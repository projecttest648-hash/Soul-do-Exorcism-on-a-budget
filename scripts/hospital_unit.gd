extends Node2D
## A room owns its props and staff. Rebuilding the world releases all of them.
const D=preload("res://scripts/district_data.gd")
const Art=preload("res://scripts/clinical_art.gd")
const Props=preload("res://scripts/ward_props.gd")
const G=preload("res://scripts/gamit.gd")
const K=preload("res://scripts/kanto_details.gd")
const Bed=preload("res://scripts/bedside.gd")
const Walk=preload("res://scripts/human_walk.gd")
const S=Vector2(6.88,3.84)
const SERVICE=Vector2(552,240)
const CR=Vector2(405,118)
const NOTES=[
	["Naiwan ang radyo ko sa pier. Naririnig ko pa rin ang balita.","I left my radio at the pier. I can still hear the news."],
	["Kapatid ko ang kumuha ng litrato. Siya ang nasa likod ng kamera.","My sister took that picture. She’s behind the camera."],
	["May pahina sa libro na basa pa. Hindi ko alam kung bakit.","One page of my book is still wet. I don’t know why."],
	["Sa gabi, may naglalagay ng tubig sa tabi ko.","Someone leaves water beside me at night."],
	["Hiniram ko ang laruang ito sa apo ko. Siya naman ang nagbabantay sa akin.","I borrowed this toy from my grandchild. Now it’s my turn to be looked after."],
	["Bago mag-ala-una, nag-iiba ang istasyon ng radyo.","Just before one, my radio changes stations."],
	["Kita mo ang ilaw sa litrato? Wala pa ang ospital noon.","See the light in the photo? The hospital wasn’t built yet."],
	["Tuwing umaga, iba ang ayos ng mga litrato ko.","Every morning my photographs have been rearranged."],
	["May sulat ang asawa ko sa likod ng lumang litrato.","My wife wrote a note on the back of that old photo."],
	["Tapos ko na ang libro. Naghihintay na lang ako ng sundo.","I finished the book. I’m just waiting for my ride."],
	["Kanina pa may kumakatok sa labas ng 404.","Someone keeps knocking outside 404."],
	["May dalawang pulseras. Tingnan mo ang petsa sa ilalim ng pangalan.","There are two wristbands. Look at the date under the name."]]
const DAY_LINES=[
	["Sa Lunes, unang biyahe ulit ako.","Monday, I’m taking the first boat out."],
	["Sabi niya, may dala raw siyang mainit na pandesal.","She promised to bring warm bread."],
	["Paborito ng apo ko ang pahinang iyon.","That’s my grandchild’s favorite page."],
	["Salamat. Hindi na gaanong masakit ang ulo ko.","Thanks. My head feels a little better."],
	["Pagbalik ng apo ko, ibabalik ko rin ito.","I’ll give it back when my grandchild visits."],
	["Umaga lang malinaw ang balita rito.","The news only comes through in the morning."],
	["Pakisabi sa kapatid ko, nandito ako.","Tell my sister I’m right here."],
	["Inayos ko na naman. Sana manatili silang ganyan.","I put them back. Maybe they’ll stay that way."],
	["Tingnan mo, magkapareho ang petsa sa tiket at litrato.","Look, the ticket and the photo have the same date."],
	["Sabi ng sundo ko, sa ibaba na lang daw ako maghintay.","My ride wants me to wait downstairs."],
	["May naghahanap ba sa batang iyon?","Is anyone looking for that child?"],
	["Huwag mong iwawala ang pulseras, ha?","Keep that wristband safe, will you?"]]
const NIGHT_LINES=[
	["Naririnig mo rin ba ’yung busina ng bangka?","Can you hear the boat horn too?"],
	["Dalawa lang kami noon. Kanino kaya ’yung anino?","There were only two of us. Whose shadow is that?"],
	["May tumutulo sa libro. Tuyo naman ang kisame.","Something’s dripping on my book. But the ceiling’s dry."],
	["Puno na naman ang baso. Ikaw ba ’yon?","My glass is full again. Was that you?"],
	["Kanina, may tumatawa sa ilalim ng kama.","I heard laughter under the bed earlier."],
	["Sandali. Parang tinatawag ako sa radyo.","Wait. I think I heard my name on the radio."],
	["Nasa labas na naman ng bintana ’yung ilaw.","There’s that light outside the window again."],
	["Hayan na. ’Yan ang kantang sinasabi ko.","There it is. That’s the song I told you about."],
	["Huwag mo munang patayin ang ilaw. Babasahin ko ulit.","Leave the light on a bit. I want to read it again."],
	["Wala na ang sundo ko. Bukas na lang siguro.","My ride’s gone. Maybe tomorrow."],
	["Tatlong katok. Tapos, yabag ng bata.","Three knocks. Then a child’s footsteps."],
	["Salamat sa ilaw. Akala ko mag-isa na naman ako.","Thanks for the light. I thought I was alone again."]]
var w
var g
var id
var floor_no
var night
const Detail=preload("res://scripts/ward_detail.gd")
var screens=[]
var display
var chair
var porter
var feed
var video
var curtain
var closed=true
var cooler
var monitor
var scope
var bed
var attendants
var station=Vector2(216,177)
var service=["",""]
var clock=0.
var last_sky=-1

func art(parent,kind,x,y,width=0,depth=0,variant=0):
	var p=Art.new()
	p.kind=kind
	p.name=kind.capitalize()
	p.variant=variant
	p.position=Vector2(x,y)
	p.z_index=int(y)
	parent.add_child(p,true)
	if width>0:
		parent.solids.append(Rect2(x-width*.5,y-depth,width,depth+1))
		parent.contact_shadow(Vector2(x+3,y-1),Vector2(width*.59,5),.24)
	return p

func setup(world):
	w=world
	id=w.kind
	floor_no=D.hospital_floor(id)
	name="Hospital"
	z_index=-2
	if id in D.LEVELS and id!="med_roof":
		art(w,"door",SERVICE.x,SERVICE.y,45,9,1)
	if id in D.UNITS or D.restroom(id):department()

func bind_game(game):
	g=game
	cooler=w.get_node_or_null("Dispenser")
	night=preload("res://scripts/ward_night.gd").new()
	w.add_child(night)
	night.setup(self)
	outfit()
	if attendants:attendants.game=g
	if id=="med_roof":queue_redraw()
	if id=="med_icu" and g.expansion.x.operation_day==g.life.state.day and g.expansion.x.ward_aid==g.expansion.community.care.gross():
		var trolley=w.get_node_or_null("Stretcher")
		if trolley:
			trolley.room=preload("res://scripts/operating_theatre.gd").patient_profile(g,false)
			trolley.profile=trolley.resting_profile()
			trolley.patient=true
			trolley.name="RecoveryBed"
			trolley.queue_redraw()
	for solid in w.solids:
		if solid.size.x>=22 and solid.size.y>=10:
			var p=Vector2(solid.get_center().x,solid.end.y)
			w.contact_shadow(p+Vector2(4,1),Vector2(solid.size.x*.61,6),.11)
			w.contact_shadow(p-Vector2(0,2),Vector2(solid.size.x*.47,3),.22)

func staff(patient_bed):
	bed=patient_bed
	attendants=preload("res://scripts/ward_rounds.gd").new()
	attendants.setup(bed,w)

func bedside(world,left,num):
	curtain=art(world,"curtain",297,207)
	curtain.open=1.
	art(world,"door",CR.x,CR.y,49,9)
	art(world,"cabinet",130,147,48,14).scale=Vector2(.83,.91)
	var n=[201,202,203,204,301,302,303,304,401,402,403,404].find(num)
	var token=art(world,"token",left,262,0,0,[5,1,2,3,4,5,0,1,0,2,3,4][n])
	token.z_index=284
	scope=art(world,"scope",140,189)
	scope.scale=Vector2.ONE*.9
	scope.z_index=190

func blocks(p):
	return (attendants and attendants.blocks(p)) or (curtain and curtain_rect(curtain.open).has_point(p))

func curtain_rect(amount):
	var height=19+roundi(111*amount)
	return Rect2(287,207-height,20,height+3)

func tick(dt):
	clock+=dt
	shift(dt)
	if id=="med_icu" and g.expansion.x.operation_day!=g.life.state.day and w.has_node("RecoveryBed"):
		var trolley=w.get_node("RecoveryBed")
		trolley.patient=false
		trolley.name="Stretcher"
		trolley.queue_redraw()
	if id=="med_roof" and last_sky!=int(g.game_minutes/60.):
		last_sky=int(g.game_minutes/60.)
		queue_redraw()
	if attendants:attendants.tick(dt)
	if curtain:
		var next=move_toward(curtain.open,1. if closed else 0.,dt*2.)
		if next!=curtain.open:
			if closed and curtain_rect(next).has_point(g.pos*S):
				closed=false
			else:
				curtain.open=next
				curtain.queue_redraw()
	if scope and int(clock*18)!=int((clock-dt)*18):
		scope.clock=clock
		scope.queue_redraw()
	night.tick(dt)

func near(c,p):
	if cooler and p.distance_to(cooler.position+Vector2(0,9))<23:
		return c.prompt("med:drink",c.t("Uminom ng tubig","Drink water"))
	if attendants and attendants.available and attendants.role==1 and attendants.person.position.distance_to(p)<26:
		return c.prompt("med:round",c.t("Kausapin ang doktor","Talk to the doctor"))
	if curtain:
		if p.distance_to(CR+Vector2(0,12))<24:return c.prompt("med:wc",c.t("Pumasok sa CR","Use restroom"))
		if p.distance_to(Vector2(297,208))<28:
			return c.prompt("med:curtain",c.t("Buksan ang kurtina","Open curtain") if closed else c.t("Isara ang kurtina","Close curtain"))
	if id in D.LEVELS:
		if id not in D.HOSPITAL and D.LIFT_ZONE.has_point(p):return c.prompt("med:lift","Elevator   B1 – RF")
		if id!="med_roof" and p.distance_to(SERVICE)<33:return c.prompt("med:dir",c.t("Mga departamento","Departments"))
	if id=="med_icu":
		for i in screens.size():
			if p.distance_to(Vector2(270+252*i,192))<24:return c.prompt("med:rail"+str(i),c.t("Kurtina","Privacy curtain")+"   "+str(i+1))
	if chair and p.distance_to(Vector2(130,278))<29:
		return c.prompt("med:wheel",c.t("Ibalik ang wheelchair","Return wheelchair") if c.rolling else c.t("Gamitin ang wheelchair","Use wheelchair"))
	if video and p.distance_to(Vector2(464,194))<34:return c.prompt("med:video",c.t("Rekord ng CCTV","CCTV playback"))
	if D.patient(id) and p.distance_to(Vector2(258,269))<23:
		return c.prompt("med:chart",c.t("Tala ng pagdalaw","Visit chart"))
	if service[0]!="" and p.distance_to(station)<35:
		return c.prompt("med:use",c.h.pair(service,0))
	return false

func interact(c,action):
	if not action.begins_with("med:"):return false
	match action:
		"med:rail0","med:rail1":
			var i=int(action.right(1))
			if i<screens.size():
				screens[i].active=not screens[i].active
				g.mission.sounds.play("paper",-6)
		"med:wheel":
			c.rolling=not c.rolling
			chair.visible=not c.rolling
			g.gesture.queue_redraw()
			g.life.toast(c.t("Ibabalik sa paglabas ng ospital.","Returned when you leave the hospital.") if c.rolling else c.t("Naibalik na.","Returned."))
		"med:video":night.surveillance(c)
		"med:chart":
			var panel=c.h.card(D.ROOMS[id][2]+"    /    "+id.right(3))
			c.h.note(panel,c.t("Huling pagdalaw   ·   ","Last visit   ·   ")+(c.t("Araw ","Day ")+str(int(c.x.chart[id])) if c.x.chart.has(id) else "—"))
			g.text(panel,c.h.pair(NOTES[[201,202,203,204,301,302,303,304,401,402,403,404].find(bed.room)],0),18)
			c.h.btn(panel,c.t("Isara","Close"),g.close_modal,true)
		"med:round":g.info("Dra. Celia Flores",c.h.pair(c.CELIA.round,0),g.close_modal,"celia_round")
		"med:drink":
			g.city.s.thirst=100.
			g.life.update_badge()
			g.gesture.perform("drink")
			g.mission.sounds.play("coffee")
			g.life.save()
			g.life.toast(c.t("Tubig   100%","Water   100%"))
		"med:curtain":
			closed=not closed
			g.mission.sounds.play("paper",-6)
		"med:wc":c.go("wc"+id.right(3))
		"med:dir":directory(c)
		"med:lift":c.ward_lift()
		"med:use":use(c)
	return true

func directory(c):
	var v=c.h.card(c.t("Mga departamento","Departments")+"     /     "+("B1" if floor_no==0 else str(floor_no)+"F"))
	for key in D.UNITS:
		if D.parent(key)==id and key not in D.LEVELS:
			var locked=key=="med_files" and not (c.h.complete() and c.x.chapter>=1)
			c.h.btn(v,g.district.label(key)+(c.t("   ·   Kaso 022","   ·   Case 022") if locked else ""),c.go.bind(key,Vector2(344,305)),false,locked)
	c.h.btn(v,c.t("Bumalik","Back"),g.close_modal)

func converse(c):
	var n=[201,202,203,204,301,302,303,304,401,402,403,404].find(bed.room)
	var line=int(c.ward_chats.get(id,0))%3
	c.ward_chats[id]=line+1
	c.x.chart[id]=int(g.life.state.day)
	var reply=D.ward_line(id,c.t("tl","en")=="en")
	var cue=id
	if line==1:
		reply=c.h.pair(NOTES[n],0)
		cue+="_note"
	elif line==2:
		reply=c.h.pair(NIGHT_LINES[n] if g.time_button.is_night else DAY_LINES[n],0)
		cue+="_night" if g.time_button.is_night else "_day"
	g.info(D.ROOMS[id][2],reply,g.close_modal,cue)

func use(c):
	var line=""
	match id:
		"med_rx":g.life.open("shop");return
		"med_opd":c.clinic();return
		"med_icu":
			if c.x.operation_day==g.life.state.day:
				c.care.review(c);return
			line=c.t("Tahimik ang silid. Kumukurap ang berdeng ilaw.","The ward is quiet. A green light blinks.")
		"med_bill":c.care.statement(c);return
		"med_lab":line=c.vitals()
		"med_xray":line=c.t("May marka ng pilay sa tala.","Sprain noted on file.") if c.x.injury else c.t("Walang bagong pinsala sa tala.","No new injuries on file.")
		"med_or":c.care.admit(c);return
		"med_files":line=c.t("404   ·   Dalawang pulseras ang inilabas sa iisang petsa. Isa lang ang nasa tala.","404   ·   Two wristbands were issued on the same day. Only one is on file.")
		"med_morgue":line=c.t("May tag na walang pangalan. Basa pa ang tali.","A nameless tag. Its string is still wet.")
		"med_supply":c.dry();return
		"med_power":
			night.restore()
			g.mission.sounds.play("key")
			line=c.t("Gumagana na ang reserbang kuryente.","Backup power online.")
		"med_roof":
			c.go("ward4",Vector2(344,298))
			g.gesture.stairs(false)
			return
		_:
			g.mission.sounds.play("coffee")
			line=c.t("Naghugas ka ng kamay.","You washed your hands.")
	g.info(g.district.label(id),line,g.close_modal)

func department():
	if D.restroom(id):
		# A compact tiled bathroom, with a private return to the same bed.
		w.room_bounds=Rect2(214,152,260,192)
		art(w,"sink",268,202,46,18)
		art(w,"toilet",408,204,36,26)
		G.put(w,"screen",409,269,55,14)
		G.put(w,"mat",268,237,0,0,"438a8b",.72,-2)
		station=Vector2(268,214)
		service=["Maghugas ng kamay","Wash hands"]
		return
	if id in D.LEVELS:
		K.piece(w,"lift",491,110,"RF" if id=="med_roof" else "B1",77,11)
		if id=="med_roof":
			art(w,"tank",194,221,105,40)
			art(w,"door",423,217,46,10,2)
			station=Vector2(423,231)
			service=["Hagdan papuntang 4F","Emergency stairs to 4F"]
			for x in [186,492]:G.put(w,"garden",x,311,132,20)
		else:
			for x in [167,260,428]:art(w,"crates",x,161,77,27)
			G.put(w,"locker",195,297,85,15,"638383")
			art(w,"generator",452,292,118,36)
		return
	station=Vector2(211,192)
	match id:
		"med_rx","med_bill","med_opd":
			service={"med_rx":["Bumili ng gamot","Buy medicine"],"med_bill":["Bayarin at resibo","Billing and receipts"],"med_opd":["Magpakonsulta","Consultation"]}[id]
			K.piece(w,"counter",211,177,["PHARMACY","BILLING","OUTPATIENT"][[ "med_rx","med_bill","med_opd"].find(id)],152,23)
			K.resident(w,184,151,5,"nurse",Vector2.DOWN)
			if id=="med_rx":
				for x in [411,477,543]:art(w,"cabinet",x,151,58,17)
				G.put(w,"rx",462,220,100,18,"",.85)
			elif id=="med_opd":
				Props.put(w,"exam",463,168,84,23)
				G.put(w,"screen",463,224,57,14)
			else:
				K.piece(w,"files",470,168,"INSURANCE",127,18)
				Props.put(w,"certificate",211,60)
			for x in [183,456]:G.put(w,"pew",x,287,108,16,"39787a")
			Props.put(w,"dispenser",551,301,22,14)
		"med_lab","med_xray","med_or","med_icu":
			service={"med_lab":["Tingnan ang kondisyon","Review vitals"],"med_xray":["Tingnan ang X-ray","Review X-ray"],"med_or":["Silid-operahan","Operating theatre"],"med_icu":["Suriin ang monitor","Inspect monitor"]}[id]
			if id=="med_lab":
				for x in [208,459]:art(w,"lab",x,175,94,23)
			elif id=="med_xray":
				art(w,"machine",211,175,58,17)
				Props.put(w,"lightbox",211,63)
				Props.put(w,"exam",455,184,84,25)
			else:
				Bed.install(w,Vector2(211,178),"44817b")
				if id=="med_or":
					art(w,"lamp",211,140)
					art(w,"lab",460,176,98,23)
				else:
					var second=Bed.install(w,Vector2(463,177),"39787a")
					second.name="Stretcher2"
					G.put(w,"monitor",385,171,24,12)
					G.put(w,"monitor",128,171,24,12)
					scope=art(w,"scope",128,172)
			art(w,"cabinet",142,283,58,17)
			G.put(w,"locker",488,302,77,16,"638383")
			K.piece(w,"desk",232,297,"office",100,22)
		"med_files":
			service=["Basahin ang tala ng 404","Read file 404"]
			for x in [211,473]:K.piece(w,"files",x,177,"ARCHIVE",126,24)
			K.piece(w,"desk",207,292,"office",97,23)
			G.put(w,"locker",459,294,84,17,"638383")
		"med_morgue":
			service=["Siyasatin ang tag","Inspect tag"]
			for x in [211,472]:art(w,"cold",x,174,107,20)
			Bed.install(w,Vector2(421,282),"617881")
			G.put(w,"screen",203,300,48,16)
		"med_supply":
			service=["Magpalit ng damit","Change into dry clothes"]
			for x in [211,469]:
				G.put(w,"locker",x,177,82,24,"638383")
				art(w,"crates",x,287,75,24)
		"med_power":
			service=["Buksan ang generator","Start generator"]
			art(w,"generator",211,177,120,34)
			G.put(w,"locker",460,177,82,21,"638383")
			for x in [161,478]:art(w,"crates",x,284,79,22)
	G.put(w,"mat",344,332,0,0,"306666",.75,-2)

func _draw():
	if D.restroom(id):
		for side in [99,477]:
			draw_rect(Rect2(side,98,112,248),Color("172736"))
			draw_rect(Rect2(side+4,104,103,235),Color("213a45"))
		draw_rect(Rect2(210,98,268,51),Color("50787e"))
		for i in 12:draw_rect(Rect2(211+22*i,142,20,5),Color("a7c6bf"))
	if id=="med_roof":
		var dark=g!=null and (g.game_minutes>=1080 or g.game_minutes<360)
		draw_rect(Rect2(99,43,489,64),Color("172943" if dark else "82bccb"))
		for i in 30:
			var y=65+(i*13)%28
			draw_rect(Rect2(100+16*i,y,17,107-y),Color("39536c" if dark else "618b9b"))
			for j in 3:draw_rect(Rect2(103+16*i+4*j,y+4,2,3),Color("e9c987" if dark else "b5d1ce"))
		for i in 4:draw_line(Vector2(99,92+4*i),Vector2(580,92+4*i),Color("263743"),1)
		for i in 21:draw_rect(Rect2(100+i*24,86,2,22),Color("273844"))
	if id in D.UNITS or D.restroom(id):
		var title="CR   /   "+id.right(3) if D.restroom(id) else D.UNITS[id][1].to_upper()
		draw_rect(Rect2(276,54,136,23),Color("1b3440"))
		draw_rect(Rect2(278,56,132,19),Color("2a666b"))
		draw_string(ThemeDB.fallback_font,Vector2(279,69),title,HORIZONTAL_ALIGNMENT_CENTER,130,10,Color("fff0c8"))
	if id in D.UNITS and id!="med_roof":
		for x in [307,381]:
			draw_rect(Rect2(x,108,2,221),Color("396b7299"))
			draw_rect(Rect2(x+2,108,1,221),Color("fffad27e"))
		for x in [117,399]:
			draw_rect(Rect2(x,117,170,69),Color("387c8623"))
			draw_rect(Rect2(x,186,170,2),Color("39767765"))
	if service[0]!="":
		draw_rect(Rect2(station.x-18,station.y,36,2),Color("cea65e"))

func outfit():
	match id:
		"hospital":
			display=Detail.put(w,"queue",174,69,73)
			for i in 2:
				var guest=Walk.new([Walk.Look.EDDIE,Walk.Look.NENA][i],w.adult_height())
				guest.position=Vector2(188+i*32,220)
				guest.z_index=221
				w.add_child(guest)
				guest.sit(1.,1 if i==0 else -1,true)
		"triage_er":
			chair=art(w,"wheel",130,272)
			chair.visible=not g.expansion.community.rolling
			Detail.put(w,"oxygen",172,234,232)
			Detail.put(w,"oxygen",429,156,150)
			porter=Walk.new(Walk.Look.EDDIE,w.adult_height())
			w.add_child(porter)
			Props.equip_doctor(porter)
			porter.position=Vector2(386,202)
			porter.z_index=202
		"med_icu","med_or":
			var icu=id=="med_icu"
			for x in ([211,463] if icu else [211]):
				Detail.put(w,"oxygen",x-33,139,137)
				Detail.put(w,"chart",x+38,129,129)
				if icu:screens.append(Detail.put(w,"rail",x,91,183))
			feed=Detail.put(w,"monitor",140 if not icu else 353,119,133)
			if not icu:
				Detail.put(w,"tray",462,165,178)
				var doctor=Walk.new(Walk.Look.NENA,w.adult_height())
				w.add_child(doctor)
				doctor.position=Vector2(509,207)
				doctor.z_index=207
				doctor.face(Vector2.DOWN)
				doctor.draw.connect(func():
					doctor.draw_rect(Rect2(-10,-49,20,6),Color("449497"))
					doctor.draw_rect(Rect2(-7,-36,14,7),Color("d0f1e4"))
					doctor.draw_rect(Rect2(-7,-29,14,16),Color("378a8e"))
					doctor.draw_rect(Rect2(-3,-24,7,3),Color("83c5bd")))
		"med_files":
			video=Detail.put(w,"cctv",473,78,86)
		"med_lab":
			Detail.put(w,"microscope",494,146,178)
			Detail.put(w,"chart",140,134,139)
			Detail.put(w,"tray",249,271,305)
		"med_xray":
			var film=Detail.put(w,"xray",487,75,110)
			film.active=g.expansion.x.injury>0
			Detail.put(w,"monitor",396,145,166)
	if D.patient(id):
		Detail.put(w,"chart",271,273,293)

func shift(dt):
	if feed and int(clock*12)!=int((clock-dt)*12):
		feed.clock=clock
		feed.queue_redraw()
	if display:
		var state=g.expansion.x
		var token=state.ward_queue if state.ward_queue_day==g.life.state.day else 0
		if token!=display.number:
			display.number=token
			display.active=token!=0
			display.queue_redraw()
	if porter:
		var dest=Vector2(386+44*(1.-cos(clock*.78)),204)
		if dest.distance_to(g.pos*S)>29:
			var step=(dest-porter.position).limit_length(dt*42.)
			porter.position+=step
			if step.length()>.05:porter.walk(step)
			else:porter.rest(dt,false)
		else:porter.rest(dt,true)
	for rail in screens:
		var next=move_toward(rail.state,1. if rail.active else 0.,dt*1.8)
		if next!=rail.state:
			rail.state=next
			rail.queue_redraw()
