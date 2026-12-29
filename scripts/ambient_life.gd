extends Node2D

const WALKERS := "barangay-walkers-v10.png"
const HumanWalk = preload("res://scripts/human_walk.gd")
const Townsfolk = preload("res://scripts/townsfolk.gd")
const SOCIAL := "barangay-social-v10.png"
const KIDS := "barangay-kids-v15.png"
const WIND_LEAF_COUNT := 15

class Walker:
	var sprite: Sprite2D
	var frames: Array[AtlasTexture] = []
	var offsets: Array[float] = []
	var route: Array[Vector2] = []
	var target := 1
	var direction := 1
	var speed := 16.0
	var distance := 0.0
	var rest := 0.0

	var shadow: Polygon2D
	var hiding:=false
	var cover:Node2D

class Idle:
	var sprite: Sprite2D
	var home := Vector2.ZERO
	var phase := 0.0
	var movement := 1.0

class Leaf:
	var sprite: Polygon2D
	var center := Vector2.ZERO
	var phase := 0.0
	var speed := 0.0

class PlayBall extends Node2D:
	func _draw() -> void:
		draw_circle(Vector2.ZERO,3.4,Color("#633e31"))
		draw_circle(Vector2(-0.2,-0.3),2.6,Color("#d2965f"))
		draw_line(Vector2(-2,1),Vector2(1.5,-2),Color("#e6c491"),0.9)

var world
var rng := RandomNumberGenerator.new()
var walkers: Array[Walker] = []
var idles: Array[Idle] = []
var leaves: Array[Leaf] = []
var swaying: Array[Sprite2D] = []
var clock := 0.0
var birds: Array[Sprite2D] = []
var bird_frames: Array[AtlasTexture] = []
var flight_time := 0.0
var next_flight := 4.0
var flight_height := 84.0
var children_playing: Array[Sprite2D] = []
var child_frames: Array[AtlasTexture] = []
var child_offsets: Array[float] = []
var play_spots: Array[Vector2] = []
var play_ball: PlayBall

var social_hour := -1
var first_speaker := 0

func populate(area: String, map, trees: Array[Sprite2D]) -> void:
	world = map
	swaying = trees
	rng.randomize()
	match area:
		"hub":
			walker(2,[Vector2(193,335),Vector2(205,357),Vector2(316,358),Vector2(352,347)])
			walker(3,[Vector2(331,250),Vector2(342,268),Vector2(351,308),Vector2(368,330)])
		"apartment_map":
			walker(2,[Vector2(310,262),Vector2(333,293),Vector2(355,319)])
			walker(3,[Vector2(421,257),Vector2(427,290),Vector2(451,321)])
		"court":
			walker(3,[Vector2(169,343),Vector2(207,345),Vector2(259,342)])
		"title":
			walker(1,[Vector2(433,264),Vector2(488,275),Vector2(528,271)])
			walker(3,[Vector2(493,334),Vector2(519,347),Vector2(552,356)])
			sitter(1,Vector2(409,362))
		"junk":
			walker(3,[Vector2(395,293),Vector2(417,284),Vector2(478,296)])
		"bayan","campus":
			walker(3,[Vector2(260,335),Vector2(316,339),Vector2(401,341),Vector2(480,335)])
		"palengke":
			walker(2,[Vector2(181,338),Vector2(222,345),Vector2(344,341)])
	if area in ["hub","apartment_map","court","title","bayan","palengke","campus","avenida","central","rosario","bridge"]:
		seed_wind()
		seed_birds()

func sync_hour(hour: int, speaker: int) -> void:
	if social_hour==hour: return
	social_hour=hour
	first_speaker=speaker
	for resident in idles:
		resident.sprite.hide()
		resident.sprite.queue_free()
	idles.clear()
	for child in children_playing:
		child.hide()
		child.queue_free()
	children_playing.clear()
	if is_instance_valid(play_ball):
		play_ball.hide()
		play_ball.queue_free()
		play_ball=null
	if hour<6 or hour>=18: return
	match world.kind:
		"hub":
			sitter(hour%2,Vector2(205,146))
			conversation([Vector2(298,158),Vector2(339,310),Vector2(523,158)][hour%3])
			if hour<9 or hour>=15: play_ball_game(Vector2(393,346),Vector2(441,346))
		"apartment_map":
			if hour%3!=0: sitter(hour%2,Vector2(477,144))
			conversation([Vector2(512,157),Vector2(188,155),Vector2(359,258)][hour%3])
			if hour<10 or hour>=14: play_ball_game(Vector2(351,347),Vector2(393,347))
		"court":
			if not Townsfolk.court_open(hour): return
			sitter(hour%2,Vector2(67,233))
			sitter(1-hour%2,Vector2(620,233))
			conversation(Vector2(555 if hour%2 else 237,339))
			if hour%2: play_ball_game(Vector2(269,342),Vector2(308,342))

func walker(kind: int, route: Array[Vector2]) -> void:
	for i in range(1,route.size()):
		var count := maxi(1,ceili(route[i-1].distance_to(route[i])/3.0))
		for step in range(count+1):
			var point := route[i-1].lerp(route[i],float(step)/count)
			if not world.free_at(point/Vector2(6.88,3.84)):
				push_warning("Skipped blocked ambient route in %s at %s" % [world.kind,point])
				return
	var walker_state := Walker.new()
	var sizes := [Vector2(29,34),Vector2(29,34),Vector2(29,20),Vector2(20,15)]
	var dimensions: Vector2 = sizes[kind]
	var start := route[0]
	if kind < 2:
		var look := HumanWalk.Look.PEDESTRIAN if kind == 0 else HumanWalk.Look.COMMUTER
		walker_state.sprite = HumanWalk.new(look,world.adult_height())
		add_child(walker_state.sprite)
		walker_state.speed = HumanWalk.SPEED
	else:
		walker_state.sprite=Sprite2D.new()
		add_child(walker_state.sprite)
		walker_state.sprite.scale=Vector2.ONE*(.6 if kind==2 else .48)
		walker_state.speed = rng.randf_range(17.0,25.0)
		if not world.is_indoor() and world.kind!="title":
			# The end of the checked path is the dry side of a low scrap-tin lean-to.
			var roof=Node2D.new()
			walker_state.cover=roof
			add_child(roof)
			roof.position=route[0]
			roof.z_index=int(route[0].y)+1
			roof.draw.connect(draw_cover.bind(roof))
			roof.hide()
		for frame in range(4):
			walker_state.frames.append(HumanWalk.resident_cell(34+kind,1+frame*2))
			walker_state.offsets.append(-39.0)
	walker_state.sprite.name = "AmbientWalker"
	walker_state.shadow = OvalShadow.new(dimensions.x*0.25,2.5)
	add_child(walker_state.shadow)
	walker_state.route = route
	walker_state.sprite.position = start.lerp(route[1],rng.randf_range(0.1,0.65))
	if rng.randf() < 0.5:
		walker_state.target = 0
		walker_state.direction = -1
	update_walker(walker_state,0.0)
	walkers.append(walker_state)

class OvalShadow extends Polygon2D:
	func _init(radius: float, height: float) -> void:
		var points := PackedVector2Array()
		for i in range(12):
			points.append(Vector2(cos(i*TAU/12.0)*radius,sin(i*TAU/12.0)*height))
		polygon = points
		color = Color(0.07,0.10,0.08,0.38)

func draw_cover(roof):
	for x in [-16,14]:roof.draw_rect(Rect2(x,-17,3,18),Color("#543529"))
	roof.draw_rect(Rect2(-19,-22,38,9),Color("#252435"))
	for i in 9:
		roof.draw_rect(Rect2(-18+i*4,-21,4,7),Color("#596770"))
		roof.draw_rect(Rect2(-18+i*4,-21,2,6),Color("#8d9892"))
	roof.draw_rect(Rect2(-18,-14,36,1),Color("#b78a57"))

func update_walker(w: Walker, delta: float) -> void:
	if is_instance_valid(w.cover):
		w.cover.visible=world.downpour
		if world.downpour and not w.hiding:
			w.hiding=true
			w.rest=0
			if w.direction>0:w.target=maxi(0,w.target-1)
			w.direction=-1
		if not world.downpour and w.hiding:
			w.hiding=false
			w.direction=1
			w.target=mini(w.target+1,w.route.size()-1)
		if w.hiding:delta*=2.1
	if w.rest > 0.0:
		w.rest -= delta
		return
	var target := w.route[w.target]
	var before := w.sprite.position
	var after := before.move_toward(target,w.speed*delta)
	if not world.free_at(after/Vector2(6.88,3.84)):
		w.rest=.45
		return
	w.sprite.position = after
	w.sprite.z_index = int(after.y)
	w.shadow.position = after
	w.shadow.z_index = w.sprite.z_index-1
	if after.is_equal_approx(target) and not (w.hiding and w.target==0):
		if w.target == w.route.size()-1 or w.target == 0:
			w.direction = -w.direction
			w.rest = rng.randf_range(0.8,2.8)
		w.target += w.direction
	if w.sprite is HumanWalk:
		var person := w.sprite as HumanWalk
		if w.rest > 0.0 or delta == 0.0: person.face(target-before)
		else: person.walk(after-before)
		return
	if absf(target.x-before.x) > 0.2: w.sprite.flip_h = target.x < before.x
	w.distance += before.distance_to(after)
	var frame := 1 if w.rest > 0.0 else int(w.distance/2.8)%4
	w.sprite.texture = w.frames[frame]
	w.sprite.offset.y = w.offsets[frame]

func sitter(id: int, point: Vector2) -> void:
	idle(id,point,0.45,world.adult_height())

func conversation(point: Vector2) -> void:
	for i in 2:
		if not world.free_at((point+Vector2(i*17,i))/Vector2(6.88,3.84)):return
	for i in range(2):
		var profile := (first_speaker+i)%Townsfolk.NEIGHBORS.size()
		var speaker := HumanWalk.new(Townsfolk.NEIGHBORS[profile][1],world.adult_height())
		Townsfolk.dress(speaker,profile)
		speaker.face(Vector2.RIGHT if i==0 else Vector2.LEFT)
		var resident := Idle.new()
		resident.home = point+Vector2(17*i,i)
		if world.asphalt_line and absf(point.y-world.street_y(point.x))<35:
			resident.home = world.sidewalk(resident.home.x,-1 if point.y<world.street_y(point.x) else 1)
		resident.sprite = speaker
		speaker.position = resident.home
		speaker.z_index = int(resident.home.y)
		resident.phase = i*PI
		idles.append(resident)
		add_child(speaker)

func idle(id: int, point: Vector2, movement: float, height := 0.0) -> void:
	var resident := Idle.new()
	var guest=HumanWalk.new(HumanWalk.Look.PEDESTRIAN+id,height)
	guest.position=point
	guest.name="AmbientNeighbor"
	add_child(guest)
	guest.sit(1.,1 if id==0 else -1,true)
	resident.sprite=guest
	resident.sprite.z_index = int(point.y)+1
	resident.home = point
	resident.phase = rng.randf_range(0.0,TAU)
	resident.movement = movement
	idles.append(resident)

func seed_wind() -> void:
	for i in range(WIND_LEAF_COUNT):
		var leaf := Leaf.new()
		leaf.sprite = Polygon2D.new()
		leaf.sprite.name = "WindLeaf"
		leaf.sprite.polygon = PackedVector2Array([Vector2(-2.5,0),Vector2(-0.6,-1.0),Vector2(2.2,-0.7),Vector2(1.1,0.8),Vector2(-1.4,1.0)])
		leaf.sprite.color = [Color("#939558"),Color("#a6a96c"),Color("#78844f"),Color("#b5a06b")][i%4]
		leaf.sprite.scale = Vector2.ONE*rng.randf_range(0.65,1.18)
		leaf.center = Vector2(rng.randf_range(0,688),rng.randf_range(65,365))
		leaf.phase = rng.randf_range(0.0,TAU)
		leaf.speed = rng.randf_range(12.0,28.0)
		add_child(leaf.sprite)
		leaves.append(leaf)

func seed_birds() -> void:
	for i in range(4): bird_frames.append(world.atlas(SOCIAL,i+4))
	for i in range(3):
		var bird: Sprite2D = world.object(SOCIAL,4,Vector2.ZERO,Vector2(14,13))
		bird.name = "NightBird"
		bird.reparent(self,false)
		bird.z_index = 418
		bird.hide()
		birds.append(bird)

func play_ball_game(left: Vector2, right: Vector2) -> void:
	var direction := right-left
	for i in range(13):
		if not world.free_at((left+direction*float(i)/12.0)/Vector2(6.88,3.84)):
			push_warning("Skipped blocked play area in "+world.kind)
			return
	play_spots = [left,right]
	child_frames.clear()
	child_offsets.clear()
	for id in range(8):
		child_frames.append(HumanWalk.resident_cell(30+int(id>=4),1+(id%4)*2))
		child_offsets.append(-39.0)
	for i in range(2):
		var child:=Sprite2D.new()
		child.scale=Vector2.ONE*.49
		child.flip_h=i==1
		child.name = "ChildAtPlay"
		add_child(child)
		children_playing.append(child)
	play_ball = PlayBall.new()
	play_ball.name = "StreetBall"
	add_child(play_ball)

func update_ball_game() -> void:
	var turn := fposmod(clock,4.0)
	var kicker := int(turn/2.0)
	var time := fposmod(turn,2.0)
	var travel := smoothstep(0.36,1.65,time)
	var start := play_spots[kicker]+Vector2(7 if kicker == 0 else -7,-1)
	var goal := play_spots[1-kicker]+Vector2(-7 if kicker == 0 else 7,-1)
	var ground := start.lerp(goal,travel)
	play_ball.position = ground+Vector2(0,-sin(travel*PI)*6.0)
	play_ball.z_index = int(ground.y)+2
	for i in range(children_playing.size()):
		var stance := 0
		var shift := 0.0
		if i == kicker:
			if time >= 0.22 and time < 0.39:
				stance = 1
				shift = 1.1
			elif time >= 0.39 and time < 0.65:
				stance = 2
				shift = 2.1
			elif time >= 0.65 and time < 0.99: stance = 3
		elif time > 1.24 and time < 1.70:
			stance = 1
			shift = 1.0
		var child := children_playing[i]
		var frame := i*4+stance
		child.texture = child_frames[frame]
		child.offset.y = child_offsets[frame]
		child.position = play_spots[i]+Vector2(shift if i == 0 else -shift,0)

func _process(delta: float) -> void:
	clock += delta
	for w in walkers: update_walker(w,delta)
	for resident in idles:
		var gesture := sin(clock*1.75+resident.phase)
		resident.sprite.position = resident.home+Vector2(gesture*0.35,-absf(gesture)*0.45)*resident.movement
		resident.sprite.rotation = gesture*0.025*resident.movement
	for i in range(swaying.size()):
		swaying[i].rotation = (sin(clock*1.4+i*0.6)*0.012+sin(clock*0.54)*0.007)*world.gust_strength
	var gust := (0.72+0.42*sin(clock*0.6))*float(world.gust_strength)
	for leaf in leaves:
		leaf.center.x += delta*leaf.speed*gust
		if leaf.center.x > 708.0:
			leaf.center.x = -20.0
			leaf.center.y = rng.randf_range(60,372)
		var wave := clock*2.1+leaf.phase
		leaf.sprite.position = leaf.center+Vector2(0,sin(wave)*8.0)
		leaf.sprite.rotation = wave*0.74
		leaf.sprite.z_index = int(leaf.sprite.position.y)+14
		leaf.sprite.modulate.a = 0.58+sin(wave*0.7)*0.25
	if not birds.is_empty(): update_birds(delta)
	if is_instance_valid(play_ball): update_ball_game()

func update_birds(delta: float) -> void:
	if clock < next_flight: return
	flight_time += delta
	for i in range(birds.size()):
		var bird := birds[i]
		bird.position = Vector2(-30+flight_time*98-i*26,flight_height+sin(flight_time*1.6+i)*14+i*11)
		bird.texture = bird_frames[(int(flight_time*10.0)+i)%4]
		bird.show()
	if flight_time > 8.3:
		for bird in birds: bird.hide()
		flight_time = 0.0
		flight_height = rng.randf_range(62.0,138.0)
		next_flight = clock+rng.randf_range(11.0,20.0)
