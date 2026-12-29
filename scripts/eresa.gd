extends RefCounted

const D = preload("res://scripts/eresa_data.gd")
const Strip = preload("res://scripts/eresa_strip.gd")
const Hunt = preload("res://scripts/eresa_hunt.gd")
const Memory=preload("res://scripts/eresa_memory.gd")
var burn:
	get:return x.get("burn",0.)
	set(value):x.burn=value
var town=preload("res://scripts/watchnight.gd").new()
var cast=preload("res://scripts/eresa_cast.gd").new()
var finale=preload("res://scripts/finale.gd").new()
var uling=preload("res://scripts/uling.gd").new()
var radio=preload("res://scripts/radyo.gd").new()
var tide=preload("res://scripts/eresa_tide.gd").new()
var g
var v
var x:
	get: return v.data.eresa

func setup(owner):
	v=owner
	g=v.g
	tide.owner=weakref(self)
	radio.owner=weakref(self)
	uling.owner=weakref(self)
	finale.owner=weakref(self)
	town.setup(self)

func fresh():
	return {"finale":0,"testimony":0,"keeper":-1,"uling":0,"rubbing":0,"disclosure":-1,"radio":0,"signal_code":0,"broadcast":-1,"n":0,"evidence":[],"trial":0,"ending":-1,"trail":-1,"memories":0,"relics":0,"coast":0,"capture":0,"verdict":-1,"calm_until":0,"ranks":[1,1,1,1,1,1],"slots":[0,1,2,3,4,5],"last_hide":0,"search_until":0,"errors":0,"haunt":0,"cleansed":0,"photos":0,"exposed":0,"shore":0,"puzzle":{},"bonds":0,"shop":0,"burn":0.,"pairs":0,"album":{},"daily":town.defaults()}

func restore(record):
	tide.board_case=-1
	if not record.has("shore") and record.get("pairs",0)>0:record.shore=5
	town.restore(record)
	record.burn=float(record.get("burn",0.))
	g.ext.input.archive.migrate({"gabi":{"eresa":record}},g.saves.slot)
	record.album=record.get("album",{})
	var current=fresh()
	for key in current:
		if key=="puzzle":
			record.puzzle=record.get("puzzle",{})
			continue
		if key in ["daily","burn","album"]:continue
		if key in ["ranks","slots"]:record[key]=record.get(key,current[key]).map(func(i):return int(i))
		elif key!="evidence":record[key]=int(record.get(key,current[key]))


func valid(record,episode):
	if not record is Dictionary or not record.get("evidence") is Array:return false
	if not radio.valid(record) or not uling.valid(record) or not finale.valid(record):return false
	if not g.saves.whole(record.get("calm_until",0),0,2147483647):return false
	if not town.valid(record.get("daily",town.defaults())):return false
	var seconds=record.get("burn",0.)
	if not (seconds is float or seconds is int) or not is_finite(seconds) or seconds<0 or seconds>=65:return false
	if not g.saves.whole(record.get("pairs",0),0,3):return false
	var album=record.get("album",{})
	if not album is Dictionary or album.size()>10:return false
	for key in album:
		if not (key is String and key.length()==1 and key.is_valid_int() and album[key] is String and album[key].length()==64 and album[key].is_valid_hex_number()):return false
	var defaults=fresh()
	for key in ["ranks","slots"]:
		var a=record.get(key,defaults[key])
		if not a is Array or a.size()!=6:return false
		var used=[]
		for j in a:
			if not g.saves.whole(j,1 if key=="ranks" else 0,5):return false
			if key=="slots" and int(j) in used:return false
			used.append(int(j))
	for key in ["last_hide","search_until","errors","haunt","cleansed","photos","bonds","shop"]:
		if not g.saves.whole(record.get(key,0),0,2147483647):return false
	if record.get("haunt",0)>100 or record.get("last_hide",0)>2:return false
	for k in record:
		if k not in defaults:return false
	for k in ["trail","memories","relics","coast","capture","verdict"]:
		if not g.saves.whole(record.get(k,defaults[k]),-1,15):return false
	for k in ["n","trial","ending"]:
		if not g.saves.whole(record.get(k),-1,10):return false
	var i=int(record.n)
	var count=record.evidence.size()
	if i<0 or count<D.CUTS[i] or count>D.CUTS[mini(10,i+1)]:return false
	if record.evidence!=D.ORDER.slice(0,count):return false
	if episode!=10 and (i>0 or count>0):return false
	if record.trial<0 or record.trial>2 or record.ending>2:return false
	if (i==10)!=(record.ending>=0):return false
	var progress=int(record.get("trail",-1))
	var length={1:2,4:2,5:5,7:3}
	if progress>=0 and (not length.has(i) or progress>=length[i] or count!=D.CUTS[i+1] or record.trial!=0):return false
	var mask=int(record.get("memories",0))
	var flags=int(record.get("relics",0))
	if mask<0 or mask>7 or flags<0 or flags>3:return false
	for j in 3:
		if mask & (1<<j) and i<=[1,4,7][j]:return false
	if flags!=0 and i<6 and (i!=5 or progress<2):return false
	var coast=int(record.get("coast",0))
	var capture=int(record.get("capture",0))
	var verdict=int(record.get("verdict",-1))
	if not g.saves.whole(record.get("exposed",0),0,1):return false
	if record.get("exposed",0)==1 and (i!=10 or coast not in [1,4,7] or capture&1):return false
	if not g.saves.whole(record.get("shore",0),0,5):return false
	var shore=int(record.get("shore",5 if record.get("pairs",0)>0 else 0))
	var puzzle=record.get("puzzle",{})
	if not puzzle is Dictionary:return false
	if not puzzle.is_empty():
		if shore!=0 or capture!=3 or coast not in [1,4,5,6,7]:return false
		if puzzle.size()!=4 or not g.saves.whole(puzzle.get("case"),coast,coast):return false
		if not g.saves.whole(puzzle.get("pick"),0,{1:3,4:7}.get(coast,2)):return false
		if not g.saves.whole(puzzle.get("progress"),0,{1:15,4:7,5:7,6:999,7:2}[coast]):return false
		if not g.saves.whole(puzzle.get("seen"),-1,2):return false
	if shore>0 and (i!=10 or coast>=10 or capture!=3):return false
	if shore==4:return false
	if shore in [1,2,3] and not (coast==9 or (coast==1 and shore==1)):return false
	if record.get("pairs",0)>0 and (capture!=3 or coast>=9 or shore!=5):return false
	if coast<0 or coast>10 or capture<0 or capture>3 or verdict>1:return false
	if i<10 and (coast!=0 or capture!=0):return false
	if (coast==10)!=(verdict>=0) or (coast==10 and capture!=0):return false
	if record.trial==2:return i==9 and count==14
	if record.trial==1:return i in [8,9] and count==D.CUTS[i+1]
	return true

func resolved():
	return open() and x.n==10 and x.ending in [0,1,2]

func finished():
	return resolved() and x.coast==10

func plus_ready():
	return finale.unlocked() and x.finale==10 and x.keeper in [0,1,2]

func last_completed():
	return 50+x.n+x.coast+x.radio+x.uling+x.finale if open() else 0

func testimony(profile):
	if not resolved() or profile<0 or g.world.kind not in ["hub","central","avenida","apartment_map","palengke","market","bayan"]:return ["",""]
	var id=profile%24
	if x.verdict>=0 or id>=12:
		var i=12+24*x.verdict+id if x.verdict>=0 else id-12
		return [p(preload("res://scripts/kanto_voices.gd").LINES[i]),"kanto179_"+str(i)]
	if id!=0:return [p(tide.reaction(id)),"bay"+str(id)]
	var group=int(g.world.kind not in ["hub","apartment_map"])
	return [report_line(group),"echo170_"+str(x.ending*2+group)]

func rumor(profile):
	return testimony(profile)[0]

func report_line(group):
	var lines=[
		["Tuwing alas-otso, binabasa na sa plaza ang pangalan ni Luz.|They read Luz’s name in the square at eight now.","Nasa unang pahina ng diyaryo ang talaan ni Tomas. Nakilala ko ang lolo ko.|Tomas’s list made the front page. I recognized my grandfather."],
		["Amoy sunog na papel sa bakuran. Sino kaya ang nagbabantay roon?|The yard smells of burnt paper. Who’s keeping watch?","May nagpapadala pa rin ng kandila sa kapilya. Kay Isabel daw.|Candles still arrive for the chapel. They're addressed to Isabel."],
		["Tahimik na sa mansiyon. Kagabi, dalawa ang aninong dumaan sa amin.|The manor’s quiet. Two shadows passed our house last night.","May nag-iwan ng bughaw na laso sa huling biyahe. Wala nang sumundo.|Someone left a blue ribbon on the last ride. Nobody came back for it."]]
	return p(lines[x.ending][group])

func open():
	return v.data.episode==10 and g.expansion.finished()

func p(s):return v.book.p(s)
func t(a,b):return v.t(a,b)
func title(i):
	var j=mini(i,9)
	return "%03d    ·    "%(51+j)+p(D.TITLES[j])

func ready():
	return x.n<10 and x.evidence.size()==D.CUTS[x.n+1]

func index():
	return mini(13,x.evidence.size()-(1 if ready() else 0))

func objective():
	if x.n==10:return tide.objective()
	var site=p(D.SITES[index()])
	if x.trail>=0:return site+"\n"+v.hint(15)+"  "+t("Ituloy ang tagpo","Resume scene")+"   ·   "+str(x.trail+1)+"/"+str({1:2,4:2,5:5,7:3}[x.n])
	if x.trial==2:return v.hint(15)+"  "+t("Piliin ang kapalaran nina Isabel at Luz.","Choose Isabel and Luz’s fate.")
	if ready():
		var verb=t("Lutasin ang palaisipan","Solve the puzzle")
		if x.trial==1:verb=t("Takasan ang anino","Escape the shadow") if x.n==8 else t("Harapin ang Maniningil","Face the Collector")
		return site+"\n"+v.hint(15)+"  "+verb
	return site+"\n"+v.hint(5)+"  "+t("Suriin","Inspect")+"    "+v.hint(15)+"  "+t("Mga tala at ruta","Files and route")

func tracker():
	if resolved():
		tide.tracker()
		return
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(x.n)
	g.quest_status.text="%d / 10"%x.n
	g.objective_label.text=objective()
	g.spirit_progress.text=t("Katibayan  ","Evidence  ")+str(x.evidence.size())+"/14"
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(60,51+x.n)
	g.quest_drawer.reset_size()

func here():
	return is_instance_valid(g.world) and g.world.kind==D.ROOMS[index()]

func waypoint(w):
	var room=D.ROOMS[index()]
	if room==w.area:return w.points[D.ORDER[index()]]
	if w.area=="uwakan":return Vector2(w.GATES.uwakan[0],38)
	if w.area=="eresa":return Vector2(344,346) if room=="uwakan" else w.points.manor
	if w.area=="eresa_hall":return w.points.outside if room in ["uwakan","eresa"] else w.points.stairs
	if w.area=="eresa_landing":return w.points.get(room,w.points.downstairs)
	return w.points.corridor

func mark(w):
	if not open() or x.n>=10 or x.trial==2 or (is_instance_valid(g.modal) and g.modal.name=="EresaHunt"):return
	var pt:Vector2=waypoint(w)
	var c:Color=g.GOLD if w.area==D.ROOMS[index()] else g.MINT
	var at=(pt+Vector2(0,-11+2*sin(w.elapsed*3))).round()
	for j in 5:w.draw_circle(at,6+j*2,Color(c,.055))
	w.draw_rect(Rect2(at-Vector2(2,5),Vector2(4,10)),Color("112030"))
	w.draw_rect(Rect2(at-Vector2(5,2),Vector2(10,4)),Color("112030"))
	w.draw_rect(Rect2(at-Vector2(1,4),Vector2(2,8)),c)
	w.draw_rect(Rect2(at-Vector2(4,1),Vector2(8,2)),c)

func sheet(heading,clip="",wide=860):
	var animated=clip in ["c52","c55","c58","end0","end1","end2"]
	var card=v.panel(heading,980 if animated else wide)
	if animated:
		card.add_theme_constant_override("separation",7)
		var film=Memory.new()
		film.name="Memory"
		film.setup(self,clip,false)
		card.add_child(film)
	else:
		var art=Strip.new()
		art.done=x.n
		art.custom_minimum_size.y=70
		card.add_child(art)
	if clip!="":quote_line(card,clip)
	return card

func quote_line(card,clip):
	var row=D.LINES[clip]
	var who=row[0] if row[0]!="Maniningil" else t("Maniningil","The Collector")
	var line=v.row(card)
	var face=Memory.new()
	face.name="Speaking"
	face.setup(self,clip,true)
	line.add_child(face)
	var words=g.column(line,4)
	words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	words.alignment=BoxContainer.ALIGNMENT_CENTER
	g.text(words,who.to_upper(),16,g.MINT)
	g.text(words,"“"+row[2 if g.language=="en" else 1]+"”",21)
	var reply=Memory.new()
	reply.setup(self,clip,true)
	reply.listener=true
	line.add_child(reply)
	g.mission.voice.speak("eresa_"+clip)

func desk():
	if not open():return
	if finale.unlocked():finale.desk();return
	if uling.unlocked():uling.desk();return
	if finished():radio.desk();return
	if resolved():tide.desk();return
	estate_files()

func estate_files():
	var card=sheet(t("Ang Sumpa ng Hasyenda Eresa","The Curse of the Eresa Estate"),"start" if x.evidence.is_empty() else "",940)
	if x.evidence.is_empty():
		v.note(card,t("Sa likod ng kasulatan mula sa Silangan, may mapa ng Uwakan. Isang kampana ang nakaguhit sa kaliwang kubo.","On the back of the deed from Silangan is a map of Uwakan. A bell marks the hut on the left."),16)
	g.text(card,title(x.n),22,g.GOLD)
	g.text(card,t("Tapos na ang mga kaso sa Hasyenda.","Estate cases complete.") if resolved() else objective(),18)
	if x.n==10:v.btn(card,t("Balikan ang wakas","Replay the ending"),ending,true)
	elif x.trial==2 or (ready() and here()):v.btn(card,t("Ipagpatuloy ang kaso","Resume investigation"),resume_case,true)
	elif g.world.wild:
		v.note(card,t("Sundan ang luntiang ilaw papunta sa silid. Ginto ang tanda ng ebidensiya.","Follow mint lights to the room. Gold marks the evidence."),16)
		v.btn(card,t("Magpatuloy sa paglalakad","Return to the trail"),g.close_modal,true)
	else:v.btn(card,t("Maglakbay sa Uwakan","Travel to Uwakan"),travel,true)
	var r=v.row(card)
	v.col(r,t("Katibayan","Evidence")+"   %d / 14"%x.evidence.size(),archive,false,x.evidence.is_empty())
	v.col(r,t("Mga kaso","Case list")+"   %d / 10"%x.n,files)
	v.col(r,t("Silangan   041–050","Silangan   041–050"),v.book.silangan)
	v.btn(card,t("Isara","Close"),g.close_modal)

func travel():
	if not open() or v.data.room>=0:return
	if g.city.road.driving or g.city.cases.hunting:
		g.life.toast(t("Huminto muna sa ligtas na lugar.","Park and reach safety first."))
		return
	g.close_modal()
	g.district.trail_origin="hub"
	g.district.arrive("uwakan",Vector2(335,348))
	g.life.save()

func archive(page=0):
	var card=sheet(t("Katibayan ng Hasyenda","Estate evidence"))
	for i in range(7*page,mini(7*page+7,x.evidence.size())):
		v.btn(card,"%02d      "%(i+1)+p(D.SITES[i]),exhibit.bind(i,true))
	var r=v.row(card)
	v.col(r,t("Nakaraan","Previous"),archive.bind(0),false,page==0)
	v.col(r,t("Susunod","Next"),archive.bind(1),false,page==1 or x.evidence.size()<=7)
	v.col(r,t("Bumalik","Back"),estate_files,true)

func files():
	var card=sheet(t("Mga kaso ng Hasyenda","Estate case files"),"",1060)
	for j in 5:
		var r=v.row(card)
		for k in 2:
			var i=2*j+k
			var caption=title(i) if i<=x.n else "%03d    ·    "%(51+i)+t("Nakasara","Locked")
			v.col(r,("✓   " if i<x.n else "")+caption,recall.bind(i),i==x.n,i>x.n)
	v.btn(card,t("Bumalik","Back"),estate_files)

func recall(i):
	if i==x.n:desk()
	elif i<x.n:
		var card=sheet(title(i),"c"+str(51+i))
		g.text(card,p(D.NOTES[i]),18)
		for idx in range(D.CUTS[i],D.CUTS[i+1]):v.note(card,p(D.SITES[idx]))
		if i in [1,4,5,7]:v.btn(card,t("Balikan ang tagpo","Revisit scene"),walk.bind(i,true))
		v.btn(card,t("Bumalik","Back"),files,true)

func inspect(w,id):
	if not open() or id not in D.ORDER:return false
	var i=D.ORDER.find(id)
	if w!=g.world.wild or w.area!=D.ROOMS[i]:return false
	if i==x.evidence.size() and not ready() and x.n<10:
		x.evidence.append(id)
		g.mission.sounds.play("paper")
		g.gesture.perform("clue")
		g.life.save()
	elif id not in x.evidence:
		var card=v.panel(g.district.label(w.area))
		g.text(card,t("Hindi pa malinaw ang naririnig mo. Balikan ito pagkatapos ng kasalukuyang pahiwatig.","The words are still faint. Follow the current lead and come back."),20)
		v.note(card,objective())
		v.btn(card,t("Magpatuloy","Continue"),g.close_modal,true)
		return true
	exhibit(i,false)
	return true

func exhibit(i,replay):
	if i>=x.evidence.size():return
	var card=sheet("%02d / 14    ·    "%(i+1)+p(D.SITES[i]),D.ORDER[i])
	if replay:
		v.btn(card,t("Bumalik sa katibayan","Back to evidence"),archive.bind(floori(i/7.0)),true)
		return
	v.note(card,objective())
	if ready() and i==index():v.btn(card,t("Magpatuloy","Continue"),resume_case,true)
	v.btn(card,t("Isara","Close"),g.close_modal)

func resume_case():
	if not open() or not ready():return
	if x.trial==2:choose()
	elif not here():desk()
	elif x.trial==1:brief()
	elif x.trail>=0:walk(x.n)
	else:puzzle()

func puzzle():
	if not ready() or x.trial!=0 or not here():return
	var data=D.LOCKS[x.n]
	var card=sheet(title(x.n))
	var detail=preload("res://scripts/eresa_exhibit.gd").new()
	detail.begin(self,x.n)
	card.add_child(detail)
	g.text(card,p(data[0]),21)
	v.note(card,p(data[3]))
	detail.answer=g.text(card,"",23,g.GOLD)
	detail.answer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	detail.hint=g.text(card,detail.instructions(),16,g.MINT)
	detail.repaint()
	var r=v.row(card)
	v.col(r,t("Pakinggan muli","Hear again"),exhibit.bind(index(),false))
	v.col(r,t("Ulitin","Reset"),puzzle)
	v.col(r,t("Isara","Close"),g.close_modal)

func unlock(i):
	if x.n!=i or not ready() or not here() or x.trial!=0:return
	if i in [1,4,5,7]:
		x.trail=0
		g.life.save()
		walk(i)
	elif i<8:complete(i)
	else:
		x.trial=1
		g.life.save()
		brief()

func walk(i,replay=false):
	if not open() or i not in [1,4,5,7]:return
	if replay and x.n<=i:return
	if not replay and (x.n!=i or not ready() or not here()):return
	g.close_modal()
	if g.quest_drawer.visible:g.toggle_quest_drawer()
	g.prompt.hide()
	var field=preload("res://scripts/eresa_walk.gd").new()
	field.name="EresaWalk"
	g.modal=field
	g.ui.add_child(field)
	field.enter(self,i,replay)

func brief(failed=false):
	if x.trial!=1:return
	var boss=x.n==9
	var card=sheet(title(x.n),"retry" if failed else ("boss" if boss else "chase"))
	v.note(card,t("Pawiin ang apat na tatak. Iwasan ang pulang guhit, bilog at alon.","Break four seals. Dodge the red line, circle and waves.") if boss else t("Takasan ang anino. Daanan ang tatlong ilaw sa tamang pagkakasunod.","Escape the shadow. Reach the three lights in order."))
	g.text(card,v.key(0)+v.key(1)+v.key(2)+v.key(3)+"    ·    "+v.key(4)+t("  Takbo    ·    Esc  Umatras","  Sprint    ·    Esc  Retreat"),17,g.GOLD)
	v.btn(card,t("Subukan muli","Try again") if failed else t("Handa na","Begin"),begin_hunt,true)
	v.btn(card,t("Gabay sa anim na kakayahan","Six combat skills"),skill_guide)
	v.note(card,t("Z / X   Hampas, hawakan para lakasan     C / Y   Kumain","Z / X   Strike, hold for power     C / Y   Eat meal"),16)
	v.btn(card,t("Mamaya na","Later"),g.close_modal)

func skill_guide():
	var card=v.panel(t("Mga kakayahan sa laban","Combat skills"),948)
	var bar=preload("res://scripts/combat_slots.gd")
	var effects=["Mabilis na umiwas sa direksiyon ng galaw.|Dodge in the direction of travel.","Pabagalin ang multo nang ilang segundo.|Slow the ghost for a few seconds.","Mag-iwan ng bilog na nagpapabagal sa humahabol.|Leave a circle that slows your pursuer.","Pansamantalang salagin ang atake.|Briefly block attacks.","Magbalik ng 36–48 lakas.|Regain 36–48 energy.",{"Raketero":"Ihanda ulit ang ibang kakayahan.|Refresh the other skills.","Albularyo":"Bawasan ang takot at protektahan ang sarili.|Calm your fear and extend your ward.","Drayber":"Pabagalin nang matagal ang kalaban.|Slow your pursuer for longer.","Maya":"Magbalik ng isang buhay at bawasan ang takot.|Restore one heart and calm your fear.","Nico":"Bumilis nang hindi napapagod.|Sprint without tiring."}[g.player_role]]
	for j in 6:
		var i=x.slots[j]
		var name=p(bar.NAMES[i] if i<5 else bar.UNIQUE[g.player_role])
		g.text(card,"%d    %s    ·    %d ⚡    /    %.1f s"%( [j+1,name,bar.PRICE[i],bar.DELAY[i]*(1.-.085*(x.ranks[i]-1))] ),17,g.GOLD)
		v.note(card,p(effects[i]),16)
	v.btn(card,t("Bumalik","Back"),brief,true)

func begin_hunt():
	if not open() or x.trial!=1 or not here():return
	g.life.save()
	g.close_modal()
	if g.quest_drawer.visible:g.toggle_quest_drawer()
	var scene=Hunt.new()
	scene.name="EresaHunt"
	g.modal=scene
	g.ui.add_child(scene)
	scene.start(self,x.n==9)

func hunted(scene,won):
	if g.modal!=scene or x.trial!=1:return
	g.close_modal()
	g.update_sprite(false)
	g.update_world()
	if not won:
		g.life.state.energy=scene.start_energy
		g.life.tired=scene.start_tired
		g.life.state.fear=scene.start_fear
		if scene.start_meals>0:g.kit.inventory.extra["meal"]=scene.start_meals
		g.life.update_badge()
		brief(true)
	elif x.n==8:complete(8)
	else:
		x.trial=2
		g.life.save()
		choose()

func choose():
	if x.trial!=2 or not open():return
	var card=sheet(title(9),"c60")
	v.note(card,t("Isang pasya lang. Itatala agad ang wakas sa kasalukuyang slot.","One decision. The ending saves immediately to the current slot."),16)
	for j in 3:v.btn(card,p(D.CHOICES[j]),confirm.bind(j))

func confirm(j):
	var card=sheet(p(D.FATES[j]))
	g.text(card,p(D.RESULTS[j]),21)
	v.note(card,p(D.CHOICES[j]))
	v.btn(card,t("Panindigan ang pasya","Confirm decision"),complete.bind(9,j),true)
	v.btn(card,t("Bumalik","Go back"),choose)

func complete(i,choice=-1):
	if not open() or i!=x.n or not ready():return
	if i==9 and (x.trial!=2 or choice not in [0,1,2]):return
	if i==8 and x.trial!=1:return
	x.n+=1
	x.trail=-1
	x.trial=0
	var pay=700+i*100
	var xp=240+i*15
	if i==9:
		x.ending=choice
		if choice==1:pay+=1200
		v.book.award("Tagapagmana ng alaala|Heir to memory")
	g.coins+=pay
	g.life.earn(xp,12 if choice==0 else 2)
	g.mission.sounds.play("release")
	var changed=i in [1,4,7] and (x.memories & (1<<[1,4,7].find(i)))!=0
	if changed:g.life.fright(-6)
	g.life.save()
	if i==9:
		ending(pay,xp)
		return
	var card=sheet(title(i),"c"+str(51+i))
	g.text(card,p(D.NOTES[i]),18)
	if changed:
		v.note(card,p(preload("res://scripts/eresa_walk.gd").DECISIONS[i][2]),16)
	g.text(card,"+₱%d     ·     +%d XP     ·     +2 "%[pay,xp]+t("reputasyon","reputation"),18,g.GOLD)
	v.note(card,title(x.n)+"\n"+objective(),16)
	var links=v.row(card)
	v.col(links,t("Magpatuloy","Continue"),g.close_modal,true)
	v.col(links,t("Mga tala","Case files"),desk)

func ending(pay=0,xp=0):
	if x.n!=10:return
	var card=sheet("060    ·    "+p(D.FATES[x.ending]),"end"+str(x.ending))
	v.note(card,p(D.RESULTS[x.ending]))
	if pay:g.text(card,"+₱%d     ·     +%d XP     ·     +%d "%[pay,xp,12 if x.ending==0 else 2]+t("reputasyon","reputation"),18,g.GOLD)
	v.btn(card,t("Mga tala","Case files") if x.coast==10 else tide.title(x.coast),desk)
	if plus_ready():v.btn(card,"New Game +",g.ext.plus)
	v.btn(card,t("Bumalik sa laro","Return to game"),g.close_modal,true)

func free_ranks():
	var total=mini(24,1+floori(g.life.level()*.5)+x.coast)
	for r in x.ranks:total-=r-1
	return maxi(total,0)

func loadout():
	var bar=preload("res://scripts/combat_slots.gd")
	var card=v.panel(t("Pagsasanay","Combat training"),970)
	v.note(card,t("Puntos   %d     ·     Bawat antas, 8.5%% mas maikling pahinga.","Points   %d     ·     Each rank cuts cooldown by 8.5%%.")%free_ranks())
	for j in 6:
		var i=x.slots[j]
		var r=v.row(card)
		var skill=p(bar.NAMES[i] if i<5 else bar.UNIQUE[g.player_role])
		var info=g.text(r,"%d    %s   Lv %d     ·    %.1fs"%[j+1,skill,x.ranks[i],bar.DELAY[i]*(1.-.085*(x.ranks[i]-1))],18,g.PAPER)
		info.custom_minimum_size.x=375
		v.col(r,t("Iangat","Rank up"),promote.bind(i),false,free_ranks()==0 or x.ranks[i]>=5)
		v.col(r,t("Ilipat sa ","Move to ")+str((j+1)%6+1),rotate.bind(j))
	v.note(card,t("Z / X  Hampas   ·   Hawakan para lakasan. Tatlong sunod na tama para sa combo.","Z / X  Strike   ·   Hold for power. Land three hits to chain a combo."),16)
	v.note(card,t("Maniningil   I   Tanglaw     II   Asin     III   Malakas na hampas     C / Y   Pagkain","Collector   I   Beacon     II   Salt     III   Charged hit     C / Y   Meal"),16)
	var r=v.row(card)
	if x.haunt>0:
		v.col(r,t("Maglinis","Cleanse")+"  %d%%"%x.haunt,cleanse_menu)
	var history=t("Magsanay","Spar")
	if x.daily.duels>0:history+="  ·  "+t("Tuktok ","Best ")+str(x.daily.best)
	v.col(r,history,practice,true)
	v.col(r,t("Ibalik ang puntos","Refund points"),refund)
	v.col(r,t("Isara","Close"),g.close_modal)

func promote(i):
	if i not in range(6) or free_ranks()<1 or x.ranks[i]>=5:return
	x.ranks[i]+=1
	g.life.save()
	loadout()

func rotate(j):
	if j not in range(6):return
	var k=(j+1)%6
	var temp=x.slots[k]
	x.slots[k]=x.slots[j]
	x.slots[j]=temp
	g.life.save()
	loadout()

func refund():
	x.ranks=[1,1,1,1,1,1]
	g.life.save()
	loadout()

func practice():
	g.close_modal()
	var dojo=preload("res://scripts/practice.gd").new()
	dojo.name="Practice"
	g.modal=dojo
	g.ui.add_child(dojo)
	dojo.start(self)

func haunt(amount):
	var prev=x.haunt
	x.haunt=mini(100,x.haunt+amount)
	if amount>0:x.daily.shadow=3 if x.haunt>=50 else 1
	if prev<50 and x.haunt>=50:
		g.life.toast(t("Kumakapit ang anino. Maglinis sa Laban.","A shadow clings to you. Cleanse in Combat."))

func cleanse_menu():
	var card=v.panel(t("Aninong nakadikit","Clinging shadow"),760)
	v.note(card,t("Sapi   %d%%   ·   Mula 50%%, mas mabilis tumaas ang takot.","Possession   %d%%   ·   At 50%% fear builds faster.")%x.haunt)
	v.note(card,t("Magdasal nang isang oras o gumamit ng tsaa para humupa ito.","Pray for an hour or use tea for immediate relief."))
	var r=v.row(card)
	v.col(r,t("Dasal   −35","Prayer   −35"),cleanse.bind(false),true)
	v.col(r,t("Tsaa   −60","Tea   −60"),cleanse.bind(true),false,g.kit.inventory.extra.get("tea",0)<1)
	v.btn(card,t("Bumalik","Back"),loadout)

func cleanse(tea):
	if x.haunt<=0:return
	if tea:
		if not g.life.remove_one("tea"):return
	else:g.life.hours(1)
	x.haunt=maxi(0,x.haunt-(60 if tea else 35))
	if x.haunt<50:x.daily.shadow=0
	x.cleansed+=1
	g.life.fright(-12.)
	g.mission.sounds.play("charm")
	g.life.save()
	loadout()

func torch_tick(dt):
	if g.life.state.battery<=0:return
	var total=burn+dt
	burn=fposmod(total,65.)
	if total<65.:return
	g.life.state.battery-=1
	if g.life.state.battery<=1:
		g.life.toast(t("Ilaw   %d/6   ·   Baterya sa bag","Torch   %d/6   ·   Use a battery in your bag")%g.life.state.battery)
