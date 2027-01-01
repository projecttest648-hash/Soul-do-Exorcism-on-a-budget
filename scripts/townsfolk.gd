extends Node2D
## Day visitors share the same four-direction walk as the player. Stop positions
## are in map pixels, with an inset for shelves, house fronts and street poles.
const HumanWalk = preload("res://scripts/human_walk.gd")
const CLOTHES = preload("res://scripts/resident_clothes.gdshader")
const Routes=preload("res://scripts/walk_routes.gd")
const ROOM_SIZE := Vector2(6.88,3.84)
const Calendar=preload("res://scripts/neighbors.gd")
const FIRST := {"apartment":0,"driver_home":4,"maya_home":8,"nico_home":12,"albularyo_home":16,
 "hall":0,"store":6,"hardware":11,"junk":15,"hub":0,"apartment_map":12,"court":5}
# Name, walk sheet, shirt color, short conversation when approached indoors.
const NEIGHBORS := [
 ["Lita",5,"dc7763","May dala akong pandesal. Kuha ka!"],
 ["Ben",4,"76a9b5","Maaga pa lang, ang haba na ng pila sa sakayan."],
 ["Iya",7,"ecc55c","May klase pa ako. Dadaan lang ako sandali."],
 ["Arnel",6,"539f8c","Nasa kanto pa ang tricycle ko."],
 ["Tita Cora",0,"a788c3","May bagong pitas kaming kalamansi. Gusto mo?"],
 ["Mang Kiko",3,"809a63","May nakita ka bang pusang puti sa labas?"],
 ["Neri",5,"68bfa5","May nagtatanong sa tindahan tungkol sa lumang court."],
 ["Olan",6,"cd6055","Pahinga muna ako bago bumalik sa pasada."],
 ["Rina",7,"92a8de","Baka may naiwan akong payong dito."],
 ["Tatay Nestor",2,"6699b4","Kabisado ko ang eskinita kahit walang ilaw."],
 ["Joel",4,"dfa447","May ipapaayos daw na ilaw sa may court."],
 ["Aling Tess",0,"bb6379","Dumadalaw lang ako. Kumusta ka na?"],
 ["Berto",3,"b28765","Sabi ni Dado, mag-ingat ka raw sa pag-uwi."],
 ["Mai",7,"cd8168","Dito ako dumadaan papunta sa palengke."],
 ["Pao",6,"778ace","Tapos na ang delivery ko sa kabilang kanto."],
 ["Vicky",5,"c79c4d","Nag-iipon kami para sa liga ng barangay."],
 ["Mang Isko",2,"a37858","Ilang taon na rin mula noong huling baha."],
 ["Mina",0,"67a69e","Masarap ang kape sa may tindahan ni Nena."],
 ["Tino",4,"9472af","Sandali lang ako. May susunduin pa ako."],
 ["Romy",6,"d99d42","Nakita mo na ba ang bagong paskil sa hall?"],
 ["Nora",5,"8ca9c5","Naku, muntik ko nang makalimutan ang sukli!"],
 ["Manong Ed",3,"648d9e","Nagpahinga muna ako. Ang layo ng nilakad ko."],
 ["Bea",7,"78aa68","May hinahanap akong lumang litrato ng barangay."],
 ["Lando",4,"b85143","Balak kong dumaan kay Mang Boy mamaya."]
]
const SPOTS := {
 "hub":[Vector2(54,190),Vector2(101,219),Vector2(157,177),Vector2(206,209),Vector2(243,174),Vector2(274,223),Vector2(351,177),Vector2(381,207),Vector2(430,177),Vector2(481,212),Vector2(541,173),Vector2(601,211),Vector2(645,189),Vector2(164,316),Vector2(228,312),Vector2(303,341),Vector2(389,327),Vector2(423,262),Vector2(247,113),Vector2(431,111),Vector2(513,94),Vector2(86,311)],
 "apartment_map":[Vector2(45,197),Vector2(89,226),Vector2(132,183),Vector2(173,214),Vector2(234,186),Vector2(276,206),Vector2(331,160),Vector2(343,226),Vector2(391,184),Vector2(442,214),Vector2(487,192),Vector2(546,224),Vector2(592,187),Vector2(642,219),Vector2(344,282),Vector2(356,102),Vector2(420,100),Vector2(240,89),Vector2(295,349),Vector2(449,342),Vector2(527,255)],
 "court":[Vector2(92,159),Vector2(95,203),Vector2(91,279),Vector2(586,311),Vector2(598,168),Vector2(601,212),Vector2(152,343),Vector2(213,346),Vector2(405,343),Vector2(471,340)],
 "apartment":[Vector2(194,269),Vector2(290,198),Vector2(388,272),Vector2(515,209),Vector2(342,176),Vector2(289,279),Vector2(449,293)],
 "albularyo_home":[Vector2(185,216),Vector2(278,186),Vector2(379,202),Vector2(278,286),Vector2(413,290),Vector2(530,205),Vector2(202,268)],
 "driver_home":[Vector2(178,218),Vector2(261,262),Vector2(347,170),Vector2(430,207),Vector2(473,264),Vector2(390,278),Vector2(299,289)],
 "maya_home":[Vector2(262,196),Vector2(334,182),Vector2(395,263),Vector2(467,276),Vector2(215,184),Vector2(426,184),Vector2(296,243)],
 "nico_home":[Vector2(211,192),Vector2(294,228),Vector2(396,189),Vector2(455,276),Vector2(529,229),Vector2(312,278),Vector2(205,275)],
 "hall":[Vector2(240,265),Vector2(235,191),Vector2(302,223),Vector2(428,265),Vector2(389,218),Vector2(462,168),Vector2(264,149),Vector2(305,282),Vector2(437,212)],
 "store":[Vector2(185,239),Vector2(281,259),Vector2(351,213),Vector2(449,235),Vector2(394,166),Vector2(207,285),Vector2(471,292),Vector2(335,261)],
 "hardware":[Vector2(234,221),Vector2(453,302),Vector2(448,226),Vector2(265,278),Vector2(398,285),Vector2(310,216)],
 "junk":[Vector2(207,178),Vector2(334,256),Vector2(470,268),Vector2(193,256),Vector2(320,182),Vector2(405,290)]
}

class Resident:
 var feet: Node2D
 var sprite: HumanWalk
 var display_name: String
 var greeting: String
 var action := "guest"
 var reach := 36.0
 var stopped := false
 var home_goal:=Vector2.INF
 var home_path:=PackedVector2Array()
 var profile := -1
 var route: Array[Vector2] = []
 var recent: Array[Vector2] = []
 var next_stop := 0
 var detour:=PackedVector2Array()
 var rest := 0.0
 var pace := 1.0
 var cover := Vector2.INF
 var try_again := 0
 var alert:Label
 var alarmed:=false
 var shock_time:=0.
 var sight:=Vector2.ZERO

var people: Array[Resident] = []
var world
var area: String
var quiet:=false
var hour := -1
var current_day := -1
var rng := RandomNumberGenerator.new()
var activity
var stationary: Array[Vector2] = []
var street := false
var stops: Array[Vector2] = []

func setup(map) -> void:
 world = map
 activity = map.get_node_or_null("BarangayActivity")
 if activity:activity.population=self
 area = map.kind
 rng.seed = area.hash()
 street = area in map.D.ROUTE
 if street: rng.randomize()
 if not street: return
 # The old marker list mixes sidewalks, plazas and driving lanes.
 # Project lane markers to the nearer curb, retaining off-road destinations.
 for marker:Vector2 in SPOTS.get(area,world.walk_points):
  if world.in_traffic(marker):
   stops.append(world.sidewalk(marker.x,-1 if marker.y<world.street_y(marker.x) else 1))
  else:
   stops.append(marker)
 for x in range(37,657,31):
  for side in [-1,1]: stops.append(world.sidewalk(x,side))

static func court_open(h: int) -> bool:
 return h>=6 and h<12

func visitors(h: int) -> int:
 if area in ["ligaya_2f","campo_lane"] or area in world.D.SCREENS:return 0
 if area=="cinema":return 2 if h>=8 and h<21 else 0
 # Only the player's private rooms expose a rest point. Public family
 # houses use district hosts and keep their visitors.
 if world.wild or world.home_plan:return 0
 if area=="court": return 5 if court_open(h) else 0
 var busy := h>=6 and h<18
 if not world.is_indoor():
  if quiet and not busy:return 0
  if not busy: return 3 if h>=18 and h<21 else (2 if h>=21 or h==5 else 1)
  return 14 if h<11 else (10 if h<14 else 12)
 if not world.walk_points.is_empty(): return (4 if h<12 else 3) if busy else 0
 if not busy: return 1 if h>=18 and h<21 else 0
 var count: int = {"hall":6,"store":5,"hardware":4,"junk":4}[area]
 return count if h<12 else count-1

func at_clear_spot(p: Vector2, passing:=false) -> bool:
 if street:
  if world.in_traffic(p): return false
  # Leave room for riders, the officer and the pedestrian landings.
  if not passing and absf(p.y-world.street_y(p.x))<38:
   if p.x>=316 and p.x<=373: return false
   if p.y<world.street_y(p.x) and (absf(p.x-158)<32 or absf(p.x-299)<9): return false
   if p.y>world.street_y(p.x) and (absf(p.x-563)<32 or absf(p.x-427)<14 or absf(p.x-395)<9): return false
 if area=="hub" and Rect2(463,252,196,111).has_point(p): return false
 if area=="court" and Rect2(101,130,485,201).has_point(p): return false
 if area=="court" and p.distance_to(Vector2(344,345))<32: return false
 if world.is_indoor():
  if p.y>302 or p.y<145: return false
  if not passing and world.service_area.grow(5).has_point(p):return false
  if area=="cinema" and (p.y<217 or absf(p.x-344)<47):return false
  if area=="municipio" and p.y<181:return false
  if world.exits.has("rest") and p.distance_to(world.exits.rest)<40: return false
  if world.npc_positions.has(area) and p.distance_to(world.npc_positions[area])<51: return false
 return Routes.fits(world,p,Routes.PERSON)

func clear_line(a: Vector2, b: Vector2) -> bool:
 if not Routes.clear(world,a,b,Routes.PERSON):return false
 var steps := ceili(a.distance_to(b)/3.0)
 for i in range(1,steps):
  var p:=a.lerp(b,float(i)/steps)
  if not at_clear_spot(p,true):return false
 return true

func room_for(p: Vector2, except: Resident, distance: float) -> bool:
 if activity:
  for animal in activity.walkers:
   if animal.kind>=2 and animal.sprite.visible and p.distance_squared_to(animal.sprite.position)<animal.gap_squared():return false
 for fixed in stationary:
  if p.distance_squared_to(fixed)<19*19: return false
 for other in people:
  if other==except or not other.feet.visible: continue
  if other.feet.position.distance_to(p)<distance: return false
 return true

func first_profile(h: int) -> int:
 var count := visitors(h)
 var shift_size := 1 if count<=3 else (2 if world.is_indoor() else ceili(count*0.36))
 return (int(FIRST.get(area,absi(area.hash())))+h*shift_size)%NEIGHBORS.size()

var bea_missing=false
func sync_hour(h: int, player: Vector2, day:=1) -> void:
 if h==hour and current_day==day:return
 current_day=day
 var initial := hour<0
 hour=h
 if world.home_plan: return
 var count := visitors(h)
 # Overlap successive shifts. A few neighbors stay while others leave.
 var first := first_profile(h)+day*5
 var roster: Array[int] = []
 # Residents with fixed addresses take priority over passing visitors.
 for id in NEIGHBORS.size():
  if bea_missing and id==22:continue
  if destination(id,h,day)!=area:continue
  roster.append(id)
 # Background visitors borrow art and greetings, never a named resident's identity.
 var target_count=mini(count,12)
 for i in NEIGHBORS.size():
  if roster.size()>=target_count:break
  var index:=(first+i)%NEIGHBORS.size()
  if index in roster or (bea_missing and index==22):continue
  roster.append(NEIGHBORS.size()+index)
 for person in people.duplicate():
  if person.profile<0: continue
  if person.profile in roster and room_for(person.feet.position,person,0) and (not street or at_clear_spot(person.feet.position)):
   roster.erase(person.profile)
  else:
   people.erase(person)
   person.feet.hide()
   person.feet.queue_free()
 if roster.is_empty(): return
 var spots:Array=stops if street else SPOTS.get(area,world.walk_points)
 var pool: Array = spots.duplicate()
 var shift := RandomNumberGenerator.new()
 shift.seed=area.hash()+h*917+day*1777
 if street:shift.randomize()
 while not roster.is_empty() and not pool.is_empty():
  var point: Vector2 = pool.pop_at(shift.randi_range(0,pool.size()-1))
  if point.distance_to(player)<36 or not at_clear_spot(point) or not room_for(point,null,26): continue
  var id: int = roster.pop_front()
  var look:=id%NEIGHBORS.size()
  var data: Array = NEIGHBORS[look]
  var person := add_resident(data[1],point,data[0] if id==look else "Bisita",data[3])
  person.profile = id
  person.pace = rng.randf_range(0.78,1.07)
  dress(person.sprite,look)
  if world.is_indoor():
   person.sprite.scale*=.96+.02*float(look%4)
  person.route.append(point)
  if not street:
   var radius := 67 if world.is_indoor() else 112
   for option: Vector2 in spots:
    if point.distance_to(option)>radius or point.distance_to(option)<24: continue
    if at_clear_spot(option):person.route.append(option)
   # Offset destinations give each person some room along the same sidewalk.
   for attempt in range(32):
    if person.route.size()>=8: break
    var option := point+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(24,0.78*radius)
    if at_clear_spot(option) and clear_line(point,option): person.route.append(option)
  person.rest = rng.randf_range(0.3,4.8)
  person.sprite.face(Vector2.from_angle(shift.randf()*TAU))
  if not initial and not world.is_indoor() and is_inside_tree():
   person.feet.modulate.a=0
   person.feet.create_tween().tween_property(person.feet,"modulate:a",1.0,0.45)

static func dress(sprite: HumanWalk, id: int) -> void:
 sprite.set_identity(4+id%NEIGHBORS.size())
 var outfit := ShaderMaterial.new()
 outfit.shader = CLOTHES
 var color:=Color(HumanWalk.SHIRTS[sprite.identity])
 outfit.set_shader_parameter("shirt",color)
 outfit.set_shader_parameter("natural_shirt",color)
 sprite.material = outfit

func add_resident(id: int, point: Vector2, display_name: String, greeting: String) -> Resident:
 var person := Resident.new()
 person.feet = Node2D.new()
 person.feet.position = point
 person.feet.z_index = int(point.y)
 add_child(person.feet)
 var shadow := Polygon2D.new()
 var ring := PackedVector2Array()
 for i in range(12):
  ring.append(Vector2.from_angle(i*TAU/12)*Vector2(0.27,0.085)*world.adult_height())
 shadow.polygon = ring
 shadow.color = Color(0.09,0.08,0.07,0.34)
 person.feet.add_child(shadow)
 person.sprite = HumanWalk.new(id,world.adult_height())
 person.feet.add_child(person.sprite)
 person.display_name = display_name
 person.greeting = greeting
 people.append(person)
 return person

# Pick a fresh route from the current position instead of shuttling between
# the same two markers. A street resident never cuts across traffic.
func plan_walk(person: Resident) -> void:
 person.detour.clear()
 var at := person.feet.position
 var candidates: Array[Vector2] = []
 var reach := rng.randf_range(97.0,201.0)
 for point in stops:
  var d := at.distance_to(point)
  if d<28 or d>reach: continue
  if (at.y<world.street_y(at.x))!=(point.y<world.street_y(point.x)):continue
  if not room_for(point,person,21):continue
  candidates.append(point)
 var fallback := Vector2.INF
 var around:=Vector2.INF
 while not candidates.is_empty():
  var point: Vector2 = candidates.pop_at(rng.randi_range(0,candidates.size()-1))
  var recent := false
  for previous in person.recent:
   if previous.distance_squared_to(point)<25*25:recent=true; break
  if recent:
   # Never turn straight back to the last stop or repeat a two-stop circuit.
   if fallback.is_finite():continue
   if person.recent.slice(-2).any(func(p):return p.distance_squared_to(point)<24*24):continue
  if not at_clear_spot(point):continue
  if not clear_line(at,point):
   if not recent and not around.is_finite():around=point
   continue
  var blocked:=false
  for other in people:
   if other==person:continue
   if Geometry2D.get_closest_point_to_segment(other.feet.position,at,point).distance_to(other.feet.position)<17.9:
    blocked=true
    break
  if blocked:continue
  fallback=point
  if not recent:break
 if not fallback.is_finite() and around.is_finite():
  person.detour=waypoints(person,around)
  if not person.detour.is_empty():fallback=around
 if not fallback.is_finite():
  # At the end of a block, step into a free forecourt rather than pacing.
  for attempt in 10:
   var point := at+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(25,58)
   if not at_clear_spot(point) or not room_for(point,person,24):continue
   if person.recent.any(func(p):return p.distance_squared_to(point)<22*22):continue
   if clear_line(at,point):
    fallback=point
    break
 if fallback.is_finite():
  person.recent.append(at)
  if person.recent.size()>4:person.recent.pop_front()
  person.route[0]=fallback
 else:
  person.route[0]=at
  person.rest=rng.randf_range(2.0,5.0)

func waypoints(person:Resident,target:Vector2)->PackedVector2Array:
 var at:=person.feet.position
 # Clerks have narrow, fixed lanes behind their counters.
 var pad:=Vector2.ZERO if person.profile<0 else Routes.PERSON
 var path:=Routes.path(world,at,target,pad)
 for point in path:
  if person.profile>=0 and not clear_line(at,point):return PackedVector2Array()
  at=point
 return path

func choose_stop(person: Resident) -> void:
 person.detour.clear()
 if street:
  plan_walk(person)
  return
 var current := person.feet.position
 var choices: Array[int] = []
 for i in range(person.route.size()):
  var target := person.route[i]
  if i==person.next_stop or current.distance_to(target)<(6 if person.profile<0 else 13):continue
  if room_for(target,person,22):choices.append(i)
 for old in person.recent:
  if choices.size()>1:choices.erase(person.route.find(old))
 while not choices.is_empty():
  var index:int=choices.pop_at(rng.randi_range(0,choices.size()-1))
  person.detour=waypoints(person,person.route[index])
  if person.detour.is_empty():continue
  person.recent.push_front(current)
  if person.recent.size()>2:person.recent.pop_back()
  person.next_stop=index
  return
 person.rest=.8

func closest_to(player: Vector2) -> Resident:
 var choice: Resident
 var nearest := INF
 for person in people:
  var distance := person.feet.position.distance_to(player)
  if person.feet.visible and person.stopped and distance < nearest:
   nearest = distance
   choice = person
 return choice

func react(origin:Vector2,active:bool,whole_room:=false) -> void:
 for person in people:
  # Let a moving spirit travel a little farther before a witness relaxes.
  var detect:=active and (whole_room or person.feet.position.distance_to(origin)<(167. if person.alarmed else 152.))
  if detect:person.sight=origin
  if detect==person.alarmed:continue
  person.alarmed=detect
  person.sprite.startled=detect
  person.shock_time=0.
  person.sprite.rotation=0.
  if detect:
   person.sprite.face(origin-person.feet.position)
   if not is_instance_valid(person.alert):
    person.alert=Label.new()
    person.alert.text=["!","?!","…"][posmod(person.profile,3)]
    person.alert.position=Vector2(-3,-world.adult_height()-16)
    person.alert.add_theme_color_override("font_color",Color("#ffcb66"))
    person.alert.add_theme_constant_override("outline_size",4)
    person.alert.add_theme_font_size_override("font_size",13)
    person.feet.add_child(person.alert)
  person.alert.visible=detect
  if not detect:person.sprite.face(Vector2.DOWN)

# Reserve a dry spot under the bus stop or along a shopfront on this side.
func rain_stops(storm:bool,shed:Vector2) -> void:
 var spots:Array[Vector2]=[shed+Vector2(-21,2),shed+Vector2(16,2)]
 for door in world.exits.values():
  if door.x<40 or door.x>648:continue
  for dx in [-27,27]:
   spots.append(door+Vector2(dx,0))
 for person in people:
  if person.profile<0:continue
  if not storm:
   if person.cover.is_finite():
    person.cover=Vector2.INF
    plan_walk(person)
   continue
  if person.cover.is_finite():continue
  if person.try_again>0:
   person.try_again-=1
   continue
  var start:=person.feet.position
  var best:=INF
  for point in spots:
   var distance:=start.distance_to(point)
   if distance>=best or not at_clear_spot(point,true) or not clear_line(start,point):continue
   if not room_for(point,person,16):continue
   if people.any(func(other):return other.cover.distance_to(point)<18):continue
   best=distance
   person.cover=point
   person.detour.clear()
  if not person.cover.is_finite():person.try_again=40

var alarm:=0.

func home_routine(person:Resident,dt:float,player:Vector2):
 var current:=person.feet.position
 var mode=person.feet.get_meta("at_home")
 var first=person==people[0]
 var home=world.home_plan
 var target:=Vector2(290 if first else 399,177)
 if mode=="meal":target=home.stool(first)
 elif mode=="sleep":target=home.mat_position(first)
 elif mode=="chat":target=Vector2(322 if first else 367,177)
 var at_table=mode=="meal" and current.is_equal_approx(target)
 person.stopped=current.distance_to(player)<=person.reach
 if person.sprite.sitting>0. or at_table:
  person.sprite.sit(dt,1 if first else -1,at_table)
  if at_table or person.sprite.sitting>0.:return
 person.sprite.rotation=0.
 if person.stopped:
  person.sprite.face(player-current)
  person.sprite.rest(dt,true)
  return
 if current.is_equal_approx(target):
  person.sprite.face(Vector2.DOWN if mode=="sleep" else (Vector2.RIGHT if first else Vector2.LEFT))
  if mode=="sleep":person.sprite.rotation=PI/2. if home.mirrored else -PI/2.
  person.sprite.rest(dt,false)
  return
 if target!=person.home_goal:
  person.home_goal=target
  person.home_path=Routes.path(world,current,target,Routes.PERSON)
 var remaining=HumanWalk.SPEED*dt
 var p:=current
 while remaining>.001 and not person.home_path.is_empty():
  var next=p.move_toward(person.home_path[0],remaining)
  if next==p or not Routes.clear(world,p,next,Routes.PERSON):break
  remaining-=p.distance_to(next)
  p=next
  if p.is_equal_approx(person.home_path[0]):person.home_path.remove_at(0)
 if p!=current:
  person.feet.position=p
  person.feet.z_index=int(p.y)
  person.sprite.walk(p-current)

func update_people(delta: float, player: Vector2) -> void:
 alarm=maxf(0.,alarm-delta)
 for person in people:
  var current := person.feet.position
  if person.feet.has_meta("taken101") or person.feet.has_meta("shopping"):continue
  if person.feet.has_meta("startled"):
   person.sprite.startled=person.alarmed
   person.sprite.rotation=0.
   person.feet.remove_meta("startled")
  if alarm>0 and person.sprite.sitting<=0.:
   person.feet.set_meta("startled",true)
   person.sprite.startled=true
   person.sprite.face(Vector2(300,150)-current if alarm>1.15 else player-current)
   person.sprite.rotation=.065*sin(alarm*22.)*alarm/2.55
   person.sprite.rest(delta,true)
   continue
  if person.alarmed and person.sprite.sitting<=0.:
   person.shock_time+=delta
   var look:=person.sight-current
   var pause:=1.5+float(person.sprite.identity%5)*.21
   var glance:=person.shock_time>pause and fposmod(person.shock_time-pause,3.75)<.65
   if area=="net" and person.action=="guest" and person.shock_time>.38 and person.shock_time<1.25:
    var sidestep:=current.move_toward(Vector2(340,311),delta*48.)
    if room_for(sidestep,person,21.) and sidestep.distance_to(player)>24 and at_clear_spot(sidestep,true) and clear_line(current,sidestep):
     person.feet.position=sidestep
     person.feet.z_index=int(sidestep.y)
     person.sprite.walk(sidestep-current)
     continue
   person.sprite.face(player-current if glance else look)
   var flinch:=clampf(person.shock_time/.36,0.,1.)
   person.sprite.rotation=signf(look.x)*.12*sin(flinch*PI)
   person.sprite.rest(delta,false)
   person.alert.visible=person.shock_time<1.1
   continue
  if person.feet.has_meta("at_home"):
   home_routine(person,delta,player)
   continue
  var was_stopped := person.stopped
  var reach := person.reach if world.is_indoor() else 23.0
  if not world.is_indoor():
   person.sprite.modulate.a = lerpf(0.23,1.0,smoothstep(6,17,current.distance_to(player)))
  person.stopped = current.distance_to(player) <= reach+(5.0 if was_stopped else 0.0)
  if person.stopped:
   person.sprite.face(player-current)
   person.sprite.rest(delta,true)
   continue
  person.sprite.rest(delta,false)
  if person.alarmed:continue
  if person.cover.is_finite():
   var shelter_at:=current.move_toward(person.cover,HumanWalk.SPEED*delta*1.4)
   if current.is_equal_approx(shelter_at):
    person.sprite.face(Vector2.DOWN)
   elif at_clear_spot(shelter_at,true) and clear_line(current,shelter_at) and room_for(shelter_at,person,14):
    person.feet.position=shelter_at
    person.feet.z_index=int(shelter_at.y)
    person.sprite.walk(shelter_at-current)
   elif delta>0:
    person.cover=Vector2.INF
    plan_walk(person)
   continue
  if was_stopped: person.rest=0
  if delta<=0: continue
  if person.rest>0:
   person.rest -= delta
   continue
  if current.is_equal_approx(person.route[person.next_stop]):
   choose_stop(person)
   if person.rest>0: continue
  var target:Vector2=person.route[person.next_stop] if person.detour.is_empty() else person.detour[0]
  var next := current.move_toward(target,HumanWalk.SPEED*person.pace*delta)
  var blocked=not Routes.clear(world,current,next,Vector2.ZERO) if person.profile<0 else (not at_clear_spot(next,true) or not clear_line(current,next))
  if blocked or not room_for(next,person,24 if world.is_indoor() else 19):
   person.sprite.face(target-current)
   person.rest=rng.randf_range(0.6,1.6)
   choose_stop(person)
   continue
  person.feet.position = next
  person.feet.z_index = int(next.y)
  if next.is_equal_approx(target):
   if not person.detour.is_empty():person.detour.remove_at(0)
   if not person.detour.is_empty():
    person.sprite.walk(next-current)
    continue
   person.sprite.face(target-current)
   person.rest=rng.randf_range(0.6,2.2) if person.profile<0 else rng.randf_range(1.4,6.0)
  else:
   person.sprite.walk(next-current)

static func destination(id:int,h:int,day:=1)->String:
 return Calendar.destination(id,h,day)
