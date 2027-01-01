extends "res://scripts/townsfolk.gd"

const D=preload("res://scripts/district_data.gd")
# Quest contacts stay available regardless of the hour, even on the night shift.
func populate(key: String, map, host_id: int) -> void:
 setup(map)
 if map.design and map.design.id!=key:return
 # The screening rooms have reserved seats and no roaming crowd.
 if key in D.UNITS or D.restroom(key):return
 if key in D.SCREENS or key in ["ligaya_2f","campo_lane"]:return
 if key=="cinema":
  var clerk=D.ROOMS[key]
  add_host(0,map.host_path,clerk[2],clerk[3],"district_host",60.0)
  return
 if key in D.ROOMS:
  var data:Array=D.ROOMS[key]
  var index:=D.ROOMS.keys().find(key)
  var look:int=[0,5,4,7,5,0,6,5,2,7,4,6,5,4,7,5,3,0,6,2,4,0,7,3,5,0,5,3][index%28]
  if key in ["cemetery","wing_cemetery"]:
   add_host(HumanWalk.Look.EDDIE,map.host_path,data[2],data[3],"district_host",42.0)
   dress(people[0].sprite,6)
   people[0].sprite.material.set_shader_parameter("shirt",Color("819775"))
   return
  if key in ["church","wing_church"]:
   add_host(HumanWalk.Look.LITA,map.host_path,data[2],data[3],"district_host",48.0)
   dress(people[0].sprite,6)
   people[0].sprite.material.set_shader_parameter("shirt",Color("af8098"))
   return
  if not map.host_path.is_empty():
   var actor:int={"municipio":5,"kapehan":3,"civil":7,"treasury":4,"welfare":5,"permits":0,"engineering":2,"mayor":5}.get(key,look)
   if key=="precinct":actor=HumanWalk.Look.EDDIE
   elif D.patient(key):actor=D.look(key)
   elif key=="doctor_office":actor=HumanWalk.Look.NENA
   elif key in D.HOSPITAL or key=="triage_er":actor=5
   add_host(actor,map.host_path,data[2],data[3],"district_host",62.0 if key in ["police","hospital","municipio","botika"] else 56.0)
   if key=="convent":
    people[0].sprite.set_identity(16)
    map.design.VenueCast.robes(people[0].sprite,true)
   if key=="doctor_office":preload("res://scripts/ward_props.gd").equip_doctor(people[0].sprite)
   if D.patient(key):
    people[0].sprite.hide()
    people[0].feet.get_child(0).hide()
    return
   dress(people[0].sprite,(index*7)%NEIGHBORS.size())
   people[0].sprite.material.set_shader_parameter("shirt",Color("3e6587" if key=="precinct" else "e3faf6" if key=="doctor_office" else ("f7ead6" if key!="kapehan" else "bc7654")))
   return
  if key=="botika":
   var counter:Vector2=map.npc_positions.botika
   add_host(HumanWalk.Look.LITA,[counter,counter+Vector2(43,0),counter+Vector2(-24,0)],data[2],data[3],"district_host",56.0)
   dress(people[0].sprite,6)
   people[0].sprite.material.set_shader_parameter("shirt",Color("e5f6ec"))
   return
  if map.home_plan:
   # Keep the middle aisle and the two case markers free during visits.
   var k=map.home_plan.FAMILY.find(key)
   var host_look:int=[HumanWalk.Look.LITA,HumanWalk.Look.NENA,HumanWalk.Look.EDDIE,HumanWalk.Look.EDDIE,HumanWalk.Look.LITA,HumanWalk.Look.NENA,HumanWalk.Look.EDDIE,HumanWalk.Look.EDDIE,HumanWalk.Look.LITA][k]
   add_host(host_look,[map.npc_positions[key],Vector2(297,235),Vector2(311,268)],data[2],data[3],"district_host",36.0)
   add_host([1,4,2,3,6,1,3,5,4][k],[Vector2(399,177),Vector2(395,262),Vector2(389,180)],["Lina","Toto","Luis","Toni","Dino","Mila","Nilo","Nina","Joey"][k],"","relative101",28)
   people[1].sprite.set_identity(HumanWalk.FAMILY[k])
  else:
   add_host(look,[Vector2(333,178),Vector2(356,228),Vector2(333,256)],data[2],data[3],"district_host",45.0)
  dress(people[0].sprite,(index*7)%NEIGHBORS.size())
  return
 if host_id<0: return
 var start: Vector2 = world.npc_positions[area]
 match key:
  "hall":
   add_host(host_id,[start,Vector2(303,start.y),Vector2(388,start.y)],"Dado","May ipapakita ako sa Raket Board.","board",62.0)
  "store":
   add_host(host_id,[start,Vector2(226,start.y),Vector2(287,start.y)],"Aling Nena","Ikaw ba ang pinapunta ni Dado?","npc",60.0)
  "hardware":
   add_host(host_id,[start,Vector2(322,144),Vector2(365,144)],"Mang Eddie","Sandali, ibababa ko muna ang tools.","npc",64.0)
  "junk":
   add_host(host_id,[start,Vector2(394,180),Vector2(443,193),Vector2(436,231)],"Mang Boy","Naghahanap ka ba ng lumang talaan?","npc")

func add_host(id: int, route: Array[Vector2], who: String, line: String, action: String, reach := 40.0) -> void:
 var person := add_resident(id,route[0],who,line)
 person.route = route
 person.action = action
 person.reach = reach

func visitors(h:int) -> int:
 if world.design and (world.design.id!=area or area in ["center7","garage90","busport","pier","fair"]):return 0
 if D.patient(area) or D.restroom(area) or area in D.UNITS or area in ["triage_er","doctor_office"]:return 0
 if area in ["net","precinct"]:return 1 if 8<=h and h<20 else 0
 if area in D.HOSPITAL:
  if area=="hospital":return 2 if h>=7 and h<19 else 1
  return 1 if h>=9 and h<18 else 0
 return super.visitors(h)

func at_clear_spot(p: Vector2, passing:=false) -> bool:
 if D.hall(area) and p.y<280 and (p.x<192 or p.x>496):return false
 if area=="hardware" and p.y<189:return false
 if area in ["church","wing_church"] and absf(p.x-344)<44:return false
 if area in ["cemetery","wing_cemetery"] and absf(p.x-344)<41:return false
 if area=="cemetery" and world.design and not (p.y>=166 and p.y<=210):return false
 if area in D.HOSPITAL and (p.y<168 or absf(p.x-344)<35 or p.distance_to(Vector2(550,241))<46):return false
 if area in D.LUNTIAN and D.LIFT_ZONE.grow(12).has_point(p):return false
 if area=="terminal" and (p.y<277 or absf(p.x-344)<69):return false
 if area=="municipio" and (p.y<234 or absf(p.x-344)<37 or (p.y<320 and (p.x<279 or p.x>409))):return false
 if area=="net" and (p.x<303 or p.y<250):return false
 if area=="hall" and p.y<208:return false
 if area=="store" and p.y<233:return false
 return super.at_clear_spot(p,passing)

func blocks(point: Vector2) -> bool:
 for person in people:
  if not person.feet.visible:continue
  var distance := (person.feet.position-point).abs()
  if distance.x < 8.0 and distance.y < 5.0: return true
 return false
