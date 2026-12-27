extends RefCounted
const Data=preload("res://scripts/lihim_data.gd")
const D=preload("res://scripts/district_data.gd")
const Screen=preload("res://scripts/pelikula.gd")
const S=Vector2(6.88,3.84)
var g
var h:
	get:return g.expansion
var x:
	get:return g.expansion.x
func t(a,b):return a if h.t("tl","en")=="tl" else b
func case_row():return Data.CASES[mini(9,x.chapter)]
func title():return "%03d    "%mini(30,21+x.chapter)+h.pair(case_row(),1)
func objective():
	if x.chapter==10:return t("Tapos ang 30 kaso. Balikan ang wakas sa H.","30 cases closed. Review your ending with H.")
	return g.district.label(case_row()[0])+"   ·   "+case_row()[3]+"\n"+[t("Kunin ang salaysay","Take the statement"),t("Buuin ang alaala","Recover the memory"),t("Basahin ang natuklasan","Review the discovery")][x.phase]+"   [H]"
func route():
	if x.chapter>=10:return Vector2.INF
	var here=g.world.kind
	var dest=case_row()[0]
	if x.chapter==1:
		if here=="patient404":return Vector2(344,261)
		if here=="ward4":return D.ward_door("patient404")
		if here in D.HOSPITAL and (here!="hospital" or x.phase==0):return D.LIFT_STOP
	if here==dest:return Vector2(422,175) if here=="palengke" else Vector2(344,261)
	if here=="old" and dest=="wing_old":return Vector2(344,138)
	if here in D.LUNTIAN and dest in D.LUNTIAN:return D.LIFT_STOP
	if g.world.exits.has(dest):return g.world.exits[dest]
	var region=D.parent(dest)
	if dest=="hall":region="hub"
	if region not in D.ROUTE:region=D.parent(region)
	if g.world.exits.has(region):return g.world.exits[region]
	if here not in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
	return g.city.edge(region)
func active():
	return h.complete() and x.chapter<10 and at_memory_site() and (g.pos*S).distance_to(route())<=26
func at_memory_site():
	if x.chapter==1:return g.world.kind=="patient404" or (x.phase>0 and g.world.kind=="hospital" and (g.pos*S).distance_to(Vector2(344,261))<=26)
	return g.world.kind==case_row()[0]
func case_page():
	if not h.complete():return
	if x.chapter==10:
		var v=h.card(title(),"lihim_end%d"%x.fate)
		h.note(v,h.pair(Data.ENDINGS[x.fate],0))
		g.text(v,h.pair(Data.ENDINGS[x.fate],2),21)
		h.btn(v,t("Kabanata IV   ·   Ang Mga Nakalimutan","Chapter IV   ·   The Forgotten"),h.iv.page,true)
		if g.vigil.estate.plus_ready():h.btn(v,"New Game +",g.ext.plus)
		archive(v)
		return
	var row=case_row()
	var stage=x.phase
	var v=h.card(title(),"lihim_case%d_%d"%[x.chapter,int(stage==2)] if active() else "",864)
	h.note(v,"  /  ".join([g.district.label(row[0]),row[3]," %d / 3"%(stage+1)]))
	g.modal.name="Investigation"
	if not active():
		g.text(v,t("Puntahan ang marka sa mapa. Pindutin ang H sa lugar ng kaso.","Follow the map marker. Press H at the investigation site."),19)
		var zone=D.parent(row[0])
		if row[0]=="palengke":h.note(v,t("Sa tapat ng aklatan ni Aling Mila, pindutin ang H. Para bumili, pindutin ang E.","Stand by Mila’s bookstall and press H. Press E to shop."))
		if row[0]=="rivera":h.note(v,t("Sa hanay ng mga bahay, kaliwa sa itaas.","In the residential district, upper left."))
		if row[0]=="hall":zone="hub"
		if row[0]!="palengke":h.note(v,g.district.label(zone)+"   ·   "+g.district.label(row[0]))
		if x.chapter==1:h.note(v,t("Sa ospital, gamitin ang elevator sa kanan. Sa 4F, pasukin ang Silid 404 at lumapit sa gitna.","Use the lift on the right in the hospital. Enter Room 404 on 4F and approach the center."))
		if x.chapter==7:h.note(v,t("Sumakay sa elevator ng Luntian sa Distrito Central.","Take the lift in Luntian, Central District."))
		if row[0]=="wing_old":
			if g.world.kind!="old":
				h.note(v,t("Umakyat sa tore sa lumang paaralan sa Tulay.","Climb the tower in the old school at the bridge."))
			elif (g.pos*S).distance_to(route())<=32:
				h.btn(v,t("Umakyat sa tore ng kampana","Climb the bell tower"),g.ext.enter.bind("wing_old"),true)
			else:
				h.note(v,t("Lumapit sa pisara sa harap ng silid at pindutin ang E.","Approach the blackboard at the front and press E."))
	elif stage<2:
		g.text(v,h.pair(row,4),20)
		h.btn(v,t("Pumasok sa alaala","Enter the memory"),begin_memory,true)
	else:
		g.text(v,h.pair(row,6),20)
		if x.chapter==9:
			h.note(v,t("Kapag sinunog ang kontrata, mawawala si Bea.","Burning the contract will erase Bea."),16)
			for i in 3:h.btn(v,h.pair(Data.ENDINGS[i],0),resolve.bind(i),i==0)
		else:h.btn(v,t("Isara ang kaso","Close the case")+"    ·    ₱850   +90 XP",resolve.bind(-1),true)
	archive(v)
func archive(v):
	var r=h.row(v)
	h.col(r,t("Mga tala","Case files"),journal)
	h.col(r,t("Wakas sa Salina","Salina ending"),h.ending)
	h.col(r,t("Balik","Return"),g.close_modal)
func journal(i=-1):
	var v=h.card(t("Mga lihim ng baha","Secrets of the flood"))
	if x.chapter==0:h.note(v,t("Wala pang bagong tala.","No new reports yet."))
	else:
		i=clampi(i if i>=0 else x.chapter-1,0,x.chapter-1)
		var rec=Data.CASES[i]
		h.note(v,"%03d    "%(21+i)+h.pair(rec,1))
		g.text(v,rec[3]+"    ·    "+h.pair(rec,4),19)
		g.text(v,h.pair(rec,6),19)
		var r=h.row(v)
		h.col(r,t("Nakaraan","Previous"),journal.bind(i-1),false,i==0)
		h.col(r,t("Susunod","Next"),journal.bind(i+1),false,i>=x.chapter-1)
	h.btn(v,t("Balik","Back"),case_page)
func resolve(choice):
	if not active() or x.phase!=2:return
	if (x.chapter==9 and choice not in [0,1,2]) or (x.chapter<9 and choice!=-1):return
	x.chapter+=1
	x.phase=0
	x.fate=choice
	if choice==1:
		g.population.bea_missing=true
		g.population.hour=-1
		if g.city.s.active=="Bea":g.city.s.active=""
		if g.city.phone.incoming=="Bea":g.city.phone.stop_ring()
	g.coins+=850
	g.life.earn(90,2)
	g.life.fright(-12)
	g.mission.sounds.play("release")
	g.life.save()
	g.update_world()
	case_page()
# The player walks through a recovered scene and interacts with objects in sequence.
const TRACKS=[
	["Tatlong maikling tunog, saka isang mahaba.","Three short notes, then one long.","Maikli|Bura|Mahaba","Short|Erase|Long",[0,0,0,2]],
	["Hanapin ang walang pangalan. Itapat dito ang tiket.","Find the blank wristband. Match the ticket to it.","Tiket|Walang ngalan|May ngalan","Ticket|Blank band|Named band",[1,0]],
	["Sundan ang pulang payong mula sa labas hanggang sa salamin.","Follow the red umbrella from outside to the reflection.","Takilya|Salamin|Kalye","Booth|Mirror|Street",[2,0,1]],
	["Sa aklat nakatago ang sulat. Iabot sa tunay na tindera, may anino siya.","Find the letter in the book. Give it to the seller with a shadow.","Anino|Aklat|Kawangis","Shadow|Book|Double",[1,0]],
	["Dalawa ang nagbayad. Siyasatin ang walang tiket at ang bakanteng upuan.","Two paid. Inspect the missing ticket and the empty seat.","May tiket|Upuan|Walang tiket","Paid|Seat|Unpaid",[2,1]],
	["Patayin ang ilaw, kunin ang ulat sa ilalim ng mesa, saka sindihan uli.","Cut the light, take the report under the table, then restore power.","Mesa|Ilaw|Pinto","Table|Light|Door",[1,0,1]],
	["Basahin ang kopya ng pamilya, saka ang tala ng huling ronda.","Read the family copy, then inspect the last patrol.","Hepe|Ronda|Pamilya","Chief|Patrol|Family",[2,1]],
	["Ibalik ang kuryente. Ilagay ang sobre sa imprenta bago pindutin ang selyo.","Restore power. Feed an envelope to the press and stamp it.","Selyo|Kuryente|Sobre","Stamp|Power|Envelope",[1,2,0]],
	["Ibaligtad ang litrato. Sundin ang pirma hanggang sa unang tagahatid.","Turn the print over. Follow the signature to the first courier.","Pirma|Lolo Ben|Larawan","Signature|Ben|Photo",[2,0,1]],
	["Ihatid kay Clara ang tinig ni Sinta bago buksan ang huling sobre.","Bring Sinta’s voice to Clara before opening the last envelope.","Sinta|Sobre|Clara","Sinta|Envelope|Clara",[0,2,1]]]
func begin_memory():
	if not active() or x.phase>=2:return
	x.phase=1
	g.life.save()
	var v=h.card(title(),"",872)
	var q=TRACKS[x.chapter]
	h.note(v,h.pair(q,0))
	var screen=show_screen(v,"past")
	screen.labels=h.pair(q,2).split("|")
	screen.clues=q[4]
	screen.challenge=x.chapter
	var r=h.row(v)
	h.col(r,t("Kaliwa  A","Left  A"),screen.seek.bind(-1))
	h.col(r,t("Siyasatin","Inspect"),screen.inspect,true)
	h.col(r,t("Kanan  D","Right  D"),screen.seek.bind(1))
	h.btn(v,t("Umalis sa alaala","Leave memory"),case_page)
func recovered():
	if not active() or x.phase!=1:return
	x.phase=2
	g.life.save()
	case_page()
func show_screen(v,mode):
	var film=Screen.new()
	film.setup(g,mode)
	v.add_child(film)
	return film
func haunt(pic):
	var ghost=Screen.new()
	ghost.setup(g,"photo")
	pic.add_child(ghost)
	ghost.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
