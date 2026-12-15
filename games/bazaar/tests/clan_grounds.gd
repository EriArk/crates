# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
const Plan=preload("res://scripts/ground_plan.gd")
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var plan:=Plan.new()
	assert(plan.restore([],"island"))
	assert(plan.rows.is_empty())
	assert(plan.restore([["hall",0.,0.,0.,2.],["rug",0.,0.,0.,1.]],"island"))
	assert(typeof(plan.rows[0][1])==TYPE_INT)
	assert(plan.at(Vector2.ZERO)==0)
	assert(plan.conflict(["lamp",1,1,0,3])!="")
	assert(plan.conflict(["hall",0,0,1,2],0)=="")
	assert(plan.conflict(["wall",0,18,0,2])!="")
	assert(not plan.restore([["lamp",0,22,0,1]],"station"))
	assert(plan.rows.size()==2)
	assert(not plan.restore([["../main",0,0,1,1]],"island"))
	assert(plan.restore([["receiver",0,0,0,0],["quarters",8,0,0,1]],"station"))
	assert(plan.crew_limit()==Plan.BASE_STAFF+2)
	for i in Plan.BASE_STAFF:plan.rows.append(["shop",0,0,0,0])
	assert(plan.may_remove(1))
	plan.rows.append(["lab",0,0,0,0])
	assert(not plan.may_remove(1))
	assert(plan.may_remove(0))
	var kit=preload("res://scripts/ground_kit.gd").new()
	root.add_child(kit)
	assert(not kit.is_processing())
	for key in Plan.CATALOG:
		for i in 4:
			var row:=[key,0,0,i,i]
			var model=kit.piece(row)
			var preview=kit.piece(row,true)
			assert(model.mesh.get_surface_count()==1 and model.mesh==preview.mesh)
			assert(preview.find_children("*","StaticBody3D",true,false).is_empty())
			model.free();preview.free()
	kit.free()
	print("Clan grounds PASS")
	quit()
