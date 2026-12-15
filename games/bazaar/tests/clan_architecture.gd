# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
const Plan=preload("res://scripts/ground_plan.gd")
const Layouts=preload("res://scripts/ground_layouts.gd")
const Orbit=preload("res://scripts/ground_kit.gd")
const Lagoon=preload("res://scripts/ground_lagoon.gd")

func _initialize() -> void:run.call_deferred()

func run() -> void:
	for terrain in ["island","station"]:
		var kit:Orbit=Lagoon.new() if terrain=="island" else Orbit.new()
		root.add_child(kit)
		var plan:=Plan.new()
		assert(plan.restore([],terrain,[1,2,3,1]))
		var high:=Plan.new()
		var rooms=JSON.parse_string('[["loft",0,0,0,0],["table",0,0,0,1,0],["bench",0,-2,0,1,1]]')
		assert(high.restore(rooms,terrain))
		assert(high.contents(0)==[1,2] and not high.may_remove(0))
		assert(high.conflict(["table",0,0,0,1,0])!="")
		assert(high.conflict(["table",0,0,0,1,1])=="")
		assert(high.relocated(0,["loft",3,4,1,0])[2]==["bench",1,4,1,1,1])
		assert(not Plan.new().restore([rooms[1]],terrain))
		for n in Layouts.TITLES.size():
			for slot in range(-1,4):
				for turn in 4:
					var rows:=Layouts.layout(n,plan.centre(slot),turn,3)
					assert(Layouts.issue(plan,rows)=="")
					assert(plan.rows.is_empty())
					var restored:=Plan.new()
					assert(restored.restore(rows,terrain,plan.sites))
					assert(Layouts.issue(restored,rows)!="")
					assert(restored.rows==rows)
		for key in Plan.CATALOG:
			var row:=[key,0,0,0,0]
			var preview:=kit.piece(row,true)
			var model:=kit.piece(row)
			assert(preview.mesh==model.mesh and model.mesh.get_surface_count()==1)
			assert(preview.find_children("*","StaticBody3D",true,false).is_empty())
			var glass:=model.find_children("*","MeshInstance3D",true,false)
			if key!="loft":assert(glass.size()==int(terrain=="station" and key in ["hall","gallery","shop","lab"]))
			if key=="hall":assert(not kit.blocks_visitor(row,Vector3.ZERO,.27,1.8))
			if key=="receiver":assert(kit.blocks_visitor(row,Vector3.ZERO,.27,1.8))
			model.free();preview.free()
		for row in Layouts.layout(0,Vector2i.ZERO,0,0):kit.add_child(kit.piece(row))
		await physics_frame
		await physics_frame
		var space:=kit.get_world_3d().direct_space_state
		for level in [.12,.8,1.74]:
			for offset in [-.38,0.,.38]:
				for pair in [[Vector3(offset,level,10),Vector3(offset,level,-6)],
					[Vector3(-5.95,level,offset+.48),Vector3(5.95,level,offset+.48)]]:
					var ray:=PhysicsRayQueryParameters3D.create(pair[0],pair[1])
					assert(space.intersect_ray(ray).is_empty())
		kit.free()
	print("Clan architecture PASS")
	quit()
