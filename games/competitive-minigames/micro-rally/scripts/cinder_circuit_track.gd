# SPDX-License-Identifier: GPL-3.0-or-later
extends "track.gd"
const Tires=preload("tire_surface.gd")
const Art=preload("art.gd")

func gate_title() -> String: return "CINDER CIRCUIT"
func gate_color() -> Color: return Color("71493c")
func roadside_theme() -> String: return "quarry"
func road_surface(_point: Vector3, _at: int) -> int: return Tires.Kind.GRAVEL
func road_follows_terrain() -> bool: return true
func _bridge_segment(_i: int) -> bool: return false
func bridge_clearance(_i: int, planned: float) -> float: return planned
func width_stations() -> Array:
	return [Vector2(0,6.0),Vector2(0.12,5.0),Vector2(0.28,7.3),Vector2(0.44,5.0),Vector2(0.60,8.0),Vector2(0.75,4.8),Vector2(0.91,7.0),Vector2(1,6.0)]
func _anchors() -> Array:
	return [Vector3(-18,0,-83),Vector3(28,0,-76),Vector3(67,0,-47),Vector3(78,0,-6),Vector3(54,0,28),Vector3(70,0,60),Vector3(35,0,81),Vector3(-8,0,72),Vector3(-57,0,83),Vector3(-80,0,48),Vector3(-76,0,7),Vector3(-54,0,-25),Vector3(-70,0,-60),Vector3(-37,0,-82)]
func base_height(x: float, z: float) -> float:
	var radius=Vector2(x,z).length()
	var rim=exp(-pow((radius-54.0)/20.0,2))
	return 3.0+rim*8.5+radius*0.018+sin(x*0.038+z*0.027)*0.32
func _build_stream() -> void:
	pass
func _decorate() -> void:
	super._decorate()
	var vent=Node3D.new(); vent.name="CinderVent"; vent.position=Vector3(0,surface_height(0,0),0); add_child(vent)
	var rim=CylinderMesh.new(); rim.top_radius=5.5; rim.bottom_radius=7.5; rim.height=2.0; rim.radial_segments=12
	var ring=MeshInstance3D.new(); ring.mesh=rim; ring.position=Vector3.UP; ring.material_override=Art.material(Color("51443d")); vent.add_child(ring)
	var core=CylinderMesh.new(); core.top_radius=3.8; core.bottom_radius=4.2; core.height=0.7; core.radial_segments=12
	var glow=MeshInstance3D.new(); glow.mesh=core; glow.position=Vector3.UP*2.05; glow.material_override=Art.material(Color("db7545"),0.65); vent.add_child(glow)
