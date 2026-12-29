extends Node2D
## The two trails loop back to the street the player came from.
const Haunting = preload("res://scripts/pagparamdam.gd")
var haunting:Haunting
const Himay=preload("res://scripts/himay.gd")
const Light = preload("res://scripts/balete_light.gdshader")
const TrailLight = preload("res://scripts/landas.gdshader")
# Locations on the upstairs back wall, measured in the same 688 x 384 space as feet.
const DOORS = {
	"eresa_suite":Vector2(109,148), "eresa_nursery":Vector2(234,148),
	"eresa_library":Vector2(454,148), "eresa_chapel":Vector2(582,148)
}
# Fixture footprints, approach points and the minimap share room coordinates.
const ROOM_FLOOR := Rect2(63,132,562,210)
const ROOM_EXIT := Rect2(321,342,46,26)
const ROOMS = {
	"eresa_suite":{
		"fixtures":[Rect2(151,100,82,107),Rect2(104,146,32,29),Rect2(371,78,51,69),Rect2(484,99,74,79),Rect2(505,170,26,31)],
		"clues":{"pillow":Vector2(244,155),"vanity":Vector2(546,189)},
		"echoes":[Vector2(365,198),Vector2(534,180),Vector2(137,284)]},
	"eresa_nursery":{
		"fixtures":[Rect2(88,92,48,79),Rect2(459,118,64,18),Rect2(557,120,35,32)],
		"clues":{"cradle":Vector2(180,145),"horse":Vector2(490,138)},
		"echoes":[Vector2(310,197),Vector2(196,180),Vector2(480,216)]},
	"eresa_library":{
		"fixtures":[Rect2(119,128,117,55),Rect2(181,170,27,28),Rect2(484,150,53,27),Rect2(395,116,29,38)],
		"clues":{"ledger":Vector2(155,190),"globe":Vector2(516,185)},
		"echoes":[Vector2(408,208),Vector2(186,184),Vector2(551,227)]},
	"eresa_chapel":{
		"fixtures":[Rect2(47,126,38,105),Rect2(603,126,39,105),Rect2(266,115,156,55)],
		"clues":{"altar":Vector2(345,174),"pew":Vector2(145,218)},
		"echoes":[Vector2(343,183),Vector2(115,219),Vector2(552,217)]}
}
const IDS = ["uwakan", "eresa", "eresa_hall", "eresa_landing", "eresa_suite", "eresa_nursery", "eresa_library", "eresa_chapel"]
const NAMES = {
	"uwakan":["Gubat ng mga Uwak", "Crow Woods"],
	"eresa":["Hasyenda Eresa", "Eresa Estate"],
	"eresa_hall":["Mansiyon ng Eresa", "Eresa Manor"],
	"eresa_landing":["Pasilyo sa Ikalawang Palapag", "Second Floor Corridor"],
	"eresa_suite":["Silid-tulugan", "Main Bedroom"],
	"eresa_nursery":["Kuwarto ng Bata", "Nursery"],
	"eresa_library":["Aklatan ng Eresa", "Eresa Library"],
	"eresa_chapel":["Kapilya ng Pamilya", "Family Chapel"]
}
const SIZE := Vector2(688,384)
const GATES = {
	"apartment_map":[220,339], "hub":[223,341],
	"uwakan":[416,341], "eresa":[521,344], "eresa_hall":[-100,344]
}
const SPAWN = {"uwakan":Vector2(377,180), "eresa":Vector2(343,245), "eresa_hall":Vector2(344,290)}
const COURT = [Vector2(316,205),Vector2(373,205),Vector2(372,269),Vector2(316,269)]
const EAST_TRAIL = 450
static func gate_at(key:String, x:float, north:bool) -> int:
	if north and key in ["hub","apartment_map"] and absf(x-EAST_TRAIL)<=23:return EAST_TRAIL
	var gate:int=GATES[key][0 if north else 1]
	return gate if absf(x-gate)<=25 else -1
const CLUES = {
	"cellar":["Buksan ang lagusan","Open the cellar hatch"],
	"bed":["Magtago sa ilalim ng kama","Hide under the bed"],
	"wardrobe":["Magtago sa aparador","Hide in the wardrobe"],
	"unhide":["Lumabas sa taguan","Leave hiding"],
	"barred":["Hintaying bumukas ang pinto","Wait for the door to unlock"],
	"bell":["Suriin ang kampana","Examine the bell","May tali pa ang kampana. Nakabaon sa lupa ang dulo nito. May humila mula sa ilalim.","The bell rope runs into the earth. Something pulled it from below."],
	"book":["Basahin ang talaan","Read the register","Huling tala ng katiwala. “Inilibing namin silang pito. Pagbalik sa bahay, walo ang nakahain.”","The caretaker’s last entry. “We buried seven. When we came home, the table was set for eight.”"],
	"hut":["Silipin ang kubo","Peer inside the hut","May pitong pares ng putikang sapatos. May bakas ng mga paang papunta sa mansiyon.","Seven pairs of muddy shoes. Bare footprints lead to the manor."],
	"manor":["Pumasok sa mansiyon","Enter the manor"],
	"piano":["Pakinggan ang piyano","Listen to the piano","Pito ang tinugtog mong nota. May sumagot ng ikawalo sa itaas.","You play seven notes. An eighth sounds upstairs."],
	"glass":["Suriin ang salamin","Examine the mirror","Pitong tao ang nasa likod mo sa salamin. Ikaw lang ang walang repleksiyon.","Seven people stand behind you in the glass. Only your own reflection is missing."],
	"clock":["Suriin ang orasan","Inspect the clock","Alas-otso. May walong pangalan sa likod ng orasan. Basa pa ang tinta sa huli.","Eight o’clock. Eight names are carved into the clock. The last is still wet with ink."],
	"stairs":["Umakyat sa ikalawang palapag","Go up to the second floor"],
	"downstairs":["Bumaba sa bulwagan","Go down to the entrance hall"],
	"corridor":["Bumalik sa pasilyo","Return to the corridor"],
	"eresa_suite":["Pumasok sa silid-tulugan","Enter the main bedroom"],
	"eresa_nursery":["Pumasok sa kuwarto ng bata","Enter the nursery"],
	"eresa_library":["Pumasok sa aklatan","Enter the library"],
	"eresa_chapel":["Pumasok sa kapilya","Enter the chapel"],
	"pillow":["Silipin ang ilalim ng unan","Look under the pillow","May punit na liham. “Isabel, kung may kumatok nang walong beses, huwag mong bubuksan. Nasa loob na tayong lahat.”","A torn letter reads, “Isabel, if you hear eight knocks, keep the door shut. We’re all inside already.”"],
	"vanity":["Punasan ang salamin","Wipe the mirror","May sumulat sa hamog mula sa kabilang panig. “Kulang pa ang bilang mo.”","Someone writes in the mist from the other side. “You missed one.”"],
	"cradle":["Suriin ang duyan","Examine the cradle","May bughaw na laso sa ilalim ng kutson. Nakaburda ang pangalang Luz. Mainit pa ang unan.","A blue ribbon under the mattress is embroidered with the name Luz. The pillow is still warm."],
	"horse":["Suriin ang kabayong kahoy","Inspect the rocking horse","Pitong guhit ang nakaukit sa kahoy. Habang nakatingin ka, may kumayod ng ikawalo.","Seven tally marks are cut into the wood. As you watch, something scratches an eighth."],
	"ledger":["Basahin ang talaan","Read the ledger","Pitong pangalan ang nakatala sa araw ng libing. Sa gilid, sulat ni Isabel. “Buhay si Luz nang isara nila ang kapilya.”","Seven names are listed on the day of the funeral. Isabel wrote in the margin, “Luz was alive when they sealed the chapel.”"],
	"globe":["Paikutin ang globo","Turn the globe","May susi sa loob na kumakalansing. Sa bawat ikot, may katok na sumasagot mula sa kapilya.","A key rattles inside. Each turn draws an answering knock from the chapel."],
	"altar":["Suriin ang altar","Inspect the altar","May bughaw na laso sa likod ng altar. Mula sa ilalim ng sahig, may bumulong. “Inay, puwede na ba akong lumabas?”","A blue ribbon lies behind the altar. A whisper rises from beneath the floor. “Mama, can I come out now?”"],
	"pew":["Suriin ang upuan","Inspect the pew","May maliliit na bakas ng paa sa alikabok. Papunta sa altar ang mga ito. Walang pabalik.","Small footprints cross the dust toward the altar. None lead back."],
	"outside":["Lumabas sa bakuran","Return to the grounds"]
}
# A separate pixel sprite keeps the silhouettes readable against the bark.
const CROW = [
	".......................",
	".......................",
	".......................",
	".......................",
	".......................",
	"..............hhhh.....",
	".............hbbbbk....",
	"............hbbkkkkk...",
	"..........hhbbkkkkkbb..",
	"........hhbbkkkkkkk..bk",
	"......hhbbbbbkkkkk.....",
	".....hbbbbbkkkkkkk.....",
	"....hbbbbkkkkkbbkk.....",
	"...hbbkkkkkkkkkkk......",
	"..bbkkkk..kkkkkk.......",
	".bkkkk....k...k........",
	"kkkk......k...k........",
	"kk.......kk..kk........",
	"........kkk..kkk......."
]
const WING = [
	"k..............",
	"bkk..k.........",
	".bbkkbk........",
	"..bkbkkk.......",
	"..bbkkbkk......",
	"...bkkkbbk.....",
	"...hbbkkbbk....",
	"....hbbkkbbk...",
	".....hbbkkbbk..",
	"......hbbbbbbk.",
	".......hbbbbkkk",
	"........hkkkkkk"
]
var crow_frames:Array[Texture2D] = []

func crow_frame(raised:bool) -> Texture2D:
	var pic:=Image.create(23,19,false,Image.FORMAT_RGBA8)
	var ink={"k":Color("050914"),"b":Color("23344e"),"h":Color("92b4c6")}
	for y in 19:
		for x in 23:
			var mark:String=CROW[y][x]
			if raised and y<WING.size() and x<15 and WING[y][x]!=".":mark=WING[y][x]
			if ink.has(mark):pic.set_pixel(x,y,ink[mark])
	return ImageTexture.create_from_image(pic)

# Each pair is a real nearby landing spot, not a random screen coordinate.
const FLIGHTS={
	"uwakan":[[Vector2(285,285),Vector2(143,213)],[Vector2(361,225),Vector2(486,229)]],
	"eresa":[[Vector2(302,238),Vector2(156,238)],[Vector2(386,238),Vector2(523,238)]]
}
var flight_time:=[0.,0.]
var away:=[false,false]
var rest:=[0.,0.]
const AIR_TIME=1.23
func fly_nearby(dt:float,feet:Vector2):
	for j in 2:
		var home:Vector2=FLIGHTS[area][j][0]
		var distance:=feet.distance_to(home+Vector2.DOWN*(23 if area=="uwakan" else 44))
		if flight_time[j]>0:
			flight_time[j]=maxf(0,flight_time[j]-dt)
			if flight_time[j]==0:rest[j]=3.5+j*.36
		elif rest[j]>0:
			rest[j]-=dt
		elif (not away[j] and distance<(59-j*9)) or (away[j] and distance>111.):
			away[j]=not away[j]
			flight_time[j]=AIR_TIME

# The flight silhouette is cached with the sitting poses. Feet tuck back,
# the far wing leads the near wing and the primary feathers spread.
func flying_frame(lift:int) -> Texture2D:
	var pic:=Image.create(36,36,false,Image.FORMAT_RGBA8)
	var dark:=Color("040913")
	var edge:=Color("7894ab")
	var blue:=Color("243950")
	for layer in 2:
		if layer==1:
			for x in range(2,34):
				var y:=20-roundi(x*.14)
				var h:=1 if x<12 or x>29 else (3 if x>=25 else 4)
				pic.fill_rect(Rect2i(x,y-h,1,h*2+1),dark)
				pic.set_pixel(x,y-h,edge if x>24 else blue)
			pic.set_pixel(28,15,Color("f9a956"))
		for j in range(15):
			var t:=j/14.
			var x:=20-j+layer*2
			var y:=18+roundi(lift*t-(4. if layer==0 else 1.)*sin(t*PI))-2+layer*2
			var half:=roundi((1.-t)*4)+1
			for k in range(-half,half+1):
				var u:=x+k+(4 if layer==0 else 0)
				var v:=clampi(y,1,34)
				pic.fill_rect(Rect2i(u,v-1,1,3),dark if layer else blue)
				if k==half:pic.set_pixel(u,v-1,edge)
				if j>9 and j%2==0:pic.fill_rect(Rect2i(u-3,v,3,1),dark)
	return ImageTexture.create_from_image(pic)

func perch(p:Vector2,mirror:int,scale_bird:float,offset:float):
	var t:=fposmod(elapsed+offset,8.3)
	draw_set_transform(p,0,Vector2(mirror*scale_bird,scale_bird))
	var pose:=1 if t<.53 and sin(t*18)>0 else 0
	draw_texture_rect(crow_frames[pose],Rect2(-12,-18,23,19),false)
	if t<8.06:draw_rect(Rect2(4,-11,2,1),Color("f3a260"))
	draw_set_transform(Vector2.ZERO)

func draw_flock():
	for i in perches.size():
		perch(perches[i],-1 if i%2 else 1,1.,i*3.7)
	for j in 2:
		var pair:Array=FLIGHTS[area][j]
		var a:Vector2=pair[0 if away[j] else 1]
		var z:Vector2=pair[1 if away[j] else 0]
		if flight_time[j]<=0.:
			perch(z,1 if j==0 else -1,1.08,3.45+j*2.15)
			continue
		var t:=1.-float(flight_time[j])/AIR_TIME
		var arc:=sin(t*PI)
		var p:=a.lerp(z,smoothstep(0.,1.,t))
		p.y-=7.+arc*(53.+19.*j)+2.*sin(t*TAU*5.)
		draw_set_transform(p.round(),0,Vector2(signf(z.x-a.x),1.))
		var pose:int=[0,1,2,3,2,1][(int(t*33.)+2*j)%6]
		draw_texture(crow_frames[2+pose],Vector2(-18,-18))
		draw_set_transform(Vector2.ZERO)

var estate
var draft
var watch
var apparition=""
var dissolve=0.
var area:String
var scenery:Sprite2D
var light:ShaderMaterial
var tracks:Array = []
var perches:Array = []
var points:Dictionary = {}
var echoes:Array
var spirit:Himay
var release_strength:=1.
var phase := 0.0
var elapsed := 0.0
var cooldown := 1.8
var fading := false
var index := -1

func path(width:float, nodes:Array):
	tracks.append([width*width,PackedVector2Array(nodes)])

func in_manor() -> bool:
	return area.begins_with("eresa_")

func passage(id:String) -> bool:
	return id in DOORS or id in ["stairs","downstairs","corridor","outside","manor"]

func setup(world, key:String):
	area = key
	scenery = Sprite2D.new()
	scenery.centered = false
	light = ShaderMaterial.new()
	light.shader = Light if in_manor() else TrailLight
	scenery.texture = load("res://assets/isidro/"+key+".png")
	if in_manor():
		scenery.region_enabled=true
		scenery.region_rect=Rect2(Vector2.ZERO,SIZE)
	else:scenery.scale = SIZE/scenery.texture.get_size()
	scenery.z_index = -30
	if in_manor():light.set_shader_parameter("room",IDS.find(key)-2)
	else:light.set_shader_parameter("estate",key=="eresa")
	scenery.material = light
	add_child(scenery)
	match key:
		"uwakan":
			path(28,[Vector2(344,384),Vector2(330,310),Vector2(341,265),Vector2(368,228),Vector2(378,177),Vector2(390,120),Vector2(410,60),Vector2(416,0)])
			path(15,[Vector2(368,227),Vector2(280,207),Vector2(222,203),Vector2(182,193),Vector2(182,186)])
			path(16,[Vector2(375,231),Vector2(450,206),Vector2(510,163),Vector2(548,154),Vector2(548,148)])
			points = {"bell":Vector2(182,188),"book":Vector2(548,148)}
			perches = [Vector2(73,87),Vector2(293,96),Vector2(495,44),Vector2(643,131),Vector2(96,212),Vector2(204,281),Vector2(478,257),Vector2(570,184)]
			echoes = [Vector2(345,264),Vector2(227,202),Vector2(499,171),Vector2(391,116),Vector2(547,154),Vector2(182,193)]
		"eresa":
			path(24,[Vector2(344,384),Vector2(344,206)])
			path(15,[Vector2(335,266),Vector2(242,238),Vector2(151,213),Vector2(106,161)])
			path(16,[Vector2(350,260),Vector2(476,226),Vector2(535,180),Vector2(520,129),Vector2(521,0)])
			var link=Node2D.new()
			link.z_index=-29
			link.draw.connect(draw_link.bind(link))
			add_child(link)
			points = {"hut":Vector2(106,160),"manor":Vector2(344,209)}
			perches = [Vector2(31,65),Vector2(188,48),Vector2(597,70),Vector2(658,86),Vector2(143,198),Vector2(30,197),Vector2(597,216)]
			echoes = [Vector2(125,184),Vector2(344,211),Vector2(344,284),Vector2(232,236),Vector2(508,201)]
		"eresa_hall":
			points = {"outside":Vector2(344,362),"piano":Vector2(164,161),"glass":Vector2(480,159),"clock":Vector2(559,149),"stairs":Vector2(344,105)}
			echoes = [Vector2(344,225),Vector2(462,157),Vector2(190,166),Vector2(344,127),Vector2(532,265)]
		"eresa_landing":
			points = DOORS.duplicate()
			points.downstairs = Vector2(344,348)
			echoes = [Vector2(307,199),Vector2(109,166),Vector2(582,169),Vector2(433,234)]
		_:
			points = ROOMS[key].clues.duplicate()
			points.corridor = Vector2(344,353)
			echoes = ROOMS[key].echoes
	if in_manor():
		manor_fittings()
		watch=preload("res://scripts/eresa_watch.gd").new()
		add_child(watch)
		watch.install(self)
		draft=preload("res://scripts/eresa_draft.gd").new()
		draft.room=IDS.find(key)-2
		draft.z_index=-5
		add_child(draft)
		haunting=Haunting.new()
		add_child(haunting)
		haunting.setup(key,scenery.texture,light)
	if not perches.is_empty():
		crow_frames.assign([crow_frame(false),crow_frame(true)])
		for lift in [-14,-8,0,12]:crow_frames.append(flying_frame(lift))
	world.exits.exit = Vector2(344 if in_manor() else GATES[key][1],364)
	spirit=Himay.new()
	spirit.hide()
	add_child(spirit)
	z_index = 1

# Occluding furniture is sampled at its actual position in each room.
# Each footprint defines collision, minimap location and the sprite's sorting row.
const FURNITURE = {
	"eresa_hall":[Rect2(114,228,116,27),Rect2(65,231,34,24),Rect2(459,228,116,27),Rect2(587,231,34,24),Rect2(146,165,27,18),Rect2(467,269,46,27)],
	"eresa_landing":[Rect2(76,249,37,26),Rect2(574,249,38,26)],
	"eresa_suite":[Rect2(435,264,117,25),Rect2(118,273,45,32)],
	"eresa_nursery":[Rect2(86,148,52,23),Rect2(128,217,111,26)],
	"eresa_library":[Rect2(119,150,117,33),Rect2(493,270,44,36)],
	"eresa_chapel":[Rect2(111,182,126,26),Rect2(449,182,126,26),Rect2(111,240,126,26),Rect2(487,251,44,31),Rect2(111,298,126,26),Rect2(449,298,126,26)]
}
var interior_feet:Array[Rect2]=[]
func manor_fittings():
	for foot:Rect2 in FURNITURE[area]:
		interior_feet.append(foot)
		get_parent().solids.append(foot)
	var rows:Array=FURNITURE[area]
	for rect:Rect2 in rows:
		var layer:=Sprite2D.new()
		var bottom:=roundi(rect.end.y)
		var tall:=78 if rect.size.y>40 else 60
		layer.texture=scenery.texture
		layer.centered=false
		layer.position=Vector2(rect.position.x-2,bottom-tall)
		layer.region_enabled=true
		layer.region_rect=Rect2(layer.position,Vector2(rect.size.x+4,tall+1))
		layer.material=light
		layer.z_index=bottom-1
		get_parent().add_child(layer)

# Extend the estate's broken stone lane up to the north boundary.
func draw_link(link:Node2D):
	var rng=RandomNumberGenerator.new()
	rng.seed=234
	for i in 45:
		var y=i*4
		var x=roundi(521+maxf(0,y-129)*.28)
		for j in range(-5,6):
			var alpha=clampf((180.-y)/19.,0.,1.)*(1.-pow(absf(j/5.3),3.))
			var p=Vector2(x+4*j+rng.randi_range(-1,1),y)
			link.draw_rect(Rect2(p,Vector2(5,5)),Color("31333a").lightened(rng.randf_range(.0,.063))*Color(1,1,1,alpha))
			if rng.randf()<.35:link.draw_rect(Rect2(p,Vector2(2,1)),Color(.51,.5,.42,.38*alpha))

# Follow the center trail through bends without swallowing deliberate left/right turns.
func follow_bend(feet:Vector2,dy:float)->Vector2:
	var straight:=feet+Vector2(0,dy)
	if area!="uwakan":return straight
	var nodes:PackedVector2Array=tracks[0][1]
	for i in range(1,nodes.size()):
		var a:=nodes[i-1]
		var b:=nodes[i]
		if straight.y>b.y and straight.y<=a.y:
			var dx:=lerpf(a.x,b.x,inverse_lerp(a.y,b.y,straight.y))-feet.x
			if absf(dx)>12. and absf(dx)<36.:
				var step:=Vector2(clampf(dx,-absf(dy)*.85,absf(dy)*.85),dy).limit_length(absf(dy))
				if walkable(feet+step):return feet+step
			break
	return straight

func trail_step(feet:Vector2,dy:float)->Vector2:
	if in_manor() or dy==0.:return feet
	for side in [-1,1]:
		for rise in [1.,.6,.3]:
			var delta=Vector2(absf(dy)*side,dy*rise).limit_length(absf(dy))
			if walkable(feet+delta) and walkable(feet+delta*.5):return feet+delta
	return feet

func walkable(p:Vector2) -> bool:
	for rect in interior_feet:
		if rect.has_point(p):return false
	if p.y < 30 or p.y >= 368: return false
	if area=="eresa_landing":
		if p.y>292: return absf(p.x-344)<53
		return p.y>=147 and p.x>44 and p.x<644
	if area in ROOMS:
		if ROOM_EXIT.has_point(p):return true
		if not ROOM_FLOOR.has_point(p):return false
		for fixture:Rect2 in ROOMS[area].fixtures:
			if fixture.has_point(p):return false
		return true
	if area=="eresa_hall":
		if p.y>304: return absf(p.x-344)<39
		if p.y<146 and absf(p.x-344)<39:return p.y>102
		if p.y<146:return p.y>=142 and p.x>=434 and p.x<=560
		return p.x>58 and p.x<630 and not Rect2(109,95,101,62).has_point(p) and not Rect2(455,118,50,37).has_point(p)
	if area=="uwakan" and ((p.x<265 and p.y<182) or (p.x>479 and p.y<144)):return false
	if area=="eresa":
		if p.x<160 and p.y<152:return false
		if Rect2(181,0,322,193).has_point(p):return false
		if p.y>=272 and (p.x<306 or p.x>383):return false
		if Geometry2D.is_point_in_polygon(p,COURT):return true
	for track in tracks:
		var line:PackedVector2Array = track[1]
		for i in range(1,line.size()):
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[i-1],line[i])) <= track[0]: return true
	return false

func action_at(p:Vector2) -> String:
	if watch and estate and estate.open():
		if watch.hiding!="":return "unhide"
		if area=="eresa_hall" and estate.x.n>=6 and p.distance_to(Vector2(290,150))<26:return "cellar"
		if area=="eresa_suite":
			if p.distance_to(Vector2(394,151))<29:return "wardrobe"
			if p.distance_to(Vector2(187,213))<23:return "bed"
		if watch.locked>0. and p.distance_to(Vector2(344,350))<34:return "barred"
	if area=="eresa_hall" and p.y<134 and absf(p.x-344)<39:return "stairs"
	if area=="eresa_landing" and p.y>302 and absf(p.x-344)<53:return "downstairs"
	if area in ROOMS and p.y>326 and absf(p.x-344)<36:return "corridor"
	var best := 32.0
	var result := ""
	for id in points:
		var distance := p.distance_to(points[id])
		if distance<best:
			best = distance
			result = id
	return result

# Share landing positions between E and walking through a threshold.
func cross_floor(g, at:Vector2, dy:float) -> bool:
	# Change floors before the character's head passes behind the HUD.
	if area=="eresa_hall" and dy<0 and at.y<=106 and absf(at.x-344)<39:
		interact(g,"stairs")
		return true
	if watch and watch.locked>0.:return false
	if dy<=0 or at.y<368 or not walkable(Vector2(at.x,367)):return false
	interact(g,"outside" if area=="eresa_hall" else ("downstairs" if area=="eresa_landing" else "corridor"))
	return true

func interact(g, id:String):
	if watch and estate and estate.open():
		if id=="cellar":
			estate.walk(5,true)
			return
		if id in ["wardrobe","bed","unhide"]:
			watch.hide_at(id)
			return
		if (id in ["corridor","barred"] and watch.locked>0.) or watch.hiding!="":return
	if not points.has(id):return
	if id in DOORS:
		g.facing=3
		g.district.arrive(id,Vector2(344,304))
		return
	match id:
		"stairs":
			g.facing=3
			g.district.arrive("eresa_landing",Vector2(344,280))
			g.gesture.stairs(true)
		"downstairs":
			g.facing=0
			g.district.arrive("eresa_hall",Vector2(344,141))
			g.gesture.stairs(false)
		"corridor":
			g.facing=0
			g.district.arrive("eresa_landing",DOORS[area]+Vector2(0,39))
		"manor": g.district.arrive("eresa_hall",Vector2(344,319))
		"outside": g.district.arrive("eresa",Vector2(344,226))
		_:
			if id in CLUES:
				if g.vigil.estate.inspect(self,id):return
				var line:Array = CLUES[id]
				if id in ["hut","bell","book"] and area in ["uwakan","eresa"]:
					var v=g.mission.card(g.district.label(area),746)
					var room=TextureRect.new()
					room.texture=preload("res://assets/isidro/ruin.png")
					room.custom_minimum_size.y=362
					room.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
					room.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					v.add_child(room)
					g.text(v,g.life.t(line[2],line[3]),18)
					g.button(v,g.life.t("Bumalik","Back"),g.close_modal,true)
				else:g.info(g.district.label(area),g.life.t(line[2],line[3]),g.close_modal)

func follow(feet:Vector2, facing:int):
	var dir:Vector2 = [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][facing]
	if watch:watch.facing=dir
	var height:float = get_parent().adult_height()
	var origin := feet+Vector2(0,-height*0.43)+dir*height*0.22
	if estate and estate.open():
		var low_power=estate.g.life.state.battery==0
		var nearby=spirit and spirit.visible and spirit.position.distance_to(feet)<86.
		if low_power or (nearby and estate.v.prefs.flash and not estate.v.prefs.low and fposmod(elapsed,3.6)<.14):
			dir=Vector2.ZERO
	light.set_shader_parameter("lamp",Vector4(origin.x,origin.y,dir.x,dir.y))
	if haunting:
		var t:=global_transform
		light.set_shader_parameter("room_bounds",Vector4(t.origin.x,t.origin.y,t.x.x,t.y.y))

func world_height()->float:
	return get_parent().adult_height()

func tick(dt:float, feet:Vector2, sounds):
	elapsed += dt
	if draft:draft.update_room(elapsed,feet,haunting.strength,estate!=null and estate.v.prefs.low)
	if area in FLIGHTS:fly_nearby(dt,feet)
	light.set_shader_parameter("seconds",elapsed)
	queue_redraw()
	if watch:
		watch.tick(dt,feet,sounds)
		if watch.hiding!="":return
	if estate and estate.open():
		estate.torch_tick(dt)
		follow(feet,estate.g.facing)
	if estate and in_manor() and estate.x.ending==2:
		settle(sounds)
		return
	if not spirit.visible:
		cooldown -= dt * (0.35 if estate and in_manor() and estate.x.ending==1 else 1.0)
		if cooldown>0: return
		# Pick a different haunt, within earshot but never on the player.
		var best := INF
		var next := -1
		for i in echoes.size():
			var dist := feet.distance_to(echoes[i])
			if i!=index and dist>58 and dist<best:
				best=dist
				next=i
		if next<0 or best>220: return
		index=next
		apparition=""
		if estate and estate.open() and in_manor():
			apparition="Luz" if area=="eresa_nursery" or (area!="eresa_suite" and index%2==0) else "Isabel"
		var identity:int=14 if apparition=="Luz" else (13 if apparition=="Isabel" else [0,2,5,3,11,1][index])
		spirit.configure(identity,43. if identity==14 else world_height())
		spirit.show()
		if haunting:haunting.begin(echoes[index])
		phase=0
		fading=false
		sounds.play("wind",-8)
	phase += dt
	if not fading:
		var base=echoes[index]
		if apparition=="Isabel":
			if phase<=dt:spirit.position=base
			spirit.position=spirit.position.move_toward(feet,dt*11.)
		elif apparition=="Luz":
			var path=base.direction_to(Vector2(344,210))
			spirit.position=base+path*minf(48.,phase*18.)+Vector2(8*sin(phase*2.3),-3*absf(sin(phase*4)))
		else:spirit.position=base+Vector2(sin(phase*1.5)*3,-3+sin(phase*2)*1.6)
	if not fading and (feet.distance_to(spirit.position)<(52 if in_manor() else 43) or phase>7):
		release_strength=spirit.strength
		fading=true
		phase=0
	var fade:=1.-release_strength*(1.-smoothstep(0.,Himay.FALL,phase)) if fading else 1.-smoothstep(0.,Himay.RISE,phase)
	dissolve=fade
	spirit.pose(elapsed,1.-fade,fading)
	if haunting:haunting.move_objects(phase,fading,fade,sounds)
	if fading and fade>=1:
		spirit.hide()
		cooldown=randf_range(5.0,10.0)

func settle(sounds):
	if not spirit.visible:return
	if haunting:haunting.move_objects(phase,true,1.,sounds)
	spirit.hide()
	cooldown=3.

func _draw():
	if estate:estate.mark(self)
	if spirit.visible:
		if haunting:haunting.draw_dust(self,spirit.position+Vector2(0,-28))
		var strength:float=1.-dissolve
		for j in 10:
			var glow_scale := 1.7 if in_manor() else 1.0
			draw_circle(spirit.position+Vector2(0,-15*glow_scale),(6+j*2)*glow_scale,Color(.37,.94,.86,.029*strength))
		for j in 13:
			var u := fposmod(elapsed*.44+j*.381,1.0)
			var p := spirit.position+Vector2(sin(j*9+u*3)*(7+u*9),-u*39)
			draw_rect(Rect2(p.floor(),Vector2(2,1)),Color(.65,1,.94,.46*strength*sin(u*PI)))
	# Small motes above the sapa, dried leaves among the lower iron gates.
	if not in_manor():
		for k in 12:
			var seed_x:=posmod(k*283+67,667)
			var seed_y:=posmod(k*107+161,286)+76
			var p:=Vector2(seed_x+sin(elapsed*.43+k)*8,seed_y+cos(elapsed*.64+k*2)*5)
			if area=="uwakan":
				var glow:=smoothstep(.15,.95,sin(elapsed*1.66+k*3.4))
				draw_circle(p.floor(),4,Color(.58,.86,.95,.11*glow))
				draw_rect(Rect2(p.floor(),Vector2(2,2)),Color(.73,.98,.92,.64*glow))
			elif k%2==0:
				var drift:=fposmod(elapsed*.085+k*.473,1.)
				p=Vector2(seed_x+drift*63+sin(elapsed*2.+k)*6,174.+drift*172.)
				draw_rect(Rect2(p.floor(),Vector2(3,1)),Color(.8,.48,.22,.65*sin(PI*drift)))
	if area in FLIGHTS:draw_flock()
