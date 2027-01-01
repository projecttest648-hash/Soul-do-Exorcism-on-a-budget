extends RefCounted
## Portable map and bag. Both use the game's existing modal/input lock.
const D=preload("res://scripts/district_data.gd")
const Chart=preload("res://scripts/barangay_map.gd")
const Inventory=preload("res://scripts/inventory.gd")
const Art=preload("res://scripts/case_art.gd")
const Story=preload("res://scripts/story_data.gd")
const Step=Story.Step
const GOLD:=Color("#efca7c")
const MINT:=Color("#8fdec0")
const PAPER:=Color("#edeedf")
const MUTED:=Color("#abc1bb")
var game
var zoom=false
var category=0
var sort_by_name=false
var map_hot
func zoom_map():
 zoom=not zoom
 small_map.scale=Vector2.ONE*(1.5 if zoom else 1.)
 strip.get_node("Zoom").text="1.5" if zoom else "1×"
 if is_instance_valid(glance):glance.arrange()
func pick_group():
 category=(category+1)%4
 bag_page=0
 show_bag()
func arrange():
 sort_by_name=not sort_by_name
 bag_page=0
 show_bag()
func category_labels():
 return [game.life.t("Lahat","All"),game.life.t("Suplay","Supplies"),game.life.t("Gamot","Medicine"),game.life.t("Iba pa","Other")]

func belong(id,market_good:=false):
 if market_good or market_items.has(id):return 1 if id.left(-1) not in ["flowers","books"] else 3
 if id in Inventory.MEDICINE:return 2
 if id in game.life.GOODS:return 1
 return 3
func rename_keys():
 if is_instance_valid(map_hot) and is_instance_valid(bag_button):
  map_hot.text=game.life.t("MAPA  ","MAP  ")+game.vigil.hint(9)
  bag_button.text="BAG  "+game.vigil.hint(8)
var bag_page:=0
var parcels={}
var market_items={}
var visible_count:=0
var glance: Control
var brief_closed:=false
var inventory:=Inventory.new()
var small_map: Chart
var strip: Control
var fold: Button
var bag_button: Button
var alert: Node2D
var unread:=false
var folded:=false
var page:=""
var filtered:=false
var selected:=""
var chosen:=""
var charts:Array[Control]=[]
var root: Control
var route: Node2D

func reset() -> void:
 inventory.restore({})
 market_items.clear()
 brief_closed=false
 folded=false
 category=0
 bag_page=0
 unread=false
 filtered=false
 chosen=""

func clear_scene() -> void:
 page=""
 selected=""
 charts.clear()
 small_map=null
 glance=null
 strip=null
 bag_button=null
 alert=null
 route=null
 root=null
 fold=null

func caption(parent: Control, value: String, rect: Rect2, font:=16, color:=PAPER) -> Label:
 var label:Label=game.text(parent,"",font,color)
 label.clip_text=true
 game.place(label,rect)
 label.text=value
 return label

func button(parent: Control, value: String, rect: Rect2, action: Callable, active:=false, font:=15) -> Button:
 var b:Button=game.button(parent,value,action,active)
 b.custom_minimum_size=Vector2.ZERO
 b.add_theme_font_size_override("font_size",font)
 game.Silay.dress(b,active,4)
 game.place(b,rect)
 return b

func floor_label()->String:
 var id:String=game.world.kind
 if D.hall(id):return id.right(1)+"F"
 if D.school_room(id):return id.left(1)+"F"
 if id in D.LUNTIAN:return str(D.LUNTIAN.find(id)+1)+"F"
 if D.hospital_interior(id):
  var n=D.hospital_floor(id)
  if id=="med_base" or n==0:return "B1"
  if id=="med_roof" or n==5:return "RF"
  return str(n)+"F"
 if id in ["cinema","municipio"]:return "1F"
 if id in D.SCREENS or id in ["ligaya_2f","wing_cinema"]:return "2F"
 if id=="mall" and game.world.design:
  var tag=game.world.design.id.get_slice("_",0)
  return str(game.world.Isidro.FLOORS.find(tag)+1)+"F"
 if id=="eresa_hall":return "1F"
 if id in ["eresa_suite","eresa_landing","eresa_nursery","eresa_library","eresa_chapel"]:return "2F"
 return ""

func hud() -> void:
 strip=Control.new()
 strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
 strip.name="FieldKit"
 game.ui.add_child(strip)
 var map_button:=button(strip,game.life.t("MAPA  ","MAP  ")+game.vigil.hint(9),Rect2(235,24,115,44),toggle.bind("map"),false,14)
 bag_button=button(strip,"BAG  "+game.vigil.hint(8),Rect2(358,24,120,44),toggle.bind("bag"),false,14)
 map_hot=map_button
 for b in [map_button,bag_button]:
  b.focus_mode=Control.FOCUS_NONE
  b.alignment=HORIZONTAL_ALIGNMENT_RIGHT
  for state in ["normal","hover","pressed"]:
   b.get_theme_stylebox(state).content_margin_right=10
  game.mission.item(b,"map" if b==map_button else "bag",Vector2(21,22),0.75)
 alert=game.mission.item(bag_button,"glint",Vector2(9,3),0.82)
 alert.visible=unread
 small_map=Chart.new()
 small_map.name="MiniMap"
 strip.add_child(small_map)
 var upstairs:bool=game.world.wild!=null and game.world.wild.in_manor()
 # Keep the back wall and the outdoor landmarks clear.
 var trail:bool=game.world.kind in ["uwakan","eresa"]
 var compact:bool=upstairs or trail or game.world.home_plan!=null or game.world.kind in D.DOORS
 var map_top:=667 if upstairs or trail or game.world.kind=="palengke" else 77
 game.place(small_map,Rect2(28,map_top,141,79) if compact else Rect2(28,map_top,190,106))
 small_map.setup(game,game.world.kind,true)
 game.Silay.attach(small_map,"corner")
 small_map.picked.connect(toggle)
 var floor_text=floor_label()
 if floor_text!="":
  var badge=caption(small_map,floor_text,Rect2(5,5,35,20),13,GOLD)
  badge.name="Floor"
  badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
  badge.add_theme_stylebox_override("normal",game.style(Color("102531"),Color("806942"),1))
 var fold_x:=172 if map_top==667 else (143 if compact else 192)
 fold=button(strip,"−",Rect2(fold_x,map_top+1,25,24),toggle_fold,false,17)
 fold.focus_mode=Control.FOCUS_NONE
 var mag=button(strip,"1×",Rect2(fold_x,map_top+26,25,24),zoom_map,false,11)
 mag.name="Zoom"
 mag.focus_mode=Control.FOCUS_NONE
 mag.tooltip_text=game.life.t("Palakihin ang mapa","Zoom map")
 glance=preload("res://scripts/quest_glance.gd").new()
 strip.add_child(glance)
 glance.setup(game,map_top==667)
 if zoom:
  zoom=false
  zoom_map()
 fold_map()
 route=Art.new("guide")
 route.z_index=596
 game.world.add_child(route)
 route.hide()

func toggle_fold() -> void:
 folded=not folded
 fold_map()

func fold_map() -> void:
 small_map.visible=not folded
 strip.get_node("Zoom").visible=not folded
 fold.text="+" if folded else "−"
 fold.tooltip_text=tr("Ipakita ang mini-map" if folded else "Itago ang mini-map")
 if is_instance_valid(glance):glance.arrange()

func refresh() -> void:
 var previous:=inventory.items.size()
 inventory.sync(game.quest_step,game.mission.found)
 market_items=game.expansion.market.carried()
 parcels.clear()
 for person in game.life.neighbors.NAMES:
  if game.life.neighbors.mark(person)==2:
   var key="favor_"+str(game.life.neighbors.NAMES.find(person))
   parcels[key]=person
   inventory.items[key]=1
 if previous>0 and inventory.items.size()>previous: unread=true
 if is_instance_valid(alert): alert.visible=unread
 if is_instance_valid(bag_button):
  bag_button.tooltip_text=tr("Mga gamit")+"  ·  "+str(inventory.items.size()+market_items.size())
 if is_instance_valid(small_map):
  small_map.tooltip_text=location()+"  ·  "+tr("Buksan ang mapa")+" [M]"
  small_map.track()
  small_map.queue_redraw()
  glance.refresh()

func track() -> void:
 if not is_instance_valid(small_map): return
 var feet:Vector2=game.actor.position
 var area:=Rect2(small_map.position,small_map.size*small_map.scale).grow_individual(12,5,12,62)
 var under:=area.has_point(feet)
 small_map.modulate.a=0.17 if under and not small_map.get_global_rect().has_point(small_map.get_global_mouse_position()) else 1.0
 if small_map.visible:
  small_map.track()
  glance.track(small_map.target)
 route.hide()
 var optional:bool=(game.vigil.estate.open() and game.vigil.estate.last_completed()<100) or game.vigil.data.pin!="" or game.expansion.has_route() or game.district.tracked!="" or game.city.focus()!="" or game.city.cases.active() or game.ext.target()!=""
 if game.city.cases.hunting or game.mission.locked or (game.quest_step==Step.DONE and not optional and not game.life.cases.ready()): return
 if game.world.wild:return # The manor and forest draw their own beacons.
 var destination:Vector2=small_map.target if small_map.visible else game.district.route_point()
 if not small_map.visible and game.vigil.data.pin!="" and game.vigil.data.pin!=game.world.kind:destination=game.vigil.pin_point()
 if game.world.passage and destination.is_finite():
  destination=game.world.passage.project_exit(destination)
 if not destination.is_finite(): return
 var kind:String=game.world.kind
 var host:bool=kind==game.district.task_contact() if optional else game.mission.needs_host()
 var distance:float=destination.distance_to(feet/2.0)
 if not optional and kind==game.mission.destination() and not host: return
 if host and game.nearby in ["board","npc","district_host"]: return
 if not optional and kind=="hub" and game.nearby==game.mission.destination(): return
 if distance<23: return
 route.position=destination+Vector2(0,-47 if host else (-39 if kind=="hub" else -13))
 if game.world.passage:route.position.y+=game.world.passage.camera_y
 route.show()

func toggle(which: String) -> void:
 if game.mission.locked: return
 if is_instance_valid(game.modal):
  if page=="": return
  if page==which:
   game.close_modal()
   return
 if which=="map":
  selected=game.world.kind
  show_map()
 else: show_bag()

func layout(which:String,title:String) -> void:
 game.mission.learned(game.mission.MAP_OPENED if which=="map" else game.mission.BAG_OPENED)
 if which=="map":
  small_map.track()
  glance.refresh()
 if page!=which: game.mission.sounds.play("zip" if which=="bag" else "page",-4)
 game.close_modal()
 charts.clear()
 page=which
 game.modal=Control.new()
 game.modal.name="FieldKitPanel"
 game.modal.size=Vector2(1376,768)
 game.ui.add_child(game.modal)
 var dim:=ColorRect.new()
 dim.size=game.modal.size
 game.Silay.veil(dim)
 game.modal.add_child(dim)
 var frame:PanelContainer=game.panel(game.modal,Rect2(95,58,1186,652))
 frame.add_theme_stylebox_override("panel",game.Silay.slate(20))
 root=Control.new()
 frame.add_child(root)
 caption(root,title,Rect2(8,4,310 if which=="bag" else 625,40),25,GOLD)
 var other:="bag" if which=="map" else "map"
 button(root,"BAG  "+game.vigil.hint(8) if which=="map" else game.life.t("MAPA  ","MAP  ")+game.vigil.hint(9),Rect2(871,0,136,41),toggle.bind(other))
 button(root,tr("Isara")+"  [Esc]",Rect2(1016,0,124,41),game.close_modal)
 game.menu_rule(root,Rect2(6,56,1134,1),Color("#385556"))
 game.menu_rule(root,Rect2(6,55,76,2),GOLD)

func location() -> String:
 var kind:String=game.world.kind
 if game.world.wild or D.extra(kind): return game.district.label(kind)
 if kind=="hub": return tr("Kanto ni Aling Nena")
 if kind=="apartment_map": return tr("Mga bahay")
 if kind==game.origin().room: return tr(game.origin().home)
 return tr(Chart.NAMES.get(kind,kind))

func show_map(local:=false) -> void:
 if game.world.wild:
  layout("map",location().to_upper())
  var local_map:=Chart.new()
  root.add_child(local_map)
  game.place(local_map,Rect2(6,96,809,452))
  local_map.setup(game,game.world.kind,false)
  var wild=game.world.wild
  if game.vigil.estate.open():
   button(root,"Hasyenda Eresa   "+game.vigil.hint(15),Rect2(845,561,280,38),game.vigil.estate.desk)
  if wild.area=="eresa_landing":
   caption(root,game.life.t("MULA SA KALIWA","FROM LEFT TO RIGHT"),Rect2(845,104,285,30),18,GOLD)
   var row:=0
   for door in wild.DOORS:
    caption(root,"%d   ·   "%(row+1)+game.district.label(door),Rect2(845,148+row*40,289,34),16,MINT)
    row+=1
   caption(root,game.life.t("Lumapit sa pinto at pindutin ang E. Sa gitna ang hagdan pababa.","Approach a door and press E. Take the center stairs to go down."),Rect2(845,321,269,99),16,PAPER)
   return
  caption(root,game.life.t("MGA DAAN","PATHS"),Rect2(845,104,285,30),18,GOLD)
  var exits:Array=[]
  var guide=game.life.t("Ang ilaw ay sumusunod sa iyong tingin. Sundan ang landas hanggang sa dulo para makatawid.","The light follows your gaze. Walk to the end of the trail to cross.")
  if wild.area=="eresa_hall":
   exits.append(game.life.t("Hagdan  ·  Ikalawang palapag","Stairs  ·  Second floor"))
   exits.append(game.life.t("Timog  ·  Bakuran","South  ·  Grounds"))
   if game.vigil.estate.open() and game.vigil.estate.x.n>=6:exits.append(game.life.t("Kaliwa ng hagdan  ·  Silong","Left of stairs  ·  Cellar"))
   guide=game.life.t("Umakyat sa gitnang hagdan para makarating sa mga kuwarto.","Climb the central staircase to reach the rooms upstairs.")
  elif wild.area in wild.ROOMS:
   exits.append(game.life.t("Timog  ·  Pasilyo sa itaas","South  ·  Upstairs corridor"))
   guide=game.life.t("Siyasatin ang mga gamit. Sa pasilyo, bumaba sa gitnang hagdan para makabalik sa bulwagan.","Inspect the objects. From the corridor, take the middle stairs back to the hall.")
  else:
   var gates=wild.GATES[wild.area]
   exits.append(game.district.trail_hint(Vector2(gates[0],40)))
   exits.append(game.district.trail_hint(Vector2(gates[1],350)))
   if wild.area=="eresa":exits.append(game.life.t("E  ·  Pumasok sa mansiyon","E  ·  Enter the manor"))
  for i in exits.size():caption(root,exits[i],Rect2(845,147+45*i,290,44),16,MINT)
  caption(root,guide,Rect2(845,310,269,116),16,PAPER)
  caption(root,game.life.t("Berde  ·  Mga daan at pasukan","Mint  ·  Trails and entrances"),Rect2(845,445,280,48),15,MINT)
  caption(root,game.life.t("Ginto  ·  Siyasatin","Gold  ·  Inspect")+"  "+game.vigil.hint(5),Rect2(845,497,280,48),15,GOLD)
  return
 if D.district(game.world.kind) in D.NEW_STREETS:game.expansion.atlas();return
 if not local and D.district(game.world.kind) in D.EXTENDED:
  game.district.outskirts()
  return
 if not local and D.extra(game.world.kind) and game.world.kind not in game.expansion.community.HOMES:
  if D.district(game.world.kind) in ["avenida","central","rosario","bridge"]:game.district.east()
  else:game.district.regional()
  return
 layout("map",tr("MAPA NG BARANGAY"))
 button(root,game.life.t("LABAS","OUTSKIRTS"),Rect2(396,0,148,41),game.district.outskirts)
 button(root,tr("BAYAN"),Rect2(553,0,145,41),game.district.regional)
 button(root,tr("Ipakita lahat" if filtered else "Bukas lang"),Rect2(707,0,155,41),filter_map)
 if selected=="" or (D.extra(selected) and selected not in game.expansion.community.HOMES): selected="hub"
 caption(root,tr("Mga bahay").to_upper()+"     ·     "+game.life.t("Hilaga papuntang Gubat ng mga Uwak","North to Crow Woods"),Rect2(6,71,555,27),16,MINT)
 caption(root,tr("Kanto ni Aling Nena").to_upper()+"     ·     "+game.life.t("Timog papuntang Hasyenda Eresa","South to Eresa Estate"),Rect2(581,71,555,27),16,MINT)
 for index in 2:
  var chart:=Chart.new()
  root.add_child(chart)
  game.place(chart,Rect2(6+575*index,102,559,312))
  chart.setup(game,"apartment_map" if index==0 else "hub",false,filtered)
  chart.selected=selected
  chart.picked.connect(select_place)
  charts.append(chart)
 button(root,game.life.t("Ipako","Pin route") if game.vigil.data.pin=="" else game.district.label(game.vigil.data.pin),Rect2(8,422,189,38),game.vigil.pins)
 button(root,game.life.t("Sa Laot","At Sea") if game.vigil.estate.resolved() else game.life.t("Hasyenda Eresa","Eresa Estate") if game.vigil.estate.open() else game.life.t("Silangan","East district"),Rect2(207,422,178,38),game.vigil.book.index_page)
 var brief=glance.info
 caption(root,brief.code+"  ·  "+brief.place,Rect2(400,417,348,48),15,GOLD)
 caption(root,tr("Ipinapakita ang mga puwedeng puntahan." if filtered else "Kandado  ·  Saradong bahay o susunod na gawain"),Rect2(759,428,380,41),14,MUTED)
 var detail:PanelContainer=game.panel(root,Rect2(6,466,1134,137))
 var c:=Control.new()
 detail.add_child(c)
 var info:=place_info(selected)
 caption(c,info[0],Rect2(0,0,450,32),18,MINT)
 caption(c,info[1],Rect2(0,34,450,72),16,PAPER)
 game.menu_rule(c,Rect2(475,2,1,94),Color("#3e5958"))
 var heading=tr("TAPOS NA" if game.vigil.estate.plus_ready() and brief.code=="100" else "SUSUNOD NA HAKBANG")
 if brief.hours!="":heading+="  ·  "+brief.hours
 if brief.via!="":heading+="  ·  "+brief.via
 caption(c,heading,Rect2(504,2,578,24),14,GOLD)
 caption(c,brief.task,Rect2(504,30,577,76),17)
 if not filtered and (game.mission.found & 2):
  var school:=button(root,tr("Lumang paaralan")+"  ·  "+tr("Bukas" if game.life.cases.school_open() else "Sarado"),Rect2(185,0,202,41),select_place.bind("school"),selected=="school",14)
  school.tooltip_text=place_info("school")[1]

func select_place(id: String) -> void:
 selected=id
 show_map(true)

func filter_map() -> void:
 filtered=not filtered
 selected=game.world.kind
 show_map(true)

func place_info(id: String) -> Array:
 if id=="school" and game.life.cases.school_open():return [tr("Lumang paaralan"),game.life.t("Sa silangan, sa tapat ng tulay.","East of town, by the river bridge.")]
 if id=="school": return [tr("Lumang paaralan")+"  ·  "+tr("Sarado"),tr("Hindi pa bukas ang paaralan sa kabanatang ito.")]
 if id in game.expansion.community.HOMES:return [game.district.label(id),game.life.t("Pumasok at kilalanin ang pamilya.","Visit the family and learn their story.")]
 if id==game.origin().room: return [location_for_home(),tr("Dito ka nakatira. Makakapagpahinga at makakapag-save ka sa loob.")]
 if id=="apartment_map": return [tr("Mga bahay"),tr("Hanapin ang kanang dulo ng kalsada para makarating sa kanto.")]
 if id=="hub": return [tr("Kanto ni Aling Nena"),tr("Bumalik sa mga bahay sa kaliwa ng kalsada.")]
 if not Chart.HUB.has(id): return [tr("Pribadong bahay")+"  ·  "+tr("Sarado"),tr("Pribadong tahanan ito. Ang bahay ng napili mong karakter lang ang puwedeng pasukin.")]
 if id in game.expansion.HOURS and game.expansion.closed(id):return [tr(Chart.NAMES[id])+"   ·   "+tr("Sarado"),game.expansion.schedule(id)]
 var place:=tr(Chart.NAMES[id])+"  ·  "+tr("Bukas")
 if id=="home": return [place,tr("Bumalik sa mga bahay sa kaliwa ng kalsada.")]
 for i in range(game.quest_step,Step.DONE):
  if Story.TASKS[i][2]!=id: continue
  if i>game.quest_step:
   return [place,tr("Nakakandado pa ang gawain. Tapusin muna ang hakbang na ito.")+"  "+game.checklist.caption(i-1)+"  ·  "+tr(Story.TASKS[i-1][1])]
  if id=="court" and not game.time_button.is_night and i in [Step.FIRST,Step.ELENA]:
   return [place,tr("Bukas ang court. Sa gabi lang puwedeng ituloy ang misyon dito.")]
  return [place,tr(Story.OBJECTIVES[i])]
 return [place,tr("Bukas ang lugar. Tapos na ang gawain dito.")]

func location_for_home() -> String:
 return tr(game.origin().home)+"  ·  "+tr("Bukas")

func change_bag(direction):
 bag_page+=direction
 show_bag()

func record(id):
 if market_items.has(id):return game.expansion.market.entry(id)
 if not parcels.has(id):return Inventory.ITEMS[id]
 var who=parcels[id]
 return ["envelope",game.life.neighbors.item(who).capitalize(),who+"   /   "+game.life.neighbors.whereabouts(who)+"\n"+game.life.t("Kausapin siya gamit ang E para tapusin ang pakiusap.","Speak with them using E to complete the favor.")]

func quantity(id):
 return market_items.get(id,inventory.items.get(id,0))

func supplies() -> void:
 category=0 if category==1 else 1
 bag_page=0
 show_bag()

func show_bag() -> void:
 refresh()
 var focus_purchase=unread and (chosen in market_items or chosen in Inventory.STACKABLE)
 unread=false
 alert.hide()
 layout("bag",tr("BAG   /   %s") % game.player_name)
 button(root,game.expansion.gear_caption(),Rect2(324,0,217,41),game.expansion.cycle_gear)
 button(root,game.life.t("Bayong","Market bag"),Rect2(551,0,134,41),game.expansion.market.bag)
 caption(root,"₱%d" % game.coins,Rect2(695,6,145,32),21,MINT)
 if not inventory.items.has(chosen) and not market_items.has(chosen): chosen="map"
 var i:=0
 var groups=category_labels()
 button(root,groups[category],Rect2(408,65,130,39),pick_group,category!=0)
 button(root,"A–Z" if not sort_by_name else game.life.t("Dami","Count"),Rect2(546,65,113,39),arrange)
 button(root,game.life.t("Kagamitan","Equipment"),Rect2(7,569,130,41),game.vigil.equipment)
 button(root,groups[0 if category==1 else 1],Rect2(145,569,121,41),supplies)
 button(root,game.life.t("Baon  7–9","Quick slots 7–9"),Rect2(274,569,154,41),game.vigil.estate.town.belt)
 if game.vigil.estate.open():
  button(root,game.life.t("Mga tala","Archive"),Rect2(436,569,107,41),game.vigil.journal)
  button(root,game.life.t("Katibayan","Evidence"),Rect2(551,569,113,41),game.vigil.estate.desk)
 else:button(root,game.life.t("Mga tala","Archive"),Rect2(436,569,228,41),game.vigil.journal)
 game.Silay.attach(root,"bag",game)
 var ids=parcels.keys()
 ids.append_array(market_items.keys())
 for key in inventory.items:
  if not key in parcels:ids.append(key)
 if category!=0:ids=ids.filter(func(id):return belong(id)==category)
 if sort_by_name:ids.sort_custom(func(a,b):return tr(record(a)[1])<tr(record(b)[1]))
 else:ids.sort_custom(func(a,b):return quantity(a)>quantity(b))
 visible_count=ids.size()
 var total=inventory.items.size()+market_items.size()
 var count=str(total) if category==0 else "%d/%d"%[visible_count,total]
 caption(root,tr("Mga gamit").to_upper()+"    ·    "+count+"     ·    "+game.expansion.iv.carry_label(),Rect2(7,74,396,27),16,MINT)
 var pages=maxi(1,ceili(ids.size()/16.0))
 if focus_purchase and chosen in ids:bag_page=floori(ids.find(chosen)/16.0)
 bag_page=clampi(bag_page,0,pages-1)
 if ids.is_empty():
  caption(root,game.life.t("Walang laman ang kategoryang ito.","No items in this category."),Rect2(12,156,600,40),18,MUTED)
  return
 if not chosen in ids.slice(bag_page*16,(bag_page+1)*16):chosen=ids[bag_page*16]
 if pages>1:
  if bag_page>0:button(root,game.life.t("Nakaraan","Previous"),Rect2(7,516,180,48),change_bag.bind(-1))
  if bag_page<pages-1:button(root,game.life.t("Susunod","Next"),Rect2(484,516,180,48),change_bag.bind(1))
  caption(root,"%d / %d"%[bag_page+1,pages],Rect2(302,519,120,42),17,MINT)
 for id in ids.slice(bag_page*16,(bag_page+1)*16):
  var data:Array=record(id)
  var x:=6+(i%4)*168
  var y:=109+(int(i/4.0))*98
  var cell:=button(root,"",Rect2(x,y,158,91),select_item.bind(id))
  cell.name="Slot_"+id
  game.Silay.attach(cell,"cell")
  cell.tooltip_text=tr(data[1])
  if id==chosen: cell.add_theme_stylebox_override("normal",game.style(Color("#123b49"),MINT,4))
  var type_code=belong(id)
  var stripe=[MINT,Color("edbf6c"),Color("eb9990"),Color("91c2dd")][type_code]
  game.menu_rule(cell,Rect2(10,10,3,16),stripe)
  game.mission.item(cell,data[0],Vector2(79,28),1.5 if data[0]=="envelope" else 1.36)
  var l:=caption(cell,data[1],Rect2(4,52,150,37),14,GOLD if id==chosen else PAPER)
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  if quantity(id)>1: caption(cell,"×%d" % quantity(id),Rect2(107,6,48,26),14,MINT)
  i+=1
 var detail:PanelContainer=game.panel(root,Rect2(702,78,438,516))
 game.Silay.attach(detail,"detail")
 var c:=Control.new()
 detail.add_child(c)
 var content:Array=record(chosen)
 var type_txt=game.life.t("Gabay","Guide") if chosen in ["map","notes"] else category_labels()[belong(chosen)]
 var kind_tag=caption(c,type_txt.to_upper(),Rect2(11,5,210,26),14,MINT)
 kind_tag.add_theme_font_override("font",game.Silay.bold())
 var amount_label=caption(c,"×"+str(quantity(chosen)),Rect2(300,5,86,26),16,GOLD)
 amount_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 game.mission.item(c,content[0],Vector2(201,106),3.0 if content[0]=="envelope" else 4.1)
 var name_label:=caption(c,content[1],Rect2(2,188,398,61),23,GOLD)
 name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 game.menu_rule(c,Rect2(21,239,360,1),Color("#425e5c"))
 var tip={"map":["Piliin ang lugar at itakda ang ruta. Makikita sa mini-map ang susunod na daan.","Choose a place and pin the route. The mini-map shows the next turn."],"notes":["Dito nakalista ang mga nakalap mong ebidensiya at ang susunod na dapat siyasatin.","Review your evidence and see what to investigate next."],"bread":["Lakas +28. Kainin kapag pagod ka na sa paglalakad.","Energy +28. Eat after a long walk."],"cell":["Dagdag na tatlong karga para sa gamit sa pagsisiyasat.","Adds three charges to investigation equipment."]}
 var detail_text=game.life.t(tip[chosen][0],tip[chosen][1]) if tip.has(chosen) else content[2]
 var desc:=caption(c,detail_text,Rect2(12,261,380,132),17,PAPER)
 desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 if market_items.has(chosen):
  var shop=game.expansion.market
  var stall=chosen.left(-1)
  button(c,shop.action(stall),Rect2(10,405,382,56),shop.use.bind(stall,int(chosen.right(1)),false,0,true),true,17)
 elif chosen in parcels:
  button(c,game.life.t("Sundan sa mapa","Track on map"),Rect2(10,405,382,56),game.city.phone.track.bind(parcels[chosen]),true,17)
 elif chosen in Inventory.MEDICINE:
  var needed=game.life.needs_remedy(chosen)
  var use=button(c,game.life.t("Gamitin","Use") if needed else game.life.t("Hindi pa kailangan","Not needed now"),Rect2(10,405,382,56),game.life.use_remedy.bind(chosen),needed,17)
  use.disabled=not needed
 elif chosen in game.life.GOODS:
  button(c,game.life.t("Gamitin","Use"),Rect2(10,405,382,56),game.life.consume.bind(chosen),true,17)
 elif chosen=="map":
  button(c,"Buksan ang mapa",Rect2(10,405,382,56),toggle.bind("map"),true,17)
 elif chosen=="notes":
  button(c,"Basahin ang kuwaderno",Rect2(10,405,382,56),open_notes,true,17)
 else:
  var l:=caption(c,"Piliin ang gamit para basahin ang detalye.",Rect2(9,422,384,45),14,MUTED)
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func open_notes() -> void:
 game.close_modal()
 game.notebook()

func select_item(id:String) -> void:
 if id==chosen and id=="map":
  toggle("map")
  return
 if id==chosen and id=="notes":
  open_notes()
  return
 chosen=id
 show_bag()
