# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## A plot contains only catalog keys and grid coordinates. Never paths or packed nodes.
const LIMIT:=128
const CATALOG:={
	"hall":["Meeting hall",7,6,"Open pavilion"],
	"gallery":["Gallery",6,4,"Covered promenade"],
	"gate":["Lantern gate",4,1,"Pass underneath"],
	"wall":["Screen",4,1,"Partition"],
	"cloth":["Silk booth",4,3,"Fabric display"],
	"food":["Tea kiosk",4,3,"Tea room"],
	"games":["Festival kiosk",4,3,"Toy collection"],
	"table":["Banquet table",4,2,"Dining room"],
	"bench":["Bench",3,1,"Two seats"],
	"pool":["Lily pond",4,4,"Garden"],
	"tree":["Blossom tree",3,3,"Garden"],
	"pine":["Jade pine",3,3,"Garden"],
	"bed":["Flower box",3,1,"Garden"],
	"lamp":["Paper lantern",1,1,"Lighting"],
	"flag":["Festival flags",1,1,"Decoration"],
	"path":["Stone path",2,2,"Ground"],
	"deck":["Cedar deck",4,4,"Ground"],
	"rug":["Woven rug",4,3,"Ground"]
}
const TINTS:=["258b85","c9554b","5679b8","9966a9","eba94b"]
var rows:Array=[]
var history:Array=[]
var spawn:=Vector2(0,18)

static func surface(key:String) -> bool:
	return key in ["path","deck","rug"]

static func rect(item:Array) -> Rect2:
	var info:Array=CATALOG[item[0]]
	var extent:=Vector2(info[1],info[2]) if int(item[3])%2==0 else Vector2(info[2],info[1])
	return Rect2(Vector2(item[1],item[2])-extent*.5,extent)

static func valid(item:Variant) -> bool:
	if not item is Array or item.size()!=5 or not item[0] is String or not CATALOG.has(item[0]):return false
	for i in range(1,5):
		if typeof(item[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(item[i]) or absf(item[i])>24 or item[i]!=int(item[i]):return false
	return item[3]>=0 and item[3]<4 and item[4]>=0 and item[4]<TINTS.size()

func conflict(item:Array,skip:=-1) -> String:
	if not valid(item):return "Unknown piece"
	var area:=rect(item)
	var end:=area.get_center().abs()+area.size*.5
	if end.length()>23.8:return "Outside the building circle"
	if not surface(item[0]) and area.grow(1.5).has_point(spawn):return "Keep your arrival clear"
	for i in rows.size():
		if i!=skip and surface(rows[i][0])==surface(item[0]) and area.intersects(rect(rows[i])):
			return "Overlaps "+CATALOG[rows[i][0]][0]
	if rows.size()>=LIMIT and skip<0:return "Plot full"
	return ""

func at(point:Vector2) -> int:
	var floor_index:=-1
	for i in rows.size():
		if rect(rows[i]).has_point(point):
			if not surface(rows[i][0]):return i
			floor_index=i
	return floor_index

func restore(data:Array,terrain:String) -> bool:
	if data.size()>LIMIT:return false
	var check=new()
	check.spawn=Vector2(0,23 if terrain=="station" else 18)
	for row in data:
		if check.conflict(row)!="":return false
		check.rows.append([row[0],int(row[1]),int(row[2]),int(row[3]),int(row[4])])
	rows=check.rows
	spawn=check.spawn
	return true
