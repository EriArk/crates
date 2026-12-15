# SPDX-License-Identifier: GPL-3.0-or-later
extends "ground_kit.gd"
## One radial socket in local coordinates, with -Z pointing away from the plaza.
const GLOW:=["87ecff00","64ffe000","ffc27700","d8afff00"]
const COLORS:=["658598","258e88","ce7847","7263ab"]
var body:=StaticBody3D.new()
var accent:String
var hub
var style:int

func barrier(p:Vector3,d:Vector3,yaw:=0.) -> void:
	var hit:=CollisionShape3D.new()
	var shape:=BoxShape3D.new();shape.size=d
	hit.shape=shape;hit.position=p;hit.rotation.y=yaw;body.add_child(hit)

func batch(roof:=false) -> void:
	var m:=MeshInstance3D.new()
	m.mesh=_builder.commit();m.material_override=_mat
	if roof:m.layers=1<<(hub.CANOPY_LAYER-1)
	add_child(m)
	_builder.clear();_builder.begin(Mesh.PRIMITIVE_TRIANGLES);_vertex_count=0

func build(world,slot:int,variant:int) -> void:
	hub=world;style=variant
	rotation.y=-slot*PI/2.
	add_child(body)
	paint=COLORS[style];accent=GLOW[style]
	var orbit:bool=hub.kind=="station"
	if orbit:
		if not style:
			barrier(Vector3(0,1, -33.4),Vector3(4.6,2.7,.28))
			for y in [.25,1.15]:rod(Vector3(-3.35,y,-33.28),Vector3(3.35,y,-33.28),.09,LIGHT)
			shell(Vector3(0,.55,-33.4),Vector3(4.6,1.,.25),STEEL)
		else:habitat()
	elif style:shoal()
	if not style and not orbit:return
	if style:
		span(31. if orbit else 36.,49. if orbit else 67.,orbit)
		var at:=Vector3(0,3.59,-33.45 if orbit else -38.)
		shell(at,Vector3(2.27,.54,.23),INK)
		box(at+Vector3(0,.29,0),Vector3(2.,.038,.21),accent)
		for side:float in SIDES:
			rod(at+Vector3(side,0,0),at+Vector3(side*2.34,.35,0),.1,TRIM)
		var signpost:=Label3D.new();signpost.text=Plan.PORTS[slot].to_upper()
		signpost.position=at+Vector3.BACK*.125;signpost.font_size=64;signpost.pixel_size=.005
		signpost.modulate=Color(GLOW[style].left(6));signpost.outline_size=0;add_child(signpost)
	batch()
	if orbit and style:canopy()

func span(start:float,end:float,orbit:bool) -> void:
	var length:=end-start
	var mid:=Vector3(0,0,-(end+start)*.5)
	barrier(mid+Vector3.DOWN*.19,Vector3(4.8,.4,length))
	box(mid+Vector3.DOWN*.3,Vector3(5.1,.55,length),RUBBER)
	for i in int(length):
		var p:=Vector3(0,-.03,-start-i-.5)
		shell(p,Vector3(4.64,.085,.99),STEEL if orbit else "9b7254")
		if i%4==1:
			for side:float in SIDES:
				box(p+Vector3(side*.18,.048,0),Vector3(.45,.012,.065),accent,Basis(Vector3.UP,-side*.55))
	for side:float in SIDES:
		var p:=mid+Vector3(side*2.34,0,0)
		barrier(p+Vector3.UP*.70,Vector3(.18,1.45,length))
		for y in [.22,1.03]:box(p+Vector3.UP*y,Vector3(.095,.095,length),TRIM)
		box(p+Vector3.UP*.97,Vector3(.104,.046,length),accent)
		box(p+Vector3(-side*.26,.014,0),Vector3(.074,.009,length),ICE)
		var spans:=ceili(length/3.)
		for i in spans+1:
			var base:=Vector3(side*2.34,0,-lerpf(start,end,float(i)/spans))
			shell(base+Vector3.UP*.42,Vector3(.21,1.35,.28),paint)
			box(base+Vector3.UP*1.10,Vector3(.22,.075,.29),accent)
			if i%2==1:rod(base+Vector3.DOWN*.17,base+Vector3(-side*.96,-1.2,0),.28,STEEL)
		for z in [-start-2.,-end+2.]:
			var top:=Vector3(side*2.34,3.98,z)
			shell(top-Vector3.UP*2,Vector3(.38,4.6,.58),PEARL)
			shell(top,Vector3(.48,.55,.68),paint)
			box(top+Vector3.UP*.32,Vector3(.34,.09,.42),accent)
			rod(top,Vector3(side*2.36,1.,z+signf(z-mid.z)*2.1),.11,TRIM)
			if not orbit:rod(top,Vector3(side*2.34,-2.1,z),.39,STEEL)
		if not orbit:
			for i in 14:
				var t:=float(i)/14;var u:=float(i+1)/14
				var a:=Vector3(side*2.34,3.94-sin(t*PI)*2.5,-start-2-t*(length-4))
				var b:=Vector3(side*2.34,3.94-sin(u*PI)*2.5,-start-2-u*(length-4))
				rod(a,b,.095,TRIM);rod(a,Vector3(a.x,1,a.z),.045,accent)
		else:
			for i in 4:
				var pylon:=Vector3(side*2.31,3.95,-33.45-4.1*i)
				rod(pylon,pylon+Vector3.DOWN*4,.22,STEEL)
				rod(pylon,pylon+Vector3(-side*2.31,.41,0),.26,PEARL)
				rod(pylon+Vector3.DOWN*.12,pylon+Vector3(-side*2.31,.29,0),.07,accent)

func deck(orbit:bool) -> void:
	var radius:=16.8 if orbit else 13.2
	var floor_mesh:=CylinderMesh.new()
	floor_mesh.radial_segments=72;floor_mesh.top_radius=radius;floor_mesh.bottom_radius=radius
	floor_mesh.height=.38
	var mat:=ShaderMaterial.new();mat.shader=preload("res://shaders/clan_deck.gdshader")
	mat.set_shader_parameter("station",orbit)
	var floor_node:=MeshInstance3D.new();floor_node.mesh=floor_mesh;floor_node.material_override=mat
	var p:=Vector3(0,-.19,-64 if orbit else -80)
	add_child(floor_node);floor_node.position=p
	var base:=CylinderShape3D.new();base.radius=radius;base.height=.38
	var hit:=CollisionShape3D.new();hit.shape=base;hit.position=p;body.add_child(hit)
	for i in 64:
		var a:=i*TAU/64;var b:=(i+1)*TAU/64
		var u:=Vector3(sin(a),0,cos(a));var v:=Vector3(sin(b),0,cos(b))
		var c:=p+Vector3.UP*.19
		rod(c+u*12.3,c+v*12.3,.06,accent)
		if not orbit or i in [0,1,62,63]:continue
		var edge:=c+(u+v)*8.15
		barrier(edge+Vector3.UP*1.05,Vector3(1.7,2.25,.22),(a+b)*.5)
		for y in [.28,1.05]:rod(c+u*16.3+Vector3.UP*y,c+v*16.3+Vector3.UP*y,.09,accent if y>1 else STEEL)
		if i%2==0:rod(c+u*16.3,c+u*16.3+Vector3.UP*1.12,.18,paint)

func habitat() -> void:
	deck(true)
	var c:=Vector3(0,0,-64)
	drum(c+Vector3.DOWN*1.4,33.6,2.11,STEEL)
	drum(c+Vector3.DOWN*2.6,29.,.7,paint)
	drum(c+Vector3.DOWN*3.6,23.,1.4,INK)
	drum(c+Vector3.DOWN*4.4,17.,.23,accent)
	for i in 12:
		var b:=Basis(Vector3.UP,i*TAU/12)
		var p:=c+b*Vector3(0,-1.28,16.5)
		shell(p,Vector3(6.4,1.58,1.19),PEARL,b)
		box(p+b*Vector3(0,0,.61),Vector3(5.12,.25,.04),INK,b)
		box(p+b*Vector3(0,0,.64),Vector3(4.36,.07,.04),accent,b)
		if i%2==0:continue
		var post:=c+b*Vector3(0,0,15.66)
		drum(post+Vector3.UP*.42,1.1,.84,paint)
		drum(post+Vector3.UP*.88,.93,.10,accent)
		if style==1:
			for j in 7:frond(post+Vector3.UP*.91,j*TAU/7.,.7,1.45,.35,"65cda8")
		elif style==2:
			for j in 3:shell(post+Vector3.UP*(1.17+j*.57),Vector3(.84,.54,.84),STEEL,b)
		else:
			ring(post+Vector3.UP*1.92,1.64,accent,b*Basis(Vector3.RIGHT,PI*.5))
			_part("orb",post+Vector3.UP*1.92,Vector3.ONE*.68,ICE)

func canopy() -> void:
	var c:=Vector3(0,0,-64)
	var height:float=[0.,11.,8.5,14.][style]
	var count:int=[0,10,8,12][style]
	var glass:SurfaceTool=hub.surface()
	for j in 16:
		var t:=j*PI/32;var u:=(j+1)*PI/32
		var a:=Vector3(0,height*sin(t),16.85*cos(t))
		var b:=Vector3(0,height*sin(u),16.85*cos(u))
		for i in count:
			var rot:=Basis(Vector3.UP,(i+.5)*TAU/count)
			rod(c+rot*a,c+rot*b,.15,TRIM)
		for i in 64:
			if i in [0,1,62,63] and a.y<4.5:continue
			var l:=Basis(Vector3.UP,i*TAU/64);var r:=Basis(Vector3.UP,(i+1)*TAU/64)
			hub.tri(glass,c+l*a,c+r*a,c+r*b);hub.tri(glass,c+l*a,c+r*b,c+l*b)
			if j==10 or (style==2 and j==7):rod(c+l*a,c+r*a,.094,accent)
	var material:=ShaderMaterial.new();material.shader=preload("res://shaders/dome.gdshader")
	glass.generate_normals()
	var cover:=MeshInstance3D.new();cover.mesh=glass.commit();cover.material_override=material
	add_child(cover);cover.layers=1<<(hub.CANOPY_LAYER-1)
	cover.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drum(c+Vector3.UP*height,4.9,.54,paint)
	drum(c+Vector3.UP*(height-.32),3.5,.12,ICE)
	batch(true)

func shoal() -> void:
	deck(false)
	var c:=Vector3(0,0,-80)
	var soil:SurfaceTool=hub.surface()
	for i in 64:
		var a:=i*TAU/64;var b:=(i+1)*TAU/64
		var u:=Vector3(sin(a),0,cos(a));var v:=Vector3(sin(b),0,cos(b))
		var heights:Array[float]=[-.065,-.09,-.72,-2.55]
		for j in 3:
			soil.set_color(Color(["74ae76","d8aa71","aca1bf"][style-1] if j<2 else "ebc68e"))
			var r:=12.5+j*2.55;var s:=r+2.55
			var p:=c+u*r+Vector3.UP*heights[j];var q:=c+v*r+Vector3.UP*heights[j]
			var h:=c+u*(s+sin(a*5.)*.76)+Vector3.UP*heights[j+1]
			var k:=c+v*(s+sin(b*5.)*.76)+Vector3.UP*heights[j+1]
			if j>0:
				p+=u*sin(a*5.)*.76;q+=v*sin(b*5.)*.76
			hub.tri(soil,p,q,k);hub.tri(soil,p,k,h)
	soil.generate_normals()
	var mat:=StandardMaterial3D.new();mat.vertex_color_use_as_albedo=true
	var ground:=MeshInstance3D.new();ground.mesh=soil.commit();ground.material_override=mat
	add_child(ground);ground.create_trimesh_collision()
	var stems:SurfaceTool=hub.surface();var leaves:SurfaceTool=hub.surface()
	for i in 11:
		var a:=(i+1)*TAU/12
		var base:=c+Vector3(sin(a),0,cos(a))*14.82-Vector3.UP*.28
		if (i+style)%3==0:
			_part("orb",base,Vector3(2.4,1.78,1.85),"697b86")
		else:hub.palm(stems,leaves,base,3.9+1.45*sin(i*3.6+style),a)
	for pair in [[stems,"805842"],[leaves,["469969","bc6048","9376be"][style-1]]]:
		pair[0].generate_normals()
		var inst:=MeshInstance3D.new();inst.mesh=pair[0].commit()
		var shade:=StandardMaterial3D.new();shade.albedo_color=Color(pair[1]);shade.cull_mode=BaseMaterial3D.CULL_DISABLED
		inst.material_override=shade;add_child(inst)
