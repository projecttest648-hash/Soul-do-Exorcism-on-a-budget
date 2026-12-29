extends Node2D
## Shared home plan in PixelWorld's 688 x 384 grid. Reflect around the
## entry aisle so mirrored homes keep the same exit and both open doorways.
const PRIVATE := ["apartment","albularyo_home","driver_home","maya_home","nico_home"]
const FAMILY := ["rivera","santos","reyes","navarro","dizon","flores","marin","agbay","lim"]
const HOMES := PRIVATE + FAMILY
const MIRRORED := ["albularyo_home","nico_home","rivera","reyes","dizon","marin","lim"]
# Lounge upholstery, pillow, floor runner and centre rug tint.
const COLORS := {
	"apartment":["366365","b45835","9a503b","ffffff"],
	"albularyo_home":["62543b","828949","456450","ffe29e"],
	"driver_home":["374c6a","b66338","415866","bbcfea"],
	"maya_home":["365867","be6563","80515b","f9d3bc"],
	"nico_home":["724538","c78a3c","445571","d4dcff"],
	"rivera":["82473a","e2a95a","8d4b40","ffdfb0"],
	"santos":["664056","c38757","67435c","f1c5de"],
	"reyes":["3a5f52","a24a4e","40635b","bce7cb"],
	"navarro":["384b6a","d49745","346475","b5cadf"],
	"flores":["824b64","dfad75","ae646b","f0d4a6"],
	"agbay":["705038","729480","88553c","d8b779"],
	"lim":["43576b","e6ad7d","747ba3","a1c6ca"],
	"marin":["334962","be8b60","376774","ecd093"],
	"dizon":["397169","e09562","9d5438","f5d392"]
}
var room_id: String
var fabric: Array
var mirrored := false
var family := false
const WALLS := [263,425]
const OPEN_TOP := 202
const OPEN_BOTTOM := 278
const INK := "251f29"
const BEAM := "72412c"
const HONEY := "d69554"
const LINEN := "f7d39b"

static func furnish(w) -> void:
	var plan := new()
	plan.name = "Tahanan"
	plan.z_index = -12
	plan.room_id = w.kind
	plan.mirrored = w.kind in MIRRORED
	plan.family = w.kind in FAMILY
	plan.fabric = COLORS[w.kind]
	if plan.mirrored:
		plan.position.x = 688
		plan.scale.x = -1
	w.home_plan = plan
	w.add_child(plan)
	plan.fit_rooms(w)

# Seats and mats are measured from the furnished room, not the street address.
const TABLES={
	"rivera":Vector2(344,207),"santos":Vector2(163,273),"reyes":Vector2(163,242),
	"navarro":Vector2(344,207),"dizon":Vector2(163,267),"flores":Vector2(344,207),
	"marin":Vector2(525,267),"agbay":Vector2(525,267),"lim":Vector2(344,207),
	"apartment":Vector2(525,267),"maya_home":Vector2(163,267),"nico_home":Vector2(163,242),
	"albularyo_home":Vector2(344,207),"driver_home":Vector2(525,267)
}
func stool(first:bool)->Vector2:
	# Keep both feet inside the wall at the outermost chair.
	var seat:Vector2=TABLES[room_id]+Vector2(-46 if first else 46,20)
	seat.x=clampf(seat.x,120,568)
	return seat

func mat_position(first:bool)->Vector2:
	return point(Vector2(526,172 if first else 209))

func point(p:Vector2) -> Vector2:
	return Vector2(688-p.x,p.y) if mirrored else p

func footprint(rect:Rect2) -> Rect2:
	if mirrored: rect.position.x=688-rect.end.x
	return rect

func fit_rooms(w) -> void:
	for x in WALLS:
		w.solids.append(Rect2(x-14,98,28,OPEN_TOP-98+5))
		w.solids.append(Rect2(x-14,OPEN_BOTTOM-3,28,350-OPEN_BOTTOM+3))
	# The private homes have a bedside save point. Family beds are scenery.
	w.furnishing(w.PROPS,0,point(Vector2(144,184)),Vector2(86,98),Vector2(74,82))
	if family:
		w.npc_positions[room_id]=Vector2(309,180)
		var keepsake=preload("res://scripts/clinical_art.gd").new()
		keepsake.kind="token"
		keepsake.variant=FAMILY.find(room_id)
		keepsake.position=point(Vector2(225,282))
		keepsake.z_index=322
		w.add_child(keepsake)
	else:
		w.rest_point(point(Vector2(170,188)))
	work_corner(w)

	w.solids.append(Rect2(290,102,108,53))
	w.solids.append(footprint(Rect2(372,291,39,34)))
	var rug=w.object("decor-v3.png",2,Vector2(344,257),Vector2(151,113))
	rug.z_index=-8
	rug.modulate=Color(fabric[3])
	w.furnishing(w.PROPS,14,point(Vector2(287,163)),Vector2(34,44),Vector2(21,14))
	if room_id in ["driver_home","nico_home"]:
		w.object(w.INTERIOR,15 if room_id=="driver_home" else 13,point(Vector2(392,319)),Vector2(44,48))
	elif room_id=="albularyo_home":
		w.object(w.ORIGIN_PROPS,1,point(Vector2(392,321)),Vector2(51,53))
	elif room_id=="maya_home":
		w.object(w.INTERIOR,5,point(Vector2(392,321)),Vector2(57,49))
	else:
		w.object(w.PROPS,11,point(Vector2(392,299)),Vector2(42,41))

	w.furnishing(w.INTERIOR,1,point(Vector2(466,146)),Vector2(86,72),Vector2(62,45))
	w.solids.append(footprint(Rect2(497,98,42,49)))
	w.furnishing(w.PROPS,3,point(Vector2(557,148)),Vector2(75,79),Vector2(47,49))
	w.furnishing(w.INTERIOR,0,point(Vector2(495,282)),Vector2(104,78),Vector2(87,36))
	w.furnishing(w.PROPS,7,point(Vector2(563,303)),Vector2(55,57),Vector2(32,22))
	w.object("decor-v3.png",7,point(Vector2(528,121)),Vector2(19,19))

func work_corner(w) -> void:
	var shelf := point(Vector2(219,153))
	var bench := point(Vector2(202,321))
	var side := point(Vector2(124,295))
	var shelf_base := Vector2(76,53)
	var bench_base := Vector2(81,42)
	var side_base := Vector2(26,14)
	match room_id:
		"albularyo_home":
			w.furnishing(w.ORIGIN_PROPS,1,shelf,Vector2(74,79),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,0,bench,Vector2(103,82),bench_base)
			w.furnishing(w.PROPS,14,side,Vector2(42,51),side_base)
		"driver_home","navarro":
			w.furnishing(w.INTERIOR,2,shelf,Vector2(82,82),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,2,bench,Vector2(102,82),bench_base)
			w.furnishing(w.ORIGIN_PROPS,3,side,Vector2(47,55),side_base)
		"maya_home","flores":
			w.furnishing(w.ORIGIN_PROPS,4,shelf,Vector2(81,82),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,5,bench,Vector2(90,78),bench_base)
			w.furnishing(w.INTERIOR,9,side,Vector2(42,46),side_base)
		"nico_home":
			w.furnishing(w.ORIGIN_PROPS,6,shelf,Vector2(80,84),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,7,bench,Vector2(100,83),bench_base)
			w.furnishing(w.INTERIOR,3,side,Vector2(39,52),side_base)
		"agbay":
			w.furnishing(w.INTERIOR,8,shelf,Vector2(76,78),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,2,bench,Vector2(95,79),bench_base)
			w.furnishing(w.PROPS,14,side,Vector2(38,50),side_base)
		"lim":
			w.furnishing(w.INTERIOR,2,shelf,Vector2(74,79),shelf_base)
			w.furnishing(w.INTERIOR,10,bench,Vector2(89,66),bench_base)
			w.furnishing(w.ORIGIN_PROPS,3,side,Vector2(41,50),side_base)
		"marin":
			w.furnishing(w.ORIGIN_PROPS,6,shelf,Vector2(80,84),shelf_base)
			w.furnishing(w.PROPS,1,bench,Vector2(90,78),bench_base)
			w.furnishing(w.PROPS,14,side,Vector2(42,51),side_base)
		"rivera","dizon":
			w.furnishing(w.INTERIOR,2,shelf,Vector2(85,80),shelf_base)
			w.furnishing(w.PROPS,1,bench,Vector2(90,78),bench_base)
			w.furnishing(w.PROPS,14,side,Vector2(42,51),side_base)
			w.furnishing(w.INTERIOR,10,point(Vector2(567,334)),Vector2(42,43),Vector2(32,16))
		"santos":
			w.furnishing(w.ORIGIN_PROPS,1,shelf,Vector2(74,79),shelf_base)
			w.furnishing(w.PROPS,1,bench,Vector2(92,75),bench_base)
			w.furnishing(w.INTERIOR,3,side,Vector2(39,52),side_base)
		"reyes":
			w.furnishing(w.ORIGIN_PROPS,1,shelf,Vector2(74,79),shelf_base)
			w.furnishing(w.PROPS,8,bench,Vector2(100,72),bench_base)
			w.furnishing(w.PROPS,6,side,Vector2(42,50),side_base)
		_:
			w.furnishing(w.ORIGIN_PROPS,1,shelf,Vector2(74,79),shelf_base)
			w.furnishing(w.ORIGIN_PROPS,5,bench,Vector2(90,78),bench_base)
			w.furnishing(w.INTERIOR,3,side,Vector2(39,52),side_base)

func r(x,y,width,height,paint):
	draw_rect(Rect2(x,y,width,height),Color(paint))

func _draw() -> void:
	# Dark narra flooring in the bedroom, a sunlit central aisle, washable tiles in the kitchen.
	r(100,98,163,247,"5a272137")
	r(263,98,162,247,"e8aa4a14")
	for x in range(102,422,18):
		r(x,98,1,247,"4722262d")
		r(x+1,98,1,247,"ffe4b323")
		for j in 4:
			var y=113+j*58+posmod(x*3,32)
			r(x,y,18,1,"42212450")
			r(x+3,y+4,8,1,"f2d4ab20")
	kitchen()
	# Paired curtain ties frame the sleeping nook.
	r(154,53,56,3,INK)
	r(155,54,54,1,HONEY)
	for side in [-1,1]:
		var edge=182+side*21
		for y in range(56,90):
			var length=4+absi(77-y)/3.0
			var x=edge+mini(0,-side*roundi(length))
			r(x,y,roundi(length)+1,1,"512731")
			r(x+1,y,roundi(length)-1,1,"aa5133")
			r(x+2,y,1,1,"dd8550")
		r(edge-4,76,9,3,BEAM)
		r(edge-4,76,9,1,LINEN)
	mat(121,205,104,38,fabric[2],"eeb774")
	# A woven mat under the dining set, mirrored with the kitchen.
	mat(445,230,101,66,fabric[2],"e3bf87")
	mat(319,312,50,23,"81503b","e5ac6c")
	for x in WALLS:
		partition(x)
	sofa()
	if room_id in FAMILY or room_id=="apartment": television()
	keepsakes()
	# A pair of sandals on the entrance mat.
	for x in [352,359]:
		r(x,319,5,11,INK)
		r(x+1,319,3,10,"739b95")
		r(x,322,5,3,"283944")
		r(x+1,322,3,1,"b3d3c0")

func mat(x,y,width,height,base,weave):
	r(x,y+2,width+2,height,"23192754")
	r(x,y,width,height,INK)
	r(x+1,y+1,width-2,height-2,base)
	for i in range(2,height-1,3):
		r(x-2,y+i,width+4,1,"ffce843a")
		r(x-2,y+i,3,1,weave)
		r(x+width-1,y+i,3,1,weave)
	for i in [3,6,width-7,width-4]:r(x+i,y+1,1,height-2,weave)
	for i in range(11,width-8,8):
		var cy=y+floori(height*.5)
		for j in range(-3,4):
			r(x+i-3+absi(j),cy+j,1,1,weave)
			r(x+i+3-absi(j),cy+j,1,1,weave)

func kitchen():
	r(425,98,163,247,"6e847c")
	for i in 9:
		for j in 16:
			var x=426+i*18
			var y=98+j*16
			var h=mini(15,345-y)
			r(x,y,17,h,["bfbc99","c5c3a3","bcc0a4"][(i*7+j*5+i*j)%3])
			r(x,y,17,1,"ebe0b3")
			r(x,y,1,h,"d7d4b7")
			if j>0:
				r(x-2,y-1,3,1,"516e64")
				r(x-1,y-2,1,3,"507469")
	r(431,98,157,10,"3126344a")
	r(431,335,157,10,"3e31352c")
	# Glazed splashback, chopping board rail and brass hooks.
	r(432,78,150,19,"31575a")
	for i in range(433,579,10):
		for y in [79,88]:
			r(i,y,9,8,"73a7a0")
			r(i,y,9,1,"aed1b4")
			r(i+1,y+1,1,2,"dddcae")
	r(449,62,36,4,INK)
	r(450,63,34,1,HONEY)
	for x in [454,463,473,480]:
		r(x-1,65,3,10,INK)
		r(x,64,1,11,"d8ab69")
		r(x-2,73,5,6,INK)
		r(x-1,74,3,4,"a9b8a6")
		r(x-1,74,1,3,"f9e7c0")
	# Sink with a curved tap and matching two-door base.
	r(496,121,44,26,INK)
	r(497,124,42,20,"336161")
	for x in [499,519]:
		r(x,125,18,17,"518080")
		r(x+1,126,16,1,"86aaa0")
		r(x+2,139,14,2,"365f61")
		r(x+13 if x<519 else x+3,129,3,3,INK)
		r(x+13 if x<519 else x+3,129,2,1,HONEY)
	r(495,112,45,12,INK)
	r(496,113,43,9,"cfb996")
	r(496,121,43,1,"efe1be")
	r(499,114,23,6,"415462")
	r(500,116,21,3,"7b9392")
	r(507,104,3,12,INK)
	r(509,103,6,3,INK)
	r(514,105,2,4,INK)
	r(508,105,1,10,"d9ded6")
	r(509,104,5,1,"eee0b4")
	r(442,147,136,3,"2c202946")
	r(443,150,134,2,"2c202922")
	mat(469,158,58,18,"416f6b","eddeae")

func partition(x):
	# Short timber returns, cut away over the walking gaps.
	for span in [[45,OPEN_TOP],[OPEN_BOTTOM,346]]:
		var y=span[0]
		var height=span[1]-y
		r(x-10,y,23,height,"24182142")
		r(x+7,y,9,height,"25172923")
		r(x-6,y,13,height,INK)
		r(x-5,y,10,height,BEAM)
		r(x-4,y,2,height,HONEY)
		r(x-1,y,3,height,"975735")
		r(x+4,y,1,height,"b07140")
		for j in range(y+12,y+height-12,22):
			r(x-4,j,9,1,"532730")
			r(x-3,j+1,7,1,"d99450")
		for j in [y,y+height-13]:
			r(x-8,j,17,13,INK)
			r(x-6,j+1,13,10,BEAM)
			r(x-5,j+1,11,4,"be8046")
			r(x-6,j+1,13,1,LINEN)
			r(x-4,j+7,9,2,"47262b")
			r(x,j+6,2,3,"e1af6f")
	# Uninterrupted floor between the two jambs. No rail across the opening.
	r(x-8,OPEN_TOP,16,3,"29192460")
	r(x-6,OPEN_TOP+3,12,2,"29192436")
	r(x-9,OPEN_BOTTOM-3,18,3,"29192440")
	# Slender slats on the jambs read as a raised partition even from above.
	for j in [OPEN_TOP-40,OPEN_BOTTOM+23]:
		for i in range(4):r(x-2,j+i*4,5,2,"48232a")

func sofa():
	# Woven frame with deep green seat cushions and two embroidered pillows.
	r(296,113,100,43,"25172048")
	r(291,149,106,5,"2c1c2b40")
	for x in [300,383]:
		r(x,143,7,10,INK)
		r(x+2,145,3,7,BEAM)
	r(297,108,94,40,INK)
	r(299,109,90,36,"85502f")
	r(299,110,90,2,HONEY)
	for x in [301,330,359]:
		r(x,113,28,25,"20303b")
		var cushion=Color(fabric[0])
		r(x+1,114,26,14,cushion)
		r(x+2,115,24,2,cushion.lightened(.22))
		r(x+1,127,26,2,cushion.darkened(.22))
		r(x,130,28,9,cushion.lightened(.11))
		r(x+1,130,26,2,cushion.lightened(.32))
		r(x+1,137,26,3,cushion.darkened(.18))
	for x in [292,386]:
		r(x,121,10,26,INK)
		r(x+1,122,8,22,BEAM)
		r(x+2,123,6,9,"c08148")
		r(x+2,123,6,1,"f8cb89")
		r(x+2,134,2,10,"a8673d")
	r(301,141,86,2,HONEY)
	for x in range(304,386,4):r(x,144,2,2,"ab703e")
	for x in [305,368]:
		r(x,117,15,15,"542f29")
		r(x+1,118,13,13,fabric[1])
		r(x+2,118,11,2,"ec9e56")
		for j in range(-4,5):
			r(x+7-4+absi(j),124+j,9-2*absi(j),1,LINEN)
		r(x+6,123,3,3,"9f4732")

func television():
	r(374,319,38,6,"271c2944")
	r(374,297,36,24,INK)
	r(375,298,34,21,"7e482e")
	r(376,298,32,2,HONEY)
	r(377,303,30,12,"33252b")
	for i in 6:
		r(379+i*3,305+i%2,2,9-i%2,["b86542","ac9868","609083"][i%3])
	r(399,308,7,5,"73615a")
	r(400,309,2,1,"e5b962")
	r(378,317,28,1,HONEY)

func keepsakes():
	if room_id=="navarro":
		# The workshop's radio, twin speakers, copper antenna and tuning scale.
		r(294,85,99,5,BEAM)
		r(296,86,95,1,HONEY)
		r(301,56,85,29,INK)
		r(303,58,81,25,"8e5535")
		for x in [314,373]:
			draw_circle(Vector2(x,71),10,Color(INK))
			draw_circle(Vector2(x,71),7,Color("54444a"))
			draw_circle(Vector2(x,71),4,Color("302938"))
			draw_circle(Vector2(x,70),2,Color(HONEY))
		r(326,61,35,13,INK)
		r(328,63,31,9,"9fcab9")
		for i in 10:r(329+3*i,64,1,3+i%3,"365454")
		r(349,63,1,9,"c44732")
		for i in 5:r(328+i*7,76,4,5,HONEY)
		draw_line(Vector2(378,56),Vector2(354,43),Color("ceaa78"),2)
	if room_id=="flores":
		# Sampayan with unfinished dresses and a missing place in the middle.
		r(296,45,96,40,"304344")
		r(286,53,115,2,"76493d")
		for j in [0,1,3,4]:
			var x=293+j*23
			var fabric=["d5a3a8","6994a4","","b88261","95ae9c"][j]
			r(x+3,51,2,6,HONEY)
			r(x+11,51,2,6,HONEY)
			r(x,56,16,9,INK)
			r(x+2,62,12,18,INK)
			r(x+1,57,14,7,fabric)
			r(x+3,61,10,18,fabric)
			r(x+3,73,10,2,LINEN)
			r(x+6,57,4,3,LINEN)
		r(346,52,2,6,HONEY)
	if room_id=="agbay":
		# House keys hung on the old locksmith's board, one hook bare.
		r(303,46,82,38,INK)
		r(305,48,78,34,"82563d")
		for j in 6:
			var px=313+j*12
			r(px,53,3,3,INK)
			if j==4:continue
			r(px-2,56,7,7,HONEY)
			r(px,58,3,3,INK)
			r(px,62,2,11+j%3*2,LINEN)
			r(px,71+j%3*2,6,2,HONEY)
	if room_id=="lim":
		r(288,51,109,2,INK)
		for j in 5:
			var px=294+j*20
			var y=53+j%2*4
			r(px,y,16,23,LINEN)
			r(px+1,y+2,14,16,"2f394e")
			r(px+6,50,3,10,HONEY)
			if j!=2:
				r(px+6,y+6,5,6,"a0bbc0")
				r(px+4,y+12,9,6,"708fa0")
	if room_id=="marin":
		# Lighthouse keeper's chart and two oil lamps.
		r(303,49,81,36,INK)
		r(305,51,77,32,"9a6345")
		r(308,54,71,26,"dec392")
		for i in 70:
			var y=roundi(64+4*cos(i*.16)+3*sin(i*.33))
			r(308+i,y,1,80-y,"638992")
		for j in 11:r(312+6*j,73-j%3,3,1,"abe0df")
		r(349,56,6,10,"a0443a")
		r(349,60,6,2,LINEN)
		r(348,54,8,3,INK)
		r(350,54,4,2,HONEY)
		for x in [283,392]:
			r(x,65,10,17,INK)
			r(x+1,67,8,12,"c68944")
			r(x+3,68,4,9,"ffe5a2")
			draw_circle(Vector2(x+5,72),14,Color("ffc57422"))
	if room_id=="dizon":
		# Knotted fishing net and cork floats hanging from the rafters.
		for j in 12:
			var x=288+j*9
			var h=roundi(sin(j*PI/11)*15)
			for i in 4:
				var y=52+h+i*6
				draw_line(Vector2(x,y),Vector2(x+9,y+5),Color("d3bd8e"),1)
				draw_line(Vector2(x,y+5),Vector2(x+9,y),Color("d3bd8e"),1)
			if j%2==0:
				r(x,50+h,6,5,"a45238")
				r(x+1,51+h,4,1,LINEN)
		for x in [118,134,150]:
			r(x,55,1,7,LINEN)
			r(x-2,63,6,12,"607782")
			r(x,64,2,9,"c4d6c8")
			r(x-2,76,6,3,"9cb4af")
			r(x+1,66,2,2,INK)

	# Small details from each family's story, away from the walking lanes.
	match room_id:
		"driver_home":
			# Graphite workshop floor with a yellow safety edge.
			r(102,254,151,89,"15253add")
			for i in range(103,247,12):
				r(i,255,6,3,"dbac5b")
				r(i,339,6,3,"dbac5b")
			for y in [271,295,319]:
				for x in range(114,249,20): r(x,y,2,2,"887d68")
		"albularyo_home":
			for x in [126,137,147]:
				r(x,53,1,11,HONEY)
				for i in range(4):
					r(x-i,62+i*2,2+i*2,2,["557746","759345","bbb35b"][x%3])
				r(x-2,60,5,2,"be703f")
			r(119,52,36,2,BEAM)
		"maya_home":
			# First-aid tin on a bracket by the supplies.
			r(113,57,28,20,INK)
			r(114,58,26,18,"ecdcb6")
			r(124,60,6,14,"b34b40")
			r(120,64,14,6,"b34b40")
			r(111,77,32,3,BEAM)
		"nico_home":
			# Parcel dispatch slips.
			r(115,55,33,25,INK)
			r(117,57,29,21,"a56744")
			for i in 3:
				r(119+i*8,60+i%2*4,7,10,["ead995","ecb798","88baaf"][i])
				r(121+i*8,60+i%2*4,2,2,INK)
				r(120+i*8,65+i%2*4,5,1,"754c3d")
		"rivera":
			# Sinta's height marks on the upright beside her bed.
			for i in 6:
				r(258,151-i*7,8,1,"ffdfa1")
				r(258,152-i*7,5,1,"4b2f2b")
				r(258,149-i*7,1,2,"ffdfa1")
		"santos":
			# Two framed film strips from the old ticket booth.
			for x in [116,137]:
				r(x,54,19,29,INK)
				r(x+2,56,15,25,"d7af73")
				r(x+3,57,13,22,"733447" if x==116 else "225568")
				draw_circle(Vector2(x+9,65),5,Color("ffb855"))
				r(x+5,73,9,2,LINEN)
				for y in range(56,81,4):r(x,y,1,1,LINEN)
		"reyes":
			# The three taps and the fourth scratch on the timber frame.
			for i in 4:
				var mark=126+i*6
				r(260,mark,5,2,"e9bc83" if i<3 else "2d1b29")
				r(258,mark+2,3,2,"391b28")
			for i in 5:
				r(113+i*8,64,6,10,["ac5845","eec583","659e8c","854459","df954d"][i])
				r(112+i*8,63,8,2,HONEY)
			r(111,74,43,3,BEAM)
