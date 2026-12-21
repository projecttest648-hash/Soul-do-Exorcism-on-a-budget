extends "res://scripts/bayan_art.gd"
## Campo Santo in Rosario. The street and the walkable courtyard use the same masonry.
const Mason=preload("res://scripts/nitso.gd")
const LAMPS=[Vector2(286,250),Vector2(402,250),Vector2(298,367),Vector2(390,367)]
const GREEN=["203f38","40613b","698344","96a64c"]
const STONE=["b8ad92","afa68d","b4aa92","bfb299","b7ae99","b2a792"]
var clock=0.0
var wicks:Array[Vector2]=[]
var garden=false

static func layer(w,part,depth):
	var item=new()
	item.kind=part
	item.name=part+str(depth)
	item.z_index=depth
	item.garden=w.kind=="wing_cemetery"
	item.set_process(part=="Votive")
	w.add_child(item)
	return item

static func wall(w,center,cols,tiers,seed_id,ratio=1.0):
	var maker=Mason.new()
	var block=Sprite2D.new()
	block.name="Nitso"+str(seed_id)
	block.texture=maker.paint(cols,tiers,seed_id,w.kind=="wing_cemetery")
	block.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	block.centered=false
	block.scale=Vector2.ONE*ratio
	var size=block.texture.get_size()*ratio
	block.position=(center-Vector2(size.x*.5,size.y)).round()
	block.z_index=int(center.y)
	w.add_child(block)
	# Only the footprint should show on the mini-map, never the vertical facade.
	var bounds=Rect2(block.position,size.ceil())
	if tiers==4 and ratio==1.0:bounds=Rect2(bounds.position.x,132,bounds.size.x,22)
	w.solids.append(bounds)
	w.contact_shadow(center+Vector2(1,1),Vector2(size.x*.51,6),.4)
	if ratio<1.0:return
	var fire=layer(w,"Votive",int(center.y)+1)
	for wick in maker.flames:
		var point=block.position+wick
		fire.wicks.append(point)
		w.add_night_light(point,32,.82)
		w.add_night_light(point,5,1.1)

static func street_wall(w):
	wall(w,Vector2(529,98),11,4,0,.34)

static func furnish(w):
	var garden_room=w.kind=="wing_cemetery"
	w.meadow()
	w.box(Rect2(0,0,688,384),Color("12342e37"),-30)
	# The old bell clue is at y=126 with a 38 px reach. The new sill ends at 154.
	w.room_bounds=Rect2(94,154,500,191)
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	w.npc_positions[w.kind]=Vector2(278,189)
	w.host_path.assign([Vector2(278,189),Vector2(238,183),Vector2(201,205),Vector2(258,211)])
	for x in [142,196,249,440,497,538]:
		for y in [178,210,322]:
			w.walk_points.append(Vector2(x,y))
	layer(w,"Walks",-9)
	layer(w,"Gate",367)
	layer(w,"Standards",250)
	layer(w,"Canopy",450)
	wall(w,Vector2(344,154),11,4,0)
	if garden_room:
		for x in [193,495]:
			w.solids.append(Rect2(x-73,243,146,58))
			w.contact_shadow(Vector2(x,301),Vector2(77,5),.36)
		layer(w,"Marigolds",301)
	else:
		wall(w,Vector2(193,298),3,2,1)
		wall(w,Vector2(495,298),3,2,2)
		w.exits.wing_cemetery=Vector2(569,206)
		layer(w,"Trellis",194)
		w.solids.append(Rect2(549,181,42,14))
	for p in LAMPS:
		w.solids.append(Rect2(p.x-7,p.y-11,14,12))
		w.contact_shadow(p,Vector2(11,4),.35)
		var light=p-Vector2(0,37)
		w.add_night_light(light,80,.74)
		w.add_night_light(light,9,1.2)
	# Greenery stays outside the occupied part of the path.
	for i in 17:
		var x=6+i*43
		w.object(w.FLORA,0 if i%3!=1 else 3,Vector2(x,54+(i*7)%31),Vector2(98,112))
	for left in [true,false]:
		for i in 9:
			var x=23+(i*23)%52
			var y=109+i*37
			var pos=Vector2(x if left else 688-x,y)
			var sprite=w.object(w.FLORA,3 if i in [1,6] else 0,pos,Vector2(85,101))
			sprite.flip_h=left
			if i%2==1:w.swaying_trees.append(sprite)
			w.contact_shadow(pos,Vector2(27,9),.28)
		for i in 12:
			var pos=Vector2(73+(i*7)%15 if left else 603+(i*7)%15,128+i*22)
			w.plant(4,pos,Vector2(38,38))
			if i%3==0:w.plant(11,pos+Vector2(6,3),Vector2(21,17))
		for offset in [0,25,46,138,161,185]:
			var x=100+offset if left else 588-offset
			w.plant(4,Vector2(x,377+offset%6),Vector2(44,43))
	# The map lamp follows the central tablet, leaving the rest of the row in moonlight.
	w.add_night_light(Vector2(344,149),61,.51)

func _process(delta):
	var last=int(clock*9)
	clock+=delta
	if last!=int(clock*9):queue_redraw()

func _draw():
	match kind:
		"Walks":walks()
		"Canopy":
			for side in [-1,1]:
				for i in 10:
					var px=344+side*295
					oval(px,188,128-i*9,218,"08233907")
				for j in 9:
					oval(344+side*(230+j%3*17),86+j*29,23-j,12+j,"172b2a0d")
		"Standards":
			for i in [0,1]:standard(LAMPS[i])
		"Gate":
			for x in [93,390]:fence(x,205)
			for i in [2,3]:standard(LAMPS[i])
		"Votive":
			for i in wicks.size():fire(wicks[i],i)
		"Trellis":trellis()
		"Marigolds":
			for x in [193,495]:bed(x,300)

func pavers(x,y,cols,rows):
	var width=cols*19
	var height=rows*14
	r(x-2,y-2,width+3,height+3,"5a5243")
	r(x-1,y-1,width+1,height+1,"837761")
	for j in rows:
		for i in cols:
			var dx=x+19*i
			var dy=y+14*j
			var k=posmod(dx*17+dy*31+i*j*77,167)
			r(dx,dy,18,13,STONE[k%6])
			r(dx,dy,18,1,"e2d3af80")
			r(dx,dy,1,13,"f2debd40")
			r(dx+1,dy+12,17,1,"655c513d")
			if k%3==1:r(dx+2+k%12,dy+3+k%7,2,1,"54463539")
			if k%13==1:
				for n in 8:r(dx+n,dy+7+roundi(n*.5)+n%2,1,1,"76685777")
			if k%11==7:
				r(dx+11,dy+12,6,2,"757748")
				r(dx+12,dy+11,2,2,"8b8d56")

func walks():
	# Perimeter slabs and a continuous paved way from the iron gate to the wall.
	pavers(116,166,24,3)
	pavers(116,305,24,2)
	pavers(316,154,3,17)
	r(107,152,475,6,"373b2d61")
	r(112,158,462,2,"18281133")
	for x in [316,372]:
		r(x,155,1,229,"d0bc95")
	for x in [193,495]:
		r(x-72,241,144,59,"37342066")
		for y in [229,301]:
			for i in 32:
				var dx=x-74+(i*31)%147
				grass(dx,y+(i*7)%4,i)
	for x in range(104,588,7):
		if abs(x-344)>31:grass(x,161+x%4,x)
	for left in [true,false]:
		for i in 42:
			var x=101+(i*29)%192
			var y=339+(i*23)%10
			grass(x if left else 688-x,y,i)
		for j in 12:
			var x=278+(j*7)%22
			grass(x if left else 688-x,253+(j*19)%44,j)
	for point in [Vector2(121,225),Vector2(264,224),Vector2(427,223),Vector2(557,225),Vector2(286,262),Vector2(401,262)]:
		bush(point.x,point.y,10)
	r(317,343,55,3,"4c4b462e")

func grass(x,y,k):
	for j in 3:
		var h=2+posmod(k*7+j*3,4)
		r(x+j*2,y-h,1,h,GREEN[(k+j)%3])
		r(x+j*2+j-1,y-h,1,2,GREEN[2+(k+j)%2])
	if k%8==2:r(x-1,y-6,2,2,"ffedb2")

func bush(x,y,width):
	oval(x,y+1,width,3,"20241f77")
	for i in range(-width,width+1,3):
		var dy=roundi(sqrt(width*width-i*i)*.63)+3
		oval(x+i,y-dy+1,4,4,GREEN[0])
		oval(x+i,y-dy,3,3,GREEN[1])
		r(x+i-1,y-dy-3,3,2,GREEN[2])
		if i%2==1:r(x+i,y-dy-4,2,1,GREEN[3])

func fence(x,width):
	frame(x,357,width,12,"90856c")
	r(x+1,358,width-2,2,"e2d5b9")
	for dx in range(4,width-1,7):
		r(x+dx,338,3,20,"172834")
		r(x+dx,338,1,19,"61716c")
		r(x+dx-1,338,5,2,"344448")
		r(x+dx+1,335,1,4,"aea078")
	for y in [342,352]:
		r(x,y,width,3,"162231")
		r(x,y,width,1,"65726b")
	for dx in ([8,103] if x<344 else [102,197]):
		frame(x+dx-6,334,13,33,"a89e86")
		r(x+dx+2,335,4,30,"736e63")
		frame(x+dx-8,331,17,5,"d7ceb1")

func standard(at):
	var x=at.x
	var y=at.y
	frame(x-8,y-6,17,7,"7a746b")
	frame(x-6,y-15,13,11,"b6ab90")
	r(x-4,y-14,2,9,"d8d1b6")
	r(x+2,y-14,3,9,"83786a")
	frame(x-3,y-31,7,17,"43504e")
	r(x-2,y-29,1,14,"959374")
	for dy in [-17,-25,-30]:
		frame(x-4,y+dy,9,3,"ad8d56")
	frame(x-6,y-44,13,15,"a77b3d")
	r(x-4,y-42,9,11,"ffdf87")
	r(x-2,y-41,5,8,"fff2c5")
	for dx in [-3,3]:r(x+dx,y-43,1,13,"846441")
	for i in 6:r(x-8+i,y-44-i,17-2*i,1,"283232" if i%2==0 else "4d615c")
	r(x-1,y-52,3,4,"333834")
	r(x,y-52,1,2,GOLD)
	r(x-7,y-30,15,2,"313634")
	r(x-5,y-29,11,1,"c29052")
	r(x-5,y-44,11,1,"8a6739")

func fire(p,i):
	var h=3+roundi(sin(clock*9.6+i))
	var wind=roundi(sin(clock*4.5+p.x))
	oval(p.x,p.y-1,5,5,"ffae411a")
	r(p.x-1,p.y-h,3,h,"ff9533")
	r(p.x+wind,p.y-h-1,1,2,"ffcd61")
	r(p.x,p.y-h+1,1,h-1,"fff4bf")

func bloom(x,y,col):
	r(x-2,y-1,5,3,col)
	r(x-1,y-2,3,5,col)
	r(x,y,1,1,"bc6532")
	r(x-1,y-1,1,1,PAPER)

func trellis():
	for x in [551,589]:
		frame(x-3,161,7,34,OAK)
		frame(x-5,188,11,8,"877f70")
		for j in 5:
			oval(x+2-j%2*5,161+j*6,4,4,GREEN[j%3])
			if j in [0,2,3]:bloom(x-2,162+j*6,PAPER)
	frame(544,157,52,5,EDGE)
	for i in range(549,596,6):
		oval(i,156+i%3,4,4,GREEN[1])
		r(i-2,153+i%3,4,2,GREEN[2])
		if i%4==1:bloom(i,156,"f8c856")
	var caption="GARDEN" if TranslationServer.get_locale().begins_with("en") else "HARDIN"
	plaque(caption,547,161,46)

func bed(x,y):
	frame(x-73,y-54,146,55,"d1c6a8")
	frame(x-70,y-51,140,45,"543d32")
	for i in range(-64,67,7):
		for j in 3:
			var px=x+i+j
			var py=y-44+j*12+posmod(i*7+j,5)
			bush(px,py+6,6)
			for k in 3:
				var petal=["ffe8ab","f28848","ef7489","ffbd36","fff4d5"][posmod(i+j+int(x),5)]
				bloom(px-4+k*4,py-3*k%5,petal)
	r(x-72,y-4,144,2,"89806f")
	for i in range(-69,65,16):
		r(x+i,y-5,1,5,"777161")
		r(x+i+1,y-5,14,1,"efe0bc")
