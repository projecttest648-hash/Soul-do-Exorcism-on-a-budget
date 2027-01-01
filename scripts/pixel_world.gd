extends Node2D
## Hand-arranged, reusable 16px terrain tiles and modular sprite props.
const D=preload("res://scripts/district_data.gd")
const DistrictWorld=preload("res://scripts/district_world.gd")
const Layout=preload("res://scripts/room_layout.gd")
const Dressing=preload("res://scripts/room_details.gd")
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
# Only fixed, resized art and its measurements survive a map change.
# Never cache nodes, per-map materials or the full source images here.
static var textures := {}
static var baselines := {}
static var figure_heights := {}
var house_footprints: Array[Rect2] = []
var kind := "hub"
var floor_map: TileMapLayer
var npc_positions := {}
var water_bounds: Array[PackedVector2Array] = []
var water_decks:Array[Rect2]=[]
var water_surfaces:Array[ShaderMaterial]=[]
static var ground_cache := {}
var palette_material: ShaderMaterial
static var field_tiles: Array[Texture2D] = []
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
	var low_sun:=smoothstep(.1,1.,absf(direction))
	for cast in sundials:
		if cast.mode=="foundation":
			cast.transform=Transform2D(Vector2.RIGHT,Vector2(1.25*direction*power,1.),cast.position)
			cast.modulate.a=.64+.36*power
			continue
		var stretch:=1.12+.55*low_sun
		cast.transform=Transform2D(Vector2(.77+absf(direction)*power*stretch,0),Vector2(0,.9+power*.14),cast.position)
		if direction>0.:cast.transform=Transform2D(Vector2(-cast.transform.x.x,0),cast.transform.y,cast.position)
		cast.modulate.a=.33+(.56+.11*low_sun)*power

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
	if (file==INTERIOR and id==7) or (file==STREET_PROPS and id in [9,10]):
		var style:="school"
		if file==STREET_PROPS:
			style="snake" if id==9 or feet.x>300 else "leaf"
			if id==10 and feet.y>310:style="pink"
		var prop:=preload("res://scripts/tubig.gd").new("cool" if file==INTERIOR else "plant",style)
		prop.compact=is_indoor()
		prop.position=feet
		prop.z_index=int(feet.y)
		add_child(prop)
		return prop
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
	if kind in ["cemetery","campo_lane","wing_cemetery","bank","subdi","pier","drain","woods","village","depot","fair","island","garage90","busport"]:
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
	var foliage=object(FLORA,crown,p,size_px)
	foliage.modulate=[Color("fcffea"),Color("e8f6ff"),Color("fff1c9"),Color("d9f6e2")][variant%4]
	swaying_trees.append(foliage)
	solids.append(Rect2(p-Vector2(7,12),Vector2(14,12)))

func building(id: int, feet: Vector2, key: String) -> void:
	object(BUILDINGS,id,feet,Vector2(116,116))
	block_house(feet,Vector2(104,63))
	exits[key] = feet+Vector2(0,8)
	place_names[key] = {"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Paupahan","apartment":"Apartment mo"}.get(key,key)

const Isidro=preload("res://scripts/isidro.gd")
var design:Isidro

func build(which: String,view:="") -> void:
	kind = which
	scale = Vector2(2,2)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground_noise.seed = 76
	ground_noise.frequency = 0.07
	if kind in Wild.IDS:
		wild=Wild.new()
		add_child(wild)
		wild.setup(self,kind)
		Dressing.install(self,kind)
		return
	if Layout.serves(kind):
		Layout.new().install(self)
	elif kind=="hardware":
		hardware_room()
	elif Isidro.serves(kind):
		design=Isidro.new()
		add_child(design)
		design.install(self,view)
		if kind=="hub":DistrictWorld.new().build(self,kind)
	else:
		if kind=="title":title_scene()
		elif D.extra(kind):DistrictWorld.new().build(self,kind)
		else:room(kind)
		var fit=preload("res://scripts/room_fit.gd")
		fit.established(self)
		if not is_indoor() and kind!="title": preload("res://scripts/tahanan.gd").grounds(self)
	Dressing.install(self,design.id if design else kind)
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
	var shop=preload("res://scripts/hardware_shop.gd").new()
	shop.z_index=-32
	add_child(shop)
	# The cashier stands between the tool wall and the front of the counter.
	var front=preload("res://scripts/hardware_shop.gd").new()
	front.cash=true
	front.position.y=7
	front.z_index=165
	add_child(front)
	room_bounds=Rect2(61,116,566,230)
	exits.exit=Vector2(344,338)
	place_names.exit="Lumabas"
	npc_positions.hardware=Vector2(344,144)
	service_area=Rect2(230,115,228,60)
	for r in [Rect2(67,70,149,68),Rect2(470,70,150,68),Rect2(230,149,228,25),
			Rect2(74,165,138,70),Rect2(475,165,139,70),
			Rect2(76,274,138,51),Rect2(475,252,139,70)]:
		solids.append(r)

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

# The grass plate contains three painted fruit trees under the south path.
# Patch these with clean grass from the same tile before composing a street.
# Real trees are separate depth-sorted sprites with individual trunk footprints.
func meadow_texture() -> Texture2D:
	var plate:=preload("res://assets/isidro/grass.png")
	if kind=="title":return plate
	const KEY:="meadow_clear"
	if not ground_cache.has(KEY):
		var image:=plate.get_image()
		if image.is_compressed():image.decompress()
		for x in [174,393,615]:
			for y in range(280,384):
				for u in range(-52,53):
					var edge:=minf(52-absf(u),y-280)
					var blend:=smoothstep(0.,12.,edge)
					var src:=image.get_pixel(x+u,y-155)
					image.set_pixel(x+u,y,image.get_pixel(x+u,y).lerp(src,blend))
		ground_cache[KEY]=ImageTexture.create_from_image(image)
	return ground_cache[KEY]

func meadow() -> void:
	var meadow_art:=Sprite2D.new()
	meadow_art.centered=false
	meadow_art.texture=meadow_texture()
	meadow_art.z_index=-31
	add_child(meadow_art)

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
		# Sparse little tufts at the transition from grass to the worn path.
		var tuft:=PackedVector2Array()
		var gleam:=PackedVector2Array()
		for i in range(2,edge.size(),4):
			var tip:=edge[i].round()
			var seed_no:=absi(int(tip.x*13.+tip.y*11.))
			if seed_no%7>3:continue
			tuft.append_array(PackedVector2Array([tip+Vector2(-2,-1),tip,tip+Vector2(1,0),tip+Vector2(2,-2-seed_no%2)]))
			gleam.append_array(PackedVector2Array([tip+Vector2(-1,0),tip+Vector2(-1,-2)]))
		if not tuft.is_empty():
			var layer:=Node2D.new()
			layer.z_index=-27
			layer.draw.connect(func():
				layer.draw_multiline(tuft,Color("55613194"))
				layer.draw_multiline(gleam,Color("b2af5594")))
			add_child(layer)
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
	return Vector2(x,street_y(x)+side*(inset+(6.0 if design else 0.0)))

func in_traffic(at: Vector2) -> bool:
	return asphalt_line != null and absf(at.y-street_y(at.x)) < (29.5 if design else 25.5)

func road(curve: Curve2D, width: float) -> void:
	if width==42 or (width<52 and asphalt_line==null):
		asphalt_line=curve
		width=46.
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
		if absf(curve.sample_baked(distance+6).x-344)<32:continue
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
	shadow.z_index = -3 if Layout.serves(kind) else -7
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
