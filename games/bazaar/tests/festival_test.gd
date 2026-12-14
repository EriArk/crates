# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree

class TicketFixture extends "res://scripts/festival_wallet.gd":
	var attempts:=0
	var orders: Array[Dictionary]=[]
	func checkout(args: Dictionary) -> bool:
		orders.append(args)
		return true
	func read(method: String, _args: Dictionary={}) -> bool:
		if method=="bazaar.festival.attempt":attempts+=1
		return true

var failures:=0
var world
var desk
var ground

func check(ok: bool, label: String) -> void:
	if not ok:push_error(label);failures+=1

func _initialize() -> void:
	run.call_deferred()

func visit(at: Vector3, kind: String) -> void:
	world.visitor.enter_space(at+Vector3.UP*.15,0)
	await process_frame
	await process_frame
	check(world.nearest.get("festival")==kind,"Approach "+kind)
	world.inspect_spot()
	check(world.modal and desk.mode==kind,"Open "+kind)

func tap_pad(button: JoyButton) -> void:
	var event:=InputEventJoypadButton.new()
	event.button_index=button
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func snapshot_for(game: String, shots: Array, maximum: int) -> Dictionary:
	return {"game":game,"player_id":"qa","price":10,"limit":maximum,"payments_available":true,"round":{
		"id":"qa-ticket","complete":shots.size()==maximum,"attempts":shots,"prize":"Honey Bear" if game=="gallery" and shots.size()>=3 else null}}

func capture(name_: String) -> void:
	var path:=OS.get_environment("FESTIVAL_CAPTURE")
	if path.is_empty() or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path.path_join(name_+".jpg"))

func run() -> void:
	node_added.connect(func(node):
		if node.get_script()==preload("res://scripts/festival_panel.gd"):
			node.wallet.free()
			node.wallet=TicketFixture.new())
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	desk=world.festival
	ground=world.square.festival
	for i in 3:await physics_frame
	tap_pad(JOY_BUTTON_B)
	check(not world.modal,"Back while walking leaves the field menu closed")
	tap_pad(JOY_BUTTON_START)
	check(world.modal and world.panel.visible,"Start opens the field menu")
	tap_pad(JOY_BUTTON_A)
	check(not world.modal,"Primary activates Resume on the focused field menu")
	tap_pad(JOY_BUTTON_START)
	tap_pad(JOY_BUTTON_B)
	check(not world.modal,"Back closes the field menu")
	await visit(ground.STALL+Vector3(0,0,1.45),"rings")
	check(not ground.active and not desk.wallet.playable() and desk.practice.visible,"Free practice alongside tickets")
	desk.practice.emit_signal("pressed")
	for i in 3:
		ground.endpoint=ground.TARGETS[i]
		tap_pad(JOY_BUTTON_A)
		for n in 100:
			if not ground.flying:break
			await physics_frame
	check(desk.tries.size()==3 and ground.score==6 and desk.play.text=="Again","Practice scoring and replay")
	tap_pad(JOY_BUTTON_A)
	check(desk.tries.is_empty() and ground.thrown==0 and desk.wallet.attempts==0 and desk.wallet.orders.is_empty(),"No paid attempts in practice")
	await capture("practice-rings")
	tap_pad(JOY_BUTTON_B)
	await visit(ground.STALL+Vector3(0,0,1.45),"rings")
	# Recorded SDK replies drive the same throw, resume and result UI as the live host.
	var shots:Array=[]
	desk.wallet._received("bazaar.festival",snapshot_for("rings",shots.duplicate(),3))
	desk.wallet.ready_for_reads=true
	desk._refresh()
	desk.play.grab_focus()
	tap_pad(JOY_BUTTON_DPAD_DOWN)
	check(desk.play.has_focus() and world.modal,"Ring aim does not move focus to Back")
	tap_pad(JOY_BUTTON_A)
	check(desk.wallet.attempts==1 and ground.flying,"One primary press throws one ring")
	ground.begin()
	ground.aim=ground.TARGETS[1];ground.clock=PI/5.6;ground._update_cursor()
	check(ground.endpoint.distance_to(ground.TARGETS[1])>.09,"Timing a ring changes whether it clears the peg")
	await capture("wanage")
	for i in 3:
		var peg:Vector2=ground.TARGETS[i]
		shots.append({"x":roundi(peg.x*100),"y":roundi(peg.y*100),"target":i,"points":ground.AWARDS[i]})
		desk.wallet._received("bazaar.festival.attempt",snapshot_for("rings",shots.duplicate(),3))
		check(ground.flight_point(peg,ground.catch_time,ground.catch_time,true,ground.HAND).distance_to(ground.board_point(peg)+Vector3.UP*ground.PEG_HEIGHT)<.001,"Ring crosses the top of the peg")
		var fps:int=[30,60,120][i]
		for frame in fps*2:ground._process(1.0/fps)
		check(ground.rings.back().position.distance_to(ground.board_point(peg))<.10,"Caught ring rests around its peg")
	check(ground.thrown==3 and ground.score==6 and desk.play.text.contains("10 Sparks"),"Three rings score and replay needs a ticket")
	var center:Vector2=ground.TARGETS[1]
	check(ground.catches(center+Vector2(.09,0)) and not ground.catches(center+Vector2(.10,0)),"One centimetre outside the ring misses")
	ground.begin()
	ground.start_throw(center+Vector2(.18,.0))
	ground._process(2.0)
	check(ground.awaiting_throw and ground.score==0 and not ground.flying,"Finishing the flight cannot award points before the receipt")
	var missed_at:Vector3=ground.rings.back().position
	var miss:={"x":roundi((center.x+.18)*100),"y":roundi(center.y*100),"target":-1,"points":0}
	ground.confirm_throw(miss)
	ground.restore([miss])
	check(ground.rings.back().position.distance_to(missed_at)<.001 and ground.score==0,"Reopening reproduces a missed throw and its resting place")
	desk.close()
	check(not world.modal and world.visitor.input_enabled and ground.rings.is_empty(),"Walking and camera restored")
	await visit(ground.gallery.SITE+Vector3(0,0,1.28),"gallery")
	desk.practice.emit_signal("pressed")
	var practice_target:Vector2=ground.gallery.MARKS[1]
	ground.gallery.point(practice_target+Vector2.RIGHT*ground.gallery.rail_offset(0,ground.gallery.rail_time+ground.gallery.TRAVEL))
	var submitted:int=desk.wallet.attempts
	tap_pad(JOY_BUTTON_A)
	check(desk.tries.size()==1 and desk.tries[0].points==1 and desk.wallet.attempts==submitted,"Local gallery hit")
	desk.wallet._received("bazaar.festival",snapshot_for("gallery",[],5))
	check(desk.training and desk.tries.size()==1,"Late wallet reply cannot replace practice")
	await capture("practice-gallery")
	tap_pad(JOY_BUTTON_B)
	await visit(ground.gallery.SITE+Vector3(0,0,1.28),"gallery")
	desk.wallet.message=""
	desk.wallet._received("bazaar.festival",snapshot_for("gallery",[],5))
	check(ground.gallery.sight.visible and world.service_camera.current,"First-person sights")
	var relative:Vector2=ground.gallery.MARKS[0]
	var screen:Vector2=world.service_camera.unproject_position(ground.gallery.to_global(Vector3(relative.x,relative.y,ground.gallery.RACK_Z)))
	ground.gallery.pointer(world.service_camera,screen)
	check(ground.gallery.aim.distance_to(relative)<.01,"Pointer hits target plane")
	check(world.service_camera.global_position.z-ground.gallery.to_global(Vector3.BACK*ground.gallery.RACK_Z).z>6,"Gallery has a real shooting lane")
	ground.gallery.rail_time=0
	ground.gallery.point(relative)
	check(absf(ground.gallery.ticket_impact().x-relative.x)>.25,"A moving toy leaves the original aim")
	var misses:=0
	for row in 2:
		misses=0
		for n in 120:
			var t:float=n*TAU/(120.0*(2.7 if row==0 else 2.2))
			if absf(ground.gallery.rail_offset(row,t+ground.gallery.TRAVEL)-ground.gallery.rail_offset(row,t))>.25:misses+=1
		check(misses>=50 and misses<=90,"Tracking the current centre sometimes misses and near the turn still works")
	var lead:float=ground.gallery.rail_offset(0,ground.gallery.TRAVEL)
	ground.gallery.point(relative+Vector2(lead,0))
	check(ground.gallery.ticket_impact().distance_to(relative)<.001,"Leading the moving toy hits its centre")
	desk.wallet.ready_for_reads=true
	desk._refresh()
	var initial:int=desk.wallet.attempts
	tap_pad(JOY_BUTTON_A)
	check(desk.wallet.attempts==initial+1 and ground.gallery.in_flight,"One primary press fires one gallery shot")
	tap_pad(JOY_BUTTON_B)
	check(not world.modal,"Back leaves an active gallery round")
	await visit(ground.gallery.SITE+Vector3(0,0,1.28),"gallery")
	desk.wallet._received("bazaar.festival",snapshot_for("gallery",[],5))
	await capture("gallery")
	shots.clear()
	for i in 3:
		shots.append({"x":0,"y":0,"target":i,"points":1})
		desk.wallet._received("bazaar.festival.attempt",snapshot_for("gallery",shots.duplicate(),5))
	await create_timer(.4).timeout
	check(ground.gallery.ribbons.size()==5 and ground.gallery.ribbons[2].visible and not ground.gallery.ribbons[1].visible,"Only the won plush has a ribbon")
	check(not ground.gallery.toys[2].visible and desk.bag.visible and desk.info.text.contains("Honey Bear"),"Prize announced on third hit")
	desk.close()
	check(ground.gallery.toys[2].visible and not ground.gallery.launcher.visible,"Booth resets for passers-by")
	await visit(ground.gallery.SITE+Vector3(0,0,1.28),"gallery")
	desk.wallet._received("bazaar.festival",snapshot_for("gallery",shots,5))
	check(not ground.gallery.toys[0].visible and desk.info.text.contains("2 / 5 left"),"Resume the same paid round")
	desk.close()
	await visit(ground.ARENA+Vector3(0,0,-.55),"arena")
	check(not desk.join.visible or desk.join.disabled,"Online entry requires a pair")
	desk.open("golf_local")
	check(desk.local_pid<0 and desk.wallet.game=="golf_local","Local pair needs a ticket before launch")
	var previous:=OS.get_environment("TRAINEROS_FESTIVAL_GOLF")
	OS.set_environment("TRAINEROS_FESTIVAL_GOLF","/does-not-exist/fixture-golf")
	desk.wallet.ready_for_reads=true
	desk.wallet._received("bazaar.festival",{"game":"golf_local","price":10,"payments_available":true})
	desk._play()
	check(desk.play.disabled and desk.wallet.orders.is_empty(),"Missing Pocket Golf blocks payment")
	if previous.is_empty():OS.unset_environment("TRAINEROS_FESTIVAL_GOLF")
	else:OS.set_environment("TRAINEROS_FESTIVAL_GOLF",previous)
	desk.open("rings")
	desk.wallet.ready_for_reads=true
	desk.wallet._received("bazaar.festival",{"game":"rings","price":10,"payments_available":true})
	desk._play()
	check(desk.wallet.orders==[{"action":"festival","game":"rings","price":10}],"One reviewed Wanage ticket")
	desk.wallet._received("bazaar.festival",snapshot_for("rings",[],3))
	desk.wallet.buy()
	check(desk.wallet.orders.size()==1,"Resume an open ticket without another checkout")
	print("FESTIVAL integration failures=",failures)
	await world.leave_bazaar(1 if failures else 0)
