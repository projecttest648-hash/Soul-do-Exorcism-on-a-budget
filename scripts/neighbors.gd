extends RefCounted
## Each entry has a home, work stop, commute, errand stop and bilingual dialogue.
const LIST={
	"Lita":["apartment","store","hub","palengke","bilao","woven tray","Naiwan ko sa palengke ang bilao ni Nanay. Puwede mo bang kunin?","I left my mother's woven tray at the market. Could you pick it up?","Ito nga! Dito niya inilalagay ang unang pandesal tuwing umaga.","That's it! She used to put the first batch of bread on this every morning."],
	"Ben":["driver_home","terminal","avenida","hardware","lumang susi","old key","May ipinagupit akong susi sa hardware. Para sa unang dyip ni Tatay.","I had a key cut at the hardware store. It's for Dad's first jeep.","Kasya pa rin. Akala ko hindi ko na maririnig ang makina nito.","It still fits. I thought I'd never hear that engine again."],
	"Iya":["nico_home","505","campus","201","kuwaderno","notebook","Pakiabot naman ng asul kong kuwaderno sa aklatan. May kanta ako roon.","Could you fetch my blue notebook from the library? I wrote a song in it.","Kakantahin ko ito sa radyo. Ikaw ang unang makakarinig.","I'll sing it on the radio. You'll be the first to hear it."],
	"Arnel":["maya_home","hardware","hub","terminal","plaka","route plate","Nasa terminal ang lumang plaka ng pasada namin. Pakikuha naman.","Our old route plate is at the terminal. Could you get it?","Sulat kamay pa ni Lolo ang pangalan ng ruta. Salamat ha.","Grandpa painted the route name by hand. Thanks."],
	"Tita Cora":["albularyo_home","botika","bayan","palengke","punla","seedling","May itinabi sa akin na punla ng kalamansi sa palengke. Pakisundo naman.","They saved a calamansi seedling for me at the market. Could you bring it back?","Sa tapat natin ito itatanim. Sa iyo ang unang bunga.","We'll plant it out front. The first fruit is yours."],
	"Mang Kiko":["apartment","junk","hub","store","kuwelyo","cat collar","May pulang kuwelyo sa tindahan ni Nena. Baka sa pusa ko iyon.","There's a red collar at Nena's store. It might belong to my cat.","Kilala ko ang tunog ng kampanilyang ito. Malapit lang pala siya.","I'd know that little bell anywhere. She must be close."],
	"Neri":["driver_home","hospital","central","court","litrato","team photo","Pakihanap ang litrato ng koponan sa may upuan sa kort.","Could you find our team photo by the court benches?","Ayan si Ate sa likod. Siya ang nagturo sa aming maglaro.","There's my sister in the back. She taught us how to play."],
	"Olan":["maya_home","kapehan","bayan","terminal","termos","thermos","Naiwan ang termos ko sa terminal. Malamig pa ang biyahe mamaya.","I left my thermos at the terminal. It'll be a cold ride later.","May kape pa! Hati tayo bago ako bumiyahe.","There's still coffee in it! Let's share it before my trip."],
	"Rina":["nico_home","net","avenida","kapehan","dilaw na payong","yellow umbrella","Pakitingnan ang dilaw kong payong sa kapihan. May burda ang hawakan.","Could you check the cafe for my yellow umbrella? There's stitching on the handle.","Si Lola ang nagtahi nito. Ayoko talagang mawala.","My grandma stitched this. I really didn't want to lose it."],
	"Tatay Nestor":["albularyo_home","church","rosario","municipio","mapa","street map","May kopya ng lumang mapa sa munisipyo. Puwede mo bang dalhin dito?","They have a copy of the old street map at town hall. Could you bring it here?","Dito ang dati naming bahay. Estero na lang ngayon.","That's where our house stood. It's a canal now."],
	"Joel":["apartment","municipio","bayan","hardware","bombilya","light bulb","May nakatabi akong bombilya sa hardware para sa eskinita natin.","There's a bulb set aside at the hardware store for our alley.","Mamaya may ilaw na sa daan. Makakauwi nang maayos ang mga bata.","We'll have light tonight. The kids can get home safely."],
	"Aling Tess":["driver_home","cinema","avenida","church","panyo","handkerchief","Naiwan sa simbahan ang panyo kong puti. May maliit na rosas sa sulok.","I left my white handkerchief at church. There's a little rose in the corner.","Regalo ito noong kasal namin. Mabuti at nakita mo.","It was a wedding gift. I'm glad you found it."],
	"Berto":["maya_home","hall","hub","police","ulat","report","May naiwan na kopya ng ulat sa presinto. Pakikuha para sa pulong.","There's a copy of the report at the station. Could you get it for the meeting?","Kumpleto na ang mga pangalan. Walang maiiwan sa listahan.","All the names are here. No one will be left off the list."],
	"Mai":["nico_home","palengke","palengke","store","talaan","order book","Nasa tindahan ni Nena ang talaan ng mga suki ko. Pakidaan naman dito.","I left my order book at Nena's shop. Could you bring it over?","Ayun! May dagdag palang order para sa pista.","There it is! We have an extra order for the festival."],
	"Pao":["driver_home","terminal","avenida","hospital","resibo","receipt","Pakikuha ang resibo ng huling hatid ko sa ospital.","Could you collect the receipt for my last hospital delivery?","Bayad na pala. Makakauwi na ako nang maaga ngayon.","They've already paid. I get to go home early today."],
	"Vicky":["apartment","court","hub","hall","pahintulot","permit","Pakiabot ng pahintulot mula sa barangay para sa liga.","Can you bring the league permit from the barangay hall?","Puwede na tayong maglaro sa Linggo! Isasali kita.","We can play on Sunday! I'll put you on the team."],
	"Mang Isko":["albularyo_home","municipio","bayan","bridge","panukat","water gauge","Pakitingnan sa tulay ang lumang panukat ng tubig. May marka pa ba?","Could you check the old gauge on the bridge? Are the marks still there?","Ganyan kataas ang tubig noon. Kaya lagi akong nakikinig sa radyo.","That's how high the river rose. It's why I keep my radio on."],
	"Mina":["maya_home","store","hub","palengke","kapeng barako","coffee beans","May pinareserba akong kapeng barako sa palengke. Pakikuha naman.","Could you pick up the coffee beans I reserved at the market?","Amoy umaga sa probinsya. Timplahan kita mamaya.","Smells like mornings back home. I'll make you a cup later."],
	"Tino":["driver_home","campus","campus","101","kard","school card","Pakiabot ng kard ng kapatid ko mula sa tanggapan ng paaralan.","Could you collect my brother's report card from the school office?","Pasado siya! May ipagmamalaki na naman si Nanay.","He passed! Mom will be so proud."],
	"Romy":["nico_home","hardware","hub","hall","paskil","notice","Kunin mo sana ang bagong paskil sa barangay. Para sa paglilinis ng ilog.","Could you get the new river cleanup notice at the hall?","Bukas pala ang umpisa. Tatawagin ko na ang mga kasama.","It starts tomorrow. I'll get the others together."],
	"Nora":["apartment","kapehan","bayan","palengke","pitaka","coin purse","Pakihanap sa palengke ang pitaka kong may berdeng tali.","Could you look for my purse at the market? It has a green cord.","Nandito pa ang pamasahe ko. Maraming salamat talaga.","My fare is still in here. Thank you so much."],
	"Manong Ed":["albularyo_home","church","rosario","terminal","sumbrero","hat","Iniwan ko sa terminal ang sumbrero kong buri. Baka naroon pa.","I left my straw hat at the terminal. It might still be there.","Sakto sa init ngayon. Ang laking tulong mo.","Just what I need in this heat. You've been a real help."],
	"Bea":["maya_home","201","campus","cinema","negatibo","film negative","May negatibo ng lumang litrato sa sinehan. Pakikuha para sa eksibit.","Could you get the old photo negative at the cinema for our exhibit?","Kitang kita ang dating plaza. Ito ang ilalagay ko sa gitna.","You can see the old plaza perfectly. This will be the centerpiece."],
	"Lando":["nico_home","junk","hub","hardware","bisagra","hinge","May binili akong bisagra sa hardware para sa pinto ng kapitbahay.","I bought a hinge at the hardware store for our neighbor's door.","Mamayang gabi, wala nang langitngit. Makakatulog na sila.","No more creaking tonight. They'll finally get some sleep."]
}
const NAMES=["Lita","Ben","Iya","Arnel","Tita Cora","Mang Kiko","Neri","Olan","Rina","Tatay Nestor","Joel","Aling Tess","Berto","Mai","Pao","Vicky","Mang Isko","Mina","Tino","Romy","Nora","Manong Ed","Bea","Lando"]

# Two connected questions per walk-sheet profile. A visitor borrows the story
# but never the named resident's trust, favors or progress.
const CONVERSATIONS={
	"Lita":["Saan ka natutong magmasa?","Who taught you to bake?","Kay Nanay. Maliit pa ako, may sarili na akong bilog ng masa. Laging sunog ’yung akin.","My mother. Even as a kid I had my own lump of dough. Mine always came out burnt.","Kinakain n’yo pa rin?","Did you eat it anyway?","Si Tatay ang umuubos. Malutong daw, bagay sa kape niya.","Dad always finished it. He said the crunch went well with his coffee."],
	"Ben":["Paano ka natutong bumiyahe?","How did you learn the route?","Konduktor ako ni Tatay tuwing bakasyon. Sa una, mas malakas pa ang busina kaysa boses ko.","I helped Dad collect fares on school breaks. At first the horn was louder than I was.","Anong una mong natutunan?","What did you learn first?","Kung sino ang huling sumasakay. Isang nars ’yon. Kahit umuulan, hinihintay namin.","Who got on last. A nurse. Even in the rain we always waited for her."],
	"Iya":["Ano ’yang hinihimig mo?","What are you humming?","Kanta ko. Narinig mo ba ’yung patak sa yero pag umuulan? Doon ko nakuha ’yung tiyempo.","My song. Ever hear rain pattering on a tin roof? That’s where I got the beat.","May pamagat na ba?","Got a title yet?","“Walang Pasok.” Huwag mong sasabihin sa adviser ko, ha?","“No Classes Today.” Don’t tell my teacher, okay?"],
	"Arnel":["Sino ang unang pasahero mo?","Who was your first passenger?","Si Lolo. Umikot lang kami sa plaza. Bayad daw niya, turon.","Grandpa. We just went around the plaza. He paid me in banana rolls.","Sapat na ’yon?","Was that enough?","Aba, dalawa ’yon! Hanggang ngayon, pag naaamoy ko ’yung asukal, naaalala ko siya.","Hey, there were two! I still think of him whenever I smell caramel."],
	"Tita Cora":["Ano’ng sikreto ng kalamansi n’yo?","How do you grow such good calamansi?","Kinakausap ko tuwing umaga. Dati tinatawanan ako ng asawa ko.","I talk to the tree every morning. My husband used to laugh at me.","Naniniwala na po siya?","Does he believe you now?","Aba, naabutan ko siyang bumubulong sa sili kahapon.","I caught him whispering to the chili plants yesterday."],
	"Mang Kiko":["Sumasagot ba sa pangalan ’yung pusa?","Does the cat come when you call?","Muning ang tawag ko. Kahit maubos laway ko, dedma ’yan.","I call her Muning. I can yell myself hoarse and she won’t budge.","Paano n’yo napapalapit?","How do you get her to come?","Kalabitin mo lang ng kutsara ’yung lata ng sardinas. Pati pusa ng kapitbahay, darating.","Tap a sardine tin with a spoon. Even the neighbor’s cat will come running."],
	"Neri":["Naglalaro ka rin ba sa court?","Did you play on that court too?","Oo, taga-abot ng tubig muna. Saka lang ako pinasok ni Ate nung napilayan ’yung sentro namin.","I started out carrying water. My sister put me in when our center hurt her ankle.","Kumusta ’yung unang laro mo?","How was your first game?","Naka-dalawang puntos ako. Sa ring nga lang ng kalaban.","I scored two points. For the other team."],
	"Olan":["Ano’ng baon mo sa pasada?","What do you take on a long shift?","Kape saka dalawang tasa. May suki akong laging unang sakay, galing sa trabaho sa gabi.","Coffee and two cups. My first regular always comes straight from the night shift.","Libre ’yung kape?","Free coffee?","Palitan kami. Siya ang may dalang mainit na pandesal.","We trade. He brings the warm bread."],
	"Rina":["Paano ko makikilala ’yung payong?","How will I know it’s your umbrella?","Dilaw ’yon. May maliit na araw sa hawakan, burda ni Lola.","It’s yellow, with a little sun on the handle. Grandma stitched it herself.","Bakit araw ang pinili niya?","Why a sun?","Para raw kahit makulimlim, may bitbit akong sikat ng araw.","She said I’d have a bit of sunshine to carry on cloudy days."],
	"Tatay Nestor":["Paano po kayo hindi naliligaw?","How do you find your way in the dark?","Sa tunog lang. Pag may gumigiling ng kape, malapit ka na sa kanto.","By sound. When you hear coffee being ground, you’re almost at the corner.","Paano pag sarado na ang tindahan?","And when the shop’s shut?","Pakinggan mo ’yung tubig. Dati may mga bahay sa tabi ng estero. Doon ako lumaki.","Listen for the water. There used to be houses along the canal. I grew up there."],
	"Joel":["Bakit pundi lagi ’yung ilaw?","Why does that light keep going out?","Sinukat na namin ’yung linya. Ayos naman. Pag may laro, magdamag ’yang bukas.","We checked the wiring. It’s fine. On game nights it stays on for hours.","Kailan namamatay?","When does it go out?","Pag isa na lang ang tao sa court. Kaya dalawa kaming pumupunta para mag-ayos.","When there’s only one person on the court. That’s why two of us go to fix it."],
	"Aling Tess":["Madalas pa po kayong manood ng sine?","Do you still go to the movies?","Pag may lumang pelikula. Sa pinakadulo kami lagi ng asawa ko, sa tabi ng pasilyo.","When they show old films. My husband and I always sat in the back by the aisle.","Bakit po doon?","Why there?","Madali siyang maiyak. Ayaw niyang may makakita pag inaabot ko ’yung panyo.","He cried easily. He didn’t want anyone to see me pass him my handkerchief."],
	"Berto":["Bakit kaya nag-aalala si Dado?","Why is Dado worried?","Dati, magkasama kami sa pagbabantay. Lagi kaming may dalang dalawang ilaw.","We used to do the rounds together. We always carried two lights.","Para may reserba?","One as a spare?","Hindi. Pag magkalayo na kami, isang kislap ang senyas na nakauwi ka na.","No. Once we split up, one flash meant you’d made it home."],
	"Mai":["Ano’ng una mong binibili sa palengke?","What do you buy first at the market?","Wala muna. Dinadaanan ko si Nanay sa puwesto. Pag ngumiti siya, maganda ang benta.","Nothing at first. I stop by Mom’s stall. If she smiles, it’s been a good day.","Paano kung nakasimangot?","And if she’s frowning?","Binibilhan ko ng taho. Dagdag na arnibal. Minsan ako rin, nakikihigop.","I get her warm tofu with extra syrup. Sometimes I sneak a sip."],
	"Pao":["Ano’ng pinakamahirap mong hinatid?","What was your hardest delivery?","Isang sorbetes na cake. Tatlong eskinita ang dinaanan ko, tapos wala palang numero ’yung bahay.","An ice cream cake. Three alleys later I found out the house had no number.","Nahanap mo rin ba?","Did you find it?","Sinundan ko ’yung sintunadong kumakanta ng maligayang bati. Umabot pa!","I followed the sound of someone singing Happy Birthday off key. Just in time!"],
	"Vicky":["Bakit kayo nag-iipon para sa liga?","What’s the team saving up for?","Sapatos ng mga bata. May magkapatid kasi na salitan sa iisang pares.","Shoes for the kids. Two brothers have been sharing a single pair.","Sabay na silang makakalaro?","Will they get to play together?","’Yan ang plano. Nag-aaway na nga kung sino ang magpapasa kanino.","That’s the plan. They’re already arguing about who has to pass to whom."],
	"Mang Isko":["Paano n’yo nalaman na tataas ang tubig?","How did you know the river would rise?","’Yung mga langgam, anak. Paakyat sa dingding, bitbit pati itlog.","The ants, kid. They were carrying their eggs up the wall.","Ano’ng una n’yong isinagip?","What did you save first?","Radyo. Doon namin narinig kung saan dinadala ang mga bata.","The radio. That’s how we found out where they were taking the children."],
	"Mina":["Paano magtimpla si Aling Nena?","How does Aling Nena make her coffee?","Depende sa mukha mo. Pag puyat ka, matapang. Pag malungkot ka, may gatas.","Depends on your face. Strong if you look tired. A splash of milk if you look sad.","Paano kung pareho?","What if I’m both?","Uupo siya sa tabi mo. Minsan ’yon lang talaga ang kailangan mo.","She’ll sit down beside you. Sometimes that’s all you need."],
	"Tino":["Sino’ng susunduin mo?","Who are you picking up?","Kapatid ko. Ang sabi niya, malaki na raw siya para sunduin.","My little brother. Says he’s too old to be picked up.","Bakit pupunta ka pa rin?","Then why are you going?","Sa kabilang kanto na ako naghihintay. Kunwari nagkataon lang na sabay kaming umuwi.","I wait one corner away. We pretend we just happened to meet on the way home."],
	"Romy":["Ano’ng meron sa ilog?","What’s going on by the river?","Maglilinis kami. Nung nakaraan, may nakuha kaming bola sa ilalim ng tulay.","We’re doing a cleanup. Last time we found a ball under the bridge.","May umangkin ba?","Did anyone claim it?","Wala. Pero kinabukasan, may naglagay ng lambat sa ring ng court.","No. But the next morning someone had put a net on the hoop."],
	"Nora":["Paano n’yo natatandaan ang mga order?","How do you remember everyone’s orders?","Isang kanta ’yan sa isip ko. Kape, tinapay, dalawang itlog.","I turn it into a little song. Coffee, bread, two eggs.","Paano pag may humabol?","What if someone adds to the order?","Ulit mula sa umpisa! Kaya bawal mo akong kausapin pag maraming tao.","I start over! That’s why you can’t talk to me during the rush."],
	"Manong Ed":["Bakit po ang layo ng lakad n’yo?","Why did you walk all that way?","Dati may daan sa likod ng simbahan. Pader na ngayon. Nakalimutan ko na naman.","There used to be a path behind the church. It’s walled off now. I forgot again.","Ano po ’yung nandoon dati?","What used to be there?","Puno ng duhat. Kulay ube lagi ang dila naming magkakapatid noon.","A Java plum tree. My siblings and I always had purple tongues."],
	"Bea":["Ano’ng hinahanap mo sa mga litrato?","What do you look for in old photos?","’Yung nasa gilid. Lahat nakangiti sa gitna, pero sa gilid mo makikita kung ano talaga ’yung araw na ’yon.","The edges. Everyone smiles in the middle, but the edges tell you what the day was really like.","May napansin ka na ba?","Found anything yet?","May batang nakapaa sa lahat ng kuha sa plaza. Si Papa pala ’yon.","There’s a barefoot boy in every picture of the plaza. Turns out it’s my dad."],
	"Lando":["Ano na naman ang kinukumpuni mo?","What are you fixing this time?","Pinto sa kapitbahay. Tatlong gabi na raw may kumakatok kahit walang tao.","The neighbor’s door. Three nights of knocking with nobody outside.","Hangin lang kaya?","Think it’s the wind?","Sana. Pinalitan ko na ’yung bisagra. Mamaya malalaman natin.","I hope so. I’ve changed the hinge. We’ll find out tonight."]
}

func story_key(person):
	if person=="Bisita" and g.nearby_resident!=null:
		return NAMES[g.nearby_resident.profile%NAMES.size()]
	return person

func chat_id(person):
	return ("guest_" if person=="Bisita" else "")+story_key(person)

func heard_today(person):
	var record=l.state.talks.get(chat_id(person),[])
	return record is Array and record.size()==2 and record[0]==l.state.day and (record[1]==1 or record[1]==2)

func conversation(box,person,greeting):
	var key=story_key(person)
	if not CONVERSATIONS.has(key):
		g.text(box,g.tr(greeting),20)
		return
	var lines=CONVERSATIONS[key]
	var stage=int(l.state.talks[chat_id(person)][1]) if heard_today(person) else 0
	if stage>0:
		g.text(box,g.player_name+"   ·   "+l.pair(lines,4*(stage-1)),17,g.MINT)
	g.text(box,l.pair(lines,4*(stage-1)+2) if stage>0 else g.tr(greeting),20)
	if stage<2:
		g.button(box,l.pair(lines,stage*4),ask.bind(person,greeting,stage),true)

func ask(person,greeting,stage):
	if not present(person):return
	var key=story_key(person)
	l.state.talks[chat_id(person)]=[l.state.day,stage+1]
	l.social(person,greeting,"v75_story%d_%d"%[NAMES.find(key),stage])

static func destination(id:int,h:int,day:int)->String:
	var data=LIST[NAMES[id]]
	var offset=id%3
	if h<6 or h>=20:return data[0]
	if h==6:return "apartment_map" if offset==0 else data[2]
	if h==7:return data[2]
	if h==17:return data[2] if offset==0 else ["bayan","palengke","apartment_map"][offset]
	if h>=18:
		if h==18 and id%6==(day%6):return "hub"
		return data[0]
	if day%7==0 and h in [10,11,15,16] and id%3==(h%3):return "hub"
	if h==11+offset:return ["palengke","kapehan","bayan","hub"][(id+day)%4]
	if (day+id)%7==0:return ["bayan","store","church","palengke","avenida","rosario"][(day+int(id/2.0)+int(h/3.0))%6]
	if data[1]=="court" and h>=12:return "hall"
	return data[1]

var g
var l
func setup(life):
	l=life
	g=l.g
func t(tl,en):return l.t(tl,en)
func mark(person):return int(g.ext.x.errands.get(person,0))
func item(person):return l.pair(LIST[person],4)
func place(person):return g.district.label(LIST[person][3])
func cue(person,completed):return ("v63_done_" if completed else "v63_ask_")+str(NAMES.find(person))
func whereabouts(person):
	if person=="Bea" and g.expansion.x.fate==1:return t("Nawawala   ·   Presinto","Missing   ·   Police station")
	var id=NAMES.find(person)
	var hour=int(g.game_minutes/60)
	var area=destination(id,hour,l.state.day)
	if area==LIST[person][0]:
		return t("Nasa bahay   ·   Balik ng 6 AM","At home   ·   Back at 6 AM")
	if area==g.world.kind and is_instance_valid(g.population):
		for p in g.population.people:
			if p.profile==id:return t("Narito","Here now")
		return t("Sa paligid ng ","Near ")+g.district.label(area)
	return g.district.label(area)

func next_stop(person):
	if person=="Bea" and g.expansion.x.fate==1:return t("Walang susunod na lakad","No further stops")
	var id=NAMES.find(person)
	var hour=int(g.game_minutes/60)
	var now=destination(id,hour,l.state.day)
	for ahead in range(1,25):
		var h=(hour+ahead)%24
		var day=l.state.day+int((hour+ahead)/24.0)
		var area=destination(id,h,day)
		if area==now:continue
		var clock="%d %s"%[12 if h%12==0 else h%12,"AM" if h<12 else "PM"]
		var name=t("Bahay","Home") if area==LIST[person][0] else g.district.label(area)
		return t("Susunod   ·   ","Next   ·   ")+clock+"   /   "+name
	return ""

func options(box,person):
	if not LIST.has(person):return
	match mark(person):
		0:
			if person in g.ext.x.visits:g.button(box,t("May maitutulong ba ako?","Can I help?"),details.bind(person,0,true),true)
		1:
			g.text(box,item(person).capitalize()+"    /    "+place(person),18,g.GOLD)
			g.button(box,t("Tingnan ang pakiusap","View favor"),details.bind(person,0,false))
		2:g.button(box,t("Ikuwento ang nakita","Report back") if person=="Mang Isko" else t("Iabot ang ","Hand over ")+item(person),complete.bind(person),true)
		3:g.button(box,t("Katuwang    ·    Kumustahin","Close friend    ·    Check in"),confide.bind(person))

func present(person):
	return g.nearby=="guest" and g.nearby_resident!=null and g.nearby_resident.display_name==person

func details(person,page,offer):
	var status=mark(person)
	var box=g.mission.card(person,746,cue(person,status==3) if status!=0 or offer else "")
	g.text(box,t("Tiwala   ","Trust   ")+str(l.state.friends.get(person,0))+"    ·    "+whereabouts(person),18,g.MINT)
	if not offer:g.text(box,next_stop(person),17,g.MUTED)
	if status==0 and not offer:
		g.text(box,t("Magbigay ng pandesal sa magkaibang araw. Sa apat na puntos, makipagkuwentuhan at tanungin kung paano ka makakatulong.","Offer bread on different days. At four trust points, spend time together and ask how you can help."),19)
	else:
		g.text(box,l.pair(LIST[person],8 if status==3 else 6),20)
		if status<2:g.text(box,place(person)+"    /    "+item(person),18,g.GOLD)
		match status:
			0:g.button(box,t("Sige, ako na","I'll take care of it"),accept.bind(person),true)
			1:
				if g.world.kind==LIST[person][3]:g.button(box,t("Suriin","Inspect") if person=="Mang Isko" else t("Kunin","Pick up"),collect.bind(person,page),true)
				else:g.text(box,t("Buksan muli ang Mga kakilala [R] pagdating doon.","Open Contacts [R] again when you arrive."),17,g.MUTED)
			2:g.text(box,t("Kausapin muli si ","Talk again to ")+person+".",18,g.GOLD)
			3:g.text(box,t("Natapos na ang pakiusap","Favor completed"),18,g.MINT)
	if not offer:g.button(box,t("Mga kakilala","Contacts"),directory.bind(page))
	if status in [1,2]:g.button(box,t("Alisin ang gabay","Stop tracking") if g.city.focus()==person else t("Sundan sa mapa","Show route"),g.city.pin.bind(person))
	if not offer:g.button(box,t("Tawagan","Call"),g.city.phone.conversation.bind(person))
	g.button(box,t("Isara","Close"),g.close_modal)

func accept(person):
	if not present(person) or mark(person)!=0 or person not in g.ext.x.visits:return
	g.ext.x.errands[person]=1
	g.city.s.active=person
	g.district.tracked=""
	g.city.phone.log_event(person,"ask")
	g.close_modal()
	l.save()
	l.toast(place(person)+"   ·   "+t("Mga kakilala [R]","Contacts [R]"))

func collect(person,page):
	if mark(person)!=1 or g.world.kind!=LIST[person][3]:return
	g.ext.x.errands[person]=2
	g.city.s.active=person
	g.district.tracked=""
	g.kit.unread=true
	g.city.phone.log_event(person,"ready")
	l.save()
	g.mission.sounds.play("tap")
	var box=g.mission.card(item(person).capitalize(),710)
	g.text(box,t("Balikan si ","Return to ")+person+"    /    "+whereabouts(person),19,g.MINT)
	g.button(box,t("Mga kakilala","Contacts"),directory.bind(page))
	g.button(box,t("Ituloy","Continue"),g.close_modal,true)

func complete(person):
	if mark(person)!=2 or not present(person):return
	g.ext.x.errands[person]=3
	if g.city.s.active==person:g.city.s.active=""
	g.city.phone.log_event(person,"done")
	l.earn(35,3,person)
	l.fright(-20)
	l.tiredness(25)
	l.save()
	var box=g.mission.card(person,710,cue(person,true))
	g.text(box,l.pair(LIST[person],8),21)
	g.text(box,t("Katuwang    ·    +35 XP    ·    +3 tiwala","Close friend    ·    +35 XP    ·    +3 trust"),18,g.MINT)
	g.button(box,t("Salamat","Thank you"),g.close_modal,true)

func directory(page=0):
	var names=[]
	var others=[]
	for person in NAMES:
		if mark(person) in [1,2]:names.append(person)
		elif l.state.friends.has(person):others.append(person)
	names.append_array(others)
	for person in l.state.friends:
		if not person in LIST:names.append(person)
	for person in NAMES:
		if not person in names:names.append(person)
	var pages=ceili(names.size()/5.0)
	page=clampi(page,0,pages-1)
	var box=g.mission.card(t("Mga kakilala","Contacts")+"     %d / %d"%[page+1,pages],820)
	box.add_theme_constant_override("separation",12)
	g.text(box,t("Piliin ang pangalan para makita ang pakiusap. Nauuna ang mga aktibo.","Select a name for details. Active favors appear first."),17,g.MINT)
	for i in range(page*5,mini(page*5+5,names.size())):
		var person=names[i]
		var name=person+"    ·    "+t("Tiwala ","Trust ")+str(l.state.friends.get(person,0))
		if not LIST.has(person):
			g.text(box,name,18)
			continue
		var state=mark(person)
		var hint=whereabouts(person)
		if state==1:hint=(t("Suriin sa ","Inspect at ") if person=="Mang Isko" else t("Kunin sa ","Pick up at "))+place(person)
		if state==2:hint=t("Balikan   /   ","Return   /   ")+hint
		if state==3:hint=t("Tapos   /   ","Done   /   ")+hint
		var btn=g.button(box,name,details.bind(person,page,false),state in [1,2])
		btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size",17)
		var right=Label.new()
		right.mouse_filter=Control.MOUSE_FILTER_IGNORE
		right.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		right.offset_right=-16
		right.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		right.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		right.add_theme_color_override("font_color",Color("#172527") if state in [1,2] else g.MINT)
		right.add_theme_font_size_override("font_size",16)
		right.text=hint
		btn.add_child(right)
	var nav=HBoxContainer.new()
	nav.add_theme_constant_override("separation",12)
	box.add_child(nav)
	if page>0:g.button(nav,t("Nakaraan","Previous"),directory.bind(page-1))
	if page+1<pages:g.button(nav,t("Susunod","Next"),directory.bind(page+1))
	g.button(nav,t("Bumalik","Back"),l.open.bind("hero"))

const MEMORIES={"Lita":["Si Tatay ang unang bumibili sa akin. Isang umaga, barya na lang ang nakita ko sa bilao.","Dad was my first customer. One morning all I found in the tray was his change.","Nagtabi ako ng pandesal para sa kanya. Kinuha ng batang laging gutom. Baka ’yon ang gusto niya.","I set a roll aside for Dad. A hungry child took it. I think that’s what he wanted."],
"Ben":["Hindi ko naibalik ang susi sa kapatid ko. Ako ang pumalit sa huli niyang pasada.","I never returned the key to my brother. I took over his last route.","Nakita ko ang sulat niya sa likod ng salamin. “Dahan-dahan, may naghihintay.”","I found his note behind the mirror. “Drive slowly. Someone’s waiting.”"],
"Iya":["May isang boses sa ensayo na hindi ko matapatan. Nasa lumang tape pala si Mama.","There was one voice I couldn’t match in rehearsal. Mom was singing on the old tape.","Isinama ko ang tape sa kanta. Ngayon lang kami nakapagduweto.","I let the tape play during my song. Our very first duet."],
"Arnel":["Ako ang nagtanggal ng plaka ng Salina. Sabi nila wala nang sasakay roon.","I took down the Salina sign. They told me no one lived there anymore.","Ibinalik ko sa garahe ang plaka. May sumulat sa alikabok. “Para po.”","I put the sign up in the garage. Someone wrote in the dust. “My stop, please.”"],
"Tita Cora":["Galing sa bakuran ng nanay ko ang punla. Wala na ang bahay namin doon.","The seedling came from Mom’s garden. Our house is gone now.","May dalawang bagong dahon. Ililipat ko ang isa sa tapat ng botika.","Two new leaves. I’ll raise a cutting outside the pharmacy."],
"Mang Kiko":["Noong bumaha, yung pusa ang gumising sa akin. Hanggang ngayon, may kalansing sa bubong.","The cat woke me during the flood. I still hear a bell on the roof.","May kuting sa alulod. Pareho sila ng puting paa.","There was a kitten in the gutter. The same little white socks."],
"Neri":["Hindi na ako naglaro mula nang mawala si Ate. Paano ako papasa sa bakanteng puwesto?","I stopped playing when my sister vanished. Who would catch my pass?","Tinuruan ko ang mga bata ng paborito niyang tira. May ka-team na ulit ako.","I taught the kids her favorite shot. I have a team again."],
"Olan":["Nagdadala ako ng dalawang baso kahit mag-isa na lang ako sa biyahe.","I still carry two cups, even on solo trips.","Inalok ko ng kape ang bagong drayber. Unang pasada pala niya.","I shared my coffee with the new driver. It was his first run."],
"Rina":["Tinahi ni Lola ang pangalan ko sa payong para lagi akong makauwi.","Grandma stitched my name into the umbrella so I’d always find my way home.","May isa pang pangalan sa ilalim ng tahi. Sa kapatid niya pala ito dati.","There’s another name under mine. It belonged to her sister first."],
"Tatay Nestor":["Sa mapa ko na lang naituturo sa apo ko ang bahay na sinilangan ko.","I can only show my grandson my birthplace on a map.","Iginuhit niya ang bahay sa gilid ng mapa. Pati puno ng duhat, tanda niya.","He drew the house in the margin. He even remembered the plum tree."],
"Joel":["Takot sa dilim ang bunso ko. Tuwing brownout, binibilang namin ang mga poste.","My youngest is afraid of the dark. We count poles during power cuts.","Siya na ang humawak ng flashlight habang nagkakabit ako ng ilaw.","She held the flashlight when I put the new bulb in."],
"Aling Tess":["Pinunasan ko ng panyo ang luha niya noong kasal namin. Siya ang mas iyakin.","I dried his tears on our wedding day. He was always the crier.","Isinabit ko sa tabi ng litrato namin. Ang bango pa rin ng sampaguita.","I hung it beside our picture. It still smells of jasmine."],
"Berto":["May pangalan akong hindi isinama sa unang ulat. Takot akong mawalan ng trabaho.","I left a name off the first report. I was afraid of losing my job.","Pinirmahan ko ang pagwawasto. Bahala na kung sino ang magalit.","I signed the correction. Let them be angry."],
"Mai":["May order para sa anim na bata tuwing pista. Walang address ang suki ko.","Every fiesta someone orders food for six kids. There’s never an address.","Iniwan ko ang anim na balot sa plaza. May anim na bangkang papel na kapalit.","I left six parcels in the plaza. Six paper boats appeared in their place."],
"Pao":["Tatlong pasada pa sana para sa gamot ni Nanay. Hindi niya alam na namamasada ako.","I needed three more trips for Mom’s medicine. She didn’t know I was driving.","Naghintay siya sa terminal. Siya pa ang nagbaon ng hapunan ko.","She waited at the terminal with my dinner."],
"Vicky":["Noon, bawal akong maglaro sa liga. Kaya ako mismo ang humingi ng permiso para sa lahat.","They used to keep me out of the league. I asked for a permit that includes everyone.","Labindalawa na ang nagpalista. May sarili na kaming liga.","Twelve signed up. We’ve got a league of our own."],
"Mang Isko":["May gabing hindi ko narinig ang babala. Mula noon, hindi ko pinapatay ang radyo.","I missed a warning one night. I’ve kept the radio on ever since.","May kahalili na ako sa pagbabantay. Nakapikit din ako sa wakas.","Someone took the next watch. I finally got some sleep."],
"Mina":["Isang lata ng kape ang naiuwi ko noong huling bisita ko kay Inay.","I brought back one tin of coffee from my last visit to Mom.","Tinawagan ko siya habang nagtitimpla. Tinuro niya ulit ang tamang sukat.","I called her while I brewed it. She taught me the recipe again."],
"Tino":["Ako ang pumirma sa kard ng kapatid ko noong wala si Nanay. Hanggang ngayon kinakabahan ako.","I signed my sister’s report card while Mom was away. I still worry about it.","Niyakap lang ako ni Nanay. Alam pala niya noon pa.","Mom hugged me. She’d known all along."],
"Romy":["Ako lang ang dumating noong unang paglilinis sa estero. Nahihiya akong magpaskil ulit.","I was the only one at the first creek cleanup. I almost didn’t put up another notice.","May pitong walis sa labas ng pinto. Hindi na ako mag-isa.","Seven brooms by the door. I’m not alone this time."],
"Nora":["Nasa pitaka ang unang kinita ko sa pagtitinda. Hindi ko kayang gastusin.","My first earnings are in that purse. I can’t bring myself to spend them.","Ipinambili ko ng paninda ng anak ko. Siya naman ang magsisimula.","I bought my daughter her first supplies. It’s her turn to start."],
"Manong Ed":["Sumbrero ito ng kumpare kong bangkero. Nangako akong ibabalik sa anak niya.","That hat belonged to my friend, a boatman. I promised it to his son.","Dumating ang anak niya. Pareho silang ngumiti kapag nasisilaw.","His son came by. They have the same smile in the sun."],
"Bea":["Akala ko sira ang negatibo. May mga batang lumilitaw kapag binababad ko sa tubig.","I thought the negative was damaged. Children appear whenever I soak it.","Nagpatuyo ako ng kopya. May anim na bakas ng daliri sa gilid.","I dried a print. Six little fingerprints along the edge."],
"Lando":["Inilagay ko ang lumang bisagra sa pinto para marinig ko kung uuwi pa si Kuya.","I left the hinge squeaky so I’d know if my brother came home.","Tahimik na ang pinto. Ngayon ko lang narinig na may kumakatok.","The hinge is quiet. Now I can hear the knocking."]}
func confide(person):
	if not present(person) or mark(person)!=3 or not person in MEMORIES:return
	var stage=int(g.expansion.x.memories.get(person,0))
	var cue=0 if stage==0 else (1 if floori(stage/10.0)<l.state.day else (3 if stage%10==2 else 2))
	var v=g.mission.card(person,744,"lihim_friend%d_%d"%[NAMES.find(person),cue])
	g.text(v,l.pair(MEMORIES[person],0),20)
	if stage==0:
		g.button(v,t("Makinig hanggang matapos siya","Stay and listen"),support.bind(person,1),true)
		g.button(v,t("Ikuwento rin ang pinagdaanan mo","Share your own story"),support.bind(person,2))
	else:
		var own=stage%10==2
		g.text(v,t("Salamat sa tiwala mo sa akin.","Thanks for trusting me with your story.") if own else t("Salamat sa pakikinig.","Thanks for hearing me out."),17,g.MINT)
		if floori(stage/10.0)<l.state.day:
			g.text(v,l.pair(MEMORIES[person],2),20)
			if stage>9:g.button(v,t("Magpalitan ng balita","Catch up"),support.bind(person,0),true)
		else:g.text(v,t("Kumustahin ulit bukas.","Check in again tomorrow."),17,g.GOLD)
	if stage in [1,2] and not bonded(person):
		g.button(v,t("Magkasamang magbantay   ·   1 oras","Keep watch together   ·   1 hour"),night_watch.bind(person),true)
	if bonded(person):g.button(v,t("Ikalawang pagbabantay","Second watch"),g.vigil.estate.town.request.bind(person))
	g.button(v,t("Paalam","Goodbye"),g.close_modal)

func bonded(person):
	var i=NAMES.find(person)
	return i>=0 and (g.vigil.estate.x.bonds & (1<<i))!=0

func night_watch(person):
	if not present(person) or person not in NAMES or bonded(person) or mark(person)!=3:return
	if int(g.expansion.x.memories.get(person,0)) not in [1,2]:return
	var idx=NAMES.find(person)
	var record=g.vigil.estate.x
	record.bonds|=1<<idx
	var trail=l.pair(MEMORIES[person],2)
	l.hours(1)
	l.earn(25,2,person)
	l.fright(-20)
	record.haunt=maxi(0,record.haunt-20)
	l.save()
	var box=g.mission.card(person,744)
	g.text(box,trail,20)
	var after=[
		["May narinig kayong yabag. Sa unang pagkakataon, dalawa kayong nakarinig.","Footsteps in the alley. For once, someone else hears them too."],
		["Isinulat ninyo ang oras ng pagkatok. Pareho sa dalawang relo.","You jot down the moment of the knock. Both watches agree."],
		["Pinagtabi ninyo ang mga tala. May iisang pangalan sa likod ng dalawang papel.","You compare notes. One name appears on the back of both sheets."],
		["Sa huling minuto, may aninong dumaan sa ilalim ng pinto. Sabay kayong napaatras.","A shadow crosses under the door. You both step back."]]
	g.text(box,l.pair(after[idx%4],0),19)
	g.text(box,t("Magkabantay   ·   +25 XP   ·   +2 tiwala","Watch partners   ·   +25 XP   ·   +2 trust"),17,g.MINT)
	g.button(box,t("Paalam","Goodbye"),g.close_modal,true)

func support(person,choice):
	if not present(person) or mark(person)!=3 or not person in MEMORIES:return
	var memories=g.expansion.x.memories
	var old=int(memories.get(person,0))
	if choice in [1,2] and old==0:
		memories[person]=l.state.day*10+choice
		l.earn(10,2 if choice==1 else 1,person)
		if choice==2:l.fright(-20)
	elif choice==0 and old>=10 and floori(old/10.0)<l.state.day:
		memories[person]=old%10
		l.earn(20,2,person)
		l.tiredness(30)
	else:return
	l.save()
	confide(person)
