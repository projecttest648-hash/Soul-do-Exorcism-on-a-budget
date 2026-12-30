extends RefCounted
const LINES={"pro0":["Noong gabing nilamon ng ilog ang San Isidro, gumuhit ng bilog ang mga drayber sa tabi ng bawat pangalang naihatid nila. Sa kabilang pahina, may mga batang wala pang bilog.","The night the river swallowed San Isidro, drivers drew circles beside the names of everyone they brought home. On the next page, some children still had none."],"pro1":["Bawat pamilyang nakauwi, naghulog ng barya sa lumang kahon ng pamasahe. Ipinambili nila ng gasolina ang kalahati. Ang natira, ipambabayad daw sa sinumang babalik para maghanap.","Each family that made it home dropped coins into an old fare box. Half paid for fuel. The rest was set aside for whoever would go back to search."],"pro2":["‘Suweldo pa rin ba kung kaluluwa ang nagpapasahod?’ biro ng konduktor. SOUL-DO ang isinulat niya sa kahon. Kinaumagahan, nawala ang ikalawang pahina. Taon ang lumipas bago lumitaw ang unang itim na sobre.","‘Is it still a salary if a soul pays you?’ the conductor joked. He wrote SOUL-DO on the box, a play on suweldo, or pay. By morning the second page was missing. Years passed before the first black envelope appeared."],"proof0":["May tiket na nakapangalan sa iyo sa kahon ng pamasahe. ‘May isa pang kailangang makauwi.’ Sa likod, may dalawang butas at tatak ng Sine Ligaya.  S.","A ticket in the fare box bears your name. ‘One passenger still needs to get home.’ Two holes and a Ligaya Cinema stamp on the back.  S."],"proof1":["Sa litrato ng puting telon, biglang may jeep. Iniaabot ng konduktora ang isang sanggol sa nars. Huminto ang orasan sa 21:17. Nasa internet café ang kopya.","A jeep appears on the blank screen in your photo. A conductor hands a baby to a nurse. The clock stopped at 21:17. The internet café has a copy."],"proof2":["Oras ng huling kuha ang password. Unahin ang oras sa 24-hour clock, saka ang minuto. Nasa litrato ng sinehan ang sagot.","The last frame’s timestamp is the password. Use the hour on a 24-hour clock, then the minutes. Check your cinema photo."],"proof3":["Sa radyo, boses ng nars. ‘Hindi siya pasyente. Sinamahan niya ang sanggol. Sabi niya, sa presinto ko ipahanap ang kapatid niyang si Elena.’","A nurse speaks on the radio. ‘She wasn’t a patient. She came with the baby. She asked me to look for her sister Elena at the police station.’"],"proof4":["Labindalawa lang daw ang inilikas. Nasa likod ang pirma ni Dado at ang pangalan ng konduktora, si S. Reyes. May kopya sa simbahan. Kanino iiwan ang blotter?","The report lists only twelve evacuees. Dado signed next to the conductor, S. Reyes. The church has a copy. Who keeps the log?"],"proof5":["Dalawang tunog para sa unang pangkat. Isa para sa sanggol. Tatlo para sa mga batang naiwan sa silong ng paaralan. Sa sementeryo, sundan ang mga tunog mula una hanggang huli.","Two tolls for the first group. One for the baby. Three for the children left in the school basement. Follow their sequence at the cemetery, first to last."],"proof6":["Sa liwanag, tatlong kampana ang lumitaw. Alalahanin ang pagkakasunod sa tala ng simbahan. Sa tamang bilang, lilitaw ang numero ng gusali.","Three bells emerge in the light. Follow the order in the parish record. The right sequence reveals a building number."],"proof7":["Sa gusali 213, itinuro ng anino ang kahong nakaipit sa bintana. Nandoon ang susi sa lumang paaralan at resibo ng huling pasada. Bayad ang lahat ng sakay. Bakit walang laman ang jeep?","At building 213 a shadow points to a box wedged in the window. Inside are the old school key and the last fare receipt. Every seat was paid for. Why was the jeep empty?"],"proof8":["Sa silong, narinig mo ang tatlong batang umiiyak. Tumatakbo ang lumang tape. Nasa likod nito ang ikalawang pahina. Tatlong bata at isang sanggol ang isinakay sa bangka sa ilalim ng tulay. Si S. lang ang naiwan.","Three children cry beneath the floor. An old tape is still running. Page two is folded behind it. Three children and a baby boarded a boat beneath the bridge. Only S. stayed."],"proof9":["May ukit sa manibela. ‘Ako si Sinta Reyes. Iniharang ko ang jeep sa agos para makaalis ang bangka.’ May apat na pirma sa tala ng bangkero. Nakaligtas ang mga bata. Sa salamin, naghihintay ng sukli ang konduktora.","Scratched into the wheel, ‘I am Sinta Reyes. I held the jeep against the current to shelter the boat.’ Four signatures confirm the children survived. In the mirror the conductor waits for change."],"proof10":["‘Ako si Sinta. Ako ang naglalagay ng mga sobre. Si Dado ang nagtatago ng kahon. Iniligtas niya ang ikalawang pahina nang ipasunog ito ng dating kapitan. Sa jeep na ito ako namatay. Ako ang huling pasahero.’ Ano ang gagawin mo sa tala?","‘I’m Sinta. I leave the envelopes. Dado keeps the box. He rescued page two when the former captain ordered it burned. I died on this jeep. I’m the last passenger.’ What do you do with the record?"],"site_terminal":["Ang plaka ng huling jeep ay nasa likod ng tiket.","The last jeep’s plate is on the back of the ticket."],"site_cinema":["Bago ang pelikula, may kuha kami ng paglikas.","We filmed the evacuation before the screening."],"site_net":["Naisalba ko ang hard drive ng sinehan.","I saved the cinema hard drive."],"site_hospital":["May batang nagising dito na walang pangalan sa talaan.","A child woke up here without a name on the list."],"site_police":["Sinong nagpalit ng oras sa blotter?","Who changed the time in the log?"],"site_tower":["Sa ikatlong bintana tumutulo ang ulan kahit tag-araw.","Rain falls at the third window even in the dry season."],"site_church":["Dalawang beses naming pinatunog ang kampana noong baha.","We rang the bell twice during the flood."],"site_cemetery":["Hindi puntod ang hanap mo. Ang pader ang basahin mo.","Read the wall, not the grave."],"site_old":["Ang silid sa ilalim ang unang tinamaan ng baha.","The basement classroom flooded first."],"site_bank":["Sa ilalim ng tulay naiwan ang dyip.","The jeep was left under the bridge."],"soul_sari_lane":["Alas-kuwatro akong naglalako ng pandesal. Noong baha, naipit sa bubong ang parol ko. Akala ng anak ko, nagtampo ako dahil nahulog ang basket. Naiwan ko lang ang ilaw para makita niya ang daan.","I sold bread at four every morning. My lantern caught on a roof in the flood. My son thought I was angry he dropped the basket. I left that light to guide him home."],"peace_sari_lane":["May ilaw na sa eskinita. Umuwi na ang anak ko.","The alley is lit. My son has come home."],"soul_road":["Pinara ko ang huling jeep para sa limang kapitbahay. Puno na. Tumakbo ako sa unahan para ipakitang sira ang tulay. Hanggang ngayon akala nila sumasakay ako.","I flagged the last jeep for five neighbors. It was full. I ran ahead to warn them the bridge had collapsed. They still think I wanted a ride."],"peace_road":["Huminto ang drayber. Ngayon lang niya nakita ang kamay ko.","The driver stopped. At last he saw my hand."],"soul_parking":["Sa likod ng upuan may baong kanin. Binalikan ko iyon nang tumaas ang tubig. Hindi pa kasi nakakakain ang bunso kong kapatid. Kahit malamig na, hinahati ko pa rin sa dalawa.","A lunch box lay behind the seat. I went back as the water rose. My little sister had not eaten. Even cold, I still split the rice in two."],"peace_parking":["Naalala pa niya ang kalahating itlog. Busog na kaming dalawa.","She remembered the half egg. We have both eaten."],"soul_junk_shadow":["Gumagawa ako ng mga latang may tali para makapag-usap ang mga bata sa magkatabing bahay. Noong huling gabi, tatlong katok ang senyas naming ligtas na. Dalawa lang ang narinig ko.","I made tin-can phones for the children next door. On the last night three taps meant safe. I only heard two."],"peace_junk_shadow":["Tatlo. Naririnig ko na ang tawanan sa kabilang bahay.","Three. I can hear laughter next door."],"soul_court_side":["Tagatala ako ng puntos. Sa likod ng scoreboard ko isinulat ang pangalan ng bawat pamilyang sumilong dito. Nabura ng ulan ang huli. Apelyido ng nanay ko. Reyes.","I kept score. Behind the scoreboard I wrote down the families sheltering here. Rain washed away the last name. It was my mother’s. Reyes."],"peace_court_side":["Nabasa ni Inay ang pangalan niya. Nandito na siya.","Mother read her name. She found me."],"soul_store_wisp":["May utang akong dalawang kandila kay Nena. Ipinailaw ko sa hagdan ng eskuwela. Nang balikan ko ang tindahan, pangalan ko na ang nasa kandila sa labas.","I owed Nena two candles. I used them on the school stairs. When I returned, my name was on the candles outside her store."],"peace_store_wisp":["Hindi pala ako sinisingil ni Nena. Inaalaala niya ako.","Nena never wanted payment. She was remembering me."],"paid":["Bayad na ang upa. Sa wakas, may susi akong hindi ko kailangang isauli bukas.","Rent is paid. For once I have a key I won’t have to return tomorrow."],"ready":["Sapat na ang pera para sa upa. Uuwi muna ako para magbayad.","I have enough for rent. Time to go home and pay."],"Raketero":["Dati, tagaayos ako ng radyo sa pier. Noong baha, iniwan ko ang mikropono para isalba ang mga piyesa. Hanggang ngayon, may tumatawag pa sa lumang istasyon.","I used to fix radios at the pier. During the flood I abandoned the microphone to save the parts. Someone is still calling that old station."],"Albularyo":["Tinuruan ako ni Lola na makinig bago magdasal. Sa ilalim ng bawat kabaong, may itinago siyang pangalan. Ngayon ko lang naunawaan kung bakit.","Grandma taught me to listen before I prayed. She hid a name beneath every coffin. Only now do I understand why."],"Drayber":["Ako ang naghatid sa nars noong gabing iyon. Tatlo kaming umalis. Pagtingin ko sa salamin, dalawa na lang kami.","I drove the nurse that night. Three of us set out. When I looked in the mirror, there were only two."],"Maya":["Tagaabot lang ako noon ng benda. May isang kamay na hindi ko binitiwan hanggang umaga. Wala siyang pangalan sa listahan ng ospital.","I used to hand out bandages. I held a hand all night until dawn. The hospital had no record of its owner."],"Nico":["May tunog sa dulo ng lumang demo ko. Akala ko noon gitara. Boses pala ng mga kaklase ko sa kabilang silid.","There was a sound at the end of my old demo. I thought it was a guitar. It was my classmates in the next room."],"bell0":["May pumasok na awit sa radyo. Galing ito sa paaralang wala nang kuryente. Pakinggan mo ang pagitan ng mga tunog.","A song came through the radio from a school without power. Listen to the spaces between the notes."],"bell1":["Susi ko ang nakasabit sa tore. Pero putol ang lubid. Walang puwedeng humila sa kampana mula rito.","My key hangs in the tower. But the rope was cut. Nobody could have pulled the bell from here."],"bell2":["Tuwing tatlong tunog, dinadala namin ang mga bata sa taas. Ang huling tunog, galing na sa ilalim ng tubig.","Every three rings we took the children upstairs. The last ring came from underwater."],"bell3":["Isang tunog para tumigil. Dalawa para makinig. Tatlo para umakyat. Iyan ang bilin ni Maestra Tala.","One to stop. Two to listen. Three to climb. Those were Teacher Tala’s instructions."],"bell4":["Ako ang huling naiwan sa silid. Ang anino ang humihila sa akin. Huwag mong hayaang mawala ang tunog!","I was the last one in the classroom. The shadow is pulling me back. Don’t let the sound die!"],"mercy":["Salamat. Hindi na ako kailangang gumising tuwing umuulan. Sa unang pagkakataon, may nakarinig sa akin.","Thank you. I no longer have to wake up every time it rains. For the first time, somebody heard me."],"alarm":["Hindi na multo ang maririnig sa tore. Kapag tumaas ang tubig, ang boses ni Tala ang gagabay sa buong bayan.","The tower is no longer haunted. When the water rises, Tala’s voice will guide the whole town."],"veil":["Nanahimik ang paaralan. Itinago mo ang kampana. Sa susunod na ulan, sino ang gigising sa atin?","The school is silent. You buried the bell. When the rains return, who will wake us?"],"film":["May isang upuan sa sinehan na laging basa. Bawat gabi, may bagong pangalan sa tiket. Dalhin ang pelikula sa ilog.","One seat in the cinema is always wet. Every night there is a new name on the ticket. Take the reel to the river."],"river":["Hindi pala palabas ang kinunan nila. Iyon ang huling biyahe ng mga nagligtas sa atin. Iuwi mo na ang pelikula.","It was never a movie. It was the last trip of our rescuers. Bring the reel home."],"homefilm":["Salamat. Ngayong gabi, sa mga pamilya nila ang buong unang hanay.","Thank you. Tonight, the whole front row belongs to their families."],"tell":["May kumakatok sa loob ng dingding. Kapag tumigil ang yabag, lumabas ka na.","Someone is knocking inside the wall. When the footsteps stop, come out."],"friend":["Ilang gabi ka nang puyat. Ako muna ang bahala sa tindahan. May iniwan akong pagkain para sa iyo.","You’ve been up for nights. I’ll watch the shop for now. I left some food for you."],"family":["Binuksan namin ang talaan. Nandito na ang mga pamilya. Hindi ka nag-iisa.","We opened the records. The families are here. You are not alone."],"proof":["Nasa amin ang mga patunay. Puwede mo nang gamitin ang lumang susi sa tore.","We have the evidence. You can use the old tower key now."]}
const D=preload("res://scripts/district_data.gd")
const Routes=preload("res://scripts/quarter.gd")
const Trial=preload("res://scripts/trial.gd")
var input=preload("res://scripts/pad.gd").new()
var g
var l
var x:Dictionary
var view
var trial
var page:=0
var seed_run={}
var shift_time:=0.0
var next_event:=90.0
var last_look=""
var outfit
var picking:=""
func setup(game):
	g=game
	l=g.life
	input.setup(self)
	reset()
func t(a,b):return l.t(a,b)
func line(id):return LINES[id][int(g.language=="en")]
func say(id):g.mission.voice.speak("v60_"+id)
func reset():
	x={"reply":-1,"gender":0,"skin":0,"bag_tint":0,"errands":{},"arrears":0,"hard":1,"hair":0,"shirt":0,"charm":0,"ranks":[0,0,0],"rent_due":3,"electric":0,"water":0,"bank":0,"ride":0,"living":[],"visits":[],"goods":[0,0,0,0,0,0,0,0],"cool":0.0,"q3":0,"final":"","secret":false,"missteps":0,"runes":[],"badges":[],"contracts":[],"run":0,"jobs":[],"mem":0,"asked":[],"focus":0,"indoor":0,"q4":0,"vows":[],"favors":[],"gear":[],"bonus":0,"weather":-1,"paint":0}
	next_event=randf_range(60,105)
	last_look=""
func restore(data):
	reset()
	if not data is Dictionary:return
	for k in x:
		if not data.has(k):continue
		if x[k] is int:x[k]=int(data[k])
		elif x[k] is float:x[k]=float(data[k])
		elif typeof(x[k])==typeof(data[k]):x[k]=data[k]
	x.weather=clampi(x.weather,-1,3)
	x.skin=clampi(x.skin,0,4)
	x.gender=clampi(x.gender,0,3)
	x.bag_tint=clampi(x.bag_tint,0,3)
	for key in ["goods","ranks","jobs"]:
		for i in x[key].size():x[key][i]=int(x[key][i])
	if l.state.day>=31 and not data.has("rent_due"):x.rent_due=3+30*int((l.state.day-1)/30)
func leave():
	clear_event()
	view=null
func clear_event():
	if is_instance_valid(trial):trial.running=false
	trial=null
func live():return is_instance_valid(g.time_button) and not g.mission.locked and not g.district.travelling
func mount():
	view=Routes.new()
	g.art.add_child(view)
	view.setup(self)
func tick(dt):
	if l.match_game.active:return
	x.cool=maxf(0,x.cool-dt)
	if is_instance_valid(view):view.elapsed+=dt
	if not g.world.wild and g.world.is_indoor() and g.time_button.is_night and g.quest_step>=g.Step.DONE and not g.quiet_night() and not g.city.cases.hunting and not g.expansion.at_case():
		var midnight=g.game_minutes<180
		next_event-=dt*(1.42 if midnight else .83)
		if next_event<1.25:g.audio.hush=.48
		if next_event<=0:
			next_event=randf_range(105,180)
			x.indoor+=1
			g.mission.sounds.play("wind")
			if is_instance_valid(view):view.haunted=3.3
			if is_instance_valid(g.population):g.population.alarm=2.55
			if randf()<(.48 if midnight else .24):begin_chase("wall")
			else:
				say("tell")
				l.toast(line("tell"))
				l.fright(14)
func outro():
	var id="paid" if l.state.paid else ("ready" if g.coins>=rental() else "")
	if g.player_role=="Raketero" and id!="":return ["v60_"+id,line(id)]
	return ["ending_"+g.player_role,g.origin().ending]
func due():return x.rent_due
func rental():return x.arrears+3500
func month():
	x.jobs=[]
	if (l.state.day-1)%30==0:
		if (g.player_role=="Raketero" or g.city.s.house!="") and not l.state.paid:x.arrears+=3500
		x.rent_due+=30
		x.electric+=450
		x.water+=180
		l.state.late=false
		l.state.paid=g.origin().room in g.city.s.homes
		l.toast(t("Bagong buwan. May singil sa tubig at kuryente.","A new month. Water and power bills have arrived."))
func spent():return g.expansion.iv.spent()+int(x.ranks[0]+x.ranks[1]+x.ranks[2])+int(g.expansion.x.perks[0]+g.expansion.x.perks[1]+g.expansion.x.perks[2])
func cooldown():return (40 if l.state.personal>=2 else 65)-4*x.ranks[0]
func wage():return 1.0+.04*x.ranks[2]
func effort():return maxf(.42,1.0-.055*x.ranks[1]-.1*int(x.charm==2)-.08*int(x.shirt==2))
func scare():return (.6 if g.expansion.x.get("verdict4",-1)==0 and is_instance_valid(g.time_button) and g.time_button.is_night else 1.0)*(1-.08*g.expansion.x.perks[1])*(.5 if g.expansion.x.ending==1 else 1.0)*(.72+.28*x.hard)*(.8 if x.charm==1 else 1.0)*(1.18 if x.electric>0 else 1.0)
func pace():
	var slow:bool=is_instance_valid(view) and view.flood()
	return ((.94 if g.expansion.x.gear==2 else (.85 if g.expansion.x.gear==1 else .77)) if slow and x.charm!=2 else 1.0)*(1.17 if x.ride>0 and g.world.kind in D.ROUTE else 1.0)
func difficulty(root):
	var b=g.button(root,"",select_difficulty)
	b.name="Difficulty"
	g.place(b,Rect2(925,98,384,55))
	show_difficulty(b)
func show_difficulty(b):
	b.text=t("Hirap   ·   ","Difficulty   ·   ")+[t("Banayad","Story"),t("Karaniwan","Normal"),t("Bangungot","Nightmare")][x.hard]
func select_difficulty():
	x.hard=(x.hard+1)%3
	show_difficulty(g.ui.get_node("Difficulty"))
func award(id):
	if id in x.badges:return
	x.badges.append(id)
	l.toast(t("Nakamit   ·   ","Achievement   ·   ")+l.pair(AWARDS[id],0))
func shortcut(k):
	if not live() or l.match_game.active:return false
	if is_instance_valid(g.modal):
		if g.modal.name=="Life" and k==KEY_V:g.close_modal();return true
		return false
	match k:
		KEY_V:menu()
		KEY_C:ability()
		KEY_H:casebook()
		_:return false
	return true
func ability():
	if x.ranks[0]==0:l.toast(t("Kunin ang unang talento sa V.","Learn your first talent in V."));return
	if x.cool>0:l.toast("%ds"%ceili(x.cool));return
	var power=x.ranks[0]
	match g.player_role:
		"Raketero":x.goods[4]+=1
		"Albularyo":l.fright(-45);next_event+=45
		"Drayber":l.tiredness(35);l.state.boost=50.0
		"Maya":l.tiredness(55);l.fright(-25)
		"Nico":l.state.battery=mini(6,l.state.battery+2)
	x.cool=100-10*power
	l.toast(l.pair(TREE[g.player_role],0))
	l.save()
const TREE={
	"Raketero":["Gawang anting-anting","Make an amulet","Gumawa ng panangga sa takot.","Craft a charm against fear.","Pagkukumpuni","Repair","Pakikipagtawaran","Bargaining"],
	"Albularyo":["Basbas","Blessing","Bawas 45 takot at ipagpaliban ang ligalig.","Lose 45 fear and delay hauntings.","Pagtitimpi","Fortitude","Hilot","Healing"],
	"Drayber":["Segunda","Second gear","Bilis sa 50 s at dagdag 35 lakas.","Speed for 50 s and 35 energy.","Tiyaga","Endurance","Pasahero","Passengers"],
	"Maya":["Lunas","Treatment","Dagdag 55 lakas at bawas 25 takot.","Gain 55 energy and lose 25 fear.","Pangangalaga","Care","Serbisyo","Service"],
	"Nico":["Power bank","Power bank","Magdagdag ng dalawang karga.","Restore two charges.","Takbuhan","Parkour","Diskarte sa net","Freelancing"]}
const AWARDS={"rent":["May matutuluyan","A roof overhead"],"craft":["Sariling gawa","Made by hand"],"friend":["Kapitbahay","Good neighbor"],"car":["May sariling gulong","My own wheels"],"win":["Bida sa court","Court star"],"bell":["Huling tunog","Last bell"],"movie":["Unang hanay","Front row"],"spirits":["Anim na paalam","Six farewells"],"new":["Balik sa simula","Second chances"],"master":["Dalubhasa","Mastery"]}
const MENU=[["Buhay","Overview"],["Mga talento","Talents"],["Pananamit","Wardrobe"],["Tahanan","Home"],["Puhunan","Supplies"],["Kabuhayan","Livelihood"],["Mga kuwento","Stories"],["Mga parangal","Achievements"],["Mga setting","Settings"]]
func label(s,y,h=50,size=18,color=null):
	l.label(s,0,y,796,h,size,color if color!=null else g.PAPER)
func button(s,y,cb,col=0,off=false,primary=false):
	return l.btn(s,col*403,y,390,cb,primary,off,46)
func menu(i=0):
	if not live():return
	if is_instance_valid(l.note):l.note.hide()
	page=i
	g.close_modal()
	g.quest_drawer.hide()
	g.modal=Control.new()
	g.modal.name="Life"
	g.ui.add_child(g.modal)
	var shade=ColorRect.new()
	g.Silay.veil(shade)
	shade.size=Vector2(1376,768)
	g.modal.add_child(shade)
	var root=Control.new()
	g.panel(g.modal,Rect2(120,56,1136,656)).add_child(root)
	g.Silay.attach(root,"folder")
	g.kit.caption(root,"SOUL-DO",Rect2(10,3,218,50),29,g.GOLD)
	g.kit.caption(root,t("San Isidro   /   Araw ","San Isidro   /   Day ")+str(l.state.day),Rect2(11,54,212,34),16,g.MINT)
	for j in MENU.size():
		var tab=g.kit.button(root,l.pair(MENU[j],0),Rect2(9,99+j*50,208,42),menu.bind(j),i==j,16)
		g.Silay.glyph(tab,["person","star","home","case","gear","coin","lamp","heart","book"][j%9],i==j)
	g.kit.button(root,t("Isara","Close")+"   [V]",Rect2(9,561,208,45),g.close_modal)
	g.menu_rule(root,Rect2(240,8,1,600),Color("#385459"))
	l.panel=Control.new()
	root.add_child(l.panel)
	g.place(l.panel,Rect2(268,0,808,616))
	l.label(l.pair(MENU[i],0),0,0,453,55,27,g.GOLD)
	l.label("Lv %d     ·     %d XP     ·     ₱%d"%[l.level(),l.state.xp,g.coins],475,2,326,48,18,g.MINT)
	l.rule(60)
	[overview,talents,wardrobe,home,supplies,living,stories,awards,settings][i].call()
func overview():
	label(g.player_name+"   /   "+g.tr(g.player_role),78,48,24,g.MINT)
	label(goal() if l.state.q>=11 else g.tr(g.mission.objective()),135,96)
	label(t("Panahon","Weather")+"    ·    "+view.forecast()+"      /      "+(t("Pista ngayon","Fiesta today") if festival() else t("Pista tuwing ika-7 araw","Fiesta every seventh day")),239,50,18,g.GOLD)
	button(t("Kaso at mga tala   [H]","Cases and clues   [H]"),310,casebook,0,false,true)
	button(t("Mapa at biyahe","Map and travel"),310,l.open.bind("routes"),1)
	button(t("Mga kakilala","Contacts"),373,l.contacts)
	button(t("Mga gawain","Jobs"),373,l.open.bind("work"),1)
	button(t("Bag at kagamitan","Pack and gear"),436,l.open.bind("tools"))
	button(t("Kuwento ng karakter","Character story"),436,menu.bind(6),1)
	label(t("R  Kuwaderno     F  Kakayahan     C  Talento     V  Buhay","R  Journal     F  Ability     C  Talent     V  Life"),523,54,17,g.MUTED)
func talents():
	var data=TREE[g.player_role]
	var pts=l.level()-1-l.state.skills.size()-spent()
	label(g.tr(g.player_role)+"    /    "+t("Puntos ","Points ")+str(pts),75,51,21,g.MINT)
	for j in 3:
		var y=143+j*124
		var rank=x.ranks[j]
		l.label(l.pair(data,[0,4,6][j])+"    %d / 4"%rank,0,y,380,36,19,g.GOLD)
		for k in 4:g.menu_rule(l.panel,Rect2(392+k*35,y+15,30,6),g.MINT if rank>k else Color("344b63"))
		l.rule(y+108)
		l.label([l.pair(data,2)+"  [C]",t("Mas kaunting lakas ang gamit sa pagtakbo at trabaho.","Use less energy running and working."),t("Dagdag 4% bawat ranggo sa kita.","Add 4% to wages per rank.")][j],0,y+37,535,66,17)
		l.btn(t("Kunin","Learn")+"   ·   1",555,y+22,220,learn.bind(j),false,rank>=4 or pts<1 or (j>0 and x.ranks[j-1]<1))
	label(t("Unahin ang unang talento. Bawat ranggo ay nagpapabilis sa muling paggamit ng F at C.","Start from the top. First talent ranks shorten F and C cooldowns."),518,84,16,g.MUTED)
func learn(j):
	if l.level()-1<=spent()+l.state.skills.size() or x.ranks[j]>=4 or (j>0 and x.ranks[j-1]<1):return
	x.ranks[j]+=1
	if x.ranks[0]+x.ranks[1]+x.ranks[2]==12:award("master")
	commit()
func commit():
	if page==3 and is_instance_valid(view):view.decorate()
	l.save()
	menu(page)

func bag_color():
	return Color(["7e4934","315875","55643b","63406b"][x.bag_tint])
func skin_color(c):
	if not x.skin:return c
	var tone=Color(["edab66","ffdbad","dc9862","a96143","774431"][x.skin])
	return tone.darkened(clampf((.94-c.v)*1.3,0,.64)).lightened(maxf(0,c.v-.94))
# Preserve the leather swatches while recolouring shirts and the exposed limbs.
const LEATHER = [0x293e39ff,0x576d5cff,0x819580ff,0x425646ff,0x405447ff,
	0x393644ff,0x66616bff,0x95909aff,0x585260ff,0x797480ff,0x4a4554ff]

func dress(base):
	var stride_sheet:bool=g.HumanWalk.has_stride(base)
	var bag:int=x.bag_tint if stride_sheet else 0
	var shoes=g.expansion.x.shoes
	var look=g.vigil.estate.town.d
	var sig=str([base.get_instance_id(),bag,x.skin,x.hair,x.shirt,x.charm,shoes,look.style,look.hat,look.haircut])
	if sig==last_look:return outfit
	if bag+x.skin+x.hair+x.shirt+x.charm+shoes+look.hat+look.style+look.haircut==0:return base
	var img=base.get_image()
	if img.is_compressed():img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var shirt=[Color.WHITE,Color("baddec"),Color("da633f"),Color("6bc5aa"),Color("ffc75d"),Color("bb9be5"),Color("e287aa"),Color("778e47"),Color("32829a")][x.shirt]
	var hair=[Color.BLACK,Color("603e39"),Color("172434"),Color("542e25"),Color("31253b"),Color("794332"),Color("48334a"),Color("9d6342")][x.hair]
	var pack_color=bag_color()
	for frame in g.HumanWalk.rows(base)*4:
		var direction=(frame >> 2)%4
		var o=Vector2i((frame%4)*64,(int(frame/4.0))*64)
		var top=63
		var bottom=0
		for y in 64:
			for i in range(9,55):
				if img.get_pixelv(o+Vector2i(i,y)).a>.6:
					top=mini(y,top)
					bottom=maxi(y,bottom)
					break
		var tall=bottom-top
		if tall<10:continue
		for y in range(top,bottom):
			var row=(y-top)/float(tall)
			for i in range(11,53):
				var at=o+Vector2i(i,y)
				var c=img.get_pixelv(at)
				if c.a<.65:continue
				if stride_sheet and y>=24 and c.to_rgba32() in LEATHER:
					if bag:img.set_pixelv(at,pack_color.lerp(Color.WHITE,c.v-.52) if c.v>.52 else pack_color.darkened(.52-c.v))
					continue
				if stride_sheet and x.skin and row>.72 and row<.92 and c.to_rgba32() in [0xf3bb83ff,0xd78e5eff]:
					img.set_pixelv(at,skin_color(c))
				elif x.skin and row>.17 and row<.72 and c.r>c.g*1.13 and c.g>c.b*1.12 and c.r>.55 and c.g>.32 and (row<.45 or abs(i-32)>6):
					img.set_pixelv(at,skin_color(c))
				elif shoes>0 and row>.91:
					var tone=Color(["222734","d4dbcd","c34f3e","349390","dc992d"][shoes])
					img.set_pixelv(at,Color("f2eace") if row>.969 else tone.darkened(.55-c.v*.5))
				elif x.shirt>=4 and (row>.61 and row<.645):img.set_pixelv(at,Color("fcead1"))
				elif x.hair and row<.36 and c.v<.45 and (row<.22 or absi(i-32)>5):
					img.set_pixelv(at,hair.darkened(.35).lerp(hair.lightened(.32),c.v*1.6))
				elif x.shirt and row>.425 and row<.726 and c.v>.18 and not (c.r>c.g*1.21 and c.g>c.b):
					img.set_pixelv(at,shirt.darkened(1-clampf(c.v*1.35,.2,.94)))
				if look.style>0 and row>.46 and row<.695 and c.v>.2 and abs(i-32)<8 and c.a>.8:
					var cloth=Color(["ffffff","a34547","284f77","db8c38"][look.style])
					if (look.style==1 and y%4==0) or (look.style==2 and abs(i-32)==5) or (look.style==3 and row>.61 and row<.66):cloth=Color("e5d6ab")
					img.set_pixelv(at,cloth.darkened(.55*(1.-c.v)))
		var side=1 if direction==1 else -1
		if x.hair>0:
			for j in 8:
				var px=32+side*(6+j)
				var py=top+int(tall*.16)+(int(j*j/7.0) if x.hair==1 else -int(j/3.0))
				if x.hair==4:
					px=28+j
					py=top-4+int(abs(j-4)*.65)
				if x.hair==5:
					px=22+j*3
					py=top-1+int(abs(j-4)*.8)+(j%2)*2
				if x.hair==6:
					px=22+j*3
					py=top+int(tall*.18)+j%3
				if x.hair==7:
					px=32+side*(11+j%2)
					py=top+int(tall*.19)+j*2
				if x.hair==3:py=top+3+abs(j-4)
				img.fill_rect(Rect2i(o.x+px-1,o.y+maxi(0,py),3,5 if x.hair!=3 else 2),hair.darkened(.38))
				img.set_pixelv(o+Vector2i(px,maxi(py+1,0)),hair.lightened(.2))
		var brow=top+int(tall*.18)
		var ink=Color("211a29")
		if look.haircut==1:
			for x0 in range(-7,8):img.fill_rect(Rect2i(o.x+32+x0,o.y+brow-3+floori(abs(x0+2)/4.),1,3),ink)
		elif look.haircut==2:
			for j in 6:
				img.fill_rect(Rect2i(o.x+23+3*j,o.y+brow-4+j%2,4,5),ink)
				img.fill_rect(Rect2i(o.x+24+3*j,o.y+brow-4+j%2,2,1),Color("724838"))
		elif look.haircut==3:
			for sign_x in [-1,1]:
				for j in 5:img.fill_rect(Rect2i(o.x+30+sign_x*(9+j%2),o.y+brow+1+3*j,4,4),ink if j<4 else Color("ce4943"))
		if look.hat==1:img.fill_rect(Rect2i(o.x+23,o.y+brow-2,18,3),Color("b64134"))
		if look.hat==2 and direction==0:
			for off in [26,33]:
				img.fill_rect(Rect2i(o.x+off,o.y+brow+3,6,4),ink)
				img.fill_rect(Rect2i(o.x+off+1,o.y+brow+3,3,1),Color("98dada"))
			img.set_pixelv(o+Vector2i(32,brow+4),ink)
		if look.hat==3:
			img.fill_rect(Rect2i(o.x+25,o.y+maxi(0,top-1),14,brow-top+1),Color("305552"))
			img.fill_rect(Rect2i(o.x+22,o.y+brow-2,20,4),Color("478680"))
		if x.charm==3:
			img.fill_rect(Rect2i(o.x+24,o.y+top+int(tall*.42),16,4),Color("a33536"))
			img.fill_rect(Rect2i(o.x+27,o.y+top+int(tall*.43),3,8),Color("eb9258"))
		elif x.charm==4:
			img.fill_rect(Rect2i(o.x+22,o.y+top,20,5),Color("246782"))
			img.fill_rect(Rect2i(o.x+20,o.y+top+4,24,2),Color("57c5bf"))
		elif x.charm:
			img.fill_rect(Rect2i(o.x+30,o.y+top+int(tall*.49),4,5),Color("#222031"))
			img.fill_rect(Rect2i(o.x+31,o.y+top+int(tall*.49),2,3),Color("#ffcb64") if x.charm==1 else Color("#9ee5fe"))
	last_look=sig
	outfit=ImageTexture.create_from_image(img)
	return outfit
func wardrobe():
	var pic=TextureRect.new()
	var sub=AtlasTexture.new()
	sub.atlas=dress(g.player_sheet(g.player_role))
	sub.region=Rect2(64,0,64,64)
	pic.texture=sub
	pic.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	g.place(pic,Rect2(0,100,255,255))
	l.panel.add_child(pic)
	var fields=[["hair",t("Buhok","Hair"),[t("Orihinal","Original"),t("Nakatali","Ponytail"),t("Patulis","Spikes"),t("May ipit","Hair clip"),t("Pusod","Bun"),t("Kulot","Curls"),"Bangs",t("Tirintas","Braid")]],["shirt",t("Damit","Outfit"),[t("Orihinal","Original"),"Denim",t("Sando","Jersey"),"Mint",t("Ginto","Gold"),"Ube","Rosal","Olive","Laguna"]],["charm",t("Aksesorya","Accessory"),[t("Wala","None"),t("Agimat","Amulet"),t("Bota","Boots"),t("Panyo","Scarf"),t("Sumbrero","Cap")]]]
	fields.append(["shoes",t("Sapatos","Shoes"),[t("Orihinal","Original"),t("Puti","White"),t("Pula","Red"),"Teal",t("Dilaw","Yellow")]])
	for i in fields.size():
		var f=fields[i]
		var y=71+i*88
		l.label(f[1],288,y,425,37,18,g.MINT)
		l.btn(f[2][g.expansion.x.shoes if i==3 else x[f[0]]],288,y+34,438,cycle.bind(f[0],f[2].size()))
	label(t("Pindutin ang bawat puwesto para magpalit. Ang agimat ay bawas takot. Ang bota ay panlaban sa baha. Mas matagal kang makatatakbo sa sando.","Cycle each slot. The amulet reduces fear. Boots let you cross floods at normal speed. The jersey saves energy."),441,104,18)
	label(t("Pareho ang galaw sa lahat ng direksiyon.","Your look carries across all four directions."),550,42,16,g.MUTED)
func cycle(key,n):
	if key=="shoes":g.expansion.x.shoes=(g.expansion.x.shoes+1)%n
	else:x[key]=(x[key]+1)%n
	if key!="paint" and is_instance_valid(g.avatar):g.avatar.texture=dress(g.player_sheet(g.player_role))
	commit()
func at_home():return g.world.kind==g.origin().room
func home():
	label(g.tr(g.origin().home)+"   /   "+t("Buwan ","Month ")+str(1+int((l.state.day-1)/30)),70,50,20,g.MINT)
	label(t("May bagong singil tuwing 30 araw. Magbayad at mag-ayos sa bahay.","New charges every 30 days. Pay bills and furnish your own home."),123,64,17)
	button(t("Tubig","Water")+"    ₱%d"%x.water,200,bill.bind("water"),0,not at_home() or x.water==0 or g.coins<x.water)
	button(t("Kuryente","Power")+"    ₱%d"%x.electric,200,bill.bind("electric"),1,not at_home() or x.electric==0 or g.coins<x.electric)
	button(t("Tulog at renta","Sleep and rent"),258,l.open.bind("day"),0,false,true)
	button(t("Baguhin ang alpombra","Change rug color"),258,cycle.bind("paint",3),1,not at_home())
	label(t("Muwebles    /    Pindutin ulit para itago o ilabas.","Furniture    /    Select again to store or display."),344,57,17,g.GOLD)
	for j in 4:
		var tag=[t("Alpombra","Rug"),t("Halamang paso","Plant"),t("Lampara","Lamp"),t("Istante","Bookcase")][j]
		var status=("✓" if str(j) in x.living else t("Ilabas","Place")) if str(j) in x.gear else "₱%d"%(120+j*65)
		button(tag+"    ·    "+status,418+int(j/2.0)*60,furniture.bind(j),j%2,not at_home())
	button(t("Ayusin ang puwesto","Move furniture"),540,g.city.daily.organize,0,not at_home())
	button(t("Mga tirahan","Housing"),540,g.city.daily.housing,1)
func spend(amount):
	if g.coins<amount:l.toast(t("Kulang ang barya.","Not enough money."));return false
	g.coins-=amount
	return true
func bill(key):
	if at_home() and spend(x[key]):x[key]=0;commit()
func furniture(j):
	if not at_home():return
	var id=str(j)
	if id not in x.gear:
		if not spend(120+j*65):return
		x.gear.append(id)
	if id in x.living:x.living.erase(id)
	else:x.living.append(id)
	commit()
const GOODS=[["Bigas","Rice"],["Itlog","Egg"],["Asin","Salt"],["Sinulid","Thread"],["Panangga","Ward"],["Silog","Egg rice"],["Sabaw","Broth"],["Mitsa","Wick"]]
func supplies():
	label(t("Mga sangkap at baon    /    Mamili sa tindahan o sa palengke.","Ingredients and supplies    /    Buy in shops or the market."),69,62,17,g.MINT)
	for i in 8:
		var y=134+53*i+(13 if i>=4 else 0)
		if i==4:l.rule(y-13)
		l.tile_icon(["grain","egg","salt","thread","ward","silog","broth","wick"][i],0,y,40,x.goods[i]>0)
		var cost=[14,10,7,12,0,0,0,0][i]
		l.label(l.pair(GOODS[i],0)+"    ×%d"%x.goods[i],55,y,181,43,17)
		if i<4:
			l.btn(t("Bili","Buy")+"   ₱%d"%cost,246,y,238,ingredient.bind(i,cost),false,not l.trading() or g.coins<cost)
			l.btn(t("Benta","Sell")+"   ₱%d"%(cost/2),496,y,274,sell.bind(i,cost/2),false,not l.trading() or x.goods[i]==0)
		else:
			var a=RECIPES[i-4]
			l.btn(l.pair(GOODS[a[0]],0)+" + "+l.pair(GOODS[a[1]],0),246,y,238,craft.bind(i),false,x.goods[a[0]]==0 or x.goods[a[1]]==0 or ((i in [5,6]) and not at_home()))
			l.btn([t("−50 takot","−50 fear"),t("+95 lakas","+95 energy"),t("+60 lakas, −20 takot","+60 energy, −20 fear"),t("+2 karga","+2 charges")][i-4],496,y,274,use.bind(i),true,x.goods[i]==0)
	label(t("Lutuin ang silog at sabaw sa bahay.","Cook meals at home."),564,40,16,g.MUTED)
const RECIPES=[[2,3],[0,1],[1,2],[0,3]]
func ingredient(i,cost):
	if l.trading() and spend(cost):x.goods[i]+=1;commit()
func sell(i,cost):
	if l.trading() and x.goods[i]>0:x.goods[i]-=1;g.coins+=cost;commit()
func craft(i):
	var recipe=RECIPES[i-4]
	if i in [5,6] and not at_home():return
	for j in recipe:
		if x.goods[j]<1:return
	for j in recipe:x.goods[j]-=1
	x.goods[i]+=1
	award("craft")
	commit()
func use(i):
	if x.goods[i]<=0:return
	x.goods[i]-=1
	l.tiredness([0,95,60,0][i-4])
	l.fright([-50,0,-20,0][i-4])
	if i==7:l.state.battery=mini(6,l.state.battery+2)
	commit()
func festival():return l.state.day%7==0
func living():
	var atm=g.world.kind in ["bayan","avenida","central","palengke","hub","terminal"]
	label(t("ATM   /   Kanto, bayan, palengke, terminal at sentro","ATM   /   Corner, town, market, terminal and downtown"),70,48,18,g.GOLD)
	label(t("Ipon sa bangko","Savings")+"    ₱%d"%x.bank,117,54,22,g.MINT)
	for j in 2:
		var amt=[100,500][j]
		button(t("Ipasok","Deposit")+"   ₱%d"%amt,184+j*54,transfer.bind(amt),0,not atm or g.coins<amt)
		button(t("Kunin","Withdraw")+"   ₱%d"%amt,184+j*54,transfer.bind(-amt),1,not atm or x.bank<amt)
	label(t("Sariling sasakyan   /   Libreng biyahe at dagdag bilis sa daan","Own a vehicle   /   Free rides and faster road travel"),300,60,17,g.GOLD)
	button(t("Tricycle    ₱2,800","Tricycle    ₱2,800") if x.ride==0 else t("Garahe   [K]","Garage   [K]"),369,buyride,0,x.ride==0 and g.world.kind!="terminal")
	button(t("Arawang raket","Daily jobs"),369,l.open.bind("work"),1)
	button(t("Mag-ayos ng pelikula   /   ₱470","Edit film   /   ₱470"),446,start_job.bind(4),0,not extra_job_ready(4))
	button(t("Bantay-pista   /   ₱650","Fiesta marshal   /   ₱650"),446,start_job.bind(5),1,not extra_job_ready(5))
	label(t("Kailangan ng 20 lakas sa sinehan o pista. Sa terminal ang bilihan ng tricycle.","Film and fiesta jobs need 20 energy. Buy a tricycle at the terminal."),514,78,16,g.GOLD if l.state.energy<EXTRA_ENERGY else g.MUTED)
func transfer(n):
	if g.coins<n or x.bank < -n:return
	x.bank+=n
	g.coins-=n
	commit()
func buyride():
	if x.ride>0:g.city.road.garage()
	elif g.world.kind=="terminal" and spend(2800):
		x.ride=1
		if "1" not in g.city.s.vehicles:g.city.s.vehicles.append("1")
		award("car")
		commit()
func visit(person):
	if person in x.visits or l.state.friends.get(person,0)<4:return
	x.visits.append(person)
	l.earn(20,2,person)
	g.kit.inventory.add_pickup("meal")
	award("friend")
	l.save()
	var box=g.mission.card(person,695,"v60_friend")
	g.text(box,line("friend"),21)
	g.text(box,t("Kanin at ulam   +1","Rice meal   +1"),18,g.MINT)
	if person in l.neighbors.LIST and l.neighbors.present(person):g.button(box,t("May maitutulong ba ako?","Can I help?"),l.neighbors.details.bind(person,0,true),true)
	g.button(box,t("Salamat","Thank you"),g.close_modal)

const PATH=["505","old","hospital","church","wing_old","wing_old","wing_old","cinema","bank","cinema"]
const MEMORY={"Raketero":["wing_terminal","wing_tower","505"],"Nico":["wing_net","wing_cinema","505"],"Maya":["wing_hospital","wing_police","church"],"Drayber":["wing_terminal","wing_hospital","wing_bank"],"Albularyo":["wing_church","wing_cemetery","bank"]}
func target():
	if l.state.q<11 or x.q3>=PATH.size():return ""
	return PATH[x.q3]
func goal():
	if g.expansion.unlocked():return g.expansion.objective()
	if g.city.cases.active():return g.city.cases.objective()
	var id=target()
	if id=="":return t("Tapos na. Tingnan ang Mga kuwento [V].","Complete. Open Stories [V].")
	var more=t("Gabi","Night") if x.q3<=6 else t("Anumang oras","Any hour")
	return ("003" if x.q3<7 else "004")+"   /   "+g.district.label(id)+"   ·   "+more+"   [H]"
func route():
	if g.city.cases.active():return g.city.cases.route()
	var k=target()
	if k=="":return Vector2.INF
	var here=g.world.kind
	if here==k:return Vector2(344,138)
	# The campus gate enters 1F. Take one flight at a time, then room 505.
	if D.hall(here) and D.school_room(k):
		var floor_now=int(here.right(1))
		var wanted=int(k.left(1))
		var door=k if wanted==floor_now else "floor"+str(floor_now+signi(wanted-floor_now))
		return g.world.exits.get(door,Vector2.INF)
	if k.begins_with("wing_") and k.substr(5)==here:return Vector2(344,138)
	if here not in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
	var parent=D.district(k)
	if here==parent:return g.world.exits.get("gate" if k=="505" else k.trim_prefix("wing_"),Vector2.INF)
	return Vector2(651 if D.ROUTE.find(here)<D.ROUTE.find(parent) else 36,203)
func tracker():
	if x.q3>=10:g.city.cases.tracker();return
	var n=x.q3
	var h=g.quest_drawer.find_child("QuestHeading",true,false)
	if h:h.text=t("Ang Huling Bell ng Paaralan","The Last School Bell") if n<7 else t("Ang Unang Hanay","Front Row")
	g.quest_status.text=("%d / 7"%n) if n<7 else ("%d / 3"%(n-7))
	if not g.quest_drawer.visible:g.quest_toggle.text=("003" if n<7 else "004")+"   [Q]"
	g.objective_label.text=goal()+"\n"+clue()
func clue():
	if x.q3>=10:return t("May isa pang gabi kung gusto mong bumalik sa simula.","Another night awaits in New Game Plus.")
	return l.pair([
	["Sa campus, umakyat sa silid 505 ng Radyo Isidro.","Visit Radio Isidro, room 505 on the campus."],
	["Suriin ang putol na lubid sa lumang paaralan.","Check the cut rope in the old school."],
	["Hanapin ang saksi sa ospital.","Find the witness in the hospital."],
	["Alamin ang hudyat sa simbahan.","Learn the signal at church."],
	["Buksan ang tore sa lumang paaralan gamit ang H. Sino ang may sala?","Press H inside the old school to visit the tower. Who is responsible?"],
	["Magtago sa aparador at abutin ang pintuan.","Hide in the cabinet and reach the door."],
	["Ibalik ang pagkakasunod ng hudyat. Piliin ang wakas.","Restore the bell signal. Choose a fate."],
	["Bumalik sa Sine Ligaya para sa huling palabas.","Return to the cinema for one last show."],
	["Dalhin ang pelikula sa silong ng tulay.","Take the reel under the bridge."],
	["Isauli ang rolyo kay Luz.","Return the reel to Luz."]][x.q3],0)
func near(p):
	if g.city.cases.in_range(p):
		g.nearby="trail"
		g.world.place_names.trail=t("Suriin ang bakas","Inspect the trace") if g.city.cases.at_mall() else t("Siyasatin","Inspect")
		g.nearby_resident=null
		return
	var id=g.world.kind
	if p.distance_to(Vector2(344,138))>32:return
	if g.nearby=="inspect":return
	if id==target() or id in D.SITES or id.begins_with("wing_"):
		g.nearby="trail"
		g.nearby_resident=null
		g.world.place_names.trail=t("Siyasatin ang lugar","Investigate here")
func casebook():
	if g.expansion.finished():g.vigil.book.index_page();return
	if x.q3>=10:g.city.cases.page();return
	legacy_casebook()
func legacy_casebook():
	var here=g.world.kind
	var ok=here==target() and (x.q3>=7 or g.time_button.is_night)
	var v=g.mission.card(t("Mga kaso sa San Isidro","Cases of San Isidro"),756)
	g.text(v,goal() if l.state.q>=11 else g.tr(g.mission.objective()),19,g.MINT)
	if l.state.q>=11:g.text(v,clue(),18)
	if ok:g.button(v,t("Sundan ang bakas","Follow the trace"),follow,true)
	if here in D.SITES:g.button(v,g.district.label("wing_"+here),enter.bind("wing_"+here))
	if here.begins_with("wing_"):g.button(v,t("Maghanap ng gamit","Search for supplies"),search)
	if l.state.q>=11 and x.q3>0 and x.q3<=6:g.button(v,t("Mga pahayag ng saksi","Witness accounts"),witnesses)
	for person in x.errands:
		if l.neighbors.mark(person)==1 and person in l.neighbors.LIST and l.neighbors.LIST[person][3]==here:
			g.button(v,t("Pakiusap   ·   ","Favor   ·   ")+person,l.neighbors.details.bind(person,0,false))
			break
	g.button(v,t("Tala ni Elena at Sinta","Elena and Sinta"),l.open.bind("case"))
	g.button(v,t("Bumalik","Back"),g.close_modal)
func enter(key):
	if key!="wing_"+g.world.kind:return
	g.close_modal()
	g.district.arrive(key,Vector2(344,296))
func search():
	var here=g.world.kind
	if not here.begins_with("wing_"):return
	if here not in x.asked:
		var i=D.SITES.keys().find(here.substr(5))%4
		x.goods[i]+=2
		x.asked.append(here)
		l.earn(10,1)
		l.save()
		l.toast(l.pair(GOODS[i],0)+"   +2")
	else:l.toast(t("Nakuha mo na ang mga gamit dito.","You already searched this room."))
	g.close_modal()
func witnesses():
	var v=g.mission.card(t("Mga saksi","Witnesses"),850)
	for i in mini(x.q3,4):g.text(v,line("bell"+str(i)),17,g.MINT if i==3 else g.PAPER)
	g.button(v,t("Bumalik","Back"),casebook,true)
func follow():
	if target()!=g.world.kind or (x.q3<7 and not g.time_button.is_night):return
	match x.q3:
		4:accuse()
		5:begin_chase("boss")
		6:ritual("tower")
		_:
			var cue=["bell0","bell1","bell2","bell3","","","","film","river","homefilm"][x.q3]
			scene(cue,step.bind(x.q3))
func step(n):
	if x.q3!=n:return
	g.close_modal()
	x.q3+=1
	l.earn(35,1)
	if n==9:
		g.city.phone.log_event("Luz","film")
		g.city.s.answered.film=true
		g.coins+=950
		award("movie")
	l.save()
	l.toast(goal())
func accuse():
	var v=g.mission.card(t("Sino ang humila?","Who pulled the bell?"),745,"v60_bell4")
	g.text(v,line("bell4"),21)
	g.text(v,t("Isipin ang lubid at ang tubig. May kapalit ang maling paratang.","Think of the rope and water. A false accusation costs trust."),17,g.MINT)
	g.button(v,"Lolo Ben",verdict.bind(false))
	g.button(v,t("Ang anino sa ilalim","The shadow below"),verdict.bind(true))
	g.button(v,"Maestra Tala",verdict.bind(false))
	g.button(v,t("Mga saksi","Witnesses"),witnesses)
func verdict(right):
	if x.q3!=4:return
	if not right:
		l.earn(0,-2)
		failure("accuse")
	else:
		x.secret=true
		step(4)
		begin_chase("boss")
func endings():
	var v=g.mission.card(t("Huling tunog","Last chime"),755)
	g.text(v,t("Nalaya na si Tala. Ano ang gagawin mo sa kampana?","Tala is free. What will you do with the bell?"),20)
	g.button(v,t("Ialay kay Tala","Dedicate it to Tala"),finish.bind("mercy"),true)
	g.button(v,t("Gawing hudyat ng baha","Turn it into a flood alarm"),finish.bind("alarm"))
	g.button(v,t("Ilibing ang kampana","Bury the bell"),finish.bind("veil"))
func finish(id):
	if x.q3!=6:return
	x.final=id
	g.coins+=1200
	l.earn(75,3 if id!="veil" else -1)
	award("bell")
	step(6)
	scene(id,casebook)
func scene(id,after):
	var v=g.mission.card(t("San Isidro   /   Alaala","San Isidro   /   Memory"),850,"v60_"+id)
	g.modal.name="Cinematic"
	var stage=Trial.new()
	stage.cinema(self,id)
	v.add_child(stage)
	var caption=g.text(v,line(id),20)
	caption.custom_minimum_size=Vector2(745,108)
	caption.visible_ratio=0
	caption.create_tween().tween_property(caption,"visible_ratio",1.0,2.1)
	g.button(v,t("Ituloy","Continue"),after,true).grab_focus()
func stories():
	var n=x.mem 
	var id=g.player_role
	label(g.tr(id)+"    /    "+t("Ang iniwan ko","What I left behind"),72,48,22,g.MINT)
	label(line(id),125,115,18)
	var place=MEMORY[id][mini(2,n)]
	label(t("Pagbalik","Homecoming")+"    %d / 3    ·    "%n+(g.district.label(place) if n<3 else t("Tapos","Complete")),251,47,18,g.GOLD)
	button(t("Balikan ang alaala","Replay memory"),311,scene.bind(id,menu.bind(6)))
	button(t("Kunin ang bakas","Collect memory"),311,memory,1,n>=3 or place!=g.world.kind)
	label(goal() if l.state.q>=11 else g.tr(g.mission.objective()),385,72,17,g.MINT)
	button(t("Siyasatin   [H]","Investigate   [H]"),463,casebook)
	button(t("Balikan ang wakas","Replay ending"),463,scene.bind(x.final,menu.bind(6)),1,x.final=="")
	button("New Game +" if g.vigil.estate.plus_ready() else "New Game +    /    100",536,plus,0,not g.vigil.estate.plus_ready(),true)
	button(t("Tala ng mga kaso","Case files"),536,l.open.bind("case"),1)
func memory():
	if x.mem>=3 or g.world.kind!=MEMORY[g.player_role][x.mem]:return
	x.mem+=1
	l.earn(30,2)
	if x.mem==3:g.coins+=650
	commit()
	if x.mem==3:scene(g.player_role,menu.bind(6))
func plus():
	if not g.vigil.estate.plus_ready():return
	var v=g.mission.card("New Game +",730)
	g.text(v,t("Pumili ng ibang slot. Mananatili ang antas, talento, kagamitan at mga parangal. Babalik ang kuwento sa una.","Choose another slot. Keep levels, skills, gear and achievements. Restart the story."),18)
	for i in range(1,4):
		if i==g.saves.slot:continue
		var label_text=t("Bakante","Empty") if g.saves.read_slot(i).is_empty() else t("May laman","Occupied")
		var b=g.button(v,"%02d     ·     "%i+label_text,g.vigil.confirm_plus.bind(i))
		b.disabled=i==g.saves.slot
	g.button(v,t("Bumalik","Back"),g.close_modal)
func start_plus(slot,replace=false):
	if not g.vigil.estate.plus_ready() or g.saves.slot==slot or (not replace and not g.saves.read_slot(slot).is_empty()):return
	if slot<1 or slot>3:return
	var record=l.state.duplicate(true)
	var old=x.duplicate(true)
	var advanced=g.expansion.x.training_tree.duplicate()
	var perks=g.expansion.x.perks.duplicate()
	var shoes=g.expansion.x.shoes
	if not g.save_progress(true):return
	g.close_modal()
	g.saves.slot=slot
	g.start_intro(true)
	for key in ["xp","skills","gear"]:l.state[key]=record[key]
	for key in ["shirt","charm","hair","ranks","badges","skin","bag_tint","gender"]:x[key]=old[key]
	g.expansion.x.perks=perks
	g.expansion.x.training_tree=advanced
	g.expansion.x.shoes=shoes
	x.run=old.run+1
	x.hard=mini(2,old.hard+1)
	l.state.energy=l.cap()
	award("new")
	g.show_origin_intro()
func awards():
	label("%d / %d"%[x.badges.size(),AWARDS.size()],75,46,22,g.MINT)
	var textlist=[t("Bayaran ang upa","Pay rent"),t("Gumawa ng bagay","Craft an item"),t("Kaibigan","Meet a friend"),t("Bumili ng sasakyan","Buy a vehicle"),t("Manalo sa 5v5","Win at 5v5"),"003","004",t("Anim na kaluluwa","Six spirits"),"New Game +",t("12 ranggo","12 ranks")]
	for i in AWARDS.size():
		var id=AWARDS.keys()[i]
		var col=(i%2)*405
		var y=138+int(i/2.0)*88
		var earned=id in x.badges
		g.menu_rule(l.panel,Rect2(col,y,392,79),Color("173a48" if earned else "14253a"))
		g.menu_rule(l.panel,Rect2(col,y,3,79),g.GOLD if earned else Color("354c63"))
		var stamp=TextureRect.new()
		stamp.texture=g.Silay.stamp("star" if earned else "case")
		stamp.mouse_filter=Control.MOUSE_FILTER_IGNORE
		stamp.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		stamp.modulate=g.GOLD if earned else g.MUTED
		g.place(stamp,Rect2(col+20,y+28,22,22))
		l.panel.add_child(stamp)
		l.label(l.pair(AWARDS[id],0),col+62,y+4,323,36,19,g.GOLD if earned else g.PAPER)
		l.label(textlist[i],col+62,y+38,323,31,15,g.MINT)
func settings():input.settings()

const EXTRA_ENERGY=20
func extra_job_ready(i):
	if l.state.energy<EXTRA_ENERGY or i in x.jobs:return false
	if i==4:return g.world.kind=="cinema"
	return i==5 and g.world.kind=="hub" and festival()
func start_job(i):
	if i<4:
		if not g.expansion.on_shift(i):return
		if g.world.kind!=l.JOBS[i][0] or l.JOBS[i][0] in l.state.jobs or l.state.energy<l.JOBS[i][5]:return
	elif not extra_job_ready(i):return
	pattern("job"+str(i),i)
func ritual(id):
	var i=6 if id=="tower" else l.cases.GHOSTS.keys().find(id)
	pattern(id,i)
func pattern(id,i):
	var work=id.begins_with("job")
	var v=g.mission.card(t("Ayusin ang pagkakasunod","Put them in order") if work else t("Ritwal","Ritual"),790)
	var game=Trial.new()
	trial=game
	v.add_child(game)
	game.sequence(self,id,i)
func begin_chase(id):
	var v=g.mission.card(t("Ang anino sa tore","Shadow in the tower") if id=="boss" else t("May kumakatok","A knock inside"),850,"v60_tell" if id=="wall" else "")
	var game=Trial.new()
	trial=game
	v.add_child(game)
	game.chase(self,id)
	if id=="boss":game.slots=preload("res://scripts/combat_slots.gd").mount(g.modal,false,g,game,"tower")
func resolve(id):
	g.close_modal()
	if id.begins_with("job"):
		var i=int(id.substr(3))
		if i<4:l.job(i)
		elif extra_job_ready(i):
			x.jobs.append(i)
			g.coins+=470 if i==4 else 650
			l.earn(25,2)
			l.tiredness(-EXTRA_ENERGY)
			l.hours(2)
			l.save()
			menu(5)
	elif id=="boss":
		step(5)
		ritual("tower")
	elif id=="tower":endings()
	elif id=="wall":
		l.fright(-25)
		l.earn(20,1)
		l.save()
	else:l.cases.settle(id)
func failure(id):
	g.close_modal()
	x.missteps+=1
	l.fright(12)
	l.save()
	var job=id.begins_with("job")
	var v=g.mission.card(t("Subukan muli","Try again"),690)
	g.text(v,(t("Putol ang lubid. Walang taong nakahila nito. Bawas 2 tiwala.","The rope was cut. Nobody could pull it. You lost 2 trust.") if id=="accuse" else t("Mali ang ayos. Sundan ang hanay mula sa kaliwa.","Wrong order. Follow the strip from the left.") if job else t("Naunahan ka ng anino. Huminga at subukan muli.","The shadow caught up. Take a breath and try again.")),20)
	g.button(v,t("Ulitin","Retry"),retry.bind(id),true)
	g.button(v,t("Mamaya","Later"),g.close_modal)
func retry(id):
	if id=="accuse":accuse()
	elif id.begins_with("job"):start_job(int(id.substr(3)))
	elif id in ["wall","boss"]:begin_chase(id)
	else:ritual(id)
