extends RefCounted
const Data=preload("res://scripts/gunita_data.gd")
const D=preload("res://scripts/district_data.gd")
const S=Vector2(6.88,3.84)
const SequenceArt=preload("res://scripts/gunita_art.gd")
const Town=preload("res://scripts/gunita_town.gd")
var g
var h:
	get:return g.expansion
var x:
	get:return g.expansion.x
var day:
	get:return g.life.state.day
var town
var field
var patient
var update_clock=0.
const LIMITS={"board_day":99999999,"boarded":262143,"book":10,"act":2,"training":3,"trained":99999999,"injury":2,"supply_day":99999999,"side":2,"floor_mask":31,"files":7,"stripe":4,"restored":99999999,"lure":9,"festival_day":99999999,"repairs":99999999,"nightmares":99999999,"fuses":4}
func t(a,b):return g.life.t(a,b)
func defaults():
	update_clock=0
	var data={"verdict4":-1,"heat":false,"auto_gear":true,"training_tree":[0,0,0,0],"wear":[100,100,100],"needs":{}}
	for key in LIMITS:data[key]=0
	return data
func valid(data):
	for key in LIMITS:
		if not g.saves.whole(data.get(key,0),0,LIMITS[key]):return false
	var book=data.get("book",0)
	var end4=data.get("verdict4",-1)
	if not g.saves.whole(end4,-1,1) or (end4>=0)!=(book==10):return false
	if (book>0 or data.get("act",0)>0) and data.get("chapter",0)!=10:return false
	if book==10 and data.get("act",0)!=0:return false
	if not data.get("auto_gear",true) is bool or not data.get("heat",false) is bool:return false
	for k in ["training_tree","wear"]:
		if not data.has(k):continue
		if not data[k] is Array or data[k].size()!=(4 if k=="training_tree" else 3):return false
		for i in data[k].size():
			if not g.saves.whole(data[k][i],0,100 if k=="wear" else [5,5,5,4][i]):return false
	if not data.get("needs",{}) is Dictionary:return false
	for field_id in ["market","purchases"]:
		if not data.get(field_id,{}) is Dictionary:return false
		for product in data.get(field_id,{}):
			if not product is String or product.left(-1) not in h.market.GOODS or product.right(1) not in ["0","1","2"]:return false
	for who in data.get("needs",{}):
		if who not in g.life.neighbors.NAMES or not g.saves.whole(data.needs[who],0,100):return false
	return true
func mount():
	field=null
	patient=null
	town=Town.new()
	g.world.add_child(town)
	town.setup(g)
func tick(dt):
	if not is_instance_valid(town) or not is_instance_valid(g.time_button):return
	town.advance(dt)
	update_clock+=dt
	if update_clock<.5:return
	update_clock=0
	if g.world.kind=="palengke":
		h.market.restock()
		if x.supply_day!=day and g.game_minutes>=840 and g.game_minutes<1080 and not g.world.downpour:
			x.supply_day=day
			for key in x.market:
				var total=h.market.GOODS[key.left(-1)][int(key.right(1))][3]
				x.market[key]=mini(total,int(x.market[key])+ceili(total*.5)) if int(x.market[key])<total else int(x.market[key])
			town.delivery=14
			g.life.toast(t("Dumating ang bagong paninda.","Fresh supplies have arrived."))
	if x.auto_gear and is_instance_valid(g.ext.view) and not g.ext.view.roof:
		var sky=g.ext.view
		x.gear=2 if sky.level>=2 else (1 if sky.level==1 or sky.summer() else 0)
func morning():
	x.board_day=day
	x.boarded=0
	var names=g.life.neighbors.NAMES
	for i in names.size():
		var who=names[i]
		var need=int(x.needs.get(who,30+(3*i)%40))
		var food=10+posmod(i*13+day*7,21)
		var income=45+(i%6)*9
		x.wallets[who]=clampi(int(x.wallets.get(who,75))+income-food,0,220)
		x.needs[who]=clampi(need+food+12,0,100)
func spent():
	var points=0
	for n in x.get("training_tree",[]):points+=int(n)
	return points
func rank(i):return int(x.training_tree[i])
func recovery():
	if x.ill or x.heat or minf(g.city.s.thirst,g.city.s.hunger)<10:return 0.
	var warm=is_instance_valid(g.ext.view) and not g.ext.view.roof and g.ext.view.summer()
	if warm and x.gear!=1:return .45
	return 6.+rank(1)*.35
func weight(id):
	if id=="cell":return 3
	if id=="meal" or id.begins_with("rice"):return 6
	if id in ["coffee","tea"] or id.begins_with("books"):return 4
	return 2
func load_weight():
	var amount=0
	for id in g.life.GOODS:amount+=weight(id)*int(g.kit.inventory.items.get(id,0))
	for id in g.kit.inventory.MEDICINE:amount+=weight(id)*int(g.kit.inventory.items.get(id,0))
	for id in x.purchases:amount+=weight(id)*int(x.purchases[id])
	return amount
func capacity():return 90+rank(0)*20
func can_carry(id):
	if load_weight()+weight(id)<=capacity():return true
	g.life.toast(t("Puno ang bag. Kumain o magbenta muna.","Bag full. Eat or sell an item first."))
	return false
func carry_label():
	return t("Bag","Bag")+"   %.1f / %.1f kg"%[load_weight()*.1,capacity()*.1]
func use_tool(i):
	if x.wear[i]<=0:
		g.life.toast(t("Kailangang kumpunihin sa Serbisyo [N].","Repair in Services [N]."))
		return false
	x.wear[i]=maxi(0,int(x.wear[i])-maxi(3,9-rank(2)))
	return true
func repair(i):
	var cost=ceili((100-x.wear[i])*.5)
	if cost<=0 or not g.ext.spend(cost):return
	x.wear[i]=100
	g.life.save()
	pack()
func hub():
	var v=h.card(t("San Isidro   ·   Buhay at gamit","San Isidro   ·   Life and gear"),"",846)
	h.note(v,carry_label()+"    ·    ₱%d    ·    Lv %d / 50"%[g.coins,g.life.level()])
	var r=h.row(v)
	h.col(r,t("Bag at pagkukumpuni","Bag and repair"),pack)
	h.col(r,t("Mga talento","Skills")+"   +%d"%h.available(),skills)
	r=h.row(v)
	h.col(r,t("Sariling misyon","Personal mission"),personal)
	h.col(r,t("Alaga","Companion"),h.community.pets)
	r=h.row(v)
	h.col(r,t("Sasakyan","Vehicle"),custom)
	h.col(r,t("Kalendaryo at kuryente","Calendar and power"),calendar)
	if h.past_clara():h.btn(v,t("Kabanata IV","Chapter IV"),h.page,true)
	h.btn(v,t("Balik","Back"),h.community.services)
func pack():
	var v=h.card(carry_label())
	h.note(v,t("Walang bigat ang ebidensiya. Kasama sa timbang ang pagkain at suplay.","Evidence is weightless. Food and supplies count toward capacity."))
	for i in 3:
		var names=[t("Radyo","Radio"),t("Kamera","Camera"),t("Ilawan","Lamp")]
		var cost=ceili((100-x.wear[i])*.5)
		h.btn(v,names[i]+"   %d%%    ·    "%x.wear[i]+t("Kumpuni","Repair")+"   ₱%d"%cost,repair.bind(i),false,cost==0 or g.coins<cost)
	h.btn(v,t("Awtomatikong panangga sa panahon","Automatic weather gear")+"    "+("ON" if x.auto_gear else "OFF"),automatic)
	h.btn(v,t("Balik","Back"),hub)
func automatic():
	x.auto_gear=not x.auto_gear
	g.life.save()
	pack()
func skills():
	var v=h.card(t("Kasanayan   ·   %d puntos","Mastery   ·   %d points")%h.available())
	var desc=[t("Pasan   ·   +2 kg sa bag","Hauling   ·   +2 kg capacity"),t("Pahinga   ·   mas mabilis bumawi","Rest   ·   faster recovery"),t("Mekaniko   ·   bawas sira","Mechanic   ·   slower wear"),t("Yabag   ·   mas tahimik sa multo","Footwork   ·   quieter steps")]
	for i in 4:
		h.btn(v,"%s     %d / %d"%[desc[i],rank(i),[5,5,5,4][i]],invest.bind(i),false,h.available()<1 or rank(i)>=(4 if i==3 else 5))
	h.btn(v,t("Ibang talento","Other talents"),h.perks)
	h.btn(v,t("Balik","Back"),hub)
func invest(i):
	if h.available()<1 or rank(i)>=(4 if i==3 else 5):return
	x.training_tree[i]+=1
	g.life.save()
	skills()
func train():
	if x.pet=="" or x.training>=3 or x.fed!=day or x.trained==day:return
	x.trained=day
	x.training+=1
	g.life.earn(12,1)
	g.life.save()
	h.community.pets()
func bandage():
	if g.world.kind not in ["hospital","triage_er","doctor_office","med_opd"] or not x.injury or not g.ext.spend(20):return
	x.injury=0
	if x.ward_rx=="wrap":x.ward_rx=""
	h.community.care.record(h.community,"sprain",20)
	g.life.save()
	h.community.clinic()
func custom():
	var v=h.card(t("Garahe   ·   Pinta","Garage   ·   Livery"))
	if g.ext.x.ride==0:h.note(v,t("Kumuha muna ng sasakyan sa garahe [K].","Get a vehicle at the garage [K]."))
	for i in 5:
		h.btn(v,["Original","Maynila   ·   Ruby","Laguna   ·   Jade","Avenida   ·   Indigo","Bayan   ·   Gold"][i]+("   ₱35" if i else ""),paint.bind(i),x.stripe==i,g.ext.x.ride==0 or x.stripe==i or (i>0 and g.coins<35))
	h.btn(v,t("Balik","Back"),hub)
func paint(i):
	if g.ext.x.ride<=0 or i==x.stripe or (i and not g.ext.spend(35)):return
	x.stripe=i
	g.city.road.refresh_paint()
	g.life.save()
	custom()
func role_id():return g.ROLES.find(g.player_role)
func personal():
	var job=Data.ROLES[role_id()]
	var v=h.card(g.player_name+"    ·    "+h.pair(job,3),"gunita_role%d"%role_id() if x.side==2 else "")
	if x.side==2:g.text(v,h.pair(job,5),20)
	else:
		var site=job[1+x.side]
		h.note(v,g.district.label(site)+"    ·    %d / 2"%(1+x.side))
		var prompts=[["Kunin ang dobleng resibo","Collect the duplicate receipt","Isauli ang sukli","Return the change"],["Kunin ang kandila","Collect a candle","Basbasan ang tahanan","Bless the home"],["Hanapin ang nawawalang tiket","Find the missing ticket","Ipakita sa konduktor","Show the conductor"],["Kunin ang sinulid","Pick up the thread","Itali sa mga pulseras","Tie the wristbands"],["Ayusin ang rekorder","Repair the recorder","Kopyahin ang huling tinig","Copy the final voice"]]
		h.btn(v,h.pair(prompts[role_id()],x.side*2),do_personal,true,g.world.kind!=site)
	h.btn(v,t("Balik","Back"),hub)
func do_personal():
	if x.side>=2 or Data.ROLES[role_id()][x.side+1]!=g.world.kind:return
	x.side+=1
	if x.side==2:
		g.coins+=300
		g.life.earn(110,2)
	g.life.save()
	personal()
func holiday():
	var d=(day-1)%360
	if d<2:return t("Bagong Taon","New Year")
	if d>=300 and d<302:return t("Undas","All Souls")
	if d>=345:return t("Pasko","Christmas")
	if day%7==0:return t("Pista","Fiesta")
	return ""
func calendar():
	var v=h.card(t("Kalendaryo   ·   Araw ","Calendar   ·   Day ")+str(day))
	h.note(v,t("Enero 1–2   Bagong Taon     Nobyembre 1–2   Undas     Disyembre 16–30   Pasko","Jan 1–2   New Year     Nov 1–2   All Souls     Dec 16–30   Christmas"),16)
	if holiday()!="":h.btn(v,holiday()+"   ·   "+t("Makilahok","Join in"),celebrate,true,x.festival_day==day)
	h.note(v,t("Sa bagyo, puwedeng mawalan ng ilaw sa gabi. Gumamit ng generator para sa buong barangay ngayong araw.","Night storms can cut the power. Run the generator to power the neighborhood for today."))
	h.btn(v,t("Generator   ₱25","Generator   ₱25"),generator,false,g.coins<25 or x.restored==day)
	h.btn(v,t("Balik","Back"),hub)
func generator():
	if x.restored==day or not g.ext.spend(25):return
	x.restored=day
	g.mission.sounds.play("motor",-7)
	g.life.save()
	calendar()
func celebrate():
	if x.festival_day==day or holiday()=="":return
	x.festival_day=day
	var date=(day-1)%360
	if is_instance_valid(town):town.stage.celebrate(date)
	if date in [300,301]:
		var estate=g.vigil.estate
		estate.x.haunt=maxi(0,estate.x.haunt-30)
		estate.town.d.shadow=0
	elif date<2:g.life.tiredness(30)
	elif date>=345:g.kit.inventory.add_pickup("bread",2)
	g.city.s.hunger=100.
	g.life.fright(-30)
	g.life.earn(20,2)
	g.life.save()
	calendar()
func floor_job():
	var i=h.community.FLOORS.find(g.world.kind)
	if i<0:return
	var v=h.card("Luntian    ·    %dF"%(i+1))
	var tests=[
	["Walang ID ang bisita. Ano ang unang hakbang?","A visitor has no ID. What first?","Iakyat|Itala sa logbook|Iabot ang susi","Send up|Log the visit|Hand over key",1],
	["May bara sa makina. Ano ang uunahin?","The machine jams. What comes first?","Patayin|Pabilisin|Pukpukin","Power off|Speed up|Strike it",0],
	["Saang kahon ang resibong nakatatak na Disyembre?","Which box gets a December receipt?","Q1|Q3|Q4","Q1|Q3|Q4",2],
	["Alin ang may diperensiya sa tatlong linya?","Which circuit has an abnormal reading?","220 V|0 V|220 V","220 V|0 V|220 V",1],
	["Aling selyo ang para sa orihinal na kopya?","Which seal marks an original?","Unang limbag|Sipi|Burador","First edition|Copy|Draft",0]]
	var test=tests[i]
	g.text(v,h.pair(test,0),20)
	if x.floor_mask&(1<<i):h.note(v,t("Natapos na ang gawaing ito.","Assignment complete."))
	else:
		var options=h.pair(test,2).split("|")
		for j in 3:h.btn(v,options[j],floor_answer.bind(i,j==test[4]))
	h.btn(v,t("Balik","Back"),h.community.lift)
func floor_answer(i,right):
	if g.world.kind!=h.community.FLOORS[i] or x.floor_mask&(1<<i):return
	if right:
		x.floor_mask|=1<<i
		g.coins+=125
		g.life.earn(25,1)
		g.life.save()
		floor_job()
	else:g.info("Luntian",t("Suriin ulit ang tala.","Review the log again."),floor_job)
func records():
	var v=h.card(t("Mga nawawala   ·   Talaan","Missing persons   ·   Archive"))
	var list=[["Sinta","Tiket sa sine","Cinema ticket"],["P. Ramos","Ronda sa Luntian","Luntian patrol"],["Bea","Lumang negatibo","Old negative"]]
	for i in (3 if x.fate==1 else 2):
		var title=h.pair(list[i],1)
		h.note(v,title)
		var r=h.row(v)
		for j in (3 if x.fate==1 else 2):h.col(r,list[j][0],match_file.bind(i,j),i==j and (x.files&(1<<i))!=0,(x.files&(1<<i))!=0)
	h.btn(v,t("Balik","Back"),h.community.records)
func match_file(i,j):
	if g.world.kind!="police" or x.files&(1<<i):return
	if i==j:
		x.files|=1<<i
		g.life.earn(15,1)
		g.life.save()
		records()
	else:g.info(t("Presinto","Station"),t("Hindi tugma ang salaysay. Balikan ang ulat.","The testimony conflicts with the record."),h.community.records)
func portrait(btn,data):
	var p=SequenceArt.new()
	p.saved=data
	p.setup(g,"portrait")
	btn.add_child(p)
	p.position=Vector2(11,6)
func identify(person):
	var fx=h.community.fx
	if not is_instance_valid(fx) or fx.scare!=4 or not is_instance_valid(person.feet):return
	var right=person==fx.target
	if right:
		fx.finish()
		g.life.fright(-10)
		g.life.earn(10,1)
		g.mission.sounds.play("release")
	else:g.life.fright(14)
	g.life.save()
	g.info(t("Sapi","Possession"),t("Bumalik ang tibok. Ligtas na siya.","Their heartbeat returned. They are safe.") if right else t("May tibok siya. Hanapin ang galaw na pabalik-balik.","There’s a pulse. Look for someone pacing unnaturally."),g.close_modal)
func identify_page():
	var v=h.card(t("Sino ang sinapian?","Who is possessed?"),"gunita_extra8")
	h.note(v,h.pair(Data.LINES[8],1))
	var fx=h.community.fx
	if not is_instance_valid(fx) or not fx.target:return
	var people=[fx.target]
	for a in g.population.people:
		if people.size()<4 and a!=fx.target:people.append(a)
	people.sort_custom(func(a,b):return a.feet.position.x<b.feet.position.x)
	for a in people:
		var dx=a.feet.position.x-g.pos.x*S.x
		var where=t("sa kaliwa","left") if dx<0 else t("sa kanan","right")
		h.btn(v,"%s   ·   %d m "%[a.display_name,roundi(absf(dx)/10)]+where,identify.bind(a))
	h.btn(v,t("Bumalik","Return"),g.close_modal)
