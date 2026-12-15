# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## A plot contains only catalog keys and grid coordinates. Never paths or packed nodes.
const LIMIT:=128
const DIRECTIONS:=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const PORTS:=["North","East","South","West","Plaza"]
const JOBS:=["shop","lab"]
const BASE_STAFF:=12
const MAX_STAFF:=16
var sites:Array=[0,0,0,0]
var reach:=80

func centre(slot:int) -> Vector2i:
	return DIRECTIONS[slot]*reach if slot>=0 else Vector2i.ZERO

func sector(p:Vector2) -> int:
	for i in 4:
		if p.distance_to(Vector2(centre(i)))<=12:return i
	return -1

func occupied(slot:int) -> bool:
	for row in rows:
		if sector(Vector2(row[1],row[2]))==slot:return true
	return false

const CATALOG:={
	"hall":["Meeting hall",7,6,"Crew pavilion"],
	"gallery":["Gallery",6,4,"Covered promenade"],
	"gate":["Portal arch",4,1,"Pass underneath"],
	"wall":["Bulkhead screen",4,1,"Partition"],
	"cloth":["Textile pod",4,3,"Fabric display"],
	"food":["Tea pod",4,3,"Tea room"],
	"games":["Toy pod",4,3,"Toy collection"],
	"table":["Mess table",4,2,"Dining room"],
	"bench":["Crew bench",3,1,"Two seats"],
	"pool":["Lily pond",4,4,"Garden"],
	"tree":["Blossom tree",3,3,"Garden"],
	"pine":["Jade pine",3,3,"Garden"],
	"bed":["Hydroponic bed",3,1,"Garden"],
	"lamp":["Light column",1,1,"Lighting"],
	"flag":["Clan pennant",1,1,"Decoration"],
	"path":["Guide strip",2,2,"Ground"],
	"deck":["Deck plate",4,4,"Ground"],
	"rug":["Cabin rug",4,3,"Ground"],
	"shop":["Workshop",5,4,"Mechanic   ·   parts"],
	"lab":["Research lab",5,4,"Scientist   ·   data"],
	"quarters":["Crew quarters",6,4,"Two berths"],
	"receiver":["Resource receiver",3,2,"Inventory to clan storage"]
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
		if typeof(item[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(item[i]) or absf(item[i])>92 or item[i]!=int(item[i]):return false
	return item[3]>=0 and item[3]<4 and item[4]>=0 and item[4]<TINTS.size()

func crew_limit(skip:=-1) -> int:
	var slots:=BASE_STAFF
	for i in rows.size():
		if skip!=i and rows[i][0]=="quarters":slots+=2
	return mini(slots,MAX_STAFF)

func count_key(key:String) -> int:
	var qty:=0
	for row in rows:
		if row[0]==key:qty+=1
	return qty

func may_remove(i:int) -> bool:
	return rows[i][0]!="quarters" or count_key("lab")+count_key("shop")<=crew_limit(i)

func conflict(item:Array,skip:=-1,loading:=false) -> String:
	if not valid(item):return "Unknown piece"
	var area:=rect(item)
	var slot:=sector(area.get_center())
	if slot>=0 and not sites[slot]:return "Connect this site first"
	var end:=(area.get_center()-Vector2(centre(slot))).abs()+area.size*.5
	if end.length()>(12. if slot>=0 else 23.8):return "Outside the building circle"
	if not surface(item[0]) and area.grow(1.5).has_point(spawn):return "Keep your arrival clear"
	var staff:=0
	for i in rows.size():
		if i!=skip and rows[i][0] in JOBS:staff+=1
		if i!=skip and surface(rows[i][0])==surface(item[0]) and area.intersects(rect(rows[i])):
			return "Overlaps "+CATALOG[rows[i][0]][0]
	if not loading and item[0] in JOBS and staff>=crew_limit(skip):
		return "All 16 crew assigned" if staff>=MAX_STAFF else "Add crew quarters for two more workers"
	if rows.size()>=LIMIT and skip<0:return "Plot full"
	return ""

func at(point:Vector2) -> int:
	var floor_index:=-1
	for i in rows.size():
		if rect(rows[i]).has_point(point):
			if not surface(rows[i][0]):return i
			floor_index=i
	return floor_index

func restore(data:Array,terrain:String,ports:Array=[0,0,0,0]) -> bool:
	if data.size()>LIMIT:return false
	if ports.size()!=4:return false
	var check=new()
	for i in 4:
		if typeof(ports[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(ports[i]) or ports[i]<0 or ports[i]>3 or ports[i]!=int(ports[i]):return false
		check.sites[i]=int(ports[i])
	check.reach=64 if terrain=="station" else 80
	check.spawn=Vector2(0,23 if terrain=="station" else 18)
	for row in data:
		if not valid(row) or check.conflict(row,-1,true)!="":return false
		check.rows.append([row[0],int(row[1]),int(row[2]),int(row[3]),int(row[4])])
	if check.count_key("shop")+check.count_key("lab")>check.crew_limit():return false
	rows=check.rows;sites=check.sites;reach=check.reach
	spawn=check.spawn
	return true
