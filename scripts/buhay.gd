extends "res://scripts/alaala.gd"
const Ligaya=preload("res://scripts/ligaya.gd")
const FX=preload("res://scripts/paramdam.gd")
const HOMES={"rivera":Vector2(48,144),"santos":Vector2(382,144),"reyes":Vector2(511,144),"navarro":Vector2(278,144),"dizon":Vector2(616,144),"flores":Vector2(105,347),"marin":Vector2(510,325),"agbay":Vector2(150,144),"lim":Vector2(656,144)}
const FLOORS=D.LUNTIAN
const COUNTERS={"police":Vector2(209,221),"hospital":Vector2(207,193),"cinema":Vector2(211,164),"net":Vector2(202,329)}
const NAMES={"police":["Blotter","Police records"],"hospital":["Gamutan","Treatment"],"cinema":["Takilya","Box office"],"net":["Maglaro","Play games"]}
var fx
var pulse=0.
var previous=-1
var details
var rolling=false
var ward_chats:Dictionary:
	get:return x.ward_chats
var care=preload("res://scripts/hospital_account.gd").new()
const CELIA={
	"hello":["Kumusta ang pakiramdam mo?","How are you feeling?"],
	"injury":["Tingnan natin ang pilay mo. Puwede kitang bendahan dito.","Let’s look at that sprain. I can bandage it here."],
	"ill":["Maupo ka muna. Libre ang konsulta at may pamalit tayong damit.","Have a seat. The consultation is free and we have dry clothes for you."],
	"fine":["Maayos ang pakiramdam mo. Magpahinga muna bago umalis.","You seem well. Rest a little before heading out."],
	"water":["Uhaw ka na. May libreng tubig sa tabi ng mga upuan.","You look thirsty. There’s free water near the chairs."],
	"food":["Mukhang gutom ka na. Kumain ka muna bago umalis.","You look hungry. Eat something before you leave."],
	"rest":["Pagod na pagod ka na. Magpahinga ka muna rito.","You look exhausted. Take a moment to rest here."],
	"round":["Dadalawin ko muna ang mga pasyente. May doktor din sa emergency room.","I'm making my rounds. There’s another doctor in the emergency room."]
}
func defaults():
	rolling=false
	pulse=0
	previous=-1
	return {"loan":false,"candle_day":-1,"omen_day":-1,"ward_chats":{},"consult_day":-1,"ward_rx":"","insured":false,"treatment":"","discharged":true,"chart":{},"ward_queue":0,"ward_queue_day":-1,"operation_day":-1,"ward_aid":0,"ward_paid":0,"ward_serial":0,"ward_history":[],"last_shift":0,"chapter":0,"phase":0,"fate":-1,"wallets":{},"receipts":{},"wetness":0,"ill":false,"pet":"","fed":0,"film":false,"tickets":0,"report":0,"arcade_day":0,"call_day":0,"answered":false,"cleanup":0}
func valid(data,save_day=null):
	if not care.valid(g,data,save_day):return false
	if not data.get("loan",false) is bool:return false
	for k in ["candle_day","omen_day"]:
		if not g.saves.whole(data.get(k,-1),-1,99999999):return false
	var limits={"last_shift":99999999,"tickets":15,"chapter":10,"phase":2,"wetness":100,"fed":99999999,"report":7,"arcade_day":99999999,"call_day":99999999,"cleanup":60}
	for key in limits:
		if not g.saves.whole(data.get(key,0),0,limits[key]):return false
	var chapter=data.get("chapter",0)
	var fate=data.get("fate",-1)
	if not g.saves.whole(fate,-1,2) or (chapter==10)!=(fate>=0):return false
	if (chapter>0 or data.get("phase",0)>0) and data.get("case",0)!=10:return false
	if chapter==10 and data.get("phase",0)!=0:return false
	for key in ["ill","film","answered"]:
		if not data.get(key,false) is bool:return false
	if data.get("pet","") not in ["","dog","cat"]:return false
	for key in ["wallets","receipts"]:
		if not data.get(key,{}) is Dictionary:return false
		for name_key in data.get(key,{}):
			if name_key not in g.life.neighbors.NAMES:return false
			var value=data[key][name_key]
			if key=="wallets":
				if not g.saves.whole(value,0,220):return false
			elif not value is String or value.left(-1) not in h.market.GOODS or value.right(1) not in ["0","1","2"]:return false
	return true
func mount():
	var w=g.world
	if not D.hospital_interior(w.kind):rolling=false
	if is_instance_valid(g.population):
		g.population.bea_missing=x.fate==1
		if x.fate==1:g.population.hour=-1
	if w.kind=="apartment_map":w.exits.merge(HOMES)
	fx=FX.new()
	w.add_child(fx)
	fx.setup(g)
	details=preload("res://scripts/street_notes.gd").new()
	w.add_child(details)
	details.prepare(self)
func shutters(night):
	var w=g.world
	for id in w.day_stalls:
		var stall=w.day_stalls[id]
		var closed=w.downpour or (night and id in D.DAY_STALLS)
		if stall[0].closed!=closed or stall[0].storm_closed!=w.downpour:
			stall[0].storm_closed=w.downpour
			stall[0].closed=closed
			stall[0].queue_redraw()
		stall[1].visible=not closed
func vitals():
	if not g.city or not g.city.s.has("hunger"):return ""
	var line=t("Busog %d%%    Tubig %d%%","Food %d%%    Water %d%%")%[g.city.s.hunger,g.city.s.thirst]
	if x.get("wetness",0)>0:line+=t("    Basa %d%%","    Wet %d%%")%x.wetness
	if x.get("heat",false):line+=t("   Hilo","   Dizzy")
	if x.get("ill",false):line+=t("    Lagnat","    Fever")
	return line+"    [N]"
func tick(dt):
	if is_instance_valid(details):details.advance(dt)
	if not is_instance_valid(g.ext.view):return
	var sky=g.ext.view
	var rain=0 if sky.roof else sky.level
	if previous==3 and rain<3 and not sky.roof:x.cleanup=60
	if not sky.roof:previous=rain
	pulse+=dt
	if pulse>=1:
		pulse-=1
		survive(rain,not sky.roof and sky.summer())
		if x.cleanup>0 and rain<3 and not sky.roof:x.cleanup-=1
	if is_instance_valid(fx):fx.advance(dt)
func survive(rain,hot):
	if hot:
		var factor=.23 if x.gear==1 else 1.
		g.city.s.thirst=maxf(0,g.city.s.thirst-.47*factor)
		g.life.tiredness(-.9*factor)
	var exposure=[0,2,4,6][rain]
	if x.gear==1:exposure=maxi(0,exposure-4)
	if x.gear==2:exposure=0
	x.wetness=clampi(x.wetness+(exposure if exposure else -1),0,100)
	if x.wetness==100 and not x.ill:
		x.ill=true
		g.life.toast(t("Nilalagnat ka. Magpalit at magpagamot sa Central.","Fever. Change clothes and visit Central Hospital."))
	if x.ill:g.life.tiredness(-1.2)
	if hot and g.city.s.thirst<=8:x.heat=true
	g.life.update_badge()
func prompt(key,line):
	g.nearby=key
	g.nearby_resident=null
	g.world.place_names[key]=line
	return true
func near(p):
	var w=g.world
	var id=w.kind
	if id=="precinct" and p.distance_to(Vector2(481,167))<31:return prompt("med:records",t("Talaan ng ebidensiya","Evidence registry"))
	if id=="apartment_map":
		for k in HOMES:
			if p.distance_to(HOMES[k])<26:return prompt(k,g.district.label(k))
	if active() and id!="palengke" and p.distance_to(route())<=26:return prompt("case101",title())
	if w.unit and w.unit.near(self,p):return true
	if Ligaya.near(self,p):return true
	if id=="net" and Rect2(57,323,241,24).has_point(p):return prompt("local101",t("Maglaro","Play games"))
	if id=="hospital" and Rect2(139,194,149,26).has_point(p):return prompt("local101",h.pair(NAMES[id],0))
	if id not in ["cinema","net"] and id in COUNTERS and p.distance_to(COUNTERS[id])<27:return prompt("local101",h.pair(NAMES[id],0))
	if id in D.HOSPITAL and (D.LIFT_ZONE.has_point(p) or (id=="hospital" and p.distance_to(D.LOBBY_LIFT)<46)):return prompt("ward_lift","Elevator   B1 – RF")
	if id=="triage_er" and p.distance_to(Vector2(210,157))<34:return prompt("er_care","Emergency")
	if id in FLOORS and (D.LIFT_ZONE.has_point(p) or (id=="tower" and (p.distance_to(Vector2(148,132))<44 or p.distance_to(Vector2(536,132))<44))):return prompt("lift101","Elevator   1F – 5F")
	if is_instance_valid(details) and details.near(p):return true
	if w.downpour and g.nearby in D.VENDORS:return prompt("storm101",t("Sarado dahil sa bagyo","Closed for the storm"))
	return false
func weather_closure(action):
	return action in ["kapehan","botika","hardware","store","vendor90"] and g.world.downpour and action!=g.ext.target() and action!=g.city.cases.stop_id() and action!=g.mission.destination()
func interact(action):
	if action=="inspect_stop" and is_instance_valid(details):details.read();return true
	var id=g.world.kind
	if id=="precinct" and action=="med:records":records();return true
	if g.world.unit and g.world.unit.interact(self,action):return true
	if Ligaya.interact(self,action):return true
	if action=="er_care" and id=="triage_er":clinic();return true
	if action=="case101":case_page();return true
	if action=="local101":local();return true
	if action=="ward_lift" and id in D.HOSPITAL:ward_lift();return true
	if action=="lift101":lift();return true
	if action=="relative101":family(id,true);return true
	if action in HOMES and id=="apartment_map":go(action);return true
	if action=="exit":
		if id in HOMES:go("apartment_map",HOMES[id]+Vector2(0,18));return true
		if id in FLOORS.slice(2):go("tower",D.LIFT_LANDING);return true
	if action=="storm101" or (g.world.downpour and action in D.VENDORS) or weather_closure(action):
		g.info(t("Bagyo","Storm"),t("Balik ka pag humupa na ang ulan.","Come back after the storm."),g.close_modal)
		return true
	return false
func go(id,at=Vector2(344,301)):
	g.close_modal()
	g.district.arrive(id,at)
	g.life.save()
func ward_lift():
	var v=h.card(t("Ospital ng San Isidro","San Isidro Hospital"))
	for i in 4:
		var label=t("Resepsiyon at gamutan","Reception and treatment") if i==0 else t("Mga silid ","Rooms ")+"%d01 – %d04"%[i+1,i+1]
		h.btn(v,"%dF    ·    "%(i+1)+label,take_lift.bind(D.HOSPITAL[i]),false,g.world.kind==D.HOSPITAL[i])
	for dest in ["med_base","med_roof"]:
		var label=("B1    ·    "+t("Morgue at imbakan","Morgue and storage")) if dest=="med_base" else ("RF    ·    "+t("Bubong","Rooftop"))
		h.btn(v,label,take_lift.bind(dest),false,g.world.kind==dest)
	h.btn(v,t("Isara","Close"),g.close_modal)
func take_lift(dest):
	if not g.world.unit:return
	var stop=g.world.unit.night.lift_stop(dest)
	go(stop,D.LOBBY_LIFT+Vector2(0,17) if stop=="hospital" else D.LIFT_LANDING)
	if dest!=stop:
		g.info(t("Sumabit ang elevator","The lift shudders"),t("Hindi ito ang pinili mong palapag. May huminga sa likod mo. Pindutin ulit ang elevator.","Wrong floor. A breath behind you. Call the lift again."),g.close_modal)
func contact(id):
	if id=="precinct":records();return true
	if D.patient(id):
		g.world.unit.converse(self)
		return true
	if id in ["triage_er","doctor_office"]:clinic();return true
	if id in D.HOSPITAL and id!="hospital":
		g.info(D.ROOMS[id][2],D.ward_line(id,t("tl","en")=="en"),g.close_modal)
		return true
	if id in HOMES:family(id);return true
	if id in FLOORS.slice(2):lift();return true
	return false
func services():
	var id=g.world.kind
	var v=h.card(t("Buhay sa San Isidro","Life in San Isidro"),"",834)
	h.note(v,vitals()+"   ·   ₱%d"%g.coins)
	g.text(v,t("Sa init, magpayong at uminom. Sa bagyo, magkapote. May libreng gamutan sa ospital sa Central.","Use an umbrella and water in the heat, a raincoat in storms. Central Hospital offers free care."),17)
	if id in COUNTERS:h.btn(v,h.pair(NAMES[id],0),local,true)
	if id in FLOORS:h.btn(v,"Luntian    ·    1F – 5F",lift,true)
	if id in HOMES:h.btn(v,g.district.label(id),family.bind(id),true)
	if active():h.btn(v,title(),case_page,true)
	elif h.past_clara() and h.iv.at_site():h.btn(v,h.iv.title(),h.iv.page,true)
	var r=h.row(v)
	h.col(r,h.gear_caption(),h.cycle_gear)
	h.col(r,t("Magpalit ng damit","Change wet clothes"),dry,false,x.wetness<=0 or not g.world.is_indoor())
	r=h.row(v)
	h.col(r,t("Alagang hayop","Pets"),pets)
	h.col(r,t("Resibo sa palengke","Market receipts"),receipts)
	h.col(r,t("Huling tawag","Last call"),call_page,false,x.call_day==0)
	h.note(v,t("Avenida    Sine Ligaya at internet café     /     Central    Presinto, ospital at Luntian","Avenida    Cinema and internet café     /     Central    Police, hospital and Luntian"),16)
	var actions=h.row(v)
	h.col(actions,t("Buhay at gamit","Life and gear"),h.iv.hub,true)
	h.col(actions,t("Isara","Close"),g.close_modal)
func dry():
	if not g.world.is_indoor():return
	x.wetness=0
	g.life.save()
	services()
func receipts():
	h.market.restock()
	var v=h.card(t("Huling anim na resibo","Last six receipts"))
	for who in x.receipts.keys().slice(maxi(0,x.receipts.size()-6)):
		var key=x.receipts[who]
		var item=h.market.GOODS[key.left(-1)][int(key.right(1))]
		h.note(v,"%s    ·    %s    ₱%d     ·    "%[who,h.pair(item,0),item[2]]+t("Natira","Balance")+"  ₱%d"%x.wallets[who])
	if x.receipts.is_empty():h.note(v,t("Wala pang bumibili ngayon.","No purchases yet today."))
	h.btn(v,t("Balik","Back"),services)
func pets():
	var v=h.card(t("Ampon sa bahay","Pet adoption"))
	if x.pet=="":
		h.note(v,t("Sa sariling bahay ka puwedeng umampon. Sasama sa iyo ang alaga mo.","Adopt at your home. Your companion will follow you."))
		h.btn(v,t("Amponin si Bantay","Adopt Bantay the dog"),adopt.bind("dog"),false,not g.ext.at_home())
		h.btn(v,t("Amponin si Muning","Adopt Muning the cat"),adopt.bind("cat"),false,not g.ext.at_home())
	else:
		h.note(v,("Bantay" if x.pet=="dog" else "Muning")+"   ·   "+t("Sanay","Training")+" %d / 3"%x.training)
		h.btn(v,t("Sanayin sa paghanap ng bakas","Train to find traces"),h.iv.train,false,x.fed!=g.life.state.day or x.training>=3 or x.trained==g.life.state.day)
		h.note(v,t("Pakainin muna. Isang pagsasanay bawat araw. Sa imbestigasyon, pindutin ang P.","Feed first. Train once a day. Press P during a hunt."),16)
		h.btn(v,t("Pakainin   ₱10    −12 takot","Feed   ₱10    −12 fear"),feed,true,x.fed==g.life.state.day or g.coins<10)
	h.btn(v,t("Balik","Back"),services)
func adopt(kind):
	if x.pet!="" or not g.ext.at_home():return
	x.pet=kind
	fx.add_pet()
	g.life.save()
	pets()
func feed():
	if x.pet=="" or x.fed==g.life.state.day or not g.ext.spend(10):return
	x.fed=g.life.state.day
	g.life.fright(-12)
	g.life.save()
	pets()
func local():
	match g.world.kind:
		"police":records()
		"hospital":clinic()
		"net":games()
		"cinema":Ligaya.booth(self)
const RELATIVES=[["Lina","Iginuhit ko ang mukha ni Sinta bago ko pa makalimutan.","I drew Sinta before I could forget her."],["Toto","May libreng palabas ako para kay Lola tuwing Linggo.","Every Sunday I put on a free show for Grandma."],["Luis","Minsan, may sumasagot na tatlong katok mula sa labas.","Sometimes three knocks answer from outside."],["Toni","Kapag tatlo ang huni, isinasara ni Tatay ang bintana.","Dad shuts the window when we hear three tones."],["Dino","Nasa dulong poste ang huling tali ng bangka.","The last mooring line hangs on the far post."],["Mila","Tinahi ni Nanay ang pangalan ko sa laylayan. Baka raw maligaw din ako.","Mama stitched my name into the hem. In case I get lost too."],["Nilo","Tatlong kisap, tapos dalawa. Ganoon magpaalam ang kapatid ko.","Three flashes, then two. That was my brother’s way of saying goodbye."],["Nina","May susi sa ilalim ng unan ko. Wala namang kandado ang pinto.","I found a key under my pillow. Our door has no lock."],["Joey","Tuwing pinatutuyo ko ang litrato, isa ang nawawala.","Every time I dry the photograph, one person disappears."]]
func family_line(id,relative=false) -> Array:
	var i=HOMES.keys().find(id)
	if relative:return [RELATIVES[i][0],h.pair(RELATIVES[i],1),"kin170_"+str(i) if i>=3 else ""]
	return [Data.HOMES[i][1],h.pair(Data.HOMES[i],2),("lihim_home%d"%i if i<3 else "home170_"+str(i))]

func family(id,relative=false):
	var line=family_line(id,relative)
	var v=h.card(t("Pamilya ","Family ")+Data.HOMES[HOMES.keys().find(id)][0],line[2])
	g.text(v,line[0]+"   ·   "+line[1],20)
	if active():h.btn(v,title(),case_page,true)
	h.btn(v,t("Paalam","Goodbye"),g.close_modal)
func lift():
	var floor_id=FLOORS.find(g.world.kind)
	var v=h.card("Luntian   ·   %dF"%(floor_id+1))
	h.note(v,t(["Nakaandar pa ang elevator.","May makinilya sa ikalawang palapag.","Sa talaan, may konsumo sa ikalimang palapag.","May linya ng kuryente mula rito papunta sa itaas.","Nakabukas pa ang imprenta ng mga itim na sobre."],["The lift is still running.","The typewriter is on the second floor.","The records show power use on floor five.","A live cable leads upstairs.","The black envelope press is still on."])[floor_id])
	var names=t(["Resepsiyon","Pagawaan","Mga tala","Makinarya","Imprenta"],["Reception","Workshop","Archives","Machines","Printing press"])
	for i in FLOORS.size():
		h.btn(v,"%dF    ·    "%(i+1)+names[i],go.bind(FLOORS[i],D.LIFT_LANDING),false,i==floor_id)
	if active():h.btn(v,title(),case_page,true)
	h.btn(v,t("Gawain sa palapag","Floor assignment"),h.iv.floor_job)
	h.btn(v,t("Isara","Close"),g.close_modal)
func clinic():
	var doctor=g.world.kind=="doctor_office"
	if g.world.kind=="hospital" and x.ward_queue_day!=g.life.state.day:
		x.ward_queue_day=g.life.state.day
		x.ward_queue=1+int(g.game_minutes/9.)
		g.life.save()
	var key="fine"
	if x.injury:key="injury"
	elif x.heat or x.ill or x.wetness>0:key="ill"
	elif g.city.s.thirst<=25:key="water"
	elif g.city.s.hunger<=25:key="food"
	elif g.life.state.energy<=20:key="rest"
	var v=h.card(D.ROOMS.doctor_office[2] if doctor else t("Ospital   ·   Triage","Hospital   ·   Triage"),"celia_"+key if doctor else "")
	if doctor:
		g.text(v,h.pair(CELIA[key],0),18)
		h.note(v,t("Lakas  ","Energy  ")+str(int(g.life.state.energy))+" / "+str(g.life.cap()))
	h.note(v,("A %03d     ·     "%x.ward_queue if g.world.kind=="hospital" else "")+vitals())
	if (x.ill or x.injury) and x.operation_day!=g.life.state.day:
		h.note(v,t("Para sa nakatakdang operasyon, pumunta sa 3F at piliin ang Silid-operahan sa SERVICES.","Scheduled surgery is on 3F. Pick Operating room at the SERVICES door."),16)
	h.btn(v,t("Pagsusuri at reseta","Assessment and prescription"),care.diagnose.bind(self))
	if x.injury:h.btn(v,t("Lunasan ang pilay   ₱20","Treat sprain   ₱20"),h.iv.bandage,false,g.coins<20)
	h.btn(v,t("Konsulta at tuyong damit   ·   Libre","Consultation and dry clothes   ·   Free"),treat.bind(false))
	if not doctor and g.world.kind!="med_opd":h.btn(v,t("Emergency   ·   ₱60    Buong lakas at tubig","Emergency   ·   ₱60    Full energy and hydration"),treat.bind(true),true,g.coins<60 or not needs_emergency())
	h.btn(v,t("Isara","Close"),g.close_modal)
func needs_emergency():
	return x.ill or x.heat or x.wetness>0 or x.injury>0 or g.city.s.thirst<99.9 or g.life.state.energy<g.life.cap()-.1 or g.life.state.fear>0
func treat(emergency):
	if g.world.kind not in ["hospital","triage_er","doctor_office","med_opd"]:return
	if emergency and (not needs_emergency() or g.world.kind in ["doctor_office","med_opd"] or not g.ext.spend(60)):return
	x.ill=false
	x.heat=false
	x.wetness=0
	if emergency:
		x.injury=0
		g.city.s.thirst=100.
		g.life.tiredness(999)
		g.life.fright(-25)
	x.ward_rx=""
	if emergency:care.record(self,"er",60)
	else:x.consult_day=int(g.life.state.day)
	g.life.save()
	clinic()
func records(selected=-1):
	var v=h.card(t("Presinto   ·   Mga nawawala","Station   ·   Missing persons"))
	var files=[["Sinta Rivera","Huling nakita sa palengke, may pulang payong.","Last seen in the market with a red umbrella."],["P. Ramos","Huling ronda sa Luntian.","Last patrol at Luntian."],["Bea","Naiwan ang kamera niya. Walang ibang nakakikilala sa kanya.","Her camera was left behind. No one else recognizes her."]]
	for i in (3 if x.fate==1 else 2):
		h.btn(v,"SI–%03d    %s"%[401+i,files[i][0]]+("    ·    "+t("Naiulat","Reported") if x.report&(1<<i) else ""),records.bind(i),i==selected)
	h.btn(v,t("Ihambing ang ebidensiya","Compare evidence"),h.iv.records)
	if selected>=0:
		h.note(v,h.pair(files[selected],1))
		if selected==2 and g.life.neighbors.mark("Bea")==2 and x.report&4:
			h.btn(v,t("Iwan ang gamit ni Bea sa presinto","Leave Bea’s item with the police"),handover,true)
		h.btn(v,t("Maghain ng ulat","File a report"),report.bind(selected),true,(x.report&(1<<selected))!=0)
	h.btn(v,t("Isara","Close"),g.close_modal)
func handover():
	if x.fate!=1 or x.report&4==0 or g.world.kind!="police" or g.life.neighbors.mark("Bea")!=2:return
	g.ext.x.errands["Bea"]=3
	g.life.earn(35,3,"Bea")
	g.life.save()
	records(2)
func report(i):
	if g.world.kind!="police" or i not in [0,1,2] or (i==2 and x.fate!=1) or x.report&(1<<i):return
	x.report|=1<<i
	g.life.earn(8,1)
	g.life.save()
	records(i)
func games(mode=""):
	var v=h.card("Konek   /   Net","",580)
	if g.world.kind=="net" and is_instance_valid(g.counter_life) and g.counter_life.fx.session>=0:
		var dim=g.modal.get_child(0)
		dim.material=null
		dim.color=Color(.02,.05,.12,.22)
		var center=v.get_parent().get_parent()
		center.size.x=644
		center.position.x=722 if g.counter_life.fx.session%6<3 else 10
	if mode=="":
		h.note(v,t("Limang tama sa walong subok   ·   +10 XP sa unang panalo bawat araw","Five of eight correct   ·   +10 XP for the first win today"))
		h.btn(v,t("Sakto!","On target"),games.bind("timing"))
		h.btn(v,t("Habol-ilaw","Light chase"),games.bind("lights"))
		h.btn(v,t("Baligtad na signal","Reverse signal"),games.bind("reverse"))
	else:
		var timing=mode=="timing"
		h.note(v,t("Pindutin sa berdeng bahagi.","Press in the green zone.") if timing else (t("Baligtarin ang ilaw. 1 at 3 ang magkapalit. Mananatili ang 2.","Mirror the light. Swap 1 and 3. Keep 2.") if mode=="reverse" else t("Piliin ang numerong umiilaw.","Pick the glowing number.")))
		var game=show_screen(v,mode)
		var r=h.row(v)
		for i in (1 if timing else 3):h.col(r,t("Tira","Hit") if timing else str(i+1),game.hit.bind(i),true)
		h.btn(v,t("Mga laro","Games"),games)
	h.btn(v,t("Lumabas","Exit"),g.close_modal)
func call_page():
	var v=h.card(t("Walang may-ari   ·   Linya 404","Disconnected   ·   Line 404"),"lihim_call" if x.answered else "")
	if x.answered:g.text(v,t("Ma? Ako ito. Nakalimutan mo na rin ba ako?","Mom? It’s me. Have you forgotten me too?"),21)
	else:h.btn(v,t("Sagutin","Answer"),answer,true)
	h.btn(v,t("Ibaba","Hang up"),g.close_modal)
func answer():
	x.answered=true
	g.life.save()
	call_page()
