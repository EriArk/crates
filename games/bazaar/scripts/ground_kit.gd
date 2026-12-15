# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://scripts/skyport.gd"
## Reuse the pier's vertex-coloured primitive baker. Each finished piece is one
## shared, immutable mesh. Placement and collision remain local to the instance.
const Plan=preload("ground_plan.gd")
const DARK:="413a4b"
const BEAM:="854e45"
const BRASS:="e6a45d"
const BASE:="45616a"
const PAPER:="fff2c0"
const BLOOM:=["e47d7c","ffaca3","efc8b1","de6a83"]
const LEAF:=["1e655e","358879","5aa268","8eba6d"]
var cache:Dictionary={}
var boxes:Array=[]
var paint:=""

func _ready() -> void:
	set_process(false)
	add_child(body);add_child(rotor)
	_mat.vertex_color_use_as_albedo=true
	_mat.roughness=.78
	_builder.begin(Mesh.PRIMITIVE_TRIANGLES)

func post(v:Vector3,height:float) -> void:
	_part("rod",v+Vector3.UP*height*.5,Vector3(.22,height,.22),BEAM)
	for y in [.14,.37,height-.24]:_part("rod",v+Vector3.UP*y,Vector3(.29,.10,.29),BRASS)
	_part("round",v+Vector3.UP*.12,Vector3(.42,.24,.42),BASE)
	boxes.append([v+Vector3.UP*height*.5,Vector3(.37,height,.37)])

func paper(v:Vector3) -> void:
	_part("orb",v,Vector3(.37,.53,.37),PAPER)
	for h in [-.23,.23]:_part("rod",v+Vector3.UP*h,Vector3(.25,.075,.25),RED)
	bar(v+Vector3.DOWN*.24,v+Vector3.DOWN*.48,.05,BRASS)

func house(key:String) -> void:
	var hall:=key=="hall"
	var x:=2.92 if hall else 2.42
	var z:=2.40 if hall else 1.4
	for i:float in [-1,1]:
		for j:float in [-1,1]:
			post(Vector3(i*x,0,j*z),3.02)
			bar(Vector3(i*x,2.25,j*z),Vector3(i*(x-.63),2.84,j*z),.13,BRASS)
			paper(Vector3(i*(x-.77),2.35,j*z))
		block(Vector3(0,2.92,i*z),Vector3(2*x+.64,.24,.24),BEAM)
		block(Vector3(i*x,2.92,0),Vector3(.24,.24,2*z+.64),BEAM)
		# Raised edges and inset battens under the eaves.
		var pitch:=atan(1.13/(z+.21))
		for n in 6:
			var t:float=(n+.5)/6.0
			var span:=z+.45
			var ridge:=4.15-t*1.12+.14*pow(t,6)
			block(Vector3(0,ridge,i*t*span),Vector3(2*x+.64+.47*t,.16,span*.21),paint,false,pitch*i)
		block(Vector3(0,3.14,i*(z+.41)),Vector3(2*x+1.12,.09,.11),BRASS)
		block(Vector3(i*x,4.26,0),Vector3(.27,.28,.31),BRASS)
		if hall:
			block(Vector3(i*x,.49,0),Vector3(.16,.84,2*z),BEAM)
			block(Vector3(i*x,.96,0),Vector3(.23,.1,2*z),BRASS)
			boxes.append([Vector3(i*x,.48,0),Vector3(.19,.96,2*z)])
			for side in [-1,1]:
				for n in 6:
					block(Vector3(i*x,1.77,side*(1.05+.21*n)),Vector3(.12,1.51,.15),PAPER if n%2 else WOOD)
	block(Vector3(0,4.18,0),Vector3(2*x+.61,.23,.29),DARK)
	boxes.append([Vector3(0,3.35,0),Vector3(x*2+.8,.65,z*2+.8)])

func kiosk(key:String) -> void:
	for side:float in [-1,1]:
		post(Vector3(1.51*side,0,-.92),2.57)
		paper(Vector3(side*1.46,1.8,.91))
		bar(Vector3(side*1.5,1.45,-.9),Vector3(side*1.5,2.27,.77),.11,BEAM)
	block(Vector3(0,1.15,-1.),Vector3(2.9,2.2,.10),DARK)
	block(Vector3(0,.49,.1),Vector3(3.22,.93,1.39),BEAM)
	block(Vector3(0,.98,.1),Vector3(3.4,.13,1.57),BRASS)
	block(Vector3(0,.58,.82),Vector3(2.88,.5,.07),paint)
	for n in 9:
		var x:float=(n-4)*.41
		var stripe:=paint if n%2==0 else MILK
		block(Vector3(x,2.55,0),Vector3(.415,.13,2.72),stripe,false,.21)
		_part("orb",Vector3(x,2.25,1.32),Vector3(.41,.32,.14),stripe)
		if n%2==1:
			var shade:String=[RED,JADE,SUN,"76a4cc"][n/2]
			if key=="cloth":
				for j in 3:block(Vector3(x,1.09+j*.11,.21),Vector3(.61,.098,.75),shade if j!=1 else MILK)
			elif key=="food":
				_part("round",Vector3(x,1.18,.23),Vector3(.41,.34,.41),shade)
				_part("round",Vector3(x,1.37,.23),Vector3(.46,.07,.46),MILK)
			else:
				_part("orb",Vector3(x,1.31,.23),Vector3(.53,.55,.45),shade)
				for s in [-1,1]:
					_part("orb",Vector3(x+.17*s,1.53,.22),Vector3.ONE*.17,shade)
					_part("orb",Vector3(x+.09*s,1.35,.435),Vector3.ONE*.052,DARK)
	boxes.append([Vector3(0,.65,-.1),Vector3(3.3,1.3,2.1)])

func plant(key:String) -> void:
	var flower:=key=="tree"
	_part("round",Vector3.UP*.22,Vector3(1.64,.39,1.64),BASE)
	_part("round",Vector3.UP*.42,Vector3(1.73,.09,1.73),BRASS)
	_part("orb",Vector3.UP*.4,Vector3(1.55,.3,1.55),LEAF[0])
	bar(Vector3.ZERO,Vector3(.17,2.7,0),.33,BEAM)
	for i in 12:
		var u:=float(i)/12.
		var tip:=Vector3(cos(i*2.4)*(.77-.53*u),1.9+u*1.69,sin(i*2.4)*(.77-.53*u))
		bar(Vector3(.12,tip.y-.86,0),tip,.13,BEAM)
		_part("orb",tip,Vector3(1.39,.96 if flower else .6,1.28),(BLOOM if flower else LEAF)[i%4])
	boxes.append([Vector3.UP*.7,Vector3(1.28,1.4,1.28)])

func craft(key:String) -> void:
	match key:
		"hall","gallery":house(key)
		"cloth","food","games":kiosk(key)
		"tree","pine":plant(key)
		"gate","wall":
			for s in [-1,1]:post(Vector3(1.65*s,0,0),3.18)
			block(Vector3(0,2.75,0),Vector3(3.61,.18,.27),BEAM)
			block(Vector3(0,3.07,0),Vector3(4,.19,.68),paint)
			block(Vector3(0,3.19,0),Vector3(4,.07,.72),BRASS)
			if key=="wall":
				block(Vector3(0,1.4,0),Vector3(3.3,2.67,.10),PAPER)
				for i in 11:block(Vector3((i-5)*.3,1.4,0),Vector3(.045,2.67,.15),BEAM)
				for i in 4:block(Vector3(0,.26+i*.75,0),Vector3(3.3,.09,.16),paint)
				boxes.append([Vector3.UP*1.42,Vector3(3.45,2.84,.23)])
			else:
				for s in [-1,1]:paper(Vector3(1.15*s,2.46,0))
				boxes.append([Vector3.UP*2.93,Vector3(3.91,.4,.54)])
		"pool":
			for step in [[.14,3.87,.27,BASE],[.3,3.73,.1,BRASS],[.36,3.5,.055,"418f9e"]]:
				_part("round",Vector3.UP*step[0],Vector3(step[1],step[2],step[1]),step[3])
			for i in 9:
				var v:=Vector3(cos(i*2.38)*1.28,.412,sin(i*2.38)*1.25)
				_part("orb",v,Vector3(.54,.044,.42),LEAF[i%4])
				if i%2: _part("orb",v+Vector3.UP*.10,Vector3(.24,.19,.23),BLOOM[i%4])
			for i in 3:
				_part("cap",Vector3.UP*(.67+.39*i),Vector3(1.72-i*.47,.57,1.72-i*.47),paint)
				_part("round",Vector3.UP*(.94+.39*i),Vector3(1.09-.27*i,.10,1.09-.27*i),PAPER)
			boxes.append([Vector3.UP*.43,Vector3(3,.86,3)])
		"table","bench":
			var wide:=key=="table"
			var top:=.76 if wide else .43
			var w:=3.43 if wide else 2.74
			var d:=1.33 if wide else .66
			for i in [-1,1]:
				block(Vector3(i*w*.39,top*.5,0),Vector3(.18,top,d),BEAM)
			block(Vector3(0,top,0),Vector3(w,.13,d),WOOD)
			if wide:
				block(Vector3(0,top+.075,0),Vector3(1.35,.03,d+.02),paint)
				for i in [-1,0,1]:
					for j in [-1,1]:_part("round",Vector3(.88*i,.867,.42*j),Vector3(.4,.05,.4),PAPER)
			else:
				block(Vector3(0,.73,-.34),Vector3(w,.45,.14),paint)
				block(Vector3(0,.98,-.34),Vector3(w,.08,.19),BRASS)
			boxes.append([Vector3.UP*top*.5,Vector3(w,top,d)])
		"bed":
			block(Vector3.UP*.26,Vector3(2.89,.49,.88),BASE)
			block(Vector3.UP*.46,Vector3(2.94,.06,.94),BRASS)
			for i in 11:
				var p:=Vector3((i-5)*.234,.59,sin(2.4*i)*.17)
				_part("orb",p,Vector3.ONE*.51,LEAF[i%4])
				_part("orb",p+Vector3.UP*.21,Vector3.ONE*.255,paint if i%2 else MILK)
			boxes.append([Vector3.UP*.32,Vector3(2.9,.64,.9)])
		"flag","lamp":
			post(Vector3.ZERO,2.4)
			if key=="lamp":
				paper(Vector3.UP*2.34)
				_part("cap",Vector3.UP*2.72,Vector3(.87,.26,.87),paint)
			else:
				bar(Vector3(-.44,2.36,0),Vector3(.44,2.36,0),.09,BRASS)
				block(Vector3(0,1.71,.113),Vector3(.7,1.27,.05),paint)
				block(Vector3(0,1.82,.148),Vector3(.34,.34,.02),PAPER)
		"path","deck","rug":
			var extent:=Plan.rect([key,0,0,0,0]).size
			var color:String={"path":"b4a591","deck":"aa6944","rug":paint}[key]
			block(Vector3.UP*.035,Vector3(extent.x-.03,.06,extent.y-.03),color)
			if key=="rug":
				for side in [-1,1]:
					block(Vector3(side*1.8,.07,0),Vector3(.095,.016,2.8),BRASS)
					block(Vector3(0,.07,side*1.32),Vector3(3.68,.016,.095),BRASS)
			else:
				for i in range(1,8):block(Vector3(0,.067,extent.y*(i/8.-.5)),Vector3(extent.x-.04,.006,.02),BEAM if key=="deck" else "8d806e")

func piece(item:Array,ghost:=false) -> MeshInstance3D:
	var key:String=item[0]
	var slot:=key+str(item[4])
	if not cache.has(slot):
		paint=Plan.TINTS[int(item[4])]
		boxes=[]
		craft(key)
		var mesh:=_builder.commit()
		mesh.surface_set_material(0,_mat)
		cache[slot]=[mesh,boxes]
		_builder.clear();_builder.begin(Mesh.PRIMITIVE_TRIANGLES);_vertex_count=0
	var model:=MeshInstance3D.new()
	model.mesh=cache[slot][0]
	model.position=Vector3(item[1],0,item[2])
	model.rotation.y=item[3]*PI*.5
	if ghost:return model
	if not cache[slot][1].is_empty():
		var solid:=StaticBody3D.new()
		model.add_child(solid)
		for spec in cache[slot][1]:
			var shape:=CollisionShape3D.new()
			var box:=BoxShape3D.new();box.size=spec[1]
			shape.shape=box;solid.add_child(shape);shape.position=spec[0]
	return model
