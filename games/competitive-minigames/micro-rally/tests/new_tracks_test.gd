# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
const Tires=preload("res://scripts/tire_surface.gd")
var failures=0
func check(ok: bool, label: String) -> void:
	if not ok: failures+=1; push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game=load("res://main.tscn").instantiate(); root.add_child(game); await process_frame
	game.set_physics_process(false)
	var cases=[
		[game.Tracks.COAST,"Copper Coast","COPPER COAST",780.0,"CopperBeacon",Tires.Kind.CONCRETE],
		[game.Tracks.CRATER,"Cinder Circuit","CINDER CIRCUIT",900.0,"CinderVent",Tires.Kind.GRAVEL]
	]
	var routes=[]
	for entry in cases:
		game.quick_track=entry[0]; game.start_race(); await physics_frame
		check(game.current_track==entry[0] and game.track.points.size()==game.track.COUNT,"New track loads its own sampled route: "+entry[1])
		check(game.track.get_node_or_null("RoadSurface")!=null and game.pickups.size()>5,"New track builds a drivable surface and supply points: "+entry[1])
		check(game.track.road_surface(game.track.points[20],20)==entry[5],"New track uses its authored tire surface: "+entry[1])
		check(game.race_limit_seconds==entry[3],"New track uses its own race limit: "+entry[1])
		check(game.track.has_node(entry[4]),"New track landmark exists: "+entry[1])
		var signs=game.track.find_children("*","Label3D",true,false).filter(func(label): return label.text==entry[2])
		check(not signs.is_empty(),"Starting arch names the selected level: "+entry[1])
		routes.append(game.track.points.duplicate())
		game.return_menu()
	check(routes.size()==2 and routes[0]!=routes[1],"New levels have independent route geometry")
	check(game.Tracks.TRACKS.has(game.Tracks.COAST) and game.Tracks.TRACKS.has(game.Tracks.CRATER),"Change track cycle can reach both new quick-play levels")
	print("NEW TRACKS TEST failures=",failures); await preload("audio_drain.gd").dispose(game,self); quit(1 if failures else 0)
