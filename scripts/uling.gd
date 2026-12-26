extends RefCounted
const Strip=preload("res://scripts/witness_strip.gd")

# Source, destination, title, lead, action, evidence, question, options, answer index, result.
const CASES=[
	["church","old","Ang Bakas sa Kahon|The Mark on the Case",
		"Paz: May bakat ng lapis sa loob ng kahon ng tape. Kuskusin mo ng uling. Ganyan kami kumopya ng pangalan sa paaralan.|Paz: There are pencil dents inside the tape case. Rub charcoal over them. That’s how we copied names at school.","Kopyahin ang bakat|Take a rubbing","N. SALAS   ·   IV–B   ·   1994",
		"Sa talaan ng IV–B, sina Nora Salas at Nilo Salas ang magpinsan. Noong 1993 pa lumipat si Nilo. Kaninong kuwaderno ang hahanapin?|Cousins Nora and Nilo Salas were both in IV–B. Nilo transferred in 1993. Whose notebook do you need?","Nilo","Nora","Mila",
		1,"Sa kuwaderno ni Nora, may tiket na ginupit na parang bangka. Labindalawang bata ang iginuhit sa bintana ng bus.|Nora’s notebook holds a ticket cut into a little boat. She drew twelve children in the bus windows."],
	["old","busport","Labindalawang Bata|Twelve Children",
		"Ben: Tinutupi ni Nora ang tiket kapag takot siya. Nasa loob ang bilang ng mga sakay.|Ben: Nora folded tickets when she was scared. The passenger count is inside.","Buklatin ang bangkang papel|Unfold the paper boat","12 bata, 1 guro, 1 drayber.|12 children, 1 teacher, 1 driver.",
		"Labintatlo ang pasaherong nakatala. Hindi kasama ang drayber sa bilang. Ilan ang kulang sa listahan?|The manifest lists thirteen passengers. It excludes the driver. How many passengers are missing?","Isa|One","Dalawa|Two","Wala|None",
		2,"Kumpleto ang mga sumakay. Sa babaan sila nabawasan. Ang huling hintuan ay ang lumang hotel.|Everyone boarded. Someone went missing after arrival. The last stop was the old hotel."],
	["busport","hotel90","Susi sa Bulsa|The Pocket Key",
		"Sa bulsa ng uniporme ng konduktor, may susi. May tatlong guhit sa tangkay at dalawang tuldok sa ulo.|A key sits in the conductor’s uniform pocket. Three lines mark the shaft and two dots mark the bow.","Kunin ang susi|Take the key","Guhit ang palapag. Tuldok ang silid.|Lines mark the floor. Dots mark the room.",
		"Sa likod ng counter, tatlong kahon ng gamit ng mga lumikas ang naiwan. Alin ang bubuksan?|Three boxes of evacuees’ belongings remain behind the counter. Which one opens with the key?","302","203","320",
		0,"Isang tsinelas lang ang naiwan ni Nora. Sa talampakan, nakatahi ang pangalan ng kumbento.|Nora left one slipper behind. The convent’s name is stitched into the sole."],
	["hotel90","convent","Pares ng Tsinelas|A Pair of Slippers",
		"May puting sinulid na nakabuhol sa tsinelas. May resibo sa ilalim ng sapin.|White thread is knotted on the slipper. A receipt lies under the lining.","Hanguin ang resibo|Lift the receipt","Tinahi bago ang misa ng alas-sais, matapos tumila ang ulan nang 05:40.|Mended before six o’clock mass, after the rain stopped at 05:40.",
		"Sister Belen: Tatlong beses akong nagtahi noon. Kailan ko nakasama si Nora?|Sister Belen: I sewed three times that morning. When was Nora with me?","05:15","05:50","06:10",
		1,"Belen: Buhay pa siya kinaumagahan. Pinadala ko siya sa ampunan. Bakit may nakapirma nang patay siya noong gabi?|Belen: She was alive the next morning. I sent her to the orphanage. Who signed off on her death the night before?"],
	["convent","orphan","Dalawang Kaarawan|Two Birthdays",
		"May tala si Belen ng batang ayaw bumitaw sa isang tsinelas. Iba ang pangalan sa bago niyang papeles.|Belen kept a note about a child who clung to a slipper. Her new papers bear another name.","Basahin ang tala ni Belen|Read Belen’s note","Hunyo 12 ang kaarawan. Hunyo 14 ang dating sa ampunan.|Born June 12. Admitted June 14.",
		"Inilagay ng tagatala ang araw ng pagdating bilang kaarawan. Aling bagong rekord ang susundan?|The clerk used the admission date as a birthday. Which new record should you follow?","Lina · 12 Jun","Rosa · 13 Jun","Lia · 14 Jun",
		2,"Lia: Ako si Nora. Huwag mong ipaalam sa kanila kung nasaan ako. Ang kapatid ko ang hanapin mo. Gabi-gabi siyang tumatawag.|Lia: I’m Nora. Please don’t tell them where I live. Find my brother. He calls every night."],
	["orphan","center7","Linyang Walang Bayad|The Free Line",
		"Lia: Mula sa lumang telepono ang tawag. Apat na beses tumutunog, tumitigil, saka dalawang beses pa.|Lia: It’s from the old phone. Four rings, a pause, then two more.","Isulat ang ritmo|Write down the rhythm","Unang pangkat ang linya. Ikalawa ang mesa.|First group is the line. Second is the desk.",
		"Sa call center, tatlo ang teleponong nakasaksak kahit sarado ang opisina. Alin ang sasagutin?|Three phones are still plugged in at the closed call center. Which one do you answer?","L4 · 02","L2 · 04","L6 · 01",
		0,"Jun: Nora, nasa paradahan pa ako. Nasa ilalim ng upuan ang listahan. Huwag mong hayaang sunugin nila ulit.|Jun: Nora, I’m still in the garage. The list is under the seat. Don’t let them burn it again."],
	["center7","garage90","Sa Ilalim ng Upuan|Under the Seat",
		"Sa dulo ng tawag ni Jun, narinig ang guwardiya. Binabasa niya ang plaka mula kanan pakaliwa.|At the end of Jun’s call a guard reads a plate from right to left.","Ihiwalay ang bulong|Isolate the whisper","Siyam, sero, anim.|Nine, zero, six.",
		"Aling sasakyan ang may listahan sa ilalim ng upuan?|Which vehicle holds the list under its seat?","906","690","609",
		2,"Bawat batang idineklarang patay ay may katapat na halaga. Sa bodega dinala ang mga kahong may lumang papeles.|Each child declared dead has a price beside their name. The boxes of original papers went to the warehouse."],
	["garage90","warehouse","Presyo ng Pangalan|The Price of a Name",
		"May papel de karbon sa pagitan ng mga pahina. Sa liwanag, lumilitaw ang mga halagang binura.|There’s carbon paper between the pages. Hold it to the light and the erased amounts appear.","Itapat sa ilaw|Hold it to the light","₱150 bawat pangalan. Labindalawa ang pangalan.|₱150 per name. Twelve names.",
		"Aling resibo ang nagpapatunay na binayaran ang buong listahan?|Which receipt proves the entire list was paid for?","₱1,650","₱1,800","₱1,950",
		1,"Ang pondo para sa mga naulila ang ginamit sa pagbili ng mga pangalan. Nakakabit sa resibo ang selyo ng presinto.|The money to buy the names came from the orphans’ fund. The receipt carries the police seal."],
	["warehouse","police","Ang Ikalawang Pirma|The Second Signature",
		"Sa gilid ng resibo, may sulat ni Jun. ‘Hindi ako ang pumirma. Tingnan mo ang oras ng paglabas ko.’|Jun wrote in the margin. ‘That isn’t my signature. Look at when I left.’","Kopyahin ang oras|Copy the time","Lumabas si Jun nang 21:10. Hindi na siya bumalik.|Jun left at 21:10 and never returned.",
		"Tatlong pirma ni Jun ang nasa logbook ng presinto. Alin ang imposibleng sa kanya?|Three signatures in the station log bear Jun’s name. Which cannot be his?","21:40","20:55","21:05",
		0,"Ramos: Si Jun ang naglabas ng listahan bago nasunog ang bodega. Namatay siya sa pagbabalik para sa pangalawang kopya. Ipinadala niya ang una sa simbahan.|Ramos: Jun got the list out before the warehouse burned. He died returning for the second copy. He sent the first to the church."],
	["police","church","Ang Ikalabintatlong Pangalan|The Thirteenth Name",
		"Sa likod ng blotter, may bilin si Jun. ‘Sa simbahan, bilangin mo ang mga pangalan. Isama mo ako.’|On the back of the report Jun wrote, ‘Count the names in church. Count me too.’","Dalhin ang bilin ni Jun|Take Jun’s message","12 bata at isang gurong naghatid sa kanila.|12 children and the teacher who brought them.",
		"Paz: Si Jun ang kuya ni Nora at guro ng IV–B. Sino ang ikalabintatlong pasahero sa tiket?|Paz: Jun was Nora’s brother and the IV–B teacher. Who was passenger thirteen?","Ang drayber|The driver","Si Jun|Jun","Si Belen|Belen",
		1,"Jun: Nora, pasensiya ka na. Nangako akong susunduin kita. Nasa iyo na ang listahan. Lia: Samahan mo akong magpasya. Baka hinahanap pa rin nila kami.|Jun: Nora, I’m sorry. I promised to come get you. The list is yours now. Lia: Help me decide. They may still be looking for us."]
]
const DISTRICTS={"church":"rosario","old":"bridge","busport":"salina","hotel90":"salina","convent":"salina","orphan":"silong","center7":"silong","garage90":"silong","warehouse":"harbor","police":"central"}
const INTRO=[
	"Matapos ang pag-ere, ibinalik ni Paz ang kahon ng tape. May kumakatok sa loob.|After the broadcast, Paz returns the tape case. Something knocks inside.",
	"Ipinadala ni Ana ang kahon ng tape kay Paz. Kahit wala ang tape, naririnig pa rin ang mga bata.|Ana sent the case to Paz. Even without the tape, the children are still audible."
]
const ENDINGS=[
	"Binasa ni Lia sa radyo ang mga resibo. Itinago niya ang mga pangalan ng mga bata. Sa unang pagkakataon, may mga magulang na nagpunta sa presinto para tumestigo.|Lia read the receipts on air, keeping the children’s names private. For the first time, parents went to the station to testify.",
	"Isa-isang hinatid ni Lia ang mga sulat sa mga pamilya. Sa ikalabindalawang bahay, may nag-abot sa kanya ng litrato. Magkatabi silang dalawa ni Jun sa unang araw ng klase.|Lia delivered the letters in person. At the twelfth house someone gave her a photo. She and Jun stood side by side on the first day of school."
]
const NEXT="Sa ilalim ng papel de karbon, lumitaw ang pirma mo. Tatlumpung taon na ang petsa.|Beneath the carbon paper, your signature appears. The date is thirty years old."
var owner
var b:
	get:return owner.get_ref()
var g:
	get:return b.g
var v:
	get:return b.v
var x:
	get:return b.x
var n:
	get:return x.uling

func unlocked():
	return b.finished() and x.radio==10

func active():
	return unlocked() and n<10

func valid(record):
	var i=record.get("uling",0)
	var step=record.get("rubbing",0)
	var choice=record.get("disclosure",-1)
	if not g.saves.whole(i,0,10) or not g.saves.whole(step,0,2) or not g.saves.whole(choice,-1,1):return false
	if record.get("radio",0)!=10 and (i!=0 or step!=0):return false
	if i==10:return step==0 and choice>=0
	return choice==-1

func title(i):
	return "%03d   ·   "%(81+i)+b.p(CASES[i][2])

func entrance():
	return CASES[n][mini(1,x.rubbing)] if active() else ""

func district():
	return DISTRICTS.get(entrance(),"")

func here():
	return active() and g.world.kind==entrance()

func objective():
	if not active():return b.t("090   ·   Tapos na ang Mga Pangalan sa Uling","090   ·   Names in Charcoal complete")
	var action=[b.p(CASES[n][4]),b.t("Suriin ang ebidensiya","Check the evidence"),b.t("Itala ang kaso","File the case") if n<9 else b.t("Magpasya","Decide")]
	return g.district.label(district())+"   /   "+g.district.label(entrance())+"\n"+v.hint(15)+"   "+action[x.rubbing]

func tracker():
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(mini(n,9))
	g.quest_status.text="%d / 10"%n
	g.objective_label.text=objective()
	g.spirit_progress.text=b.t("Katibayan   ","Evidence   ")+"%d / 10"%(n+mini(1,x.rubbing))
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(90,81+n)
	g.quest_drawer.reset_size()

func desk(retry=false):
	if not unlocked():return
	var part=""
	if n<10 and here() and x.rubbing!=1:part="b" if x.rubbing==2 else "a"
	var card=v.case_card(b.t("Mga Pangalan sa Uling","Names in Charcoal")+"    /    %02d · 10"%n,950,n+81,part)
	g.text(card,title(mini(n,9)),22,g.GOLD)
	if n==10:
		v.note(card,b.p(ENDINGS[x.disclosure]))
		g.text(card,b.p(NEXT),19)
		v.btn(card,b.finale.title(mini(9,x.finale)),b.finale.desk,true)
	else:
		var c=CASES[n]
		Strip.mount(card,g,8,n,x.rubbing)
		if n==0 and x.rubbing==0:v.note(card,b.p(INTRO[x.broadcast]),17)
		if x.rubbing>0:
			g.text(card,g.district.label(c[0])+"   /   "+b.p(c[5]),18,g.MINT)
		if not here():
			v.note(card,objective())
			v.btn(card,b.t("Ituro sa mapa","Pin route"),v.pin.bind(district()),true)
		elif x.rubbing==0:
			g.text(card,b.p(c[3]),19)
			v.btn(card,b.p(c[4]),collect.bind(n),true)
		elif x.rubbing==1:
			g.text(card,b.p(c[6]),19)
			if retry:v.note(card,b.t("Hindi tugma. Balikan ang ebidensiya sa itaas.","Mismatch. Check the evidence above."),16)
			var choices=v.row(card)
			for j in 3:v.col(choices,b.p(c[7+j]),answer.bind(n,j))
		else:
			g.text(card,b.p(c[11]),19)
			if n==9:
				v.note(card,b.t("Permanente ang pasya mo.","This choice is permanent."),16)
				v.btn(card,b.t("Ipaere ang ulat sa radyo","Broadcast the report"),finish.bind(n,0),true)
				v.btn(card,b.t("Sulatan ang mga pamilya","Write to the families"),finish.bind(n,1))
			else:v.btn(card,b.t("Isara ang kaso","File the case"),finish.bind(n,0),true)
	var row=v.row(card)
	v.col(row,b.t("Mga tala","Case files"),archive.bind(n-1),false,n==0)
	v.col(row,"071–080   ·   Radyo",b.radio.desk)
	v.col(row,b.t("Isara","Close"),g.close_modal)

func checkpoint():
	v.data.pin=""
	tracker()
	g.life.save()
	g.mission.sounds.play("paper")
	desk()

func collect(i):
	if not here() or i!=n or x.rubbing!=0:return
	x.rubbing=1
	checkpoint()

func answer(i,j):
	if not here() or i!=n or x.rubbing!=1 or j not in [0,1,2]:return
	if j!=CASES[n][10]:
		desk(true)
		return
	x.rubbing=2
	checkpoint()

func finish(i,choice):
	if not here() or i!=n or x.rubbing!=2 or choice not in [0,1] or (i<9 and choice!=0):return
	var pay=1000+i*100
	var xp=350+i*15
	if i==9:x.disclosure=choice
	x.uling+=1
	x.rubbing=0
	v.data.pin=""
	g.coins+=pay
	g.life.earn(xp,5 if i==9 else 2)
	tracker()
	g.life.save()
	g.mission.sounds.play("release")
	var card=v.panel(title(i))
	v.note(card,b.p(ENDINGS[choice]) if n==10 else title(n)+"   /   "+g.district.label(entrance()))
	if n==10:g.text(card,b.p(NEXT),19)
	g.text(card,"+₱%d     ·     +%d XP"%[pay,xp],22,g.GOLD)
	v.btn(card,b.finale.title(0) if n==10 else b.t("Susunod na kaso","Next case"),b.desk,true)
	v.btn(card,b.t("Isara","Close"),g.close_modal)

func archive(i):
	if not unlocked() or i<0 or i>=n:return
	var c=CASES[i]
	var card=v.panel(title(i),940)
	Strip.mount(card,g,8,i,2)
	g.text(card,g.district.label(c[0])+"   /   "+b.p(c[5]),19,g.GOLD)
	v.note(card,g.district.label(c[1])+"   /   "+b.p(c[7+c[10]]))
	g.text(card,b.p(c[11]),19)
	if i==9:v.note(card,b.p(ENDINGS[x.disclosure]))
	var row=v.row(card)
	v.col(row,b.t("Nakaraan","Previous"),archive.bind(i-1),false,i==0)
	v.col(row,b.t("Susunod","Next"),archive.bind(i+1),false,i+1>=n)
	v.btn(card,b.t("Bumalik","Back"),desk)
