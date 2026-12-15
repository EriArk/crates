# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## The first five cells match Ship Home's fabricator_plate.gd, OctoFox-OS
## 8c0cfdf3. Use the actual sample atlas rather than another colour code.
const Deck=preload("res://addons/traineros/deck_ui.gd")
const SPECIMENS=preload("res://assets/clan/specimens.webp")
const RAW:=["bauxite","magnetite","sunbell","tideflower","starbloom"]
const PRODUCTS:={"parts":preload("res://assets/clan/parts.svg"),"data":preload("res://assets/clan/data.svg"),
	"frame":preload("res://assets/clan/frame.svg"),"biogel":preload("res://assets/clan/biogel.svg")}

static func picture(parent:Control,key:String,px:int) -> TextureRect:
	var view:=TextureRect.new()
	view.mouse_filter=Control.MOUSE_FILTER_IGNORE
	view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.custom_minimum_size=Vector2.ONE*px
	view.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	view.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if key in RAW:
		var i:=RAW.find(key)
		var cell:=AtlasTexture.new()
		cell.atlas=SPECIMENS
		cell.region=Rect2((i%4)*224,(i/4)*224,224,224)
		cell.filter_clip=true
		view.texture=cell
	else:view.texture=PRODUCTS[key]
	parent.add_child(view)
	return view

static func text(parent:Control,caption:String,px:int,tone:=Deck.INK) -> Label:
	var l:=Label.new()
	l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color",tone)
	l.add_theme_font_size_override("font_size",px)
	l.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	parent.add_child(l)
	return l

static func row(parent:Control,gap:=8) -> HBoxContainer:
	var line:=HBoxContainer.new()
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.alignment=BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation",gap)
	parent.add_child(line)
	return line

static func tile(parent:HBoxContainer,key:String,fn:Callable) -> Dictionary:
	var b:=Button.new();parent.add_child(b)
	Deck.button(b,"",Deck.AQUA,3)
	b.custom_minimum_size=Vector2(112,164)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(fn)
	var box:=VBoxContainer.new();b.add_child(box)
	box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment=BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation",1)
	var icon:=picture(box,key,78)
	text(box,key.capitalize(),16)
	var count:=text(box,"",20,Deck.AQUA)
	var lower:=row(box,4)
	return {"button":b,"key":key,"icon":icon,"count":count,"lower":lower}

static func balances(parent:Control) -> Dictionary:
	var line:=row(parent,18)
	var labels:={}
	for key in PRODUCTS:
		var section:=row(line,6)
		picture(section,key,35)
		text(section,key.capitalize(),15,Deck.MUTED)
		labels[key]=text(section,"0",17)
	return labels

static func recipe_item(line:HBoxContainer,key:String,output:=false) -> void:
	var v:=VBoxContainer.new();line.add_child(v)
	v.custom_minimum_size.x=102
	picture(v,key,80)
	text(v,key.capitalize(),16,Deck.GOLD if output else Deck.INK)
