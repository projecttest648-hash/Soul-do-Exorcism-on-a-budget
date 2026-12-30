extends RefCounted
## Three independent runs. The old chapter file is a read-only fallback for slot one.
const LEGACY="user://soul_do_chapter1.json"
var slot:=0
var g
var elapsed:=0.0
var loading:=false
var notice:Label

func t(a,b):
 return b if g.language=="en" else a

func path(i:int) -> String:
 return "user://san_isidro_%d.json"%i

# The same checks protect local reads, backup rotation and portable copies.
func whole(value,low:int,high:int) -> bool:
 return (value is int or value is float) and is_finite(value) and value>=low and value<=high and int(value)==value

func valid(data,allow_legacy:=false) -> bool:
 if not data is Dictionary or not whole(data.get("quest"),0,12):return false
 if data.get("role","Raketero") not in g.ROLES:return false
 var version=data.get("version",0)
 if not whole(version,0,9):return false
 for k in ["case","bag","life","season","district","city"]:
  if data.has(k) and not data[k] is Dictionary:return false
 for k in ["coins","x","y","minutes","court_seconds"]:
  if data.has(k) and (not (data[k] is int or data[k] is float) or not is_finite(data[k])):return false
 if data.has("district"):
  var area=data.district
  for k in ["x","y"]:
   if area.has(k) and (not (area[k] is int or area[k] is float) or not is_finite(area[k])):return false
  if not area.get("jobs",{}) is Dictionary:return false
  for job in area.get("jobs",{}).values():
   if not whole(job,0,2):return false
 if data.has("feet"):
  if not data.feet is Array or data.feet.size()!=2:return false
  for v in data.feet:
   if not (v is int or v is float) or not is_finite(v):return false
 if version<8:
  return allow_legacy and not data.has("season") and data.has("role") and data.has("name") and data.has("coins") and data.name is String
 if version==9:
  for k in ["salina","city","feet","coins","name","where","minutes","case","bag","district","gabi"]:
   if not data.has(k):return false
  if not data.name is String or not data.where is String or not g.vigil.valid(data.gabi):return false
 if not data.has("role") or not data.has("life") or not data.has("season"):return false
 if data.has("city"):
  var city=data.city
  if not whole(city.get("arc",-1),-1,18) or not whole(city.get("verdict",-1),-1,2):return false
  if not city.get("photos",{}) is Dictionary or city.get("photos",{}).size()>16:return false
  for stamp in city.get("photos",{}).values():
   if not str(stamp).is_valid_int():return false
  if not city.get("mail",[]) is Array or not city.get("layouts",{}) is Dictionary:return false
  for letter in city.get("mail",[]):
   if not letter is Array or letter.size()!=4 or not letter[0] is String or not letter[1] is String:return false
   if not whole(letter[2],0,2147483647) or not whole(letter[3],0,1440):return false
  for coord in city.get("layouts",{}).values():
   if not coord is Array or coord.size()!=2 or not whole(coord[0],0,688) or not whole(coord[1],0,384):return false
 var life=data.life
 for k in ["gear","skills","jobs","scans","clues"]:
  if not life.get(k) is Array:return false
 for k in ["friends","gift","choices"]:
  if not life.get(k) is Dictionary:return false
 if life.gear.size()!=3 or not whole(life.get("personal"),0,2):return false
 for value in life.gear:
  if not whole(value,1,3):return false
 for value in life.skills:
  if not whole(value,0,5):return false
 for k in ["day","xp","energy","fear","q","rep","battery","tool"]:
  if not (life.get(k) is int or life.get(k) is float) or not is_finite(life[k]):return false
 if not whole(life.q,0,g.life.cases.STEPS.size()) or not whole(life.tool,0,2):return false
 for scan in life.scans:
  if not whole(scan,0,g.life.cases.STEPS.size()-1):return false
 for amount in life.friends.values():
  if not whole(amount,-2147483647,2147483647):return false
 if data.has("salina") and not g.expansion.valid(data.salina,life.day):return false
 var x=data.season
 if not whole(x.get("ride",0),0,3):return false
 for k in ["ranks","goods","badges","living","gear","visits","asked","jobs","vows"]:
  if not x.get(k) is Array:return false
 if x.ranks.size()!=3 or x.goods.size()!=8:return false
 for job in x.jobs:
  if not whole(job,4,5):return false
 for value in x.ranks:
  if not whole(value,0,4):return false
 for value in x.goods:
  if not whole(value,0,2147483647):return false
 var limits={"hard":2,"shirt":8,"charm":4,"hair":7,"paint":2,"q3":10,"mem":3}
 for k in limits:
  if not whole(x.get(k),0,limits[k]):return false
 if x.has("errands"):
  if not x.errands is Dictionary:return false
  for person in x.errands:
   if not person is String or not whole(x.errands[person],1,3):return false
 return x.get("final","") in ["","alarm","veil","mercy"]

func read_file(p:String) -> Dictionary:
 if not FileAccess.file_exists(p): return {}
 var json:=JSON.new()
 if json.parse(FileAccess.get_file_as_string(p))!=OK:return {}
 var data=json.data
 if valid(data,true):return data
 return {}

func read_slot(i:int) -> Dictionary:
 if i<1 or i>3: return {}
 var p:=path(i)
 for key in [p,"snapshot",p+".bak"]:
  var data:Dictionary=g.ext.input.archive.recover(i) if key=="snapshot" else read_file(key)
  if not data.is_empty(): return data
 for j in 3:
  var old=g.ext.input.archive.unpack(g.ext.input.archive.history(i,j))
  if not old.is_empty():
   var restored:Dictionary=g.ext.input.archive.rebuild(old,false)
   if not restored.is_empty():return restored
 return read_file(LEGACY) if i==1 else {}

func any_save() -> bool:
 for i in range(1,4):
  if not read_slot(i).is_empty(): return true
 return false

# Resolve progress from this slot, even while another run is active.
func case_number(d:Dictionary) -> int:
 if int(d.get("quest",0))<12:return 1
 if int(d.get("life",{}).get("q",0))<11:return 2
 var q3=int(d.get("season",{}).get("q3",0))
 if q3<7:return 3
 if q3<10:return 4
 var arc=int(d.get("city",{}).get("arc",-1))
 if arc<18:return clampi(5+floori(arc/3.0),5,10)
 var chapter=d.get("salina",{})
 var run=d.get("gabi",{})
 var estate=run.get("eresa",{})
 var start=11
 for count in [chapter.get("case",0),chapter.get("chapter",0),chapter.get("book",0),run.get("episode",0),estate.get("n",0),estate.get("coast",0),estate.get("radio",0),estate.get("uling",0),estate.get("finale",0)]:
  if int(count)<10:return start+maxi(0,int(count))
  start+=10
 return 100

func show(mode:String) -> void:
 var box=g.mission.card(t("Mga save","Save slots"),792)
 g.modal.name="SaveSlots"
 g.text(box,{"new":t("Saan magsisimula ang bagong kuwento?","Choose a slot for your new story."),"load":t("Piliin ang kuwentong itutuloy.","Choose a story to continue."),"copy":t("Dito na rin mapupunta ang mga susunod na autosave.","Future autosaves will use the selected slot.")}[mode],18,g.MINT)
 for i in range(1,4):
  var data:=read_slot(i)
  var title:String=t("Bakante","Empty")
  if not data.is_empty():
   var life=data.get("life",{})
   var ch:=case_number(data)
   title="%s    ·    %s    /    %s %d    ·    %03d    ·    ₱%d"%[str(data.get("name","")).left(16),g.tr(str(data.get("role","Raketero"))),t("Araw","Day"),int(life.get("day",1)),ch,int(data.get("coins",120))]
  if FileAccess.file_exists(path(i)) and read_file(path(i)).is_empty():
   title=t("Sirang save","Damaged save") if data.is_empty() else t("Reserba   ·   ","Backup   ·   ")+title
  var btn=g.button(box,"",choose.bind(mode,i),i==slot)
  g.vigil.slot_card(btn,i,title,data)
  g.Silay.attach(btn,"slot")
  btn.name="Slot%d"%i
  btn.custom_minimum_size.y=84
  btn.add_theme_font_size_override("font_size",17)
  btn.disabled=mode=="load" and data.is_empty()
 g.text(box,t("Autosave bawat minuto, sa mahalagang gawain at sa paglipat ng lugar.","Autosaves every minute, at milestones and between areas."),15,g.MUTED)
 g.button(box,t("Lokal na reserba at paglipat","Local recovery and transfer"),g.ext.input.archive.panel)
 g.button(box,t("Bumalik","Back"),g.close_modal)

func choose(mode:String,i:int) -> void:
 if mode!="load" and not (mode=="copy" and slot==i) and (not read_slot(i).is_empty() or FileAccess.file_exists(path(i))):
  var box=g.mission.card(t("Palitan ang save %d?","Replace save %d?")%i,670)
  g.text(box,t("Mapapalitan ang kasalukuyang progreso sa slot na ito sa susunod na pag-save.","Saving here will replace this slot’s current progress."),19)
  g.button(box,t("Pumili ng ibang slot","Choose another slot"),show.bind(mode),true)
  g.button(box,t("Palitan","Replace"),activate.bind(mode,i))
 else: activate(mode,i)

func activate(mode:String,i:int) -> void:
 var previous:=slot
 var previous_elapsed:=elapsed
 g.close_modal()
 slot=i
 elapsed=0
 if mode=="new":g.start_intro()
 elif mode=="copy":
  if not g.save_progress():
   slot=previous
   elapsed=previous_elapsed
 elif not g.load_progress():
  slot=previous
  elapsed=previous_elapsed
  g.life.toast(t("Hindi mabasa ang save. Subukan ang lokal na reserba.","Could not load this save. Try local recovery."))

func active() -> bool:
 return slot>0 and not loading and is_instance_valid(g.time_button) and not g.district.travelling and not g.life.match_game.active

func tick(dt:float) -> void:
 if not active():return
 elapsed+=dt
 if elapsed>=60 and not g.mission.locked:
  # Do not write and allocate an error toast every frame on a full disk.
  if not g.save_progress(true):elapsed=45.

func commit(data:Dictionary) -> bool:
 if slot<1 or slot>3 or not valid(data):return false
 var p:=path(slot)
 var temp:=p+".tmp"
 var backup:=p+".bak"
 var f:=FileAccess.open(temp,FileAccess.WRITE)
 if f==null: return false
 f.store_string(JSON.stringify(data))
 f.flush()
 var ok:=f.get_error()==OK
 f.close()
 if not ok or read_file(temp).is_empty(): return false
 if FileAccess.file_exists(p):
  if not read_file(p).is_empty():
   if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup)!=OK: return false
   if DirAccess.rename_absolute(p,backup)!=OK: return false
  elif DirAccess.rename_absolute(p,p+".bad"+str(Time.get_ticks_msec()))!=OK: return false
 if DirAccess.rename_absolute(temp,p)!=OK:
  if FileAccess.file_exists(backup):DirAccess.rename_absolute(backup,p)
  return false
 g.ext.input.archive.snapshot(slot,data)
 elapsed=0.0
 return true
