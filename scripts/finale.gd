extends RefCounted

# Site, district, title, testimony, instruction, labels, ordered solution, discovery.
const FILES=[
	["church","rosario","Ang Pirmang Nauna|A Signature Before Its Time",
		"Paz: Itapat mo ang papel ni Jun sa ilaw. Pati tuldok ng bolpen sa pirma mo, nasa papel din. Pero may tatak sa ibabaw ng tinta.|Paz: Hold Jun’s sheet up to the light. Even the dot your pen left is there. But there’s a stamp on top of the ink.",
		"Alin ang huling inilagay sa papel?|Which went on the paper last?",["Uling|Charcoal","Tatak|Stamp","Pirma|Signature"],[1],
		"Ang tatak ay petsa ng pagbukas ng kaso. Walang petsa sa pirma. Sa likod, may numero ng silid sa lumang paaralan.|The stamp dates the opening of the case. The signature is undated. A classroom number shows through on the back."],
	["old","bridge","Ang Blangkong Linya|The Empty Line",
		"Ben: Tuwing may inililigtas si Clara, sinusulat ko ang pangalan sa pisara. Isang bata ang biglang nakalimot sa mukha ng nanay niya.|Ben: Each time Clara saved someone, I wrote a name on the board. One child suddenly forgot her mother’s face.",
		"Ayusin ang nangyari. Nauna ang saklolo, huli ang paglimot.|Rebuild the timeline. Rescue came first, forgetting came last.",["Paglimot|Forgetting","Saklolo|Rescue","Pagtala|Entry"],[1,2,0],
		"Sa ilalim ng pisara, may lumang utos. “Iwanang blangko ang saksi.” Ipinadala ang kopya sa presinto.|Under the board you find an order. “Leave the witness line blank.” A copy went to the station."],
	["police","central","Dalawang Kopya|Two Copies",
		"Ramos: Isa ang numero ng dalawang papel na ito. Sa una, saksi ang pipirma. Sa pangalawa, siya na ang sisingilin.|Ramos: Two forms share a number. On one you sign as a witness. On the other you owe the debt.",
		"Piliin ang magkaparehong numero. Unahin ang orihinal.|Match the serial numbers. Choose the original first.",["Kopya 17|Copy 17","Kopya 71|Copy 71","Orihinal 17|Original 17"],[2,0],
		"Nasa pagitan ng mga papel ang manipis na karbon. Gawa ito sa pabrika sa Daang Bakal. May ukit sa gilid na SALAMIN.|A thin carbon sheet lies between the forms. It came from the factory on Foundry Road. MIRROR is etched into the edge."],
	["plant","works","Imprentang Baligtad|The Mirror Press",
		"Kit: Kapag may pumirma sa bagong sobre, lumalabas ang pirma sa pinakamatandang kasong walang saksi. Tingnan mo ang numero sa salamin.|Kit: Sign a new envelope and your signature appears on the oldest case without a witness. Look at that number in the mirror.",
		"Basahin mula kanan pakaliwa ang 491.|Read 491 from right to left.",["194","149","914"],[0],
		"Sa drawer 194, nakita mo ang una mong resibo sa Soul-do. Ang pirma sa pagtanggap ng bayad ang kinopya. May kalakip na tiket ni Ramon.|Drawer 194 holds your first Soul-do receipt. The press copied your signature when you collected your pay. Ramon’s ticket is tucked inside."],
	["pier","harbor","Ang Utang ng Bangkero|The Boatman’s Debt",
		"Sa tiket ni Ramon, may dalawang butas sa tabi ng pangalan ni Luz. Isa sa pag-alis at isa sa pagbalik. Pinunit ang bahagi para sa bayad.|Ramon’s ticket bears two punches beside Luz’s name. One for departure and one for return. The fare stub is missing.",
		"Piliin ang dalawang tatak ng biyahe ayon sa pagkakasunod.|Pick both travel marks in order.",["Balik|Return","Bayad|Fare","Alis|Departure"],[2,0],
		"Sa puwang ng punit, kasya ang resibo mo. Matagal nang bayad ang utang ni Ramon. Sinisingil itong muli sa bawat bagong saksi.|Your receipt fits the torn edge. Ramon’s debt was paid long ago. Every new witness is charged again."],
	["warehouse","harbor","Bodega ng mga Boses|The Storehouse of Voices",
		"Sa bawat kahon may isang tinig. Narinig mo si Mila, tapos si Ana. Sa dulo ng estante, ikaw ang humihingi ng tulong.|Each box holds a voice. First Mila, then Ana. At the end of the shelf, it’s you asking for help.",
		"Buksan muna ang kahon ng ina, kasunod ang anak, saka ang sa iyo.|Open the mother’s box, then her daughter’s, then yours.",["Ana","Ikaw|You","Mila"],[2,0,1],
		"Boses mo noong unang gabi sa court. “May nakakarinig ba?” May sumagot sa mahinang bulong. Si Elena. Nasa ospital ang huling mensahe niya.|It’s your voice on the first night at the court. “Can anyone hear me?” Elena whispers back. Her last message is at the hospital."],
	["hospital","central","Bantay sa Gabi|Night Watch",
		"Nars Lina: Naaalala ni Elena ang lahat ng batang dinala sa amin. Kahit ang batang nakalimutan na ng sariling magulang. Isinulat niya ang mga pangalan sa likod ng mga pulseras.|Nurse Lina: Elena remembered every child brought here, even the one forgotten by her parents. She wrote their names on the backs of wristbands.",
		"Alin ang dating pangalan ni Lia sa IV–B?|What was Lia’s name in IV–B?",["Ana","Mila","Nora"],[2],
		"Sa pulseras ni Nora, may bilin si Elena. “Puwedeng ibalik ang alaala kapag may ibang makapagsalaysay nito.” Hanapin ang kuha sa Sine Ligaya.|Elena left a note on Nora’s band. “A memory can return when someone else tells it.” Find the footage at Sine Ligaya."],
	["cinema","avenida","Isang Upuang Bakante|One Empty Seat",
		"Sa pelikula ni Jun, kumakaway si Nora. Sa bakanteng upuan sa tabi mo, may batang sabay kumakaway. Nang tawagin mo siyang Nora, tumigil ang pag-ikot ng rolyo.|In Jun’s film Nora waves. A child waves back from the empty seat beside you. When you call her Nora, the reel stops.",
		"Itugma ang pangalan sa pelikula sa pangalan sa ampunan. Pelikula muna.|Match the film name to the orphanage name, film first.",["Nora","Lia","Lina"],[0,1],
		"Nagkabalikan ang dalawang alaala. Umilaw ang tabing. Si Clara ang nasa harap ng kamera, hawak ang isang blangkong sobre sa tore.|The two memories join. The screen lights up. Clara stands before the camera in the tower holding a blank envelope."],
	["tower","central","Ang Huling Raketero|The Last Witness",
		"Clara: Ako ang nag-iwan ng unang sobre. Gusto kong may makaalala sa mga bata. Nang gawing negosyo ang mga pirma, pati ako nakalimot kung para kanino ko ito ginawa.|Clara: I left the first envelope. I wanted someone to remember the children. When signatures became a business, even I forgot who I did this for.",
		"Ihinto ang imprenta. Tanggalin ang kuryente bago alisin ang karbon. Huli ang sobre.|Stop the press. Cut power before removing the carbon. Take the envelope last.",["Karbon|Carbon","Kuryente|Power","Sobre|Envelope"],[1,0,2],
		"Tumahimik ang makina. Sa unang pagkakataon, walang bagong pirma. Dalhin ang talaan sa simbahan. Naghihintay si Elena sa unang hanay.|The machine falls silent. For the first time, no new signature appears. Bring the ledger to church. Elena waits in the front pew."],
	["church","rosario","Ang Tunay na Kapalit|The Price We Pay",
		"Elena: Noong una kitang tinawag sa court, akala ko ako na lang ang nakakaalala. Ngayon, tingnan mo kung ilang tao ang dumating para makinig.|Elena: When I called you to the court, I thought I was the last one who remembered. Look how many people came to listen.",
		"Buoin ang huling salaysay. Pangalan sa paaralan, pangalan sa ampunan, saka ang guro.|Complete the testimony. School name, orphanage name, then the teacher.",["Jun","Nora","Lia"],[1,2,0],
		"Niyakap ni Lia ang larawan ng kuya niya. Nabura ang halaga sa tabi ng bawat pangalan. Naiwan sa iyo ang mga alaalang nakasara sa talaan. Kanino mo ipagkakatiwala ang mga ito?|Lia holds her brother’s photograph close. Every price fades from the page. The memories remain sealed inside the ledger. Who will keep them?"]
]
const CHOICES=["Sa buong barangay|The whole barangay","Sa mga pamilya|The families","Ako ang mag-iingat|I will keep them"]
const TITLES=["Isang Daang Tinig|A Hundred Voices","Mga Sulat sa Umaga|Letters at Dawn","Ang Tagapag-ingat|The Keeper"]
const ENDINGS=[
	"Isa-isang tumayo ang mga kapitbahay. Bumalik ang tinig ng mga bata sa bawat kuwentong ikinuwento nila. Sa court, si Elena ang huling tumawag ng pangalan. Sa pagkakataong ito, lahat ay sumagot.|The neighbors stood one by one. Each story brought a child’s voice back. Elena called the last name at the court. This time everyone answered.",
	"Binigyan mo ng tig-isang pahina ang bawat pamilya. Sa pagsikat ng araw, binasa ni Lia ang sulat ng kuya niya sa hapag. May natira pang isang sobre sa pinto mo. Sa loob, litrato ninyong lahat sa court.|You gave each family a page. At sunrise Lia read her brother’s letter at breakfast. A final envelope waited at your door. Inside was a photograph of everyone at the court.",
	"Inilagay mo ang talaan sa bag mo. Tuwing may nakakalimot, binibisita mo siya para magkuwento. Isang gabi, nakatanggap ka ng unang bayad sa bago mong trabaho. Isang tasang kape at isang taos-pusong salamat.|You packed the ledger in your bag. Whenever someone forgets, you visit and tell their story. One evening you receive your first payment for the new job. A cup of coffee and a heartfelt thank you."
]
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
	get:return x.finale

func unlocked():
	return b.uling.unlocked() and x.uling==10

func active():
	return unlocked() and n<10

func valid(record):
	var i=record.get("finale",0)
	var progress=record.get("testimony",0)
	var fate=record.get("keeper",-1)
	if not g.saves.whole(i,0,10) or not g.saves.whole(progress,0,3) or not g.saves.whole(fate,-1,2):return false
	if record.get("uling",0)!=10 and (i!=0 or progress!=0):return false
	if i==10:return progress==0 and fate>=0
	return fate==-1 and progress<=FILES[int(i)][6].size()

func title(i):
	return "%03d   ·   "%(91+i)+b.p(FILES[i][2])

func entrance():
	return FILES[n][0] if active() else ""

func district():
	return FILES[n][1] if active() else ""

func here():
	return active() and g.world.kind==entrance()

func solved():
	return active() and x.testimony==FILES[n][6].size()

func echo_line(i):
	var lines=[]
	match i:
		0:lines=["Matapos ang ulat ni Lia, dinala ng mga saksi ang resibo mo kay Paz.|After Lia’s report, witnesses brought your receipt to Paz.","Sa ikalabindalawang sulat ni Lia, nakita ni Paz ang resibo mo.|Paz found your receipt in Lia’s twelfth letter."]
		4:lines=["Mula sa plaza, umalingawngaw ang walong pangalan.|The eight names echo from the square.","Sa laot, naririnig mong nagtatawanan sina Ramon at Luz.|Offshore you hear Ramon and Luz laughing."]
		5:lines=["Sa radyo, may sumasabay sa ulat ni Mila.|Another voice joins Mila’s broadcast.","Dinig ang awit ni Mila para sa apo niya.|Mila’s lullaby to her grandchild fills the room."]
		_:return ""
	return b.p(lines[{0:x.disclosure,4:x.verdict,5:x.broadcast}[i]])

func objective():
	if n==10:return b.t("Tapos ang Season 1","Season 1 complete")+"   ·   "+b.p(TITLES[x.keeper])
	var task=b.t("Buuin ang salaysay","Complete testimony")+"   %d/%d"%[x.testimony,FILES[n][6].size()]
	if solved():task=b.t("Magpasya","Decide") if n==9 else b.t("Itala ang kaso","File case")
	return g.district.label(district())+"   /   "+g.district.label(entrance())+"\n"+v.hint(15)+"  "+task

func tracker():
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(mini(n,9))
	g.quest_status.text="%d / 10"%n
	g.objective_label.text=objective()
	g.spirit_progress.text="Season 1   ·   %d / 100"%(90+n)
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(100,91+n)
	g.quest_drawer.reset_size()

func desk(retry=false):
	if not unlocked():return
	if n==10:
		epilogue()
		return
	var part=""
	if here():part="b" if solved() else "a"
	var card=v.case_card(title(n),950,n+91,part)
	var c=FILES[n]
	if not here():
		v.note(card,objective())
		v.btn(card,b.t("Ituro sa mapa","Pin route"),v.pin.bind(district()),true)
	elif solved():
		g.text(card,b.p(c[7]),19)
		if n==9:
			v.note(card,b.t("Piliin ang wakas. Maaari mo pa itong repasuhin.","Choose an ending. You can review it before confirming."))
			for j in 3:v.btn(card,b.p(CHOICES[j]),review.bind(j))
		else:v.btn(card,b.t("Itala ang kaso","File case"),finish.bind(n,-1),true)
	else:
		if echo_line(n)!="":v.note(card,echo_line(n),16)
		g.text(card,b.p(c[3]),19)
		v.note(card,b.p(c[4]))
		var picked=c[6].slice(0,x.testimony)
		var labels=[]
		for j in picked:labels.append(b.p(c[5][j]))
		var line="%d / %d    "%[picked.size(),c[6].size()]+"   ·   ".join(labels)
		if retry:line+=b.t("   Hindi tugma. Subukan ulit.","   Mismatch. Try again.")
		g.text(card,line,17,g.GOLD)
		var row=v.row(card)
		for j in 3:v.col(row,b.p(c[5][j]),select.bind(n,x.testimony,j),false,j in picked)
	navigation(card)

func navigation(card):
	var row=v.row(card)
	v.col(row,b.t("Mga tala","Case files"),archive.bind(n-1),false,n==0)
	v.col(row,"081–090   ·   "+b.t("Uling","Charcoal"),b.uling.desk)
	v.col(row,b.t("Isara","Close"),g.close_modal)

func select(i,step,j):
	if not here() or n!=i or solved() or step!=x.testimony or j not in [0,1,2]:return
	if FILES[i][6][step]!=j:
		desk(true)
		return
	x.testimony+=1
	g.mission.sounds.play("paper")
	tracker()
	g.life.save()
	desk()

func review(j):
	if not here() or n!=9 or not solved() or j not in [0,1,2]:return
	var card=v.panel(title(9))
	g.text(card,b.p(CHOICES[j]),22,g.GOLD)
	v.note(card,b.t("Permanente ang pasya mo. Mananatili ang save mo kapag nagsimula ka ng New Game + sa ibang slot.","Your decision is permanent. New Game + uses another slot and keeps this save."))
	v.btn(card,b.t("Pagtibayin ang pasya","Confirm decision"),finish.bind(9,j),true)
	v.btn(card,b.t("Bumalik","Back"),desk)

func finish(i,j):
	if not here() or n!=i or not solved():return
	if (i<9 and j!=-1) or (i==9 and j not in [0,1,2]):return
	var pay=1100+i*100
	var xp=400+i*15
	x.keeper=j
	x.finale+=1
	x.testimony=0
	v.data.pin=""
	g.coins+=pay
	g.life.earn(xp,5 if i==9 else 2)
	tracker()
	g.life.save()
	g.mission.sounds.play("release")
	var reward="+₱%d    ·    +%d XP"%[pay,xp]
	if n==10:
		cinema(reward)
		return
	var card=v.panel(title(i))
	v.note(card,title(n)+"   /   "+g.district.label(entrance()))
	g.text(card,reward,22,g.GOLD)
	v.btn(card,b.t("Susunod na kaso","Next case"),desk,true)
	v.btn(card,b.t("Isara","Close"),g.close_modal)

func cinema(reward=""):
	if not b.plus_ready():return
	g.close_modal()
	if g.quest_drawer.visible:g.toggle_quest_drawer()
	g.prompt.hide()
	var movie=preload("res://scripts/daybreak.gd").new()
	movie.name="Daybreak"
	g.modal=movie
	g.ui.add_child(movie)
	movie.start(self,reward)

func epilogue(reward=""):
	if not b.plus_ready():return
	var card=v.panel("SOUL-DO    /    Season 1    ·    100 / 100",950)
	g.text(card,b.p(TITLES[x.keeper]),23,g.GOLD)
	g.text(card,b.p(ENDINGS[x.keeper]),19)
	v.note(card,b.p(["Sa labas, naghihintay ang mga saksi ni Lia.","Nasa labas ang mga pamilyang sinulatan ni Lia."][x.disclosure]+"|"+["Lia’s witnesses wait outside.","The families Lia wrote to wait outside."][x.disclosure]))
	if reward!="":g.text(card,reward,18,g.GOLD)
	v.btn(card,"New Game +",g.ext.plus,true)
	v.btn(card,b.t("Balikan ang wakas","Replay ending"),cinema)
	navigation(card)

func archive(i):
	if not unlocked() or i<0 or i>=n:return
	var c=FILES[i]
	var card=v.panel(title(i),950)
	v.note(card,g.district.label(c[0]))
	g.text(card,b.p(c[3]),18)
	v.note(card,b.p(c[7]))
	if i==9:g.text(card,b.p(TITLES[x.keeper]),19,g.GOLD)
	var row=v.row(card)
	v.col(row,b.t("Nakaraan","Previous"),archive.bind(i-1),false,i==0)
	v.col(row,b.t("Susunod","Next"),archive.bind(i+1),false,i+1>=n)
	v.btn(card,b.t("Bumalik","Back"),desk)
