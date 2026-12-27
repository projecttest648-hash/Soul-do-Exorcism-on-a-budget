extends Node2D
## Set dressing sits below actors and keeps the original paths and doors.
const D=preload("res://scripts/district_data.gd")
const INK=Color("101928")
const CLINIC=["doctor_office","hospital","ward2","ward3","ward4","wing_hospital","police","wing_police","tower","wing_tower","floor3a","floor4a","floor5a","botika"]
const NEON=["net","cinema","wing_net","wing_cinema","center7","garage90"]
const HOMES=preload("res://scripts/apartment.gd").HOMES
var id=""
var seed_id=0
var warm
var line
var light
var wood
var outside=false
var corridor=false
static func interiors(world):
	var trim=new()
	world.add_child(trim)
	trim.id=world.kind
	trim.name="Bahay"
	trim.z_index=-15
	trim.seed_id=posmod(world.kind.hash(),12)
	trim.corridor=D.hall(world.kind)
	trim.wood=world.kind in HOMES or world.kind in ["kapehan","mansion","old","orphan","convent","church"]
	trim.warm=Color("825844") if trim.wood else Color("43535c")
	trim.line=Color("e6b071") if trim.wood else Color("87abac")
	trim.light=Color("ffcd72")
	if trim.id in CLINIC:trim.light=Color("b6f1ef")
	if trim.id in NEON:trim.light=Color("eb97b9" if trim.id=="cinema" else "7dd8ff")
	var lights=ColorRect.new()
	lights.size=Vector2(688,384)
	lights.name="Silaw"
	lights.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lights.z_index=490
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scripts/loob113.gdshader")
	mat.set_shader_parameter("tint",Vector3(trim.light.r,trim.light.g,trim.light.b))
	mat.set_shader_parameter("low",1. if trim.id in NEON else .0)
	if trim.id in HOMES:mat.set_shader_parameter("sconce_offset",46.)
	mat.set_shader_parameter("cool",1. if trim.id in CLINIC else .0)
	lights.material=mat
	world.add_child(lights)
static func grounds(world):
	var a=new()
	a.outside=true
	a.name="Halamanan"
	world.add_child(a)
	a.z_index=-6
	a.id=world.kind
	if world.kind in ["avenida","central","palengke","bayan","campus","hub","apartment_map","court"]:
		for p in [Vector2(2,397),Vector2(50,405),Vector2(643,402),Vector2(686,398)]:
			var shade=world.object(world.FLORA,3,p,Vector2(73,64))
			shade.z_index=372
			shade.modulate=Color("9caeadbd")
func r(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func diamond(x,y,sz,c):
	for j in range(-sz,sz+1):
		var half=sz-absi(j)
		r(x-half,y+j,2*half+1,1,c)
func rug(x,y,w,h,c):
	r(x-2,y-2,w+4,h+4,"1b223453")
	r(x,y,w,h,c)
	draw_rect(Rect2(x+3,y+3,w-6,h-6),Color("d5aa6f"),false,1)
	draw_rect(Rect2(x+6,y+6,w-12,h-12),Color("cb926e"),false,1)
	for j in range(2,w-2,4):
		r(x+j,y-2,1,2,"d3ab73")
		r(x+j,y+h,1,2,"d3ab73")
	for j in range(13,w-9,12):
		diamond(x+j,y+9,2,"e1ae69")
		diamond(x+j,y+h-10,2,"e1ae69")
	for j in range(18,w-11,18):
		diamond(x+j,y+floori(h*.5),6,"daa75d")
		diamond(x+j,y+floori(h*.5),4,c)
		diamond(x+j,y+floori(h*.5),2,"d6985e")
func lamp(x,y):
	r(x-2,y-16,4,19,INK)
	r(x-1,y-16,1,12,line)
	r(x-6,y-4,12,4,INK)
	r(x-5,y,10,10,"332937")
	r(x-4,y,8,8,light)
	r(x-2,y+1,3,6,"fffada")
	r(x-5,y+8,10,1,line)
	r(x-2,y+9,4,3,INK)
	for j in 4:draw_circle(Vector2(x,y+3),12-j*2,Color(light,.04))
func wall():
	for j in 6:
		draw_rect(Rect2(88-j,36-j,512+j*2,322+j*2),Color("07152034"),false,1)
	for x in [94,588]:
		r(x-2,43,10,305,"0d1b26")
		r(x,45,6,301,warm)
		r(x+2,46,1,297,line)
		for y in range(49,347,49):
			r(x-1,y,8,6,"1a2636")
			r(x,y+1,6,1,line)
	r(94,40,500,6,INK)
	r(94,41,500,3,warm)
	r(95,44,498,1,line)
	for i in range(0,488,13):
		r(100+i,46,1,47,"0b193220")
		r(101+i,46,1,47,"efdbad13")
	r(100,46,488,6,"0c172978")
	r(100,52,488,2,"0c17292a")
	r(100,76,488,1,"0c172967")
	r(100,77,488,1,line)
	for x in range(102,586,10):
		r(x,79,7,13,"080f1b26")
	r(100,93,488,4,INK)
	r(100,93,488,2,warm)
	r(100,94,488,1,line)
	for x in [104,223,458,576]:
		r(x-2,46,9,51,"0e182661")
		r(x,46,5,50,warm)
		r(x,46,1,47,line)
		r(x-1,51,7,3,INK)
		r(x-1,87,7,6,"2e2830")
		r(x,88,5,1,line)
	if not corridor:
		var offset := 46 if id in HOMES else 85
		for x in [344-offset,344+offset]:lamp(x,68)
		if id in HOMES:
			# Family photograph in a dark hardwood frame.
			r(317,54,54,32,"292332")
			r(319,56,50,28,"cf965a")
			r(321,58,46,24,"304a5a")
			r(322,70,44,11,"43696a")
			for j in 3:
				var x=331+j*12
				var y=63+posmod(j+seed_id,3)*3
				r(x-4,y-1,9,9,"231f2d")
				r(x-3,y+2,7,6,"dfac78")
				r(x-4,y+8,9,80-y-8,["b26957","dfb068","7cb1a2"][(j+seed_id)%3])
				r(x-2,y+4,1,1,INK)
				r(x+2,y+4,1,1,INK)
			r(325,60,39,1,"e4dad431")
	for x in [94,365]:
		r(x,345,229,6,INK)
		r(x,346,229,2,warm)
		r(x,345,229,1,line)
	r(323,345,42,6,"523a37")
	for x in range(324,364,6):r(x,345,5,5,"ad8158")
	r(323,346,42,1,"ecc386")
func tiles():
	if id in CLINIC or D.hospital_interior(id) or corridor or id=="hall" or id=="terminal":
		for x in range(100,588,27):
			r(x,99,1,246,"21365130")
			r(x+1,99,1,246,"fffade2a")
		for y in range(103,344,22):
			r(101,y,486,1,"21365130")
			r(101,y+1,486,1,"fffade24")
		for x in [111,576]:
			r(x,100,3,245,"28495777")
			r(x+4,100,1,245,"f8ecc784")
	elif wood:
		r(100,98,488,247,"371c2020")
		for x in range(102,583,18):
			r(x,99,1,245,"67373520")
			r(x+1,99,1,245,"fac59820")
			for j in range(5):r(x,103+52*j+x%29,17,1,"43212928")
	if id in ["hall","police","tower","church","terminal","wing_tower"]:
		for x in [304,382]:
			r(x,104,2,234,"e2b66595")
			r(x+2,104,1,234,"3c454d91")
		for y in range(120,329,26):diamond(344,y,3,"efe1bb51")
	if id in NEON:
		for x in [101,584]:
			r(x,103,3,241,Color(light,.62))
			for j in range(1,5):r(x-j*2,103,4*j,241,Color(light,.025))
		if id=="cinema":
			for y in range(131,335,30):
				for x in [315,372]:diamond(x,y,2,"ffd682")
	if id=="wing_hospital":
		for x in [201,485]:
			for y in [224,291]:
				r(x-65,y-3,121,4,"204d5244")
				r(x-64,y-4,119,1,"9dc4bd")
		for x in [320,360]:
			r(x,113,1,213,"26585469")
		r(341,305,6,18,"b0534c90")
		r(335,311,18,6,"b0534c90")
	if id=="net":
		for y in [145,228,305]:
			for x in [159,253,434,528]:
				r(x-36,y-3,72,18,"08142149")
				r(x-35,y+14,70,1,"71cfc866")
func plants():
	if id=="court":return
	for x in [7,49,101,573,628,670]:
		var y=369+posmod(x*13+id.length(),14)
		for j in 11:
			var pt=Vector2(x+j*3-15,y+int(sin(x+j)*3))
			var blade=3+posmod(x+j*7,6)
			draw_line(pt,pt+Vector2(j%5-2,-blade),Color("516f3c99"),1)
			if j%3==1:
				r(pt.x-1,pt.y-blade,3,2,"efc76d")
				r(pt.x,pt.y-blade-1,1,1,"ffe4a8")
	if id in D.DOORS and id!="bridge":
		for x in [67,621]:
			var y=338+x%11
			for i in 13:
				r(x+i*6-31,y+int(3*sin(i*.25)),3,1,"d8c17880")
func _draw():
	if outside:
		plants()
		return
	# Dark capiz lattice beyond the lit edges of a room.
	for x in [0,596]:
		r(x,0,92,384,"0c1926")
		for j in range(8,390,16):
			for k in range(4,90,16):
				diamond(x+k,j,6,"29405238")
				diamond(x+k,j,4,"101f2d")
	for y in [0,351]:r(0,y,688,40 if y==0 else 33,"0a1724")
	wall()
	tiles()
