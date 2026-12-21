# SPDX-License-Identifier: GPL-3.0-or-later
extends "track.gd"
const Tires=preload("tire_surface.gd")
const Art=preload("art.gd")

func gate_title() -> String: return "COPPER COAST"
func gate_color() -> Color: return Color("9b533e")
func roadside_theme() -> String: return "circuit"
func road_surface(_point: Vector3, _at: int) -> int: return Tires.Kind.CONCRETE
func road_follows_terrain() -> bool: return true
func _bridge_segment(_i: int) -> bool: return false
func bridge_clearance(_i: int, planned: float) -> float: return planned
func width_stations() -> Array:
	return [Vector2(0,6.2),Vector2(0.17,7.8),Vector2(0.31,5.2),Vector2(0.48,7.0),Vector2(0.64,5.0),Vector2(0.82,7.5),Vector2(1,6.2)]
func _anchors() -> Array:
	return [Vector3(-64,0,62),Vector3(-83,0,22),Vector3(-82,0,-22),Vector3(-59,0,-63),Vector3(-22,0,-81),Vector3(22,0,-78),Vector3(62,0,-55),Vector3(82,0,-17),Vector3(71,0,24),Vector3(44,0,58),Vector3(11,0,79),Vector3(-27,0,78)]
func base_height(x: float, z: float) -> float:
	var radius=Vector2(x,z).length()
	var land=clampf(1.0-radius/112.0,0.0,1.0)
	return -1.2+7.0*pow(land,1.3)+sin(x*0.045)*0.55+cos(z*0.041)*0.48
func _build_stream() -> void:
	var plane=PlaneMesh.new(); plane.size=Vector2(240,240); plane.subdivide_depth=1
	var sea=MeshInstance3D.new(); sea.name="CoastalWater"; sea.mesh=plane; sea.position=Vector3(0,-1.9,0)
	var material=ShaderMaterial.new(); material.shader=preload("res://shaders/water.gdshader"); sea.material_override=material; add_child(sea)
func _decorate() -> void:
	super._decorate()
	var beacon=Node3D.new(); beacon.name="CopperBeacon"; beacon.position=Vector3(0,surface_height(0,0),0); add_child(beacon)
	Art.box(beacon,Vector3(3.0,13.0,3.0),Vector3.UP*6.5,Color("e6d7b5"))
	Art.box(beacon,Vector3(3.2,1.3,3.2),Vector3.UP*10.2,Color("a6533e"))
	Art.box(beacon,Vector3(4.0,1.1,4.0),Vector3.UP*13.1,Color("263b45"))
	Art.box(beacon,Vector3(2.6,0.55,2.6),Vector3.UP*13.9,Color("ffd275"))
