extends RefCounted
## The two instruments can be used in either order. Only verified traces persist.
const FILES=[
	["pier","Ang Ikawalong Tiket|The Eighth Ticket","May papel sa ilalim ng katig. Bakit bukas ang petsa?|There's a slip under the outrigger. Why is it dated tomorrow?","Tiket ni Luz, may tatak ng bodega.|Luz’s ticket, stamped at the warehouse.","Huwag kayong sasakay. Nasa bodega ang totoong listahan.|Don't get aboard. The real list is in the warehouse."],
	["warehouse","Ang Kargamentong Humihinga|Breathing Cargo","Bawat katok, may sumasagot mula sa timbangan.|A reply comes from the scale after every knock.","Pitong sako, walong pangalan. Selyo ng pabrika.|Seven sacks, eight names. A factory seal.","Ipinangalan nila sa amin ang mga sako para walang maghanap ng bangkay.|They put our names on sacks so no one would search for bodies."],
	["plant","Sirena sa Pagawaan|The Factory Siren","Patay na ang makina. May tunog pa rin sa loob.|The motor is dead. The sound is still inside.","Nakawad ang sirena sa tarangkahan ng lagusan.|The siren is wired to the tunnel gate.","Pag tumunog nang tatlo, bubukas ang tubig. Tumakbo ka sa lagusan.|Three blasts release the water. Run to the tunnel."],
	["drain","Guhit ng Tubig|The Waterline","Bakas ng palad ang sukat ng baha sa dingding.|Handprints mark the high water on the wall.","Isang palad na may singsing ng Barrio Maligaya.|A handprint from a ring worn in Barrio Maligaya.","Iniwan ko ang singsing kay Nanay. Sabihin mo, nakauwi ako.|I left my ring with my mother. Tell her I made it home."],
	["village","Hapag para sa Walo|A Table for Eight","May isang platong laging mainit.|One plate is always warm.","Larawan ng bangkero kasama ang hepe.|A photo of the boatman with the police chief.","Si Ramon ang bangkero. Hanapin mo ang salaysay niya sa presinto.|Ramon steered the boat. Find his statement at the station."],
	["police","Pahina Labimpito|Page Seventeen","Nawala ang huling pahina ng salaysay ni Ramon.|The final page of Ramon’s account is missing.","Sa likod ng papel, may bakat ng susi ng Ingat-yaman sa munisipyo.|The paper bears the mark of the municipal treasury key.","Itinago ko ang kopya sa kaha. Pati anak ko pinagbawalan nilang magsalita.|I hid a copy in the vault. They even silenced my child."],
	["treasury","Ang Kabayaran|Blood Money","Ang hulog sa kaha ay walong baryang basa.|Eight wet coins fall into the vault.","Resibo ng donasyon sa kampana ng simbahan.|A donation receipt for the church bell.","Ipinambili nila ng kampana ang bayad sa pananahimik ko.|They spent my hush money on a church bell."],
	["church","Ang Maling Kalembang|The Wrong Toll","Kasabay ng kampana ang busina ng bangka.|The bell tolls in time with a boat horn.","Nakaukit sa tanso ang mapa ng isla.|A map of the island is etched in the bronze.","Baligtad ang utos. Ang akala naming saklolo, hudyat pala para palubugin kami.|They reversed the signal. Our call for help became the order to sink us."],
	["island","Bantay ng Parola|Lighthouse Keeper","Sumisindi ang ilaw kahit wala nang bantay.|The light shines without a keeper.","Ang pirma ng tagapagligtas ay kay Ramon.|The rescuer’s signature belongs to Ramon.","May nailigtas ako, pero hindi ko naabutan ang anak ko.|I saved someone, but I was too late for my daughter."],
	["pier","Ang Pagbalik ng Bangkero|Return of the Boatman","Bumalik ang bangka. Walang tao sa timon.|The boat has returned. No one is at the helm.","Nasa salamin ang bangkero. Isang tiket ang hawak niya.|The boatman holds one ticket in the reflection.","Anak ko si Luz. Kahit isang beses, gusto kong marinig niyang tinawag ko siya.|Luz is my daughter. Just once, I want her to hear me call her name."]
]
const VOICES=[
	"Binalik ko sa pantalan ang tsinelas na inanod dito. Kasukat ng paa ng anak ko.|I took the washed-up sandal back to the pier. It would fit my child.",
	"May tumahi ng bughaw na laso sa uniporme ko. Wala namang ibang tao sa bahay.|Someone sewed a blue ribbon on my uniform. I was home alone.",
	"Narinig mo rin ba ang walong kalembang bago sumikat ang araw?|Did you hear eight bells before sunrise too?",
	"Si Lola pala ang naglaba ng kumot ni Isabel. Tinago niya hanggang ngayon.|Grandma washed Isabel’s blanket. She kept it all these years.",
	"Hindi ko na sinisingil ang mga bata sa tawiran. Utang ko iyon kay Ramon.|Children cross for free now. I owe Ramon that much.",
	"Kagabi lang ako ulit nakatulog nang bukas ang bintana.|Last night I finally slept with my window open again.",
	"May lumang litrato sa tindahan. Ikaw ang unang nagtanong kung sino sila.|There’s an old photo at the shop. You were the first to ask who they were.",
	"Hindi multo ang kinatatakutan ko. Buhay pa ang pumirma sa utos.|Ghosts don’t scare me. The man who signed the order is still alive.",
	"Tinuruan ako ni Tatay ng awit sa bangka. Kay Luz pala iyon.|Dad taught me a boat song. It belonged to Luz.",
	"May nag-iwan ng walong pandesal sa pintuan. Mainit pa.|Someone left eight bread rolls at the door. They were still warm.",
	"Tiningnan ko ang listahan. Apelyido ng nanay ko ang nasa pangatlong linya.|I checked the list. My mother’s surname is on the third line."
]
const DISTRICTS=["harbor","harbor","works","works","hills","central","bayan","rosario","salina","harbor"]
const PAIRS=[
	["Timbangan|Weighing scale","Bodega|Warehouse"],
	["Pabrika|Factory","Simbahan|Church"],
	["Lagusan|Tunnel","Bangko|Bank"],
	["Isla|Island","Barrio Maligaya|Barrio Maligaya"],
	["Presinto|Police station","Bodega|Warehouse"],
	["Daungan|Pier","Ingat-yaman|Treasury"],
	["Simbahan|Church","Pagawaan|Factory"],
	["Presinto|Police station","Isla|Island"],
	["Huling pasahero|Last passenger","Bangkero|Boatman"]]
const ANSWER=[1,0,0,1,0,1,0,1,1]
var owner
var book:
	get:return owner.get_ref()
var g:
	get:return book.g
var v:
	get:return book.v
var x:
	get:return book.x

func reaction(profile):
	return VOICES[(profile-1)%11]

func title(i):
	return "%03d    ·    "%(61+i)+book.p(FILES[i][1])

func place():
	if x.coast==6:return book.t("Munisipyo • Ingat-yaman","Town hall • Treasury")
	return g.district.label(FILES[mini(x.coast,9)][0])

func here():
	return book.resolved() and x.coast<10 and g.world.kind==FILES[x.coast][0]

func objective():
	if x.coast==10:return book.t("070    ·    Natapos ang mga kaso sa laot","070    ·    Coastal cases complete")
	var verb=book.p(["Kamera at rekorder|Camera and recorder","Irekord ang boses|Record the voice","Kunan ng larawan|Take a photo","Pagdugtungin ang mga bakas|Link the clues"][x.capture])
	return g.district.label(DISTRICTS[x.coast])+"   /   "+place()+"\n"+v.hint(15)+"  "+verb

func tracker():
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(mini(x.coast,9))
	g.quest_status.text="%d / 10"%x.coast
	g.objective_label.text=objective()
	g.spirit_progress.text=book.t("Katibayan  ","Evidence  ")+str(x.coast*2+(x.capture&1)+(x.capture>>1))+"/20"
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(70,61+x.coast)
	g.quest_drawer.reset_size()

func desk():
	if not book.resolved():return
	var i=x.coast
	var card=v.panel(book.t("Mga Tinig sa Laot","Voices at Sea"),944)
	g.text(card,title(mini(9,i)),23,g.GOLD)
	v.note(card,objective())
	if i==10:
		v.note(card,ending())
		v.btn(card,"New Game +",g.ext.plus,true)
	else:
		g.text(card,book.p(FILES[i][2]),19)
		if i==0:v.note(card,book.t("Sa likod ng kasunduan ni Tomas, may tiket. Basa pa ang tinta.","A ticket lies behind Tomas’s contract. The ink is still wet."),16)
		if here():
			var row=v.row(card)
			for j in 2:
				var done=x.capture & (1<<j)
				var label=book.t("Kamera","Camera") if j==0 else book.t("Rekorder","Recorder")
				v.col(row,("✓   " if done else "")+label,scan.bind(j),not done,done!=0)
			if x.capture==3:v.btn(card,book.t("Pagsamahin ang dalawang bakas","Link both traces"),link,true)
		else:
			v.btn(card,book.t("Ituro sa mapa    ·    ","Pin route    ·    ")+g.district.label(DISTRICTS[i]),v.pin.bind(DISTRICTS[i]),true)
		if x.capture&1:v.note(card,book.p(FILES[i][3]),17)
		if x.capture&2:v.note(card,"“"+book.p(FILES[i][4])+"”",17)
	var r=v.row(card)
	v.col(r,book.t("Mga tala sa laot","Coastal files")+"   %d / 10"%i,archive,false,i==0)
	v.col(r,book.t("Hasyenda Eresa","Eresa Estate")+"   051–060",book.estate_files)
	v.btn(card,book.t("Isara","Close"),g.close_modal)

func scan(which):
	if not here() or which not in [0,1] or x.capture & (1<<which):return
	g.close_modal()
	if g.quest_drawer.visible:g.toggle_quest_drawer()
	g.prompt.hide()
	var field=preload("res://scripts/tide_lens.gd").new()
	field.name="TideLens"
	g.ui.add_child(field)
	g.modal=field
	field.start(self,which)

func record(field):
	if not here() or field!=g.modal or field.index!=x.coast or not field.aligned():return
	var bit=1<<field.mode
	if x.capture & bit:return
	x.capture|=bit
	g.life.save()
	g.mission.sounds.play("paper" if bit==1 else "static145",-5)
	desk()
	if bit==2:g.mission.voice.speak("tide"+str(x.coast))

func archive():
	var card=v.panel(book.t("Talaan ng mga bakas","Trace archive"),1010)
	for j in ceili(x.coast*.5):
		var row=v.row(card)
		for k in 2:
			var i=j*2+k
			if i<x.coast:v.col(row,title(i),replay.bind(i))
	v.btn(card,book.t("Bumalik","Back"),desk)

func replay(i):
	if i<0 or i>=x.coast:return
	var card=v.panel(title(i))
	v.note(card,book.p(FILES[i][3]))
	g.text(card,"“"+book.p(FILES[i][4])+"”",20)
	g.mission.voice.speak("tide"+str(i))
	v.btn(card,book.t("Bumalik","Back"),archive)

func link(wrong=false):
	if not here() or x.capture!=3:return
	var i=x.coast
	var card=v.panel(title(i),900)
	v.note(card,book.p(FILES[i][3]))
	g.text(card,"“"+book.p(FILES[i][4])+"”",20)
	if i<9:
		var prompt=book.t("Saan susunod ang bakas?","Where does the trail lead?") if i!=8 else book.t("Sino ang pumirma?","Who signed the record?")
		v.note(card,book.t("Hindi tugma. Balikan ang dalawang bakas.","That doesn't fit. Review both traces.") if wrong else prompt)
		for j in 2:v.btn(card,book.p(PAIRS[i][j]),resolve.bind(i,j))
	else:
		v.note(card,book.t("Isang ritwal lang ang maaari. Permanente ang pasya.","One rite only. Your choice is permanent."))
		v.btn(card,book.t("Patunugin ang kampana para sa lahat","Ring the bell for everyone"),rite.bind(0))
		v.btn(card,book.t("Ibalik ang tiket sa bangka ni Ramon","Return the ticket to Ramon’s boat"),rite.bind(1))
	v.btn(card,book.t("Bumalik","Back"),desk)

func rite(path):
	if not here() or x.coast!=9 or x.capture!=3 or path not in [0,1]:return
	g.close_modal()
	var field=preload("res://scripts/tide_rite.gd").new()
	field.name="TideRite"
	g.modal=field
	g.ui.add_child(field)
	field.start(self,path)

func ending():
	return book.p(["Nasa plaza ang walong pangalan. Sumagot ang busina sa huling kalembang.|Eight names hang in the square. A horn answers the last bell.","Sa bukang-liwayway, naglayag ang mag-ama. Hindi na bumalik ang bangka.|Father and daughter sailed at daybreak. The boat never returned."][x.verdict])

func resolve(i,j):
	if i==9 and (not is_instance_valid(g.modal) or g.modal.name!="TideRite" or g.modal.path!=j or not g.modal.complete()):return
	if not here() or i!=x.coast or j not in [0,1] or x.capture!=3:return
	if i<9 and j!=ANSWER[i]:
		g.mission.sounds.play("knock")
		link(true)
		return
	x.coast+=1
	x.capture=0
	if i==9:x.verdict=j
	var pay=850+75*i
	g.coins+=pay
	g.life.earn(260+10*i,5 if i==9 and j==0 else 2)
	g.mission.sounds.play("bell145" if i==9 and j==0 else "release")
	g.life.save()
	var card=v.panel(title(i))
	g.text(card,ending() if i==9 else title(i+1),21,g.GOLD)
	v.note(card,"+₱%d     ·     +%d XP"%[pay,260+10*i])
	v.btn(card,book.t("Mga tala","Case files"),desk,true)
	v.btn(card,book.t("Isara","Close"),g.close_modal)
