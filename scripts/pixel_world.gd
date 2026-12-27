extends Node2D
## Hand-arranged, reusable 16px terrain tiles and modular sprite props.
const D=preload("res://scripts/district_data.gd")
const DistrictWorld=preload("res://scripts/district_world.gd")
const Wild=preload("res://scripts/balete.gd")
var wild:Wild
const Home = preload("res://scripts/apartment.gd")
var home_plan: Home
var town_clock:Node2D
var passage
var day_stalls:Dictionary={}
var cab:Sprite2D
var driver:Sprite2D
var walk_points:Array[Vector2]=[]
var service_area := Rect2()
var host_path:Array[Vector2]=[]
var unit
var room_bounds := Rect2(105,102,478,243)
const S := Vector2(688,384)
const OUTDOOR_BOUNDS := Rect2(24,30,640,338)
const FLORA := "flora-v4.png"
const BUILDINGS := "pinoy-buildings-v5.png"
const STREET_PROPS := "pinoy-props-v5.png"
const HOMES := "barangay-homes-v10.png"
const INTERIOR := "barangay-interiors-v15.png"
const PROPS := "props-v3.png"
const ORIGIN_PROPS := "barangay-origin-props-v16.png"
const ADULT_HEIGHT := 26.0
# Heights are measured from soles to crown in the 688 x 384 world.
# Each art set has its own scale. Player, residents and spirits share it.
const HOME_HEIGHT := 54.0
const INDOOR_ADULT_HEIGHT := 48.0
const MANOR_HEIGHT := 68.0
var downpour:=false
const AmbientLife := preload("res://scripts/ambient_life.gd")
const BARANGAY_PALETTE := preload("res://scripts/barangay_palette.gdshader")
const Yard=preload("res://scripts/sulok.gd")
var yard_materials={}
const FIELD_ATLAS := "barangay-terrain-v8.png"
const GRASS := 0
const DIRT := 1
const ASPHALT := 2
const CONCRETE := 3
const BasketballCourt = preload("res://scripts/basketball_court.gd")
const NIGHT_SHADER := preload("res://scripts/barangay_night.gdshader")
const MAX_LIGHTS := 40
var solids: Array[Rect2] = []
var exits := {}
var place_names := {}
var textures := {}
var baselines := {}
var figure_heights := {}
var house_footprints: Array[Rect2] = []
var kind := "hub"
var floor_map: TileMapLayer
var npc_positions := {}
var water_bounds: Array[PackedVector2Array] = []
var water_decks:Array[Rect2]=[]
var water_surfaces:Array[ShaderMaterial]=[]
var ground_cache := {}
var palette_material: ShaderMaterial
var field_tiles: Array[Texture2D] = []
var ground_noise := FastNoiseLite.new()
var window_lights:=PackedVector4Array()
var night_lights := PackedVector4Array()
var foreground_poles: Array[Sprite2D] = []
var baskets: Array[BasketballCourt] = []
var gust_strength:=1.0
var eaves:Array[Vector3]=[]
var swaying_trees: Array[Sprite2D] = []
var sundials:Array[Node2D]=[]
var sun_key:=-1
func daylight_cast(minutes:float,brightness:float,rain:float,light:ShaderMaterial,reduced:bool):
	var key:=floori(minutes)+int(rain*10)*1500+int(reduced)*20000
	if key==sun_key:return
	sun_key=key
	var direction:=clampf((minutes-720.)/360.,-1.,1.)
	light.set_shader_parameter("exterior",1.)
	light.set_shader_parameter("sun_dir",direction)
	light.set_shader_parameter("rainfall",rain)
	light.set_shader_parameter("breeze",0. if reduced else 1.)
	var power:=brightness*(1.-rain)
	for cast in sundials:
		if cast.mode=="foundation":
			cast.transform=Transform2D(Vector2.RIGHT,Vector2(1.25*direction*power,1.),cast.position)
			cast.modulate.a=.64+.36*power
			continue
		var stretch:=1.45
		cast.transform=Transform2D(Vector2(.77+absf(direction)*power*stretch,0),Vector2(0,.9+power*.14),cast.position)
		if direction>0.:cast.transform=Transform2D(Vector2(-cast.transform.x.x,0),cast.transform.y,cast.position)
		cast.modulate.a=.48+.52*power

func texture(file: String) -> Texture2D:
	if not textures.has(file):
		var original: Texture2D = load("res://assets/"+file)
		var img := original.get_image()
		var target := Vector2i(256,256)
		if file in ["buildings-v3.png","npcs-v3.png","decor-v3.png"]: target = Vector2i(256,128)
		if file == "terrain-v3.png": target = Vector2i(64,64)
		if file in [FLORA,"garden-v4.png",STREET_PROPS,INTERIOR]: target = Vector2i(512,512)
		if file in [BUILDINGS,HOMES,AmbientLife.KIDS,ORIGIN_PROPS]: target = Vector2i(512,256)
		if file == "pinoy-ground-v5.png": target = Vector2i(128,128)
		if file == AmbientLife.WALKERS:
			img = align_atlas_rows(img,[0,339,695,952,1247])
		elif file == AmbientLife.SOCIAL:
			img = align_atlas_rows(img,[0,522,887])
		else:
			img.resize(target.x,target.y,Image.INTERPOLATE_NEAREST)
		textures[file] = ImageTexture.create_from_image(img)
	return textures[file]

func align_atlas_rows(source: Image, boundaries: Array[int]) -> Image:
	# Slice at the transparent space between drawn rows, then align to engine cells.
	var result := Image.create_empty(512,128*(boundaries.size()-1),false,Image.FORMAT_RGBA8)
	for row in range(boundaries.size()-1):
		var bounds := Rect2i(0,boundaries[row],source.get_width(),boundaries[row+1]-boundaries[row])
		var strip := source.get_region(bounds)
		strip.convert(Image.FORMAT_RGBA8)
		strip.resize(512,128,Image.INTERPOLATE_NEAREST)
		result.blit_rect(strip,Rect2i(0,0,512,128),Vector2i(0,row*128))
	return result

func atlas(file: String, id: int, cols := 4) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = texture(file)
	var cell := cell_size(file)
	a.region = Rect2((id%cols)*cell,(int(float(id)/cols))*cell,cell,cell)
	return a

func has_wheels(file:String,id:int) -> bool:
	return file==STREET_PROPS and id in preload("res://scripts/rolling_stock.gd").TYRES

func object(file: String, id: int, feet: Vector2, dimensions := Vector2(64,64)) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = atlas(file,id)
	if file in [BUILDINGS,HOMES]:
		contact_shadow(feet+Vector2(8,-1),Vector2(dimensions.x*0.43,9),0.29)
	if file in [FLORA,BUILDINGS,STREET_PROPS,HOMES]:
		if palette_material == null:
			palette_material = ShaderMaterial.new()
			palette_material.shader = BARANGAY_PALETTE
		sprite.material = palette_material
	var cell := cell_size(file)
	sprite.scale = dimensions/float(cell)
	sprite.offset.y = cell/2.0-baseline(file,id)
	sprite.position = feet
	if has_wheels(file,id):
		sprite.set_meta("ground",baseline(file,id))
		preload("res://scripts/rolling_stock.gd").new().setup(id,sprite)
	sprite.z_index = int(feet.y)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	if file in [FLORA,BUILDINGS,HOMES] and kind!="title":
		Yard.grade(self,sprite,file,id,feet,dimensions)
		if file!=FLORA:eaves.append(Vector3(feet.x,feet.y,dimensions.x*.36))
	return sprite

func baseline(file: String, id: int) -> int:
	var key := file+str(id)
	if not baselines.has(key):
		var img := atlas(file,id).get_image()
		var cell := cell_size(file)
		var bottom := cell-1
		var found := false
		for y in range(cell-1,-1,-1):
			for x in range(cell):
				if img.get_pixel(x,y).a > 0.7:
					bottom = y
					found = true
					break
			if found: break
		baselines[key] = bottom
	return baselines[key]

func figure_height(file: String, id: int) -> int:
	var key := file+str(id)
	if not figure_heights.has(key):
		var image := atlas(file,id).get_image()
		var cell := cell_size(file)
		var bottom := baseline(file,id)
		for y in range(bottom+1):
			for x in range(cell):
				if image.get_pixel(x,y).a > 0.7:
					figure_heights[key] = bottom-y+1
					return figure_heights[key]
		figure_heights[key] = cell
	return figure_heights[key]

func is_indoor() -> bool:
	return not D.DOORS.has(kind) and kind not in ["hub","apartment_map","court","title"]

func adult_height() -> float:
	if wild: return MANOR_HEIGHT if wild.in_manor() else 32.0
	if not is_indoor(): return ADULT_HEIGHT
	if D.hospital_interior(kind):return HOME_HEIGHT
	if kind in ["apartment","maya_home","albularyo_home","driver_home","nico_home","rivera","santos","reyes","navarro","dizon","flores","marin","agbay","lim","hall","store","hardware","junk","hospital"]:
		return HOME_HEIGHT
	# These sites use distant scenery or vehicles instead of the room furniture set.
	if kind in ["terminal","cemetery","campo_lane","wing_cemetery","bank","subdi","pier","drain","woods","village","depot","fair","island","garage90","busport"]:
		return 36.0
	return INDOOR_ADULT_HEIGHT

func figure(file: String, id: int, feet: Vector2, height := 0.0) -> Sprite2D:
	var target_height := height if height > 0.0 else adult_height()
	var size_drawn := cell_size(file)*target_height/float(figure_height(file,id))
	return object(file,id,feet,Vector2.ONE*size_drawn)

func box(r: Rect2, color: Color, depth := -5) -> void:
	var b := Polygon2D.new()
	b.polygon = PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	b.color = color
	b.z_index = depth
	add_child(b)

func tree(p: Vector2, palm := false) -> void:
	var variant:=posmod(int(p.x*23+p.y*13)+kind.hash(),11)
	var crown:=2 if palm else (3 if variant%3==0 else 0)
	var size_px:=Vector2(72,91) if palm else Vector2(76,84)
	size_px*=.92+variant*.018
	Yard.shade(self,p,palm)
	swaying_trees.append(object(FLORA,crown,p,size_px))
	solids.append(Rect2(p-Vector2(7,12),Vector2(14,12)))

func building(id: int, feet: Vector2, key: String) -> void:
	object(BUILDINGS,id,feet,Vector2(116,116))
	block_house(feet,Vector2(104,63))
	exits[key] = feet+Vector2(0,8)
	place_names[key] = {"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Paupahan","apartment":"Apartment mo"}.get(key,key)

func build(which: String) -> void:
	kind = which
	scale = Vector2(2,2)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground_noise.seed = 76
	ground_noise.frequency = 0.07
	if kind in Wild.IDS:
		wild=Wild.new()
		add_child(wild)
		wild.setup(self,kind)
		return
	match kind:
		"hub": hub()
		"apartment_map": apartment_map()
		"court": court()
		"title": title_scene()
		_:
			if D.extra(kind): DistrictWorld.new().build(self,kind)
			else: room(kind)
	if kind=="hub": DistrictWorld.new().build(self,kind)
	var fit=preload("res://scripts/room_fit.gd")
	fit.established(self)
	if kind in D.PORTS or kind in ["subdi","village","pier","bank","woods","drain"]:fit.grounds(self)
	if not is_indoor() and kind!="title": preload("res://scripts/tahanan.gd").grounds(self)
	# Room layouts and patrols use map pixels. Collision queries use percentages.
	for i in range(walk_points.size()-1,-1,-1):
		if not free_at(walk_points[i]*100./S):
			walk_points.remove_at(i)
	# Preserve the street and quest light slots before adding any small window pools.
	for light in window_lights:
		if night_lights.size()>=MAX_LIGHTS:break
		night_lights.append(light)
	var activity := AmbientLife.new()
	activity.name = "BarangayActivity"
	add_child(activity)
	activity.populate(kind,self,swaying_trees)

func hub() -> void:
	meadow()
	path([Vector2(22,283),Vector2(72,271),Vector2(118,273),Vector2(145,288)],34)
	path([Vector2(345,411),Vector2(334,352),Vector2(280,319),Vector2(224,326),Vector2(172,311),Vector2(154,290)],35)
	path([Vector2(336,346),Vector2(399,336),Vector2(440,310),Vector2(455,277),Vector2(430,249),Vector2(416,215)],43,false)
	path([Vector2(210,-16),Vector2(210,70),Vector2(218,93),Vector2(242,105)],23)
	path([Vector2(234,81),Vector2(249,112),Vector2(235,147),Vector2(244,187)],20)
	path([Vector2(423,85),Vector2(441,111),Vector2(430,153),Vector2(411,188)],21)
	path([Vector2(129,75),Vector2(179,79),Vector2(226,91)],13)
	path([Vector2(306,56),Vector2(351,77),Vector2(391,81),Vector2(428,93)],13)
	path([Vector2(482,88),Vector2(516,97),Vector2(553,78)],13)
	path([Vector2(18,101),Vector2(39,124),Vector2(31,149),Vector2(49,177)],17)
	path([Vector2(670,115),Vector2(670,144),Vector2(655,183)],17)
	path([Vector2(-30,206),Vector2(145,195),Vector2(242,207),Vector2(344,202),Vector2(438,190),Vector2(553,198),Vector2(718,197)],42)
	frontage(Rect2(150,152,31,18))
	frontage(Rect2(328,153,32,24))
	frontage(Rect2(537,151,30,19))
	building(0,Vector2(168,160),"store")
	building(1,Vector2(344,160),"hall")
	building(2,Vector2(552,160),"hardware")
	building(3,Vector2(168,294),"junk")
	building(4,Vector2(344,294),"home")
	BasketballCourt.new().install(self,Rect2(486,246,128,50))
	exits.court = Vector2(558,305)
	place_names.court = "Barangay Court"
	hub_neighbors()
	house_row([
		[0,Vector2(98,73),Vector2(67,69)], [1,Vector2(166,66),Vector2(65,85)],
		[3,Vector2(304,57),Vector2(69,79)], [5,Vector2(373,58),Vector2(62,72)],
		[2,Vector2(488,80),Vector2(66,72)], [6,Vector2(550,63),Vector2(71,75)],
		[7,Vector2(80,379),Vector2(80,78)], [4,Vector2(582,382),Vector2(79,78)]
	])
	street_prop(4,Vector2(459,275),Vector2(52,56),Rect2(445,259,28,16))
	street_prop(6,Vector2(470,303),Vector2(40,31),Rect2(455,293,30,10))
	canal_side()
	# Stagger the two rows so the foreground crossarms clear the far poles.
	pole_line([Vector2(18,168),Vector2(93,162),Vector2(268,173),Vector2(435,155),Vector2(489,158),Vector2(601,164),Vector2(672,164)])
	pole_line([Vector2(47,243),Vector2(110,235),Vector2(228,245),Vector2(405,232),Vector2(462,231),Vector2(622,237),Vector2(652,237)],true)
	add_night_light(Vector2(164,131),83,0.68)
	add_night_light(Vector2(346,154),88,0.78)
	add_night_light(Vector2(552,143),66,0.53)
	add_night_light(Vector2(463,273),58,0.68)
	add_night_light(Vector2(163,281),64,0.58)
	add_night_light(Vector2(347,287),67,0.61)
	add_night_light(Vector2(115,62),47,0.48)
	add_night_light(Vector2(492,73),43,0.43)
	street_prop(3,Vector2(59,283),Vector2(67,51),Rect2(31,267,56,16))
	street_prop(13,Vector2(229,285),Vector2(26,25),Rect2(221,277,17,8))
	street_prop(5,Vector2(291,285),Vector2(25,28),Rect2(282,278,18,7))
	plant(11,Vector2(283,273),Vector2(34,42))
	plant(11,Vector2(493,152),Vector2(33,41))
	plant_border([Vector2(1,37),Vector2(27,28),Vector2(10,349),Vector2(43,382),Vector2(96,397),Vector2(508,385),Vector2(556,391),Vector2(605,378),Vector2(687,49)])
	garden_details([Vector2(50,154),Vector2(196,150),Vector2(277,160),Vector2(396,158),Vector2(588,155),Vector2(636,165),Vector2(104,238),Vector2(263,286),Vector2(479,338),Vector2(582,350),Vector2(245,366),Vector2(491,87)])
	storm_drain(Vector2(111,176))

func apartment_map() -> void:
	meadow()
	path([Vector2(163,252),Vector2(207,242),Vector2(259,241),Vector2(272,265)],26)
	path([Vector2(430,259),Vector2(463,250),Vector2(510,253)],28)
	path([Vector2(-30,209),Vector2(142,201),Vector2(244,195),Vector2(345,205),Vector2(449,196),Vector2(554,207),Vector2(718,206)],38)
	path([Vector2(344,410),Vector2(330,294),Vector2(346,232)],28)
	path([Vector2(344,-30),Vector2(345,180)],28)
	path([Vector2(36,127),Vector2(63,116),Vector2(103,80)],14)
	path([Vector2(650,132),Vector2(630,109)],14)
	path([Vector2(103,80),Vector2(155,88),Vector2(214,81),Vector2(279,69),Vector2(342,81)],15)
	path([Vector2(343,81),Vector2(413,92),Vector2(484,78),Vector2(561,88),Vector2(630,109)],15)
	frontage(Rect2(226,159,28,20))
	frontage(Rect2(436,159,28,17))
	path([Vector2(240,335),Vector2(267,315),Vector2(330,294)],28)
	path([Vector2(450,335),Vector2(412,315),Vector2(330,294)],28)
	building(4,Vector2(240,170),"apartment")
	building(5,Vector2(450,170),"maya_home")
	for q in [Vector2(36,108),Vector2(650,114),Vector2(35,345),Vector2(658,350)]: neighbor(q)
	house_row([
		[2,Vector2(111,76),Vector2(78,72)], [6,Vector2(184,72),Vector2(68,75)],
		[5,Vector2(270,58),Vector2(63,73)], [0,Vector2(412,77),Vector2(72,74)],
		[1,Vector2(491,65),Vector2(70,88)], [7,Vector2(560,78),Vector2(69,68)],
		[3,Vector2(110,359),Vector2(75,87)], [4,Vector2(549,385),Vector2(77,79)],
		[7,Vector2(240,330),Vector2(112,99)], [4,Vector2(450,330),Vector2(111,100)]
	])
	exits.albularyo_home = Vector2(184,80)
	exits.driver_home = Vector2(450,338)
	exits.nico_home = Vector2(240,338)
	for key in ["albularyo_home","driver_home","maya_home","nico_home"]: place_names[key] = "Pumasok sa bahay"
	tree(Vector2(87,160),true)
	tree(Vector2(594,95),true)
	pond(PackedVector2Array([Vector2(568,265),Vector2(613,250),Vector2(641,274),Vector2(634,320),Vector2(604,338),Vector2(569,321),Vector2(552,292)]))
	street_prop(5,Vector2(178,252),Vector2(24,27),Rect2(171,245,14,7))
	object(STREET_PROPS,1,Vector2(220,243),Vector2(76,30))
	object(STREET_PROPS,9,Vector2(254,253),Vector2(18,23))
	street_prop(7,Vector2(466,246),Vector2(43,30),Rect2(451,237,30,9))
	street_prop(15,Vector2(500,255),Vector2(35,37),Rect2(489,245,22,10))
	pole_line([Vector2(51,173),Vector2(135,169),Vector2(296,168),Vector2(382,169),Vector2(548,174),Vector2(673,174)])
	pole_line([Vector2(28,243),Vector2(112,240),Vector2(273,237),Vector2(405,237),Vector2(565,244),Vector2(650,244)],true)
	add_night_light(Vector2(242,158),79,0.71)
	add_night_light(Vector2(437,151),61,0.55)
	add_night_light(Vector2(223,327),58,0.53)
	add_night_light(Vector2(183,69),46,0.5)
	add_night_light(Vector2(501,64),51,0.5)
	plant_border([Vector2(6,40),Vector2(18,321),Vector2(106,381),Vector2(596,374),Vector2(682,62)])
	garden_details([Vector2(58,154),Vector2(112,163),Vector2(198,158),Vector2(284,171),Vector2(382,151),Vector2(517,159),Vector2(588,180),Vector2(276,281),Vector2(116,269),Vector2(549,264),Vector2(513,347)])


func court() -> void:
	meadow()
	path([Vector2(95,120),Vector2(175,108),Vector2(344,112),Vector2(530,109),Vector2(595,124)],30)
	path([Vector2(344,384),Vector2(343,340)],34)
	BasketballCourt.new().install(self,Rect2(100,135,488,190))
	path([Vector2(86,134),Vector2(88,223),Vector2(88,328),Vector2(184,342),Vector2(344,342),Vector2(505,342),Vector2(598,330),Vector2(600,235),Vector2(600,135)],22)
	for q in [Vector2(28,144),Vector2(34,345),Vector2(660,141),Vector2(665,360)]: neighbor(q)
	house_row([
		[7,Vector2(84,81),Vector2(68,75)], [4,Vector2(210,72),Vector2(70,76)],
		[1,Vector2(283,70),Vector2(71,83)], [5,Vector2(392,66),Vector2(69,74)],
		[2,Vector2(468,75),Vector2(72,76)], [3,Vector2(606,83),Vector2(73,84)],
		[6,Vector2(116,402),Vector2(82,85)], [0,Vector2(574,403),Vector2(83,82)]
	])
	tree(Vector2(56,230),true)
	tree(Vector2(632,223),true)
	object("pinoy-buildings-v5.png",0,Vector2(160,111),Vector2(96,96))
	object("pinoy-buildings-v5.png",5,Vector2(536,111),Vector2(96,96))
	for q in [Vector2(67,233),Vector2(620,233)]: street_prop(7,q,Vector2(40,30),Rect2(q-Vector2(15,10),Vector2(30,10)))
	var left_corner := Vector2(72,130)
	var right_corner := Vector2(618,130)
	pole_line([left_corner,Vector2(246,94)])
	pole_line([Vector2(443,94),right_corner])
	var center_pole := Vector2(343,119)
	utility_pole(center_pole,false)
	cable(Vector2(246,94),center_pole,7)
	cable(center_pole,Vector2(443,94),7)
	var side_poles := [Vector2(73,338),Vector2(615,338)]
	for feet in side_poles: utility_pole(feet)
	cable(left_corner,side_poles[0],5)
	cable(right_corner,side_poles[1],5)
	add_night_light(Vector2(164,101),62,0.56)
	add_night_light(Vector2(285,65),45,0.47)
	add_night_light(Vector2(468,68),49,0.48)
	pond(PackedVector2Array([Vector2(626,260),Vector2(670,250),Vector2(702,267),Vector2(704,349),Vector2(660,347),Vector2(622,325),Vector2(613,288)]))
	plant_border([Vector2(7,72),Vector2(8,287),Vector2(51,386),Vector2(618,384),Vector2(682,65)])
	garden_details([Vector2(51,239),Vector2(63,267),Vector2(175,125),Vector2(226,120),Vector2(476,121),Vector2(535,125),Vector2(624,248),Vector2(202,354),Vector2(471,355)])
	exits.exit = Vector2(344,350)
	place_names.exit = "Balik sa kanto"
	solids.append(Rect2(0,0,688,125))

func room(which: String, shell_only:=false) -> void:
	var paint := {
		"apartment": Color("#48635f"), "hall": Color("#536d69"),
		"store": Color("#806b52"), "hardware": Color("#536572"), "junk": Color("#6f655a"),
		"albularyo_home": Color("#746050"), "driver_home": Color("#59676a"),
		"maya_home": Color("#536d6a"), "nico_home": Color("#4c566b"),
	}
	var surface := {"apartment":10,"hall":8,"store":8,"hardware":0,"junk":5,
		"albularyo_home":10,"driver_home":0,"maya_home":8,"nico_home":10}
	var floor_tint := {
		"apartment": Color("#ab896b"), "hall": Color("#999b8e"), "store": Color("#baa580"),
		"hardware": Color("#858a81"), "junk": Color("#9b8e75"),
		"albularyo_home": Color("#9b765a"), "driver_home": Color("#9e9e90"),
		"maya_home": Color("#b6ae9c"), "nico_home": Color("#967e72"),
	}
	box(Rect2(Vector2.ZERO,S),Color("#14232a"),-32)
	box(Rect2(94,41,500,310),Color("#2b3f40"),-31)
	box(Rect2(100,46,488,49),paint[which],-30)
	box(Rect2(100,78,488,17),paint[which].darkened(0.19),-29)
	box(Rect2(100,93,488,5),Color("#b2a58c"),-23)
	var floor_rect := Rect2(100,98,488,250)
	box(floor_rect,floor_tint[which],-22)
	textured_poly(rect_points(floor_rect),surface[which],-21,Color(1,1,1,0.51))
	box(Rect2(100,98,488,8),Color("#18212440"),-20)
	box(Rect2(94,346,229,5),paint[which],-9)
	box(Rect2(365,346,229,5),paint[which],-9)
	box(Rect2(323,345,42,7),Color("#7b8072"),-9)
	preload("res://scripts/tahanan.gd").interiors(self)
	if kind=="municipio":
		get_node("Bahay").hide()
		get_node("Silaw").material.set_shader_parameter("half_width",310.)
		room_bounds=Rect2(40,141,608,204)
		exits.exit=Vector2(344,338)
		place_names.exit="Lumabas"
		return
	if kind in D.UNITS or D.restroom(kind) or kind in ["triage_er","doctor_office"] or kind in D.HOSPITAL:
		exits.exit=Vector2(344,338)
		place_names.exit="Lumabas"
		return
	if D.hall(kind):
		exits.exit=Vector2(344,338)
		return
	var shift := -4 if kind in Home.MIRRORED else 0
	object("decor-v3.png",0,Vector2(182+shift,86),Vector2(54,42))
	object("decor-v3.png",0,Vector2(510+shift,86),Vector2(54,42))
	var clock_x := 139 if kind in Home.MIRRORED else 549
	object("decor-v3.png",5,Vector2(clock_x,80),Vector2(24,28))
	exits.exit = Vector2(344,338)
	place_names.exit = "Lumabas"
	if kind in Home.HOMES:
		Home.furnish(self)
		return
	if shell_only: return
	match which:
		"hall": hall_room()
		"store": store_room()
		"hardware": hardware_room()
		"junk": junk_room()

func rect_points(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])

func furnishing(sheet: String, id: int, point: Vector2, size_drawn: Vector2, footprint: Vector2) -> void:
	if not has_wheels(sheet,id):
		contact_shadow(point+Vector2(2,-2),Vector2(footprint.x*0.52,5),0.23)
	object(sheet,id,point,size_drawn).set_meta("furniture",true)
	solids.append(Rect2(point-Vector2(footprint.x/2,footprint.y),footprint+Vector2(0,1)))


func rest_point(point: Vector2) -> void:
	exits.rest = point
	place_names.rest = "Magpahinga at mag-save"


func hall_room() -> void:
	object(PROPS,5,Vector2(446,89),Vector2(96,59))
	furnishing(INTERIOR,5,Vector2(158,151),Vector2(76,87),Vector2(54,30))
	furnishing(INTERIOR,5,Vector2(530,140),Vector2(68,73),Vector2(49,26))
	furnishing(INTERIOR,7,Vector2(562,190),Vector2(42,65),Vector2(26,18))
	furnishing(INTERIOR,6,Vector2(344,188),Vector2(151,70),Vector2(138,30))
	furnishing(PROPS,14,Vector2(119,187),Vector2(44,51),Vector2(26,11))
	for point in [Vector2(175,238),Vector2(175,304),Vector2(507,238),Vector2(507,304)]:
		furnishing(INTERIOR,4,point,Vector2(100,63),Vector2(80,28))
	object("decor-v3.png",2,Vector2(344,316),Vector2(110,52)).z_index = -8
	npc_positions.hall = Vector2(344,157)

func store_room() -> void:
	for x in [155,238,416,499]:
		furnishing(INTERIOR,8,Vector2(x,151),Vector2(86,80),Vector2(69,30))
	furnishing(PROPS,3,Vector2(559,152),Vector2(58,73),Vector2(38,34))
	furnishing(INTERIOR,11,Vector2(258,223),Vector2(122,78),Vector2(99,37))
	furnishing(INTERIOR,8,Vector2(135,247),Vector2(67,84),Vector2(47,29))
	furnishing(INTERIOR,9,Vector2(135,307),Vector2(62,57),Vector2(45,26))
	furnishing(INTERIOR,10,Vector2(521,229),Vector2(77,55),Vector2(58,25))
	furnishing(INTERIOR,9,Vector2(521,298),Vector2(76,68),Vector2(58,31))
	furnishing(INTERIOR,10,Vector2(426,298),Vector2(90,57),Vector2(65,27))
	npc_positions.store = Vector2(258,182)

func hardware_room() -> void:
	furnishing(INTERIOR,13,Vector2(153,155),Vector2(79,82),Vector2(66,32))
	for x in [231,457,535]:
		furnishing(PROPS,9,Vector2(x,150),Vector2(79,87),Vector2(59,29))
	furnishing(INTERIOR,13,Vector2(319,151),Vector2(77,82),Vector2(65,30))
	furnishing(INTERIOR,12,Vector2(174,231),Vector2(116,89),Vector2(87,44))
	furnishing(INTERIOR,12,Vector2(493,231),Vector2(120,88),Vector2(83,37))
	furnishing(INTERIOR,10,Vector2(142,310),Vector2(70,59),Vector2(48,29))
	furnishing(INTERIOR,9,Vector2(220,310),Vector2(68,56),Vector2(49,26))
	furnishing(INTERIOR,10,Vector2(266,231),Vector2(66,52),Vector2(49,24))
	furnishing(INTERIOR,13,Vector2(532,310),Vector2(58,76),Vector2(43,26))
	npc_positions.hardware = Vector2(408,211)

func junk_room() -> void:
	furnishing(INTERIOR,5,Vector2(147,151),Vector2(76,87),Vector2(54,30))
	for x in [217,291,469,542]:
		furnishing(INTERIOR,14,Vector2(x,151),Vector2(74,71),Vector2(52,27))
	furnishing(INTERIOR,15,Vector2(153,229),Vector2(86,69),Vector2(67,31))
	furnishing(INTERIOR,12,Vector2(241,229),Vector2(108,79),Vector2(82,37))
	furnishing(INTERIOR,15,Vector2(525,232),Vector2(89,71),Vector2(65,29))
	furnishing(INTERIOR,14,Vector2(139,310),Vector2(66,58),Vector2(48,24))
	furnishing(INTERIOR,14,Vector2(218,310),Vector2(93,60),Vector2(68,28))
	# Leave Mang Boy's stop at (436,231) outside the repair bench.
	furnishing(INTERIOR,15,Vector2(393,151),Vector2(68,55),Vector2(50,23))
	furnishing(INTERIOR,14,Vector2(525,310),Vector2(81,57),Vector2(58,25))
	npc_positions.junk = Vector2(360,196)

func free_at(normalized: Vector2) -> bool:
	var p := normalized*S/100.0
	if wild: return wild.walkable(p)
	var area := OUTDOOR_BOUNDS
	if is_indoor(): area = room_bounds
	if home_plan: area = Rect2(112,115,464,226)
	if kind in ["court","title"]: area = Rect2(64,126,560,232)
	if not area.has_point(p): return false
	for poly in water_bounds:
		if not Geometry2D.is_point_in_polygon(p,poly):continue
		var on_deck=false
		for walkway in water_decks:
			if walkway.has_point(p):
				on_deck=true
				break
		if not on_deck:return false
	for r in solids:
		if r.has_point(p): return false
	return true

func cell_size(file: String) -> int:
	if file == "terrain-v3.png": return 16
	if file == "pinoy-ground-v5.png": return 32
	if file in [FLORA,"garden-v4.png",BUILDINGS,STREET_PROPS,HOMES,INTERIOR,ORIGIN_PROPS,AmbientLife.WALKERS,AmbientLife.SOCIAL,AmbientLife.KIDS]: return 128
	return 64

func ground_tile(id: int) -> Texture2D:
	if not ground_cache.has(id):
		var img := texture("pinoy-ground-v5.png").get_image()
		var cell := 32
		if id == 1:
			var original: Texture2D = load("res://assets/pinoy-ground-v5.png")
			img = original.get_image()
			img.resize(256,256,Image.INTERPOLATE_NEAREST)
			cell = 64
		ground_cache[id] = ImageTexture.create_from_image(img.get_region(Rect2i((id%4)*cell,(int(id/4.0))*cell,cell,cell)))
	return ground_cache[id]

func meadow() -> void:
	Yard.border(self)
	field_polygon(PackedVector2Array([Vector2.ZERO,Vector2(S.x,0),S,Vector2(0,S.y)]),GRASS,-31)

func field_polygon(points: PackedVector2Array, tile: int, depth: int, tint := Color.WHITE) -> void:
	if depth<=-19:
		var surface:=Polygon2D.new()
		surface.polygon=points
		surface.color=tint
		surface.z_index=depth
		Yard.field(self,surface,tile,depth)
		add_child(surface)
		return
	if field_tiles.is_empty():
		var source: Texture2D = load("res://assets/"+FIELD_ATLAS)
		var image := source.get_image()
		var half := Vector2i(Vector2(image.get_size())*.5)
		for row in range(2):
			for column in range(2):
				var swatch := image.get_region(Rect2i(Vector2i(column,row)*half,half))
				swatch.resize(144,144,Image.INTERPOLATE_NEAREST)
				field_tiles.append(ImageTexture.create_from_image(swatch))
	var layer := Polygon2D.new()
	layer.polygon = points
	layer.uv = points
	layer.texture = field_tiles[tile]
	layer.texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
	layer.color = tint
	layer.z_index = depth
	add_child(layer)

func textured_poly(points: PackedVector2Array, tile: int, depth: int, tint := Color.WHITE) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.uv = points
	poly.texture = ground_tile(tile)
	poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	poly.color = tint
	poly.z_index = depth
	add_child(poly)
	return poly


func path(points: Array, width := 26.0, paved := true) -> void:
	var curve := Curve2D.new()
	for i in range(points.size()):
		var prev: Vector2 = points[maxi(0,i-1)]
		var next: Vector2 = points[mini(points.size()-1,i+1)]
		var tangent: Vector2 = (next-prev)*0.18
		curve.add_point(points[i],-tangent,tangent)
	if paved and width >= 38:
		road(curve,width)
		return
	var baked := curve.get_baked_points()
	for outline in Geometry2D.offset_polyline(baked,width/2.0,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND):
		var edge := worn_edge(outline)
		field_polygon(edge,DIRT,-29,Color(0.79,0.78,0.62))
		var center := PackedVector2Array()
		for point in edge:
			var closest := curve.get_closest_point(point)
			center.append(point.move_toward(closest,1.8))
		if not Geometry2D.triangulate_polygon(center).is_empty():
			field_polygon(center,DIRT,-28)

func worn_edge(outline: PackedVector2Array) -> PackedVector2Array:
	var edge := PackedVector2Array()
	for i in range(outline.size()):
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var steps := maxi(1,ceili(a.distance_to(b)/5.0))
		for j in range(steps):
			var p := a.lerp(b,float(j)/steps)
			var drift := Vector2(ground_noise.get_noise_2dv(p),ground_noise.get_noise_2dv(p+Vector2(72,92)))
			edge.append(p+drift*4.0)
	return outline if Geometry2D.triangulate_polygon(edge).is_empty() else edge

var asphalt_line:Curve2D
func street_y(x:float)->float:
	if not asphalt_line:return 202.0
	return asphalt_line.get_closest_point(Vector2(clampf(x,0,688),201)).y

# Keep feet and shadows on the concrete, following the bend of the actual road.
func sidewalk(x: float, side: int, inset := 28.0) -> Vector2:
	return Vector2(x,street_y(x)+side*inset)

func in_traffic(at: Vector2) -> bool:
	return asphalt_line != null and absf(at.y-street_y(at.x)) < 25.5

func road(curve: Curve2D, width: float) -> void:
	if width==42 or (width<52 and asphalt_line==null):asphalt_line=curve
	var baked := curve.get_baked_points()
	for walk in Geometry2D.offset_polyline(baked,width/2.0+13,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND):
		field_polygon(walk,CONCRETE,-26,Color(0.70,0.72,0.62))
	for walk in Geometry2D.offset_polyline(baked,width/2.0+12,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND):
		field_polygon(walk,CONCRETE,-25,Color(1.08,1.07,1.0))
	for curb in Geometry2D.offset_polyline(baked,width/2.0+2,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND):
		field_polygon(curb,CONCRETE,-24,Color(0.80,0.81,0.74))
	for surface in Geometry2D.offset_polyline(baked,width/2.0,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND):
		field_polygon(surface,ASPHALT,-23)
	var length := int(curve.get_baked_length())
	for distance in range(16,length-14,34):
		ground_line(curve.sample_baked(distance),curve.sample_baked(distance+12),1.25,Color("#dbbf84cd"),-22)
	for distance in range(18,length-5,17):
		var point := curve.sample_baked(distance)
		var normal := (curve.sample_baked(distance+4)-curve.sample_baked(distance-4)).normalized().orthogonal()
		for side in [-1,1]:
			var offset := normal*float(side)
			ground_line(point+offset*(width/2.0+2),point+offset*(width/2.0+12),0.6,Color("#6d6a59b0"),-24)

func ground_line(a: Vector2, b: Vector2, width: float, color: Color, depth: int) -> void:
	var line := Line2D.new()
	line.points = PackedVector2Array([a,b])
	line.width = width
	line.default_color = color
	line.z_index = depth
	add_child(line)

func storm_drain(at: Vector2) -> void:
	box(Rect2(at,Vector2(14,3)),Color("#3e4439"),-20)
	for x in range(2,13,2):
		box(Rect2(at+Vector2(x,0),Vector2(0.6,3)),Color("#898878"),-19)

func pond(points: PackedVector2Array) -> void:
	var center := Vector2.ZERO
	for point in points: center += point
	center /= points.size()
	var outer := PackedVector2Array()
	var face := PackedVector2Array()
	for point in points:
		var bank := center+(point-center)*1.10
		outer.append(bank)
		face.append(bank+Vector2(0,5))
	textured_poly(face,6,-22,Color("#647760"))
	textured_poly(outer,6,-21)
	var surface=textured_poly(points,2,-20)
	if kind!="drain":preload("res://scripts/baybay.gd").install(self,"pond",surface)
	water_bounds.append(outer)

func pine(p: Vector2) -> void:
	tree(p,true)

func flowers(p: Vector2, id := 8, dimensions := Vector2(18,18)) -> void:
	object("flora-v4.png",id,p,dimensions)

func shrub(p: Vector2, id := 4) -> void:
	object("flora-v4.png",id,p,Vector2(26,30))
	solids.append(Rect2(p-Vector2(7,6),Vector2(14,7)))

func hub_neighbors() -> void:
	for q in [Vector2(26,113),Vector2(660,116),Vector2(673,363),Vector2(263,90),Vector2(434,87)]: neighbor(q)
	for q in [Vector2(74,151),Vector2(623,177)]: tree(q,true)
	for q in [Vector2(81,92),Vector2(624,103)]: tree(q)

func scatter(areas: Array, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for area in areas:
		for i in range(6):
			var p: Vector2 = area.position+Vector2(rng.randf()*area.size.x,rng.randf()*area.size.y)
			flowers(p,8+rng.randi_range(0,3),Vector2(rng.randf_range(9,16),rng.randf_range(12,18)))

func street_prop(id: int, feet: Vector2, dimensions: Vector2, footprint: Rect2) -> void:
	if not has_wheels(STREET_PROPS,id):
		contact_shadow(feet+Vector2(3,-2),Vector2(footprint.size.x*0.52,footprint.size.y*0.43),0.31)
	object("pinoy-props-v5.png",id,feet,dimensions)
	solids.append(footprint)

func neighbor(feet: Vector2) -> void:
	object(BUILDINGS,5,feet,Vector2(86,99))
	block_house(feet,Vector2(71,54))

func block_house(feet: Vector2, footprint: Vector2) -> void:
	var walls := Rect2(feet-Vector2(footprint.x/2,footprint.y),footprint+Vector2(0,2))
	house_footprints.append(walls)
	solids.append(walls)

func house_row(houses: Array) -> void:
	for home in houses:
		var feet: Vector2 = home[1]
		var size_drawn: Vector2 = home[2]
		object(HOMES,home[0],feet,size_drawn)
		block_house(feet,Vector2(size_drawn.x*0.83,size_drawn.y*0.47))

func update_pole_visibility(player_feet: Vector2) -> void:
	if kind in ["avenida","central"]:
		for tree_sprite in swaying_trees:
			if tree_sprite.position.y<330: continue
			var offset:=tree_sprite.position-player_feet
			var behind_tree:=offset.y>=0 and offset.y<77
			tree_sprite.self_modulate.a=lerpf(.22,1.0,smoothstep(14.0,34.0,absf(offset.x))) if behind_tree else 1.0
	for basket in baskets: basket.fade_behind_player(player_feet)
	for pole in foreground_poles:
		var gap := pole.position-player_feet
		var behind := gap.y >= 0 and gap.y < 130
		pole.self_modulate.a = lerpf(0.22,1.0,smoothstep(6.0,20.0,absf(gap.x))) if behind else 1.0

func pole_height() -> float:
	return 108.0 if kind in D.ROUTE else 96.0

func utility_pole(feet: Vector2, lamp_on := true, south_side := false) -> void:
	var height := pole_height()
	var side := -1 if south_side else 1
	contact_shadow(feet+Vector2(2,0),Vector2(7,2.5),0.52)
	# Seat the shaft in a low concrete footing at the collision point.
	var depth := int(feet.y)
	box(Rect2(feet-Vector2(5,4),Vector2(10,5)),Color("#322f2b"),depth)
	box(Rect2(feet-Vector2(4,3),Vector2(8,3)),Color("#70695d"),depth)
	box(Rect2(feet-Vector2(4,4),Vector2(8,2)),Color("#b8ad91"),depth)
	var pole := object("pinoy-props-v5.png",0,feet,Vector2(height*0.36,height))
	pole.offset.x = 3.0*side
	pole.offset.y -= 4.0
	pole.flip_h = south_side
	if south_side: foreground_poles.append(pole)
	solids.append(Rect2(feet-Vector2(3,5),Vector2(6,5)))
	if lamp_on:
		var pool_offset := Vector2(10,16)*side if kind in D.ROUTE else Vector2(10,-7)
		add_night_light(feet+pool_offset,69,0.81)
		add_night_light(feet+Vector2(height*0.08*side,-height*0.61),11,1.1)

func pole_line(points: Array[Vector2], south_side := false) -> void:
	if kind in D.ROUTE:
		# Both maps share the same wire height at the road crossing.
		var boundary_y := 244.0 if south_side else 173.0
		cable(Vector2(0,boundary_y),points.front(),1.0)
		cable(points.back(),Vector2(S.x,boundary_y),1.0)
	for i in range(points.size()):
		utility_pole(points[i],true,south_side)
		if i > 0:
			var start := points[i-1]
			var end := points[i]
			var sag := start.distance_to(end)*(0.04 if south_side else 0.07)
			cable(start,end,clampf(sag,3,15))

func cable(from_base: Vector2, to_base: Vector2, sag := 10.0) -> void:
	var attachment := Vector2(0,roundf(pole_height()*0.91))
	var start := from_base-attachment
	var end := to_base-attachment
	for offset in [0.0,3.0]:
		var line := Line2D.new()
		line.width = 0.7
		line.default_color = Color("#151e26e0")
		line.z_index = 420
		for i in range(25):
			var t := i/24.0
			line.add_point(start.lerp(end,t)+Vector2(0,offset+sin(t*PI)*sag))
		add_child(line)

func canal_side() -> void:
	pond(PackedVector2Array([Vector2(638,244),Vector2(676,244),Vector2(702,248),Vector2(704,348),Vector2(661,350),Vector2(630,327),Vector2(619,283)]))

func frontage(r: Rect2) -> void:
	var corners := PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	field_polygon(corners,CONCRETE,-27,Color(0.73,0.73,0.66))
	var inside := r.grow(-1)
	field_polygon(PackedVector2Array([inside.position,Vector2(inside.end.x,inside.position.y),inside.end,Vector2(inside.position.x,inside.end.y)]),CONCRETE,-27,Color(1.04,1.04,0.98))

func plant(id: int, point: Vector2, size: Vector2) -> void:
	var sprite := object(FLORA,id,point,size)
	if id == 0: swaying_trees.append(sprite)

func plant_border(points: Array[Vector2]) -> void:
	for i in range(points.size()):
		var size := 50.0+float(i%3)*11.0
		plant(0 if i%3 == 0 else 4,points[i],Vector2(size,size))

func garden_details(points: Array[Vector2]) -> void:
	for i in range(points.size()):
		var point := points[i]
		plant(11,point,Vector2(14,17))
		if i%3 == 0:
			plant(9,point+Vector2(13,-1),Vector2(12,12))

func contact_shadow(feet: Vector2, radii: Vector2, strength: float) -> void:
	var points := PackedVector2Array()
	for i in range(16):
		points.append(feet+Vector2(cos(i*TAU/16),sin(i*TAU/16))*radii)
	var shadow := Polygon2D.new()
	shadow.polygon = points
	shadow.color = Color(0.13,0.20,0.12,strength)
	shadow.z_index = -7
	add_child(shadow)

func title_scene() -> void:
	name = "PinoyTitleBackdrop"
	meadow()
	path([Vector2(352,325),Vector2(416,351),Vector2(467,353),Vector2(554,325),Vector2(660,373)],41,false)
	plant_border([Vector2(280,52),Vector2(530,75),Vector2(662,85),Vector2(675,176),Vector2(674,390)])
	garden_details([Vector2(457,220),Vector2(553,204),Vector2(640,224),Vector2(653,311),Vector2(568,349)])
	path([Vector2(240,263),Vector2(400,242),Vector2(530,248),Vector2(720,239)],68)
	path([Vector2(590,404),Vector2(586,312),Vector2(589,243),Vector2(608,171)],27)
	object("pinoy-buildings-v5.png",4,Vector2(343,174),Vector2(146,146))
	object("pinoy-buildings-v5.png",0,Vector2(474,215),Vector2(160,160))
	object("pinoy-buildings-v5.png",5,Vector2(629,181),Vector2(130,130))
	house_row([
		[1,Vector2(403,102),Vector2(86,104)], [6,Vector2(490,102),Vector2(81,82)],
		[2,Vector2(567,102),Vector2(79,85)], [5,Vector2(652,101),Vector2(79,92)]
	])
	object("pinoy-buildings-v5.png",7,Vector2(369,348),Vector2(120,120))
	object("pinoy-props-v5.png",1,Vector2(616,216),Vector2(89,32))
	object("pinoy-props-v5.png",2,Vector2(552,321),Vector2(86,78))
	object("pinoy-props-v5.png",4,Vector2(444,357),Vector2(58,64))
	object("pinoy-props-v5.png",3,Vector2(674,378),Vector2(130,86))
	object(STREET_PROPS,6,Vector2(411,362),Vector2(40,32))
	tree(Vector2(667,347),true)
	pole_line([Vector2(269,207),Vector2(398,196),Vector2(559,201),Vector2(650,193)])
	utility_pole(Vector2(609,339))
	cable(Vector2(650,193),Vector2(609,339),8)
	add_night_light(Vector2(465,185),85,0.73)
	add_night_light(Vector2(369,321),72,0.72)

func add_night_light(point: Vector2, radius: float, intensity: float) -> void:
	night_lights.append(Vector4(point.x,point.y,radius,intensity))

func night_layer() -> ColorRect:
	var night_shader := ShaderMaterial.new()
	night_shader.shader = NIGHT_SHADER
	var lights := night_lights.duplicate()
	night_shader.set_shader_parameter("lamp_count",mini(lights.size(),MAX_LIGHTS))
	lights.resize(MAX_LIGHTS)
	night_shader.set_shader_parameter("lamps",lights)
	var layer := ColorRect.new()
	layer.name = "BarangayNight"
	layer.size = S*2
	layer.z_index = 580
	layer.material = night_shader
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return layer
