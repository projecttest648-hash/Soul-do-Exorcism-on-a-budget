extends Control
# All points use the same 688 x 384 space as movement and collisions.
const D=preload("res://scripts/district_data.gd")
const MARKET_ROOFS:={"fish":Color("#659cb0"),"fruit":Color("#5b9c68"),"books":Color("#bc6040"),"bakery":Color("#e7a046"),"rice":Color("#ab7757"),"flowers":Color("#cd5781")}
const Scenery=preload("res://scripts/district_art.gd")
const World = preload("res://scripts/pixel_world.gd")
const Story = preload("res://scripts/story_data.gd")
const GOLD := Color("#ffcf72")
const MINT := Color("#82f1d3")
const INK := Color("#0b1d26")
const HUB = World.Isidro.KANTO
const NAMES := {"rivera":"Rivera","santos":"Santos","reyes":"Reyes","navarro":"Navarro","dizon":"Dizon","flores":"Flores","marin":"Marin","agbay":"Agbay","lim":"Lim","store":"Tindahan ni Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Daan pauwi","court":"Barangay Court"}
const BUILDINGS := {"store":0,"hall":1,"hardware":2,"junk":3,"home":4,"apartment":4,"maya_home":5}
const HOUSES := {"rivera":2,"santos":0,"reyes":7,"navarro":5,"dizon":1,"flores":4,"marin":6,"agbay":5,"lim":5,"albularyo_home":6,"driver_home":4,"nico_home":7}
signal picked(key: String)
var game
var region: String
var compact: bool
var only_open: bool
var points := {}
var sprites := {}
var hits := {}
var selected := ""
var target := Vector2.INF
var player := Vector2.INF

func setup(owner_game, area: String, small: bool, filtered:=false) -> void:
	game=owner_game
	compact=small
	only_open=filtered
	region=area
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	if region=="hub": points=HUB.duplicate()
	if region in D.DOORS:
		points=D.DOORS[region].duplicate()
		if not small:
			var i:=0
			for id in points:
				var kind:String="stall" if id in D.VENDORS else ("school" if id=="gate" else ("townhall" if id=="municipio" else "shop"))
				if id in D.SITES or id in D.SUBURB:kind="landmark"
				var prop:=Scenery.new(kind,id,i)
				if region=="palengke" and id in D.DAY_STALLS: prop.closed=game.time_button.is_night
				prop.scale=size/Vector2(688,384)
				prop.position=pos(points[id])
				add_child(prop)
				i+=1
			mouse_default_cursor_shape=Control.CURSOR_ARROW
	if region=="apartment_map":
		points.merge(game.expansion.community.HOMES)
		for home in Story.ORIGINS.values():
			if not filtered or home.room==game.origin().room: points[home.room]=home.door
	for key in points:
		if BUILDINGS.has(key): sprites[key]=game.world.atlas(World.BUILDINGS,BUILDINGS[key])
		elif HOUSES.has(key): sprites[key]=game.world.atlas(World.HOMES,HOUSES[key])
	if not small:
		sprites.tree=game.world.atlas(World.FLORA,3)
		sprites.palm=game.world.atlas(World.FLORA,2)
		sprites.jeep=game.world.atlas(World.STREET_PROPS,3)
	if compact: tooltip_text=tr("Buksan ang mapa")
	track()

func track() -> void:
	var kind:String=game.world.kind
	var next:=Vector2.INF
	var at:=Vector2.INF
	if compact or region==kind: at=game.pos*Vector2(6.88,3.84)
	elif points.has(kind): at=points[kind]
	elif region=="campus" and D.district(kind)=="campus": at=points.gate
	if compact:
		next=game.district.route_point()
		if game.vigil.data.pin!="" and game.vigil.data.pin!=kind and not game.world.wild:
			next=game.vigil.pin_point()
	elif is_instance_valid(game.kit.glance) and game.kit.glance.info.target!="":
		var goal:String=game.kit.glance.info.target
		if points.has(goal):next=points[goal]
		elif region=="campus" and D.school_room(goal):next=points.gate
		elif region=="central" and D.hospital_interior(goal):next=points.get("hospital",Vector2.INF)
		elif points.has(D.parent(goal)):next=points[D.parent(goal)]
		elif region=="palengke" and goal=="palengke":next=points.fruit if game.expansion.past_clara() else points.books
	if target!=next or player!=at:
		target=next
		player=at
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
	if compact:
		picked.emit("map")
		accept_event()
		return
	for key in hits:
		if hits[key].has_point(event.position):
			picked.emit(key)
			accept_event()
			return

func pos(p: Vector2) -> Vector2:
	return (p*size/World.S).round()

func route(arr: Array, width: float, tint: Color) -> void:
	var path:=PackedVector2Array()
	for point in arr: path.append(pos(point))
	draw_polyline(path,tint,maxf(1,width*size.x/688.0),false)

func pad(area: Rect2, color: Color) -> void:
	draw_rect(Rect2(pos(area.position),pos(area.size)),color)

func diamond(at: Vector2,r: float,c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at+Vector2.UP*r,at+Vector2.RIGHT*r,at+Vector2.DOWN*r,at+Vector2.LEFT*r]),c)

func lock_symbol(at: Vector2) -> void:
	var k:=0.55 if compact else 1.0
	draw_circle(at,11*k,INK)
	draw_arc(at+Vector2(0,-1)*k,4*k,PI,TAU,10,Color("#b1c0bd"),2*k)
	draw_rect(Rect2(at+Vector2(-6,-1)*k,Vector2(12,9)*k),Color("#b1c0bd"))
	draw_rect(Rect2(at+Vector2(-1,1)*k,Vector2(2,4)*k),INK)

func court(rect: Rect2) -> void:
	var slab:=Rect2(pos(rect.position),pos(rect.size))
	draw_rect(slab,Color("#85543d"))
	var c:=Color("#f1cf9d")
	draw_rect(slab.grow(-2),c,false,1)
	draw_line(Vector2(slab.get_center().x,slab.position.y+2),Vector2(slab.get_center().x,slab.end.y-2),c,1)
	draw_circle(slab.get_center(),slab.size.y*0.19,c,false,1)
	for side in [0.0,0.8]:
		draw_rect(Rect2(slab.position+slab.size*Vector2(side,0.33),slab.size*Vector2(0.2,0.34)),c,false,1)

func outskirts_ground() -> void:
	var depth:=size.x/688.0
	var water:=Color("#1a5168")
	var concrete:=Color("#848478")
	var wood:=Color("#ae8656")
	var tile:=Color("#ae694a")
	var shade:=Color("#1b3935")
	var trees:Array[Vector2]=[]
	match region:
		"estates":
			for x in [236,345,454]:
				pad(Rect2(x-44,271,88,61),Color("#cab483"))
				pad(Rect2(x-49,251,98,31),tile)
				pad(Rect2(x-8,303,16,29),INK)
				pad(Rect2(x-33,295,14,14),shade)
			for x in [42,267,423,636]:
				trees.append(Vector2(x,158))
				trees.append(Vector2(x,365))
		"harbor":
			for y in [-6,270]:
				pad(Rect2(160,y,368,115),water)
				for j in 23:pad(Rect2(184+j*61%290,y+7+j*47%101,15+j%7,4),Color("#337594"))
			for j in 8:pad(Rect2(310,259+10*j,68,9),wood)
			for x in [111,569]:pad(Rect2(x-64,253,128,68),concrete)
		"plaza":
			pad(Rect2(188,243,312,106),concrete)
			for r in [49,41,35,12]:
				draw_circle(pos(Vector2(344,296)),depth*r,Color("#d5b378") if r==49 else (shade if r==41 else (water if r==35 else MINT)))
			for x in [236,452]:pad(Rect2(x-34,287,68,21),wood)
			for x in [60,148,526,636]:trees.append(Vector2(x,369))
		"works":
			for x in [103,209]:
				pad(Rect2(x,10,18,78),Color("#614841"))
				for j in 3:pad(Rect2(x,10+j*17,18,8),tile)
			pad(Rect2(0,245,688,103),Color("#696d65"))
			for x in [74,483]:
				for j in 3:
					pad(Rect2(x+12*j,251+27*j,89,25),INK)
					pad(Rect2(x+12*j+3,254+27*j,81,19),[tile,wood,water][j])
			for j in 8:pad(Rect2(310,259+10*j,68,9),wood)
		"hills":
			for i in 15:trees.append(Vector2(20+i*46,44+(i*17)%41))
			for x in [32,81,274,425,590,647]:
				trees.append(Vector2(x,155))
				trees.append(Vector2(x,342))
				trees.append(Vector2(x+31,373))
	for p in trees:
		if compact:draw_circle(pos(p-Vector2(0,26)),depth*29,Color("#407155"))
		else:draw_texture_rect(sprites.tree,Rect2(pos(p-Vector2(39,78)),Vector2(78,83)*depth),false)
func ground() -> void:
	var homes:=region=="apartment_map"
	var outdoor:=D.DOORS.has(region) or homes or region in ["hub","court"]
	draw_rect(Rect2(Vector2.ZERO,size),Color("#24483d") if outdoor else Color("#172830"))
	if region=="campo_lane":
		pad(Rect2(91,55,506,302),Color("#344c3d"))
		pad(Rect2(297,55,95,302),Color("#ab9c81"))
		for y in game.world.passage.ROWS:
			var row=game.world.passage.map_rect(Rect2(116,y+10,456,42))
			pad(row,Color("#ab9c81"))
			for x in game.world.passage.CENTERS:
				var bank=game.world.passage.map_rect(Rect2(x-92,y-116,184,116))
				pad(bank,Color("#e0d7b8"))
				pad(bank.grow(-6),Color("#8c8472"))
		return
	if region in ["island","bank","pier"] and game.world.kind==region:
		var timber=Color("bc9164")
		draw_rect(Rect2(Vector2.ZERO,size),Color("345840"))
		if region=="island":
			pad(Rect2(0,0,688,132),Color("215e73"))
			pad(Rect2(0,132,688,8),Color("52a9a5"))
			pad(Rect2(317,44,56,131),timber)
			route([Vector2(344,165),Vector2(300,243),Vector2(360,290),Vector2(344,384)],48,timber)
		else:
			pad(Rect2(0,0,688,384),Color("215e73"))
			if region=="pier":
				pad(Rect2(50,145,588,175),timber)
				pad(Rect2(279,320,130,64),timber)
			else:
				pad(Rect2(0,186,688,75),timber)
				pad(Rect2(217,261,253,123),timber)
		for walkway in game.world.water_decks:pad(walkway,timber)
		for rect in game.world.solids:
			if rect.size.x<18 or rect.end.y>=348:continue
			pad(rect.grow(2),INK)
			pad(rect,Color("d9b17a"))
		return
	if not outdoor:
		if region in ["garage90","fair","mall","convent"] and region==game.world.kind and game.world.design:
			var floor_area:Rect2=game.world.room_bounds
			pad(floor_area.grow(6),Color("#94b6a8"))
			pad(floor_area,Color("#435860"))
			if region=="garage90":
				pad(Rect2(278,245,20,99),Color("#a6b7ab"))
				pad(Rect2(278,328,68,16),Color("#a6b7ab"))
			for rect in game.world.solids:
				pad(rect.grow(2),INK)
				pad(rect,Color("#bf9c71"))
			for door in game.world.design.portals.values():
				diamond(pos(door),4 if compact else 7,INK)
				diamond(pos(door),2.5 if compact else 5,MINT)
			pad(Rect2(game.world.exits.exit-Vector2(14,7),Vector2(28,14)),MINT)
			return
		var extra:=66 if region=="municipio" else (26 if region in ["cinema","ligaya_2f"] or region in D.SCREENS else 0)
		pad(Rect2(92-extra,82,504+2*extra,273),Color("#94b6a8"))
		pad(Rect2(99-extra,91,490+2*extra,257),Color("#435860"))
		for y in range(103,331,48):pad(Rect2(103-extra,y,480+2*extra,1.8),Color("#536e73"))
		var plan=game.world.home_plan
		if plan:
			pad(plan.footprint(Rect2(100,98,162,247)),Color("#665048"))
			pad(plan.footprint(Rect2(426,98,162,247)),Color("#48726e"))
		for rect in game.world.solids:
			pad(rect.grow(2.0),INK)
			pad(rect,Color("#bf9c71"))
			pad(Rect2(rect.position,Vector2(rect.size.x,3)),Color("#ecd5a0"))
		if plan and not plan.family:
			var bed:=pos(game.world.exits.rest)
			draw_circle(bed,4.0 if compact else 8.0,INK)
			draw_circle(bed,2.5 if compact else 5.0,MINT)
		pad(Rect2(327,328,34,18),Color("#c9d7cd"))
		return
	if not compact:
		# Small tufts use the same palette as the field in the playable world.
		for i in 220:
			var spot:=pos(Vector2(fposmod(i*739,688),fposmod(i*319,384)))
			draw_rect(Rect2(spot,Vector2(2,3)),Color("#386049"))
			draw_rect(Rect2(spot+Vector2(3,1),Vector2(2,2)),Color("#42654b"))
	for i in 90:
		var seed_x:float=fposmod(i*67.0,680.0)
		var pt:=pos(Vector2(seed_x,fposmod(i*129.0+seed_x,382.0)))
		draw_rect(Rect2(pt,Vector2(3,2)),Color("#41644b"))
	if region=="bridge":
		route([Vector2(341,0),Vector2(342,194),Vector2(344,384)],168,Color("225974"))
		for y in [160,235]:
			pad(Rect2(239,y,210,8),Color("d5ba86"))
			for x in [247,441]:pad(Rect2(x-6,y-4,13,15),GOLD)
	if region=="court":
		court(Rect2(100,135,488,190))
		for x in [66,620]: pad(Rect2(x-15,215,30,16),Color("#d0ab69"))
		pad(Rect2(333,335,22,44),Color("#907858"))
		return
	if region=="bridge":
		for x in [126,556]:pad(Rect2(x-30,280,60,16),Color("809c93"))
	elif region in D.DOORS:
		route([Vector2(71,280),Vector2(333,343),Vector2(585,275)],41,Color("#927c5c"))
	else:
		for x in [World.Wild.GATES[region][0],World.Wild.EAST_TRAIL]:
			route([Vector2(x,0),Vector2(x,189)],25,Color("#867656"))
		route([Vector2(344,210),Vector2(344,384)],33,Color("#867656"))
		route([Vector2(24,315),Vector2(136,342),Vector2(331,353),Vector2(438,329)],24,Color("#927c5c"))
		if homes:route([Vector2(438,329),Vector2(557,343),Vector2(674,328)],21,Color("#927c5c"))
		else:court(Rect2(468,275,186,83))
	if region in D.EXTENDED:outskirts_ground()
	var street: Array=[Vector2(-12,207),Vector2(155,196),Vector2(292,205),Vector2(440,194),Vector2(715,203)]
	if homes or region=="hub":street=[Vector2(-12,195),Vector2(204,195),Vector2(344,201),Vector2(488,195),Vector2(715,195)]
	route(street,62,Color("#7b8374"))
	route(street,43,Color("#434e50"))
	for i in range(street.size()-1):
		var start:Vector2=street[i]
		var end:Vector2=street[i+1]
		var count:=maxi(1,roundi(start.distance_to(end)/37.))
		for j in count:
			var pt:=start.lerp(end,float(j)/count)
			if absf(pt.x-342)>30:pad(Rect2(pt.x,pt.y,14,2),Color("#d9c798"))
	for y in range(182,220,8):pad(Rect2(325,y,37,4),Color("#c0cabb"))
	if region in D.DOORS: return
	if not compact:
		for i in range(25):
			var x:=20+((i*53)%655)
			var y:=32+((i*37)%36) if i%2==0 else 367+(i%3)*6
			if homes and x in range(132,246) and y<100: continue
			if region in World.Wild.GATES and World.Wild.gate_at(region,x,y<100)>=0:continue
			var at:=pos(Vector2(x,y))
			var k:=(34+(i%5)*4)*size.x/559.0
			draw_texture_rect(sprites.tree,Rect2(at-Vector2(k*0.5,k*0.83),Vector2(k,k)),false,Color("#bed6b5"))
		for p in [Vector2(66,173),Vector2(628,171),Vector2(103,314)]:
			if not homes and p.y>300: continue
			draw_texture_rect(sprites.palm,Rect2(pos(p)-Vector2(25,73)*size.x/559.0,Vector2(50,74)*size.x/559.0),false)
		if not homes:
			draw_texture_rect(sprites.jeep,Rect2(pos(Vector2(22,227)),Vector2(70,55)*size.x/559.0),false)

func pending_task(key: String) -> bool:
	if compact or only_open or region!="hub" or key=="home": return false
	for i in range(game.quest_step,Story.Step.DONE):
		if Story.TASKS[i][2]==key:
			if i>game.quest_step: return true
			return key=="court" and not game.time_button.is_night and i in [Story.Step.FIRST,Story.Step.ELENA]
	return false

func place_icon(key: String) -> void:
	var at:=pos(points[key])
	var closed:bool=region=="apartment_map" and key!=game.origin().room and key not in game.expansion.community.HOMES
	var home:bool=region=="apartment_map" and key==game.origin().room
	var family:bool=region=="apartment_map" and key in game.expansion.community.HOMES
	var height:=size.x*(0.14 if region=="hub" else (.052 if family else .12))
	var c:=at-Vector2(0,height*0.45)
	var rect:=Rect2(at-Vector2(height*0.5,height),Vector2.ONE*height)
	if selected==key:
		draw_circle(c,height*0.56,Color("#edca7229"))
		draw_circle(c,height*0.56,GOLD,false,2,true)
	if sprites.has(key):
		draw_rect(Rect2(at-Vector2(height*.43,5),Vector2(height*.86,8)),Color("0d222478"))
		draw_texture_rect(sprites[key],rect,false,Color("#8c9c9c") if closed else Color.WHITE)
	if size.x<300 and not compact: return
	if closed: lock_symbol(c)
	elif pending_task(key): lock_symbol(c+Vector2(39,-16))
	if compact: return
	var label:=tr("Bahay mo") if home else tr(NAMES.get(key,"Sarado"))
	var font:=get_theme_font("font","Label")
	var w:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+16
	var origin:=Vector2(clampf(at.x-w/2,4,size.x-w-4),minf(at.y+1,size.y-24))
	if family:origin.y-=54 if points[key].x<645 else 26
	draw_rect(Rect2(origin+Vector2(0,2),Vector2(w,21)),Color("071218b0"))
	draw_rect(Rect2(origin,Vector2(w,21)),INK)
	draw_rect(Rect2(origin,Vector2(w,21)),GOLD if selected==key else Color("517667"),false,1)
	draw_string(font,origin+Vector2(8,15),label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,GOLD if selected==key else (Color("#a0b5ab") if closed else Color("#f2f1df")))
	hits[key]=rect.merge(Rect2(origin,Vector2(w,21)))

func ward_directory():
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	var er=region=="triage_er"
	var doctor=region=="doctor_office"
	var room=D.patient(region)
	var floor_id=D.hospital_floor(region)
	var font=ThemeDB.fallback_font
	var title=game.life.t("OSPITAL","HOSPITAL")
	if floor_id==0:title+="    B1"
	elif floor_id==5:title+="    RF"
	elif er:title+="    ER"
	else:title+="    %dF"%floor_id
	draw_string(font,Vector2(9,19),title,HORIZONTAL_ALIGNMENT_LEFT,143,14,GOLD)
	var line=game.life.t("Pagtanggap","Reception") if floor_id==1 else str(floor_id)+"01 – "+str(floor_id)+"04"
	var here=game.life.t("Silid ","Room ")+region.right(3) if room else line
	if doctor or region in D.UNITS or D.restroom(region):here=game.district.label(region)
	draw_string(font,Vector2(9,37),"Emergency" if er else here,HORIZONTAL_ALIGNMENT_LEFT,147,13,MINT)
	if region in D.UNITS or D.restroom(region):
		draw_string(font,Vector2(8,59),game.life.t("Labasan sa ibaba","Exit at the bottom"),HORIZONTAL_ALIGNMENT_LEFT,144,12,Color.WHITE)
	elif floor_id>1:
		for i in 4:
			var num=str(floor_id*100+i+1)
			var active=region=="patient"+num
			var goal=target==D.ward_door("patient"+num)
			var x=8+39*i
			draw_rect(Rect2(x,45,36,18),GOLD if goal else (MINT if active else Color("32505d")))
			draw_string(font,Vector2(x,59),num,HORIZONTAL_ALIGNMENT_CENTER,36,12,INK if active or goal else Color.WHITE)
	else:
		draw_string(font,Vector2(8,59),game.life.t("Doktor   ·   ER   ·   2F–4F","Doctor   ·   ER   ·   2F–4F"),HORIZONTAL_ALIGNMENT_LEFT,144,13,Color.WHITE)
	draw_rect(Rect2(9,69,166,29),Color("25434a"))
	var dot=Vector2(9+(player.x-100)*.34,69+(player.y-99)*.11)
	if player.is_finite():draw_circle(dot,4,MINT)
	if region=="hospital":draw_string(font,Vector2(93,83),"DR",HORIZONTAL_ALIGNMENT_CENTER,24,10,MINT)
	if region in D.LEVELS:draw_string(font,Vector2(132,83),"LIFT",HORIZONTAL_ALIGNMENT_CENTER,36,10,GOLD)
	diamond(Vector2(92,97),4,GOLD)

func _draw() -> void:
	if game==null or not is_instance_valid(game.world): return
	if compact and D.hospital_interior(region):
		ward_directory()
		return
	var wild=game.world.wild
	if wild and region==game.world.kind:
		if compact:
			draw_rect(Rect2(Vector2.ZERO,size),Color("132738"))
			var path_color:=Color("768e91")
			if region=="uwakan":
				draw_rect(Rect2(Vector2.ZERO,size),Color("173932"))
				pad(Rect2(95,75,164,100),Color("95704e"))
				pad(Rect2(481,29,138,105),Color("95704e"))
				path_color=Color("b69362")
			elif region=="eresa":
				draw_rect(Rect2(Vector2.ZERO,size),Color("263937"))
				pad(Rect2(183,45,319,146),Color("74685f"))
				pad(Rect2(182,33,322,60),Color("864f42"))
				pad(Rect2(309,126,70,66),Color("422c2b"))
				pad(Rect2(35,54,116,94),Color("835e42"))
				for x in [0,388]:pad(Rect2(x,291,300,9),Color("b4a38c"))
				path_color=Color("a89a85")
			for line in wild.tracks:
				route(Array(line[1]),2*sqrt(line[0]),path_color)
			if region=="eresa":
				var lawn:=PackedVector2Array()
				for p in World.Wild.COURT:lawn.append(pos(p))
				draw_colored_polygon(lawn,path_color)
				pad(Rect2(313,192,62,30),path_color)
			if region=="eresa_hall":
				pad(Rect2(58,146,572,158),path_color)
				pad(Rect2(306,104,76,268),Color("99725f"))
			elif region=="eresa_landing":
				pad(Rect2(44,147,600,146),path_color)
				pad(Rect2(291,292,106,78),path_color)
				pad(Rect2(44,194,600,45),Color("925957"))
			elif region in World.Wild.ROOMS:
				pad(World.Wild.ROOM_FLOOR,path_color)
				pad(World.Wild.ROOM_EXIT,path_color)
				for fixture:Rect2 in World.Wild.ROOMS[region].fixtures:
					pad(fixture,Color("554347"))
			for key in wild.points:
				var at:=pos(wild.points[key])
				draw_circle(at,4,INK)
				draw_circle(at,2.5,MINT if wild.passage(key) else GOLD)
			if wild.area=="eresa_hall" and game.vigil.estate.open() and game.vigil.estate.x.n>=6:draw_circle(pos(Vector2(290,150)),2.5,MINT)
			if wild.in_manor():
				for footprint in wild.interior_feet:pad(footprint,Color("554347"))
		else:
			draw_texture_rect(wild.scenery.texture,Rect2(Vector2.ZERO,size),false)
			if region=="eresa":route([Vector2(521,0),Vector2(520,129),Vector2(535,180)],29,Color("46444a"))
			if wild.area=="eresa_hall" and game.vigil.estate.open() and game.vigil.estate.x.n>=6:diamond(pos(Vector2(290,150)),7,MINT)
			for key in wild.points:
				var point:=pos(wild.points[key])
				diamond(point,10,INK)
				diamond(point,7,MINT if wild.passage(key) else GOLD)
	else:
		ground()
	hits.clear()
	if region in D.DOORS:
		if compact:
			for key in points:
				var p:Vector2=points[key]
				if region=="palengke":
					var roof:Color=MARKET_ROOFS[key]
					var shut:bool=key in D.DAY_STALLS and game.time_button.is_night
					pad(Rect2(p.x-54,p.y-58,108,50),INK)
					pad(Rect2(p.x-59,p.y-80,118,30),roof)
					pad(Rect2(p.x-54,p.y-54,108,6),Color("#ffe1a0"))
					if shut:
						pad(Rect2(p.x-47,p.y-48,94,36),Color("#657580"))
					else:
						pad(Rect2(p.x-53,p.y-23,106,15),Color("#d49363"))
						for u in [-33,0,33]: pad(Rect2(p.x+u-12,p.y-35,24,12),roof.lightened(0.4))
					continue
				var w:int=280 if key=="gate" else 99
				pad(Rect2(p.x-int(w/2.0),p.y-63,w,57),Color("#e0c599"))
				pad(Rect2(p.x-int(w/2.0)-4,p.y-80,w+8,27),Color("#bc7452"))
				pad(Rect2(p.x-11,p.y-34,22,30),INK)
	elif D.hall(region) or region in ["campo_lane","municipio","cinema","ligaya_2f"]:
		for exit in game.world.exits.values(): diamond(pos(exit),3,MINT)
	else:
		for key in points: place_icon(key)
	if region in D.BAYS:
		for key in D.AVENIDA_JEEPS:
			var at:Vector2=D.AVENIDA_JEEPS[key]
			if compact:
				pad(Rect2(at.x-42,at.y-37,84,31),Color("#e6c8a2"))
				pad(Rect2(at.x-47,at.y-53,94,18),Color("#c35f38") if key=="jeep_west" else Color("#35998c"))
			else:
				draw_texture_rect(sprites.jeep,Rect2(pos(at-Vector2(53,66)),pos(Vector2(106,74))),false)
	if region in D.STOPS:
		var stop:=pos(D.STOPS[region])
		var r:=4 if compact else 7
		draw_circle(stop,r+2,INK)
		draw_circle(stop,r,Color("#ff9366"))
	if region in World.Wild.GATES:
		for i in (3 if region in ["hub","apartment_map"] else 2):
			var gate:int=World.Wild.EAST_TRAIL if i==2 else World.Wild.GATES[region][i]
			if gate<0:continue
			var mark:=pos(Vector2(gate,369 if i==1 else 15))
			diamond(mark,5 if compact else 10,INK)
			diamond(mark,3 if compact else 7,GOLD)
	if target.is_finite():
		var at:=pos(target)
		if points.values().has(target): at.y+=size.x*0.036 if region in D.DOORS else -size.x*(0.072 if compact else 0.113)
		var radius:=5 if compact else 10
		draw_circle(at,radius+5,Color(GOLD,.19))
		diamond(at,radius+2,INK)
		diamond(at,radius,GOLD)
		diamond(at,2 if compact else 4,INK)
	if player.is_finite():
		var at:=pos(player)
		if not compact and points.has(game.world.kind): at.y-=size.x*0.044
		var radius:=4 if compact else 7
		draw_circle(at,radius+5,Color(MINT,.28))
		draw_circle(at,radius+3,INK)
		draw_circle(at,radius+1,Color("31867e"))
		draw_circle(at,radius,MINT)
		draw_circle(at,2 if compact else 3,Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#688979"),false,2)
	for x in [0,size.x-1]:
		for y in [0,size.y-1]:
			draw_rect(Rect2(0 if x==0 else x-9,y,10,1),Color("dcc694"))
			draw_rect(Rect2(x,0 if y==0 else y-9,1,10),Color("dcc694"))
