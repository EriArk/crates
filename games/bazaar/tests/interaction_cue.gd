# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
var errors:Array[String]=[]
var world
var visitor

func check(value:bool,reason:String) -> void:
	if not value:errors.append(reason);push_error(reason)

func pad(button:JoyButton) -> void:
	for down in [true,false]:
		var event:=InputEventJoypadButton.new()
		event.button_index=button;event.pressed=down
		root.push_input(event,true)

func key(code:Key) -> void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.physical_keycode=code;event.pressed=down
		root.push_input(event,true)

func _initialize() -> void:run.call_deferred()

func move(at:Vector3,heading:=0.0) -> void:
	visitor.enter_space(at+Vector3.UP*.06,heading)
	world.population.update_activity()
	world._process(0)

func run() -> void:
	world=load("res://main.tscn").instantiate()
	root.add_child(world);world.smoke_mode=true
	visitor=world.visitor
	await process_frame;await process_frame
	visitor.set_physics_process(false)
	var descriptor:=OS.get_environment("BAZAAR_TEST_DESCRIPTOR")
	if not descriptor.is_empty():visitor.appearance(JSON.parse_string(FileAccess.get_file_as_string(descriptor)))
	var compass=world.compass
	var view:=Camera3D.new();world.add_child(view)
	compass.sync(view,Vector3.ZERO)
	check(compass.bearing==0 and compass.offsets.size()==4,"Compass shows the park landmarks")
	view.rotation.y=-PI*.5
	compass.sync(view,Vector3.ZERO)
	check(compass.bearing==90,"Camera east is east on the compass")
	compass.sync(view,Vector3(210,0,0))
	check(compass.offsets==PackedInt32Array([999,999,999,999]),"Indoor cameras have no misleading exterior markers")
	view.free()
	var cue=world.cue
	cue.read_remap({},"")
	var stall:Dictionary=world.square.stall_layout(2)
	move(stall.approach,stall.yaw)
	for row in [["playstation","□","△"],["nintendo","Y","X"],["xbox","X","Y"]]:
		cue.configured_family=row[0];cue.family=row[0]
		key(KEY_LEFT);world._process(0)
		check(cue.mark.text=="F" and cue.alt_mark.text=="T","Keyboard follows pad")
		var drift:=InputEventJoypadMotion.new();drift.axis_value=.08;root.push_input(drift,true)
		check(not cue.gamepad,"Drift cannot steal keyboard")
		pad(JOY_BUTTON_LEFT_SHOULDER);world._process(0)
		check(cue.mark.text==row[1] and cue.alt_mark.text==row[2],"Two different face icons for "+row[0])
		check(world.prompt.visible and world.talk.visible and cue.tail.visible,"Both actions at the stall")
		check(not world.prompt.get_global_rect().intersects(world.talk.get_global_rect()),"No overlap")
	pad(JOY_BUTTON_A)
	check(not world.modal and visitor.jump_requested,"South only jumps")
	visitor.jump_requested=false
	pad(JOY_BUTTON_Y)
	check(world.dialogue.visible and not world.prompt.visible and not cue.tail.visible,"North talks to staff")
	pad(JOY_BUTTON_A)
	check(world.dialogue.page==0 and world.dialogue.cursor>0 and not visitor.jump_requested,"South reveals without jumping")
	pad(JOY_BUTTON_B);world._process(0)
	pad(JOY_BUTTON_X)
	check(world.services.visible and not visitor.jump_requested and not world.talk.visible,"West opens goods without a jump")
	pad(JOY_BUTTON_B);world._process(0)
	world.talk.button_down.emit()
	var bench:Vector3=world.square.GARDEN+Vector3(6,0,0)
	move(bench+Vector3(-.7,0,0),-1.1)
	world.talk.pressed.emit()
	check(not world.modal and not visitor.seated,"Release on a new target is ignored")
	pad(JOY_BUTTON_X);world._process(0)
	check(visitor.seated and world.prompt.text=="Get up" and not visitor.jump_requested,"Sit and show the inverse action")
	if not descriptor.is_empty():check(visitor.locomotion!=null and visitor.locomotion.current=="Sitting_Idle","Seated SDK pose")
	pad(JOY_BUTTON_START)
	check(world.modal and not cue.tail.visible,"Pause hides arrow")
	pad(JOY_BUTTON_B);world._process(0);key(KEY_F);world._process(0)
	check(not visitor.seated and world.prompt.text=="Sit","Same key gets up")
	var finger:=InputEventScreenTouch.new();finger.index=1;finger.pressed=true;finger.position=Vector2(14,200)
	root.push_input(finger,true);world._process(0)
	check(cue.mark.tapping and world.touch_actions.visible,"Touch does not advertise keyboard controls")
	world.prompt.button_down.emit();world.prompt.pressed.emit()
	check(visitor.seated and not world.touch_actions.visible,"Tap seats without stale movement buttons")
	world._process(0);key(KEY_E)
	check(not visitor.seated,"Legacy keyboard shortcut remains usable")
	# Exercise the exact SDL environment from OctoFox's Crates launcher.
	var prefix:="a".repeat(32)+",Gamepad,"
	var original:=prefix+"a:b0,b:b1,x:b2,y:b3,"
	var profile:={"family":"nintendo","southConfirms":false,"mapping":original}
	cue.read_remap(profile,original)
	check(cue.physical_face(JOY_BUTTON_X)==JOY_BUTTON_X,"Direct launch keeps physical positions")
	cue.read_remap(profile,prefix+"b:b0,a:b1,y:b2,x:b3,")
	cue.configured_family="nintendo";cue.family="nintendo"
	cue.active_pad=-1
	check(cue.physical_face(JOY_BUTTON_X)==JOY_BUTTON_Y and cue.physical_face(JOY_BUTTON_A)==JOY_BUTTON_B,"Launcher swaps both pairs")
	cue.active_pad=0
	if 0 not in Input.get_connected_joypads():
		world._process(0);pad(JOY_BUTTON_Y);world._process(0)
		check(visitor.seated and cue.mark.text=="Y","Nintendo west still seats from Crates")
		pad(JOY_BUTTON_Y);pad(JOY_BUTTON_B)
		check(not visitor.seated and visitor.jump_requested,"Nintendo south still jumps")
	move(Vector3(0,0,0))
	check(not world.prompt.visible and not world.talk.visible and not cue.tail.visible,"No floating hint out of range")
	world.show_menu()
	for piece in world.hud_parts:check(not piece.visible,"Pause hides the walking HUD")
	world.panel.hide();world.services.open("curios")
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(world.services.page=="decorator" and world.services.shoulder_hint.visible,"Bumper opens decorator with pad legend")
	pad(JOY_BUTTON_LEFT_SHOULDER)
	check(world.services.page=="store","Left bumper returns to supplies")
	key(KEY_UP)
	check(not world.services.shoulder_hint.visible,"Keyboard removes shoulder legend")
	world.hide_menu()
	print("BAZAAR CUES: ","PASSED" if errors.is_empty() else errors)
	await world.leave_bazaar(0 if errors.is_empty() else 1)
