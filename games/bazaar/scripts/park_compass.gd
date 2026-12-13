# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Headings follow the camera while it catches up with the player's turn.
const Deck=preload("res://addons/traineros/deck_ui.gd")
const NAMES:=["N","NE","E","SE","S","SW","W","NW"]
const EDGE:=Color("081c2cd9")
var bearing:=-1.0
var landmarks:Array=[]
var offsets:=PackedInt32Array()
var last:=Vector2.INF

func _ready() -> void:
	name="Compass"
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	offset_top=14;offset_bottom=71;offset_left=-172;offset_right=172

func set_park(square) -> void:
	landmarks=[[square.festival.ARENA,"cup",Deck.GOLD],[square.TOWN,"market",Deck.AQUA],[square.HARBOR,"fish",Color("9edafa")],[square.GARDEN,"life",Color("bfed98")]]
	offsets.resize(landmarks.size())

func sync(camera:Camera3D,at:Vector3) -> void:
	var facing:Vector3=-camera.global_basis.z
	# 1/3 degree is about one logical pixel. No repaint for a stationary heading.
	var angle:=roundf(fposmod(rad_to_deg(atan2(facing.x,-facing.z)),360.0)*3.0)/3.0
	var pos:=Vector2(at.x,at.z)
	if angle==bearing and pos.distance_squared_to(last)<.0625:return
	bearing=angle;last=pos
	for i in landmarks.size():
		var point:Vector3=landmarks[i][0]
		var dir:=Vector2(point.x,point.z)-pos
		offsets[i]=999
		if dir.length_squared()<64 or at.x>180:continue
		var x:=roundi(wrapf(rad_to_deg(atan2(dir.x,-dir.y))-bearing,-180,180)*3)
		if absi(x)>151:continue
		# Keep a single symbol when two destinations align on the same bearing.
		var clear:=true
		for earlier in i:
			if absi(x-offsets[earlier])<29:clear=false;break
		if clear:offsets[i]=x
	queue_redraw()

func _draw() -> void:
	var mid:=size.x*.5
	var font:=ThemeDB.fallback_font
	var base:=roundi(bearing/7.5)
	var ticks:=PackedVector2Array()
	var headings:=PackedInt32Array()
	for j in range(base-7,base+8):
		var x:=roundf(mid+(j*7.5-bearing)*3.)
		if j%6==0:headings.append(j)
		elif absf(x-mid)<153:
			ticks.append(Vector2(x,6 if j%3==0 else 10));ticks.append(Vector2(x,15))
	draw_multiline(ticks,Color(EDGE,.76),3.5)
	draw_multiline(ticks,Deck.INK,1.5)
	for j in headings:
		var x:=roundf(mid+(j*7.5-bearing)*3.)
		var alpha:=1.-smoothstep(121,171,absf(x-mid))
		var text:String=NAMES[posmod(j/6,8)]
		var at:=Vector2(x-22,17)
		draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_CENTER,44,16,4,Color(EDGE,alpha))
		draw_string(font,at,text,HORIZONTAL_ALIGNMENT_CENTER,44,16,Color(Deck.INK,alpha))
	var tip:=PackedVector2Array([Vector2(mid-5,27),Vector2(mid,22),Vector2(mid+5,27)])
	draw_polyline(tip,EDGE,5,true);draw_polyline(tip,Deck.GOLD,2.5,true)
	for i in offsets.size():
		if offsets[i]==999:continue
		var where:=Vector2(mid+offsets[i],43)
		draw_circle(where,12,Color("0d2536cc"),true,-1,true)
		Deck.Icons.draw(self,landmarks[i][1],where,18,landmarks[i][2])
