extends Node2D
## The scenery is a painted room. Only the actual object silhouettes can
## occlude people. Floor contact, height and draw order are independent.
const ROOMS = {
	"eresa_hall":[
		["bench",Rect2(131,214,117,29)], ["bench",Rect2(441,214,117,29)],
		["candle",Rect2(65,231,34,25)], ["candle",Rect2(586,231,34,25)],
		["stool",Rect2(147,164,26,20)], ["fallen",Rect2(464,255,52,46)],
		["floor",Rect2(109,95,101,62)], ["floor",Rect2(455,118,50,37)],
		["floor",Rect2(543,94,34,54)]],
	"eresa_landing":[
		["planter",Rect2(74,250,41,26)], ["planter",Rect2(573,250,41,26)],
		["floor",Rect2(155,120,34,26)], ["floor",Rect2(500,120,34,26)]],
	"eresa_suite":[
		["bench",Rect2(435,263,117,29)], ["fallen",Rect2(115,270,52,46)],
		["floor",Rect2(151,100,82,107)], ["floor",Rect2(104,146,32,29)],
		["floor",Rect2(371,78,51,69)], ["floor",Rect2(484,99,74,79)],
		["floor",Rect2(505,170,26,31)]],
	"eresa_nursery":[
		["floor",Rect2(87,96,50,76)], ["cradle",Rect2(140,118,83,25)],
		["floor",Rect2(459,118,64,18)], ["floor",Rect2(557,120,35,32)]],
	"eresa_library":[
		["desk",Rect2(119,128,117,55)], ["stool",Rect2(182,168,26,30)],
		["globe",Rect2(484,150,53,27)], ["floor",Rect2(395,116,29,38)],
		["fallen",Rect2(492,270,52,46)]],
	"eresa_chapel":[
		["pew",Rect2(111,182,127,28)], ["pew",Rect2(448,182,127,28)],
		["pew",Rect2(111,239,127,28)], ["fallen",Rect2(484,239,52,46)],
		["pew",Rect2(111,297,127,28)], ["pew",Rect2(448,297,127,28)],
		["floor",Rect2(266,115,156,55)]]
}

# Move both benches one plank back and away from the side tables. Build
# the room once on entry. Never write to the shared texture or player data.
static func hall_layout(source:Texture2D) -> Texture2D:
	var original:=source.get_image()
	if original.is_compressed():original.decompress()
	var room:=original.duplicate() as Image
	for index in 2:
		var old_x:=113 if index==0 else 459
		var dest:Vector2=ROOMS.eresa_hall[index][1].position
		room.blit_rect(original,Rect2i(old_x-2,186,121,32),Vector2i(old_x-2,228))
		room.blit_rect(original,Rect2i(old_x,228,117,29),Vector2i(dest))
	# The tip of the broken chair formerly touched the right bench.
	room.blit_rect(original,Rect2i(510,255,7,5),Vector2i(510,255))
	return ImageTexture.create_from_image(room)

# A tipped chair has a narrow upper rail and feet, not a solid square.
static func footprints(part:Array) -> Array:
	var base:Rect2=part[1]
	if part[0]!="fallen":return [base]
	var origin:=base.position
	return [
		Rect2(origin+Vector2(31,1),Vector2(20,8)),
		Rect2(origin+Vector2(14,7),Vector2(30,8)),
		Rect2(origin+Vector2(2,13),Vector2(40,9)),
		Rect2(origin+Vector2(5,22),Vector2(41,12)),
		Rect2(origin+Vector2(10,33),Vector2(19,10))]

var kind:String
var bounds:Rect2
var atlas:Texture2D

func setup(shape:String, foot:Rect2, scene:Texture2D, lighting:ShaderMaterial):
	kind=shape
	bounds=foot
	atlas=scene
	material=lighting
	z_index=roundi(foot.end.y)-1
	texture_filter=TEXTURE_FILTER_NEAREST
	if kind=="cradle":
		atlas=preload("res://assets/eresa-nursery.png")
	elif kind=="globe":
		# Draw the brass and enamel without the room texture shader.
		var globe:=Node2D.new()
		globe.position=bounds.position+Vector2(26,-13)
		globe.draw.connect(draw_globe.bind(globe))
		add_child(globe)

func strip(x:int,y:int,w:int,h:int):
	var cut:=Rect2(bounds.position+Vector2(x,y),Vector2(w,h))
	draw_texture_rect_region(atlas,cut,cut)

func contour(points:PackedVector2Array):
	var uv:=PackedVector2Array()
	for i in points.size():
		points[i]+=bounds.position
		uv.append(points[i]/atlas.get_size())
	draw_colored_polygon(points,Color.WHITE,uv,atlas)

func _draw():
	var w:=int(bounds.size.x)
	var h:=int(bounds.size.y)
	match kind:
		"bench","pew":
			strip(2,0,w-4,18)
			strip(0,18,w,8)
			for x in [3,w-9]:strip(x,26,6,h-26)
		"stool","desk":
			strip(0,0,w,h-7)
			for x in [1,w-7]:strip(x,h-7,5,7)
		"planter","candle":
			strip(0,0,w,8)
			strip(3,8,w-6,h-8)
			if kind=="candle":
				strip(13,-12,7,12)
				strip(10,-3,13,3)
			else:
				strip(10,-12,13,12)
				contour([Vector2(3,-15),Vector2(7,-24),Vector2(16,-32),Vector2(25,-27),Vector2(30,-17),Vector2(23,-11),Vector2(11,-10)])
		"fallen":
			# Thin rails leave the gaps in the chair back transparent.
			contour([Vector2(0,14),Vector2(34,1),Vector2(36,4),Vector2(2,17)])
			for x in [1,9,17,25,33]:
				var y:=14-roundi(x*.36)
				contour([Vector2(x,y),Vector2(x+3,y-1),Vector2(x+8,y+13),Vector2(x+5,y+14)])
			contour([Vector2(5,27),Vector2(39,14),Vector2(49,0),Vector2(52,2),Vector2(42,17),Vector2(48,34),Vector2(44,35),Vector2(40,29),Vector2(15,38),Vector2(17,45),Vector2(13,46)])
		"cradle":
			# The ribbon and cradle are in the same place as in Luz's memory.
			var room_rect:=Rect2(139,96,85,47)
			draw_texture_rect_region(atlas,room_rect,room_rect)
		"globe":
			strip(0,0,w,h)

func draw_globe(g:Node2D):
	for y in range(-12,13):
		var rad:=roundi(sqrt(148.-y*y))
		g.draw_rect(Rect2(-rad,y,2*rad+1,1),Color("171729"))
		if rad>3:
			g.draw_rect(Rect2(1-rad,y,2*rad-2,1),Color("3a6471" if y<3 else "274c62"))
			g.draw_rect(Rect2(rad-3,y,3,1),Color("24354d"))
	for land in [Rect2(-8,-5,6,5),Rect2(-6,-8,6,4),Rect2(-5,-1,3,5),
			Rect2(1,-5,7,3),Rect2(3,-2,5,4),Rect2(1,2,4,4),Rect2(-2,5,5,3)]:
		g.draw_rect(land,Color("808353" if land.position.y<2 else "686848"))
	g.draw_rect(Rect2(-6,-8,4,2),Color("bfba7a"))
	for n in 45:
		var angle:=float(n)*PI/44.-.52
		g.draw_rect(Rect2((Vector2.from_angle(angle)*14.).round(),Vector2(2,2)),Color("9d6e38" if n<32 else "ca9857"))
	g.draw_rect(Rect2(-2,13,5,4),Color("795033"))
	g.draw_rect(Rect2(-8,17,17,2),Color("201a2a"))
	g.draw_rect(Rect2(-6,16,13,2),Color("a2784a"))
	g.draw_rect(Rect2(-4,16,4,1),Color("e0ac61"))
