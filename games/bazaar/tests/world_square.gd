# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Optional two-process SDK rehearsal with disposable OS accounts.
var game
var entered:=false
var active:=false

func _initialize() -> void:run.call_deferred()

func run() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.island_visit.use_endpoint(OS.get_environment("WORLD_ENDPOINT"))
	game.visitor.position.x+=OS.get_environment("WORLD_SEAT").to_int()
	active=true

func _process(_dt:float) -> bool:
	if not active:return false
	var square=game.island_visit
	if not entered and square.actors.size()==1 and square.session.linked:
		if game.personal or square.session.is_host() or (game.population.follow_routes and square.routes[0].has("shared_position")):
			print("SQUARE_CONNECTED")
			entered=true
	if entered and FileAccess.file_exists(OS.get_environment("WORLD_STOP")):
		active=false
		finish.call_deferred()
	return false

func finish() -> void:
	var square=game.island_visit
	game.show_menu()
	square.mode_button.pressed.emit()
	square.mode_button.pressed.emit()
	for i in 12:await process_frame
	if not square.actors.is_empty() or square.mode!="Solo" or (not game.personal and game.population.follow_routes):
		quit(3);return
	print("SOLO")
	await game.leave_bazaar()
