# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
const Plan=preload("res://scripts/ground_plan.gd")
const District=preload("res://scripts/clan_district.gd")
func _initialize():run.call_deferred()

func run():
	for terrain in ["station","island"]:
		var plan:=Plan.new()
		var r:=64 if terrain=="station" else 80
		var rows:=[["shop",0,r,1,0],["lab",-r,0,0,1]]
		assert(not plan.restore(rows,terrain))
		assert(plan.restore(rows,terrain,[1.,2.,3.,1.]))
		assert(plan.occupied(2) and not plan.occupied(1))
		assert(plan.conflict(["lab",-r,0,1,0])!="")
		assert(plan.conflict(["tree",11,r,2,1])!="")
		assert(plan.conflict(["tree",r,1,0,1])=="")
		var hub=preload("res://scripts/personal_world.gd").new()
		hub.kind=terrain;hub.clan_space=true;hub.vista=2
		root.add_child(hub)
		var level:=0. if r==64 else 1.46
		for i in 4:
			var site:=District.new()
			hub.add_child(site);site.position.y=level;site.build(hub,i,plan.sites[i])
		await physics_frame
		await physics_frame
		var physics=hub.get_world_3d().direct_space_state
		for axis:Vector3 in [Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT]:
			var from:=Vector3.UP*(level+.62)+axis*22.
			var hit=physics.intersect_ray(PhysicsRayQueryParameters3D.create(from,from+axis*(r-22.)))
			if hit:print("Obstruction ",terrain,hit.position)
			assert(not hit)
			for step in range(44,2*r):
				var at:Vector3=axis*step*.5+Vector3.UP*level
				var floor_hit=physics.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP*.24,at-Vector3.UP*.21))
				if not floor_hit:print("Gap ",terrain,at)
				assert(floor_hit)
		var visitor=preload("res://scripts/walker.gd").new()
		hub.add_child(visitor)
		visitor.set_controls(true)
		for sign_z in [-1,1]:
			var dest:float=-(r-2) if sign_z<0 else -22
			visitor.enter_space(Vector3(0,level+.18,-22 if sign_z<0 else 2-r),0)
			visitor.touch_move=Vector2(0,sign_z)
			visitor.touch_sprint=true
			for step in 900:
				await physics_frame
				if (visitor.position.z-dest)*sign_z>0:break
			print(terrain," crossing ",sign_z," to ",visitor.position)
			assert(abs(visitor.position.z-dest)<.5 and visitor.is_on_floor())
		hub.free()
	print("Clan district crossings PASS")
	quit()
