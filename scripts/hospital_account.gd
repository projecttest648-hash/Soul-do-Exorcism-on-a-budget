extends RefCounted
## Hospital charges are local to the active save. Old saves have no admission or receipts.
const Theatre=preload("res://scripts/operating_theatre.gd")
const Stock=preload("res://scripts/inventory.gd")
const COSTS=[
	["Silid at gamit","Theatre and supplies",75],
	["Pangkat ng operasyon","Surgical team",85],
	["Pagbabantay sa ICU","Recovery in ICU",40]]
const SUBSIDY=80
const MAX_ROWS=8
const LABELS={
	"consult":["Konsulta","Consultation"],"sprain":["Lunas sa pilay","Sprain treatment"],
	"er":["Emergency","Emergency care"],"fever":["Gamot sa lagnat","Fever medicine"],
	"wrap":["Benda","Bandage"],"rehydrate":["Elektrolit","Electrolytes"],
	"operation":["Pagpasok sa OR","OR admission"],"volunteer":["Tulong sa pasyente","Volunteer shift"],
	"payment":["Bayad sa operasyon","Surgery payment"]}

func gross():
	return COSTS[0][2]+COSTS[1][2]+COSTS[2][2]

func balance(x):
	if x.operation_day<0:return 0
	return gross()-x.ward_aid-x.ward_paid

func valid(g,data,save_day=null):
	# Validate against the day in THIS slot, even if a different slot is active.
	if save_day==null:save_day=g.life.state.get("day",1)
	if not g.saves.whole(save_day,0,99999999):return false
	for field in ["consult_day","ward_queue_day"]:
		if not g.saves.whole(data.get(field,-1),-1,int(save_day)):return false
	if not g.saves.whole(data.get("ward_queue",0),0,9999):return false
	if data.get("ward_rx","") not in ["","wrap","fever","rehydrate"]:return false
	if data.get("treatment","") not in ["","injury","ill","assist"]:return false
	for field in ["insured","discharged"]:
		if not data.get(field,false) is bool:return false
	var chats=data.get("ward_chats",{})
	var chart=data.get("chart",{})
	if not chats is Dictionary or not chart is Dictionary or chart.size()>12:return false
	for key in chats:
		if not key is String or not key.begins_with("patient") or key.length()!=10 or key.right(3) not in ["201","202","203","204","301","302","303","304","401","402","403","404"]:return false
		if not g.saves.whole(chats[key],0,3):return false
	for key in chart:
		if key not in chats or not g.saves.whole(chart[key],0,int(save_day)):return false
	var day=data.get("operation_day",-1)
	var aid=data.get("ward_aid",0)
	var paid=data.get("ward_paid",0)
	var serial=data.get("ward_serial",0)
	if not g.saves.whole(day,-1,int(save_day)) or not g.saves.whole(serial,0,99999999):return false
	if not g.saves.whole(aid,0,gross()) or not g.saves.whole(paid,0,gross()-aid):return false
	if day<0:
		if aid!=0 or paid!=0 or not data.get("discharged",true) or data.get("treatment","")!="":return false
	elif int(aid) not in [SUBSIDY,gross(),SUBSIDY+40] or serial==0:return false
	if aid==SUBSIDY+40 and not data.get("insured",false):return false
	if data.get("treatment","")!="" and (data.treatment=="assist")!=(aid==gross()):return false
	var history=data.get("ward_history",[])
	if not history is Array or history.size()!=mini(MAX_ROWS,int(serial)):return false
	var previous=int(save_day)
	var seen_admission=false
	var payments=0
	var admission_date=-1
	for row in history:
		if not row is Array or row.size()!=3:return false
		if not g.saves.whole(row[0],0,previous) or not row[1] is String or row[1] not in LABELS:return false
		if not g.saves.whole(row[2],0,gross()):return false
		previous=int(row[0])
		var amount=int(row[2])
		if row[1] in ["operation","volunteer","payment"] and (day<0 or (not seen_admission and previous<day)):return false
		match row[1]:
			"payment":
				if amount<=0 or amount>gross()-SUBSIDY:return false
				if not seen_admission:payments+=amount
			"operation","volunteer":
				if amount!=0 or (admission_date>=0 and previous>=admission_date):return false
				admission_date=previous
				if not seen_admission:
					if day!=previous or (row[1]=="volunteer")!=(aid==gross()):return false
					seen_admission=true
			"consult","sprain","er":
				if amount!={"consult":0,"sprain":20,"er":60}[row[1]]:return false
			_:
				if amount<1 or amount>Stock.MEDICINE[row[1]]:return false
	if not seen_admission and day>=0 and serial<=MAX_ROWS:return false
	if payments>paid or (seen_admission and payments!=paid):return false
	return true

func record(c,key,amount):
	var x=c.x
	if amount>0 and is_instance_valid(c.g.gesture):c.g.gesture.perform("pay")
	x.ward_serial+=1
	x.ward_history.push_front([int(c.g.life.state.day),key,amount])
	if x.ward_history.size()>MAX_ROWS:x.ward_history.pop_back()

func item(c,v,label,amount,highlight=false):
	var line=HBoxContainer.new()
	v.add_child(line)
	var l=c.g.text(line,label,17,c.g.GOLD if highlight else c.g.PAPER)
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var r=c.g.text(line,amount,17,c.g.GOLD if highlight else c.g.MINT)
	r.custom_minimum_size.x=151
	r.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT

func detail(c,v,aid,paid):
	for row in COSTS:item(c,v,c.h.pair(row,0),"₱%d"%row[2])
	item(c,v,c.t("Kabuuang singil","Total charges"),"₱%d"%gross(),true)
	item(c,v,c.t("Tulong ng ospital","Hospital assistance"),"−₱%d"%aid)
	item(c,v,c.t("Naibayad mo","Your payments"),"₱%d"%paid)
	item(c,v,c.t("Natitirang bayarin","Outstanding"),"₱%d"%(gross()-aid-paid),true)

func statement(c):
	if c.g.world.kind!="med_bill":return
	var x=c.x
	var v=c.h.card(c.t("Kahera   /   1F","Billing   /   1F"),"",746)
	var due=balance(x)
	if x.operation_day>=0:
		c.h.note(v,c.t("Araw %d   ·   ","Day %d   ·   ")%x.operation_day+(c.t("Pasyenteng tinulungan mo","Patient you assisted") if x.ward_aid==gross() else c.g.player_name))
		detail(c,v,x.ward_aid,x.ward_paid)
	else:
		c.h.note(v,c.t("Wala kang utang. Presyo ng mga serbisyo","No balance due. Service rates"))
		for k in ["consult","sprain","er"]:item(c,v,c.h.pair(LABELS[k],0),"₱%d"%{"consult":0,"sprain":20,"er":60}[k])
		item(c,v,c.t("Operasyon matapos ang tulong","Surgery after subsidy"),"₱%d"%(gross()-SUBSIDY))
	item(c,v,c.t("Baryang dala","Cash on hand"),"₱%d"%c.g.coins)
	if due>0:
		var part=mini(20,mini(due,c.g.coins))
		c.h.btn(v,c.t("Bayaran nang buo","Pay in full")+"   ₱%d"%due,pay.bind(c,due,x.ward_serial),true,c.g.coins<due)
		if part>0 and part<due:
			c.h.btn(v,c.t("Maghulog","Pay installment")+"   ₱%d"%part,pay.bind(c,part,x.ward_serial))
		elif part==0:c.h.note(v,c.t("Puwede kang bumalik para magbayad.","You can return to pay later."),16)
	c.h.btn(v,c.t("Tala at tulong pinansiyal","Records and assistance"),records.bind(c))
	c.h.btn(v,c.t("Mga resibo","Receipts"),history.bind(c),false,x.ward_history.is_empty())
	c.h.btn(v,c.t("Isara","Close"),c.g.close_modal)

func history(c):
	if c.g.world.kind!="med_bill":return
	var v=c.h.card(c.t("Huling mga resibo","Recent receipts"),"",746)
	var index=c.x.ward_serial
	c.h.note(v,c.t("Ospital ng San Isidro    ·    Mga naibayad","San Isidro Hospital    ·    Payments"))
	for row in c.x.ward_history:
		var left=("#%04d     "%index)+c.t("Araw %d","Day %d")%row[0]+"     "+c.h.pair(LABELS[row[1]],0)
		item(c,v,left,"₱%d"%row[2])
		index-=1
	c.h.btn(v,c.t("Bumalik","Back"),statement.bind(c),true)

func pay(c,amount,serial):
	if c.g.world.kind!="med_bill" or serial!=c.x.ward_serial:return
	if amount<=0 or amount>balance(c.x) or not c.g.ext.spend(amount):return
	c.x.ward_paid+=amount
	record(c,"payment",amount)
	c.g.life.save()
	c.g.mission.sounds.play("paper")
	statement(c)

func aid_for(x):
	return SUBSIDY+(40 if x.insured else 0)

func records(c):
	var v=c.h.card(c.t("Talaan ng pasyente","Patient record"),"",790)
	c.h.note(v,c.g.player_name+"   /   "+c.vitals())
	if c.x.consult_day>=0:item(c,v,c.t("Huling libreng konsulta","Last free consultation"),c.t("Araw ","Day ")+str(c.x.consult_day))
	if c.x.operation_day>=0:
		item(c,v,c.t("Huling operasyon","Last operation"),c.t("Araw ","Day ")+str(c.x.operation_day))
		item(c,v,c.t("Nakalabas na","Discharged") if c.x.discharged else c.t("Nasa ICU","In ICU"),"₱%d"%balance(c.x))
	if c.x.ward_rx!="":item(c,v,c.t("Reseta sa 1F","Prescription on 1F"),c.h.pair(LABELS[c.x.ward_rx],0))
	c.h.note(v,c.t("Seguro ng barangay   ·   Dagdag na ₱40 sa tulong para sa susunod na operasyon. Libre ang pagpapatala.","Community cover   ·   ₱40 additional aid on future operations. Enrollment is free."),16)
	c.h.btn(v,c.t("Nakatala na","Enrolled") if c.x.insured else c.t("Magpatala sa seguro","Enroll in coverage"),enroll.bind(c),true,c.x.insured)
	c.h.btn(v,c.t("Bumalik","Back"),statement.bind(c))

func enroll(c):
	if c.g.world.kind!="med_bill" or c.x.insured:return
	c.x.insured=true
	c.g.life.save()
	records(c)

func diagnose(c):
	var x=c.x
	var med="wrap" if x.injury else ("fever" if x.ill else ("rehydrate" if x.heat or c.g.city.s.thirst<40 else ""))
	x.ward_rx=med
	x.consult_day=int(c.g.life.state.day)
	c.g.life.save()
	var v=c.h.card(c.t("Pagsusuri ni Dra. Flores","Dr. Flores’s assessment"),"",786)
	c.h.note(v,c.vitals())
	if med!="":
		var finding={"wrap":["May pilay. Puwedeng magpabenda sa klinika.","Sprain noted. Bandaging is available at the clinic."],"fever":["May lagnat. Libre ang konsulta at pamalit na damit.","Fever noted. A consultation and dry clothing are free."],"rehydrate":["Kailangan mo ng tubig. May dispenser sa pasilyo.","Low hydration. There is a water dispenser in the hall."]}
		c.h.note(v,c.h.pair(finding[med],0))
		item(c,v,c.h.pair(LABELS[med],0),"₱%d"%c.g.life.price(med))
		c.h.note(v,c.t("May diskuwento ang unang bili ng nasa reseta sa botika ng ospital.","Your first prescription purchase at the hospital pharmacy is discounted."),16)
	else:c.h.note(v,c.t("Walang kailangang bilhin. Magpahinga muna.","No prescription needed. Take a rest."))
	c.h.btn(v,c.t("Bumalik","Back"),c.clinic,true)

func admit(c):
	if c.g.world.kind!="med_or":return
	var x=c.x
	var v=c.h.card(c.t("Silid-operahan   /   3F","Operating room   /   3F"),"",780)
	if balance(x)>0:
		c.h.note(v,c.t("May natitirang ₱%d. Pumunta sa kahera sa 1F para magbayad nang buo o hulugan.","₱%d remains due. Visit Billing on 1F to pay in full or in installments.")%balance(x))
	elif x.operation_day==c.g.life.state.day:
		c.h.note(v,c.t("Tapos na ang operasyon ngayong araw. Balikan ang pasyente sa ICU.","Today’s surgery is complete. Check on recovery in the ICU."))
	else:
		var personal=bool(x.injury) or x.ill
		c.h.note(v,c.t("Nakatakdang pasyente","Scheduled patient")+"   ·   "+(c.g.player_name if personal else c.t("Bisita mula sa pantalan","Visitor from the pier")))
		if personal:
			c.h.note(v,c.t("Pagsusuri   ·   ","Assessment   ·   ")+(c.t("Pinsala sa binti   /   Suporta sa paa","Leg injury   /   Stabilization") if x.injury else c.t("Lagnat   /   Bantay-pasyente","Fever   /   Monitored care")),16)
		detail(c,v,aid_for(x) if personal else gross(),0)
		c.g.text(v,c.t("Sa 1F ang bayaran matapos ang operasyon. May mas murang lunas din sa klinika.","Pay on 1F after surgery. Less expensive treatment is available at the clinic.") if personal else c.t("Boluntaryo ka sa control panel. Sagot ng ospital ang lahat ng gastos.","Assist at the control panel. The hospital covers the full cost."),17)
		c.h.btn(v,c.t("Simulan ang operasyon","Start surgery"),begin.bind(c,personal),true)
	c.h.btn(v,c.t("Bumalik","Back"),c.g.close_modal)

func begin(c,personal):
	if c.g.world.kind!="med_or" or c.x.operation_day==c.g.life.state.day or balance(c.x)>0:return
	if personal!=(bool(c.x.injury) or c.x.ill):return
	var v=c.h.card(c.t("Pangkat ni Dra. Flores","Dr. Flores’s team"),"",876)
	var scene=Theatre.new()
	v.add_child(scene)
	scene.setup(c,v,personal,finish.bind(c,personal))

func finish(c,personal):
	var x=c.x
	if c.g.world.kind!="med_or" or x.operation_day==c.g.life.state.day or balance(x)>0:return
	if personal!=(bool(x.injury) or x.ill):return
	x.operation_day=int(c.g.life.state.day)
	x.ward_aid=aid_for(x) if personal else gross()
	x.treatment=("injury" if x.injury else "ill") if personal else "assist"
	x.discharged=false
	x.ward_paid=0
	if personal:
		x.ward_rx=""
		x.ill=false
		x.injury=0
		x.wetness=0
		x.heat=false
		c.g.life.tiredness(999)
	record(c,"operation" if personal else "volunteer",0)
	c.go("med_icu",Vector2(226,204))
	recover(c)

func recover(c):
	if c.g.world.kind!="med_icu" or c.x.discharged:return
	var v=c.h.card(c.t("Paglipat sa ICU","ICU transfer"),"",784)
	var transfer=preload("res://scripts/icu_transfer.gd").new()
	v.add_child(transfer)
	transfer.start(c)
	c.h.note(v,c.t("Inihahanda ang papeles sa paglabas.","Preparing the discharge record."),16)
	var leave=c.h.btn(v,c.t("Lumabas sa ICU","Discharge"),discharge.bind(c,transfer),true,true)
	transfer.finished.connect(func():
		if is_instance_valid(leave) and leave.is_visible_in_tree():
			leave.disabled=false
			leave.grab_focus()
	)

func discharge(c,transfer):
	if c.g.world.kind!="med_icu" or c.x.discharged or transfer.age<3.:return
	c.x.discharged=true
	c.g.life.save()
	review(c)

func review(c):
	if c.g.world.kind!="med_icu":return
	var v=c.h.card(c.t("Pagbawi ng lakas   /   ICU","Recovery   /   ICU"),"",746)
	c.h.note(v,c.t("Maayos na ang tibok. Salamat sa tulong mo ngayong araw.","The heartbeat is steady. Thank you for helping today.") if c.x.ward_aid==gross() else c.t("Tapos na ang operasyon mo. Bumalik na ang lakas mo.","Your surgery is over. Your energy is restored."))
	detail(c,v,c.x.ward_aid,c.x.ward_paid)
	if balance(c.x)>0:c.h.note(v,c.t("Magbayad sa kahera sa 1F. Puwede ang hulugan.","Visit Billing on 1F. Installments are accepted."),16)
	c.h.btn(v,c.t("Isara","Close"),c.g.close_modal,true)
