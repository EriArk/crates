# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
class Visit extends "res://scripts/clan_space.gd":
	func current_slot() -> int:return -1
	func reconnect():
		welcome()

var space=Visit.new()
var left:=false
var failed:=false
func check(test:bool,why:String):
	if not test:push_error(why);failed=true

func frame(key:String):
	for i in 4:await process_frame
	var r:Rect2=space.panel.get_global_rect()
	check(root.get_visible_rect().encloses(r),key+" "+str(r))
	var path:=OS.get_environment("PORT_SHOTS")
	if path=="" or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path.path_join(key+".jpg"),.94)

func _initialize():run.call_deferred()
func run():
	space.embedded=true
	space.return_requested.connect(func():left=true)
	root.add_child(space)
	space.set_transit_controls(false)
	space.clan={"name":"Tide","terrain":"station","projects":1,"capacity":20,"industry":{"shop":1330,"lab":850,"per_unit":240,"cap":4800},
		"supplies":{"bauxite":7,"magnetite":3,"sunbell":2,"tideflower":0,"starbloom":5,"frame":2,"biogel":1}}
	space.role="builder"
	space.plan.rows.append(["shop",0,0,0,0])
	space.plan.rows.append(["lab",6,0,0,0])
	space.settlement.industry()
	await frame("crew")
	check(space.settlement.readouts[0].stock.text.begins_with("5 / 20"),"Actual parts")
	var store=space.storage
	store.research()
	await frame("projects")
	check(store.entries[0].button.disabled and not store.entries[1].button.disabled and store.entries[3].button.disabled,"Project dependencies")
	space.role="member";store.refresh()
	check(store.entries.all(func(d):return d.button.disabled),"Only builders may fund")
	space.role="builder";store.stores()
	await frame("stores")
	check(store.entries[3].button.disabled,"Empty material unavailable")
	store.entries[0].button.pressed.emit()
	store.adjust(20)
	check(store.units==5 and store.after.text.contains("0 parts"),"Maximum batch respects shared parts")
	await frame("batch")
	space.client.action="save";space.depart();check(not left,"Keep pending edit")
	space.client.action="";space.depart();check(left,"Return to game")
	space.queue_free();await process_frame
	if not failed:print("CLAN STATIONS: PASS")
	quit(int(failed))
