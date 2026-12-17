# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Offline controller and store integration. No SDK orders leave this fixture.
class StoreFixture extends "res://scripts/services_client.gd":
	var last: Dictionary={}
	func connect_host() -> void:
		has_checkout=true
		ready_for_reads=true
	func checkout(args: Dictionary) -> bool:
		last=args
		return true

var failures: Array[String]=[]
var scene
var menu

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func _initialize() -> void:run.call_deferred()

func capture(label: String) -> void:
	var dir:=OS.get_environment("BAZAAR_SHOTS")
	if dir.is_empty() or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dir.path_join(label+".png"))==OK,label)

func offer(items: Array, enabled:=true) -> void:
	menu.request_view=menu.view_serial
	menu.request_page=menu.page
	menu.request_slot=menu.selected
	menu.received("bazaar.store",{"items":items,"payments_available":enabled})

func run() -> void:
	scene=load("res://main.tscn").instantiate()
	node_added.connect(func(item):
		if item.get_script()==preload("res://scripts/service_menu.gd"):
			item.client.free()
			item.client=StoreFixture.new())
	root.add_child(scene)
	scene.smoke_mode=true
	scene.square.life.stop_sound()
	menu=scene.services
	if not menu.client is StoreFixture:
		push_error("No isolated store")
		quit(1)
		return
	var walker=scene.visitor
	walker.set_physics_process(false)
	await process_frame
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var fixture:=OS.get_environment("BAZAAR_TEST_DESCRIPTOR")
	if not fixture.is_empty():
		walker.client.disconnect_host()
		walker.appearance(JSON.parse_string(FileAccess.get_file_as_string(fixture)))
	var offers: Array=[]
	for style: String in menu.Garment.STYLES:
		offers.append({"id":"costume."+style,"kind":"garment","sku":style+".set","price":50})
		for part: String in menu.Garment.SLOTS:
			var sku:=style+"."+part.to_lower()
			offers.append({"id":sku,"kind":"garment","sku":sku,"price":35 if part in ["Boots","Hat"] else 45})
	offers.append({"id":"meal.steak","kind":"food","title":"Seared steak","effects":{"health":35},"price":10})
	offers.append({"id":"case","kind":"material","title":"Empty cartridge","price":12})
	walker.position=Vector3(230,0,-1.65)
	scene._process(0)
	scene.inspect_spot()
	check(menu.service=="tailor","Tailor")
	offer(offers)
	var tile=menu.content.get_child(1).get_child(3)
	tile.grab_focus()
	await create_timer(1.1).timeout
	check(menu.garment_order("set").id=="costume.captain","Set follows preview")
	check(menu.content.size.x<=menu.shelf.size.x+1,"No horizontal overflow")
	await capture("wisp")
	menu.content.get_child(2).pressed.emit()
	check(menu.client.last=={"action":"store","offer":"costume.captain","price":50},"Single full outfit quote")
	offers[15].owned=true
	offer(offers)
	check(menu.content.get_child(2).disabled,"Owned set")
	menu.content.get_child(4).get_child(0).get_child(0).pressed.emit()
	check(not menu.content.get_child(2).visible,"No unrelated set purchase when mixing")
	menu.content.get_child(4).get_child(0).get_child(1).pressed.emit()
	check(menu.client.last=={"action":"store","offer":"botanist.top","price":45},"Single mixed item")
	offer(offers,false)
	check(menu.garment_order("Top").is_empty(),"No stale quote")
	scene.hide_menu()
	walker.position=Vector3(210,0,-1.65)
	scene._process(0)
	scene.inspect_spot()
	offer(offers)
	check(menu.service=="tea" and menu.content.get_child_count()==2,"Tea shop serves only food")
	menu.content.get_child(-1).pressed.emit()
	check(menu.client.last.offer=="meal.steak","Food order")
	scene.hide_menu()
	check_counter()
	print("BAZAAR_SHOP ",JSON.stringify({"failures":failures}))
	walker.clear_identity("test")
	await scene.leave_bazaar(0 if failures.is_empty() else 1)

func check_counter()->void:
	menu.client.has_counter=true
	menu.show();menu.service="stall";menu.page="mine";menu.selected=2
	menu.world_data={"player_id":"pilot","payments_available":true,"places":[{"slot":2,"tenant_id":"pilot","species":"Frog"}]}
	menu.loading=false;menu.resolve_needed=false
	menu.server_items=[{"id":"sale","state":"listed","seller_id":"pilot","revision":"5","price":65,"presentation":{"title":"Sample"}}]
	for action in ["reprice","withdraw"]:
		menu.loading=false;menu.render()
		check(menu.inspector.visible,"Seller can inspect listings at the counter")
		var controls:Array=menu.detail.find_children("*","Button",true,false)
		check(controls.size()==2,"Seller has both actions")
		if controls.size()!=2:return
		controls[0 if action=="reprice" else 1].pressed.emit()
		check(menu.client.last=={"action":action,"slot":2,"listing_id":"sale","revision":"5","price":65},"Review "+action+" with its quote")
	menu.loading=false;menu.page="goods";menu.server_items[0].seller_id="other"
	menu.render()
	var lot:Dictionary=menu.server_items[0]
	menu.buy_good(lot)
	check(menu.client.last.action=="buy" and menu.client.last.price==65,"Review exactly one purchase")
	menu.client.last={}
	menu.buy_good(lot)
	check(menu.client.last.is_empty(),"Ignore repeated confirm during review")
	menu.loading=false;menu.resolve_needed=true;menu.render()
	check(not menu.may_buy(lot) and menu.find_child("Resolve",true,false).visible,"Recover outstanding receipt first")
	menu.buy_good(lot)
	check(menu.client.last.is_empty(),"No retry before receipt")
	menu.checkout({"action":"inventory"})
	menu.received("bazaar.checkout",{"viewed":true})
	check(menu.resolve_needed,"Viewing inventory never resolves a payment")
	menu.loading=false
	menu.checkout({"action":"resolve"})
	check(menu.client.last.action=="resolve","Allow receipt recovery")
	menu.close()
