
extends RefCounted
const D=preload("res://scripts/district_data.gd")
const S=preload("res://scripts/story_data.gd").Step
const H=preload("res://scripts/haunting.gd")
const SCALE=Vector2(6.88,3.84)
# Location, instrument, task, discovery
const STEPS=[
 ["terminal",-1,"Tanggapin ang tiket","Accept the ticket","May tiket na nakapangalan sa iyo sa kahon ng pamasahe. ‘May isa pang kailangang makauwi.’ Sa likod, may dalawang butas at tatak ng Sine Ligaya.  S.","A ticket in the fare box bears your name. ‘One passenger still needs to get home.’ Two holes and a Ligaya Cinema stamp on the back.  S."],
 ["cinema",1,"Kunan ang pelikula","Photograph the film","Sa litrato ng puting telon, biglang may jeep. Iniaabot ng konduktora ang isang sanggol sa nars. Huminto ang orasan sa 21:17. Nasa internet café ang kopya.","A jeep appears on the blank screen in your photo. A conductor hands a baby to a nurse. The clock stopped at 21:17. The internet café has a copy."],
 ["net",-1,"Buksan ang video","Unlock the film","Oras ng huling kuha ang password. Unahin ang oras sa 24-hour clock, saka ang minuto. Nasa litrato ng sinehan ang sagot.","The last frame’s timestamp is the password. Use the hour on a 24-hour clock, then the minutes. Check your cinema photo."],
 ["hospital",0,"Pakinggan ang nars","Listen to the nurse","Sa radyo, boses ng nars. ‘Hindi siya pasyente. Sinamahan niya ang sanggol. Sabi niya, sa presinto ko ipahanap ang kapatid niyang si Elena.’","A nurse speaks on the radio. ‘She wasn’t a patient. She came with the baby. She asked me to look for her sister Elena at the police station.’"],
 ["police",-1,"Suriin ang blotter","Review the log","Labindalawa lang daw ang inilikas. Nasa likod ang pirma ni Dado at ang pangalan ng konduktora, si S. Reyes. May kopya sa simbahan. Kanino iiwan ang blotter?","The report lists only twelve evacuees. Dado signed next to the conductor, S. Reyes. The church has a copy. Who keeps the log?"],
 ["church",-1,"Hanapin ang kampana","Find the bell","Dalawang tunog para sa unang pangkat. Isa para sa sanggol. Tatlo para sa mga batang naiwan sa silong ng paaralan. Sa sementeryo, sundan ang mga tunog mula una hanggang huli.","Two tolls for the first group. One for the baby. Three for the children left in the school basement. Follow their sequence at the cemetery, first to last."],
 ["cemetery",2,"Basahin ang lapida","Read the stone","Sa liwanag, tatlong kampana ang lumitaw. Alalahanin ang pagkakasunod sa tala ng simbahan. Sa tamang bilang, lilitaw ang numero ng gusali.","Three bells emerge in the light. Follow the order in the parish record. The right sequence reveals a building number."],
 ["tower",1,"Kunan ang bintana","Photograph the window","Sa gusali 213, itinuro ng anino ang kahong nakaipit sa bintana. Nandoon ang susi sa lumang paaralan at resibo ng huling pasada. Bayad ang lahat ng sakay. Bakit walang laman ang jeep?","At building 213 a shadow points to a box wedged in the window. Inside are the old school key and the last fare receipt. Every seat was paid for. Why was the jeep empty?"],
 ["old",0,"Hanapin ang pahina","Recover page two","Sa silong, narinig mo ang tatlong batang umiiyak. Tumatakbo ang lumang tape. Nasa likod nito ang ikalawang pahina. Tatlong bata at isang sanggol ang isinakay sa bangka sa ilalim ng tulay. Si S. lang ang naiwan.","Three children cry beneath the floor. An old tape is still running. Page two is folded behind it. Three children and a baby boarded a boat beneath the bridge. Only S. stayed."],
 ["bank",2,"Siyasatin ang jeep","Inspect the jeep","May ukit sa manibela. ‘Ako si Sinta Reyes. Iniharang ko ang jeep sa agos para makaalis ang bangka.’ May apat na pirma sa tala ng bangkero. Nakaligtas ang mga bata. Sa salamin, naghihintay ng sukli ang konduktora.","Scratched into the wheel, ‘I am Sinta Reyes. I held the jeep against the current to shelter the boat.’ Four signatures confirm the children survived. In the mirror the conductor waits for change."],
 ["terminal",-1,"Ibalik ang sukli","Return the change","‘Ako si Sinta. Ako ang naglalagay ng mga sobre. Si Dado ang nagtatago ng kahon. Iniligtas niya ang ikalawang pahina nang ipasunog ito ng dating kapitan. Sa jeep na ito ako namatay. Ako ang huling pasahero.’ Ano ang gagawin mo sa tala?","‘I’m Sinta. I leave the envelopes. Dado keeps the box. He rescued page two when the former captain ordered it burned. I died on this jeep. I’m the last passenger.’ What do you do with the record?"]]
var life
var g
var marker:Node2D
# The player stands on the approach side. Draw the object a little farther
# back, so approaching it never means standing inside furniture or water.
const STANDS = {
 "terminal":Vector2(344,193), "cinema":Vector2(344,154), "net":Vector2(344,154),
 "hospital":Vector2(344,154), "police":Vector2(344,154), "church":Vector2(344,164),
 "cemetery":Vector2(344,164), "tower":Vector2(319,145), "old":Vector2(344,154),
 "bank":Vector2(359,225)
}
var point:Vector2:
 get:return STANDS[STEPS[clampi(st().q,0,STEPS.size()-1)][0]]
var digits:=""
var selected:=""
var history:=-1
func st() -> Dictionary:return life.state
func t(a,b) -> String:return life.t(a,b)
func p(a,i) -> String:return life.pair(a,i)
func reset():
 selected=""
 digits=""
 history=-1
func ready() -> bool:return g.quest_step==S.DONE and not g.mission.teaser_pending and st().q<STEPS.size()
func school_open() -> bool:return st().q>=8
func dest() -> String:return g.ext.target() if st().q>=11 else (STEPS[st().q][0] if ready() else "")
func title(i:int) -> String:return p(STEPS[i],2)
func place(i:int) -> String:return g.district.label(STEPS[i][0])
func elena_result() -> String:
 if g.ending_choice=="gentle":return t("Binanggit mo ang mga pangalan. Aalalayan ka ng pamilya ni Elena.","You read the names. Elena’s family will stand by you.")
 return t("Iniwan mo ang mga patunay. May kopya ng tala ang barangay.","You showed the evidence. A copy remains at the hall.")
func objective() -> String:
 if st().q>=11:return g.ext.goal()
 if not ready():return t("Naitala ang wakas sa Mga Kaso [R].","Your ending is saved under Cases [R].")
 return "002   ·   "+title(st().q)+"   /   "+place(st().q)+"   ·   "+t("Gabi","Night")
func checklist() -> String:
 var out:=objective()
 if ready():
  out+="\n"+t("R para bumiyahe. E sa kumikislap na bakas.","Travel via R. Press E at the glint.")
  for j in range(maxi(0,st().q-2),mini(st().q+3,STEPS.size())):
   out+="\n"+("✓  " if j<st().q else "•  " if j==st().q else "   ")+title(j)
 return out
func setup_map():
 marker=null
 if not ready() or g.world.kind!=dest():return
 marker=Node2D.new()
 marker.z_index=594
 g.world.add_child(marker)
 var spot:=point+Vector2(26,-22)
 if dest()=="terminal":spot=Vector2(370,140)
 elif dest()=="bank":spot=Vector2(388,212)
 var icon=["ticket_stub","school","tape","phone","file","notes","key","school","page","wheel_rim","fare_change"][st().q]
 g.mission.item(marker,icon,spot,1.)
 g.mission.item(marker,"glint",spot-Vector2(0,17),1.)
 g.mission.item(marker,"foot_mark",point)
 refresh()
func refresh():
 if is_instance_valid(marker):marker.visible=ready() and g.time_button.is_night
func near(at:Vector2):
 if not is_instance_valid(marker) or not ready():return
 refresh()
 if marker.visible and at.distance_to(point)<38:
  g.nearby="inspect"
  g.nearby_resident=null
  g.world.place_names.inspect=title(st().q)
func route() -> Vector2:
 if st().q>=11:return g.ext.route()
 if not ready():return Vector2.INF
 var area:String=g.world.kind
 if area==dest():return point
 if area not in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
 var parent:=D.parent(dest())
 if parent==area:return g.world.exits[dest()]
 return Vector2(651 if D.ROUTE.find(area)<D.ROUTE.find(parent) else 36,203)
func reading(i:int) -> String:
 g.mission.sounds.play("wind" if i==0 else "torch",-5)
 if not ready():return t("Walang bakas dito.","No trace here.")
 return objective()+"  ·  "+("E" if STEPS[st().q][1]<0 else p(life.TOOLS[STEPS[st().q][1]],0))
func can_inspect(reach:float) -> bool:
 return ready() and g.world.kind==dest() and g.time_button.is_night and (g.pos*SCALE).distance_to(point)<=reach
func scan(i:int,reach:float) -> bool:
 if not can_inspect(reach) or STEPS[st().q][1]!=i or st().q in st().scans:return false
 st().scans.append(st().q)
 life.fright(8)
 inspect()
 return true
func inspect():
 if not can_inspect(100):return
 var n:int=st().q
 var required:int=STEPS[n][1]
 var box=g.mission.card("002    /    "+place(n),800,"" if required>=0 and n not in st().scans else "v60_proof"+str(n))
 if required>=0 and n not in st().scans:
  g.text(box,t("May bakas sa dilim. Piliin ang kagamitan.","There is a trace here. Choose a tool."),20)
  g.text(box,[t("May bulong sa hangin.","A whisper in the air."),t("May anyo sa salamin.","An image in the glass."),t("May ukit sa dilim.","An engraving in shadow.")][required],19,g.MINT)
  for i in 3:g.button(box,p(life.TOOLS[i],0)+"   ·   "+str(st().battery)+"/6",try_tool.bind(i,n),st().tool==i)
  g.button(box,t("Bumalik","Back"),g.close_modal)
  return
 g.text(box,title(n),21,g.MINT)
 g.text(box,evidence(n),19)
 if n in [2,6]:
  digits=""
  g.button(box,t("Ilagay ang code","Enter code"),puzzle.bind(n),true)
 elif n==4:
  g.button(box,t("Ipagkatiwala kay Dado","Trust Dado"),advance.bind(n,"dado"),true)
  g.button(box,t("Bigyan ng kopya ang mga pamilya","Give the families a copy"),advance.bind(n,"family"))
 elif n==10:
  g.button(box,t("Isapubliko ang tala","Publish the records"),advance.bind(n,"publish"),true)
  g.button(box,t("Iuwi muna si Sinta","Bring Sinta home first"),advance.bind(n,"home"))
 else:g.button(box,t("Itala sa kuwaderno","Record in journal"),advance.bind(n,"read"),true)
 g.button(box,t("Mamaya na","Later"),g.close_modal)

func evidence(n:int) -> String:
 var line:=p(STEPS[n],4)
 if n==3:
  line+="\n\n"+(t("Kilala ng nars ang tinig mo sa pagbasa ng mga pangalan.","The nurse remembers you reading the names.") if g.ending_choice=="gentle" else t("Nasa ospital ang kopya ng ID na ipinakita mo kay Elena.","The hospital has a copy of the ID you showed Elena."))
 if n==8:
  line+="\n"+(t("Si Dado ang nagbukas ng silid para sa iyo.","Dado unlocked the room for you.") if st().choices.get("log")=="dado" else t("Sinamahan ka ng mga magulang sa pagbaba.","The parents came downstairs with you."))
 return line
func try_tool(i,n):
 if st().q!=n or not can_inspect(100):return
 st().tool=i
 if st().battery<=0:
  life.toast(t("Gumamit ng baterya sa bag o matulog sa bahay.","Use a battery from your bag or sleep at home."))
  return
 if i!=STEPS[n][1]:
  life.fright(5)
  life.toast(t("Walang nakuhang bakas. Subukan ang ibang gamit.","No trace. Try a different tool."))
  return
 life.use_tool()

func puzzle(n:int):
 if n!=st().q or not can_inspect(100):return
 var code:String="2117" if n==2 else "213"
 if digits==code:
  advance(n,"solved")
  return
 var box=g.mission.card(title(n),812)
 g.text(box,evidence(n-1),18)
 var failed:=digits.length()==code.length()
 g.text(box,(digits+"  "+t("Subukang muli","Try again")) if failed else digits.rpad(code.length(),"·"),26,g.GOLD)
 if failed:
  digits=""
  life.fright(6)
  g.mission.sounds.play("flicker")
 for row in 2:
  var h=HBoxContainer.new()
  box.add_child(h)
  for j in 5:
   var num:=str(row*5+j)
   var b=g.button(h,num,press.bind(num,n))
   b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 g.button(box,t("Burahin","Reset"),press.bind("",n))
 g.button(box,t("Isara","Close"),g.close_modal)

func press(key,n):
 digits=digits+key if key!="" else ""
 puzzle(n)

func advance(n:int,choice:String):
 if n!=st().q or not can_inspect(100):return
 if STEPS[n][1]>=0 and n not in st().scans:return
 if n in [2,6] and digits!=("2117" if n==2 else "213"):return
 if n==4:
  st().choices.log=choice
  life.earn(0,3,"Dado" if choice=="dado" else t("Pamilya","Families"))
 if n==3:
  if g.ending_choice=="gentle":life.fright(-30)
  else:st().battery=6
 st().clues.append(STEPS[n][0])
 st().q+=1
 history=-1
 if is_instance_valid(marker):marker.queue_free()
 marker=null
 g.district.tracked=""
 g.close_modal()
 life.earn(15,1,place(n))
 if n==10:
  st().ending=choice
  g.coins+=900
  life.earn(100,5,"Sinta")
  g.mission.sounds.play("release")
 else:g.mission.sounds.play("page")
 life.save()
 life.open("case")

func ending() -> String:
 var x:=t("Sa umaga, binasa sa Radyo Isidro ang ikalawang pahina. Bumalik sa mga pamilya ang mga pangalan. Naging saksi ang buong bayan.","At dawn Radio Isidro read page two. The families reclaimed their names. The town bore witness.") if st().ending=="publish" else t("Inihatid mo si Sinta sa lumang hintuan. Sa salamin, magkatabi na sila ni Elena. Sa mga pamilya muna napunta ang tala.","You took Sinta to her old stop. In the mirror, Elena sat beside her. The families received the record first.")
 x+="\n\n"+(t("Binuksan ni Dado ang kahon at tumestigo laban sa dating kapitan.","Dado opened the box and testified against the former captain.") if st().choices.get("log")=="dado" else t("Itinatag ng mga pamilya ang sariling bantay-baha sa tulay.","The families formed their own flood watch at the bridge."))
 x+="\n\n"+(t("Sa bawat pagtawid, maririnig ang magkapatid na nagbibilang. Labing-anim na silang lahat.","At each crossing the sisters count together. All sixteen are safe.") if g.ending_choice=="gentle" else t("Ginawang bantayog ang ID ni Elena at ang tiket ni Sinta. Wala nang pangalang mabubura.","Elena’s ID and Sinta’s ticket became a memorial."))
 return x

func journal():
 var n:int=st().q
 life.label(t("001    Ang Ilaw sa Court","001    The Light on the Court"),0,72,776,34,20,g.MINT)
 life.label(elena_result() if g.quest_step>=S.PHOTO else g.tr(g.mission.objective()),0,110,798,62,16)
 life.btn(t("Ebidensiya ni Elena","Elena’s evidence"),0,182,250,g.mission.notebook)
 life.btn(t("Mga kaluluwa","Spirits")+"   %d/6"%g.cleared_spirits.size(),262,182,248,life.open.bind("ghosts"))
 life.btn(t("Mga lugar","Travel"),524,182,229,life.open.bind("routes"))
 life.rule(239)
 life.label(t("002    Ang Huling Pasahero","002    The Last Passenger")+"     ·     %d / 11"%n,0,248,791,38,20,g.GOLD)
 if g.quest_step!=S.DONE:
  life.label(t("Tapusin ang kaso sa court para mabuksan ang susunod na sobre.","Finish the case at the court to open the next envelope."),0,306,780,80)
  return
 if history>=0:
  life.label(place(history)+"   /   "+title(history),0,291,790,40,17,g.MINT)
  life.label(evidence(history),0,331,798,188,17)
 else:
  if ready():
   life.label(objective(),0,291,790,46,18,g.MINT)
   var hint:String=t("Sa gabi, pumunta sa %s at hanapin ang kumikislap na papel sa loob. Gamitin ang E. Piliin ang Mga Lugar kung malayo. Libre ang paglalakad.","At night go to %s and find the glint inside. Press E. Use Travel for a ride or walk for free.")%g.district.label(D.parent(dest()))
   if n==3:hint=t("Sa video, ‘Ospital’ ang huling sabi ng nars. Hanapin siya sa Distrito Central.","The nurse’s last word on the video is ‘hospital’. Look in Central district.")
   if n==7:hint=t("Gusali 213 sa Distrito Central. Kunan ng larawan ang bintana.","Building 213 in Central district. Photograph the window.")
   if n==8:hint=t("Nasa iyo na ang susi. Bukas na ang lumang paaralan sa kabila ng tulay.","You have the key. The old school across the bridge is open.")
   life.label(hint,0,345,783,127,18)
   life.label(t("Naitalang bakas","Traces recorded")+"   %d    ·    ₱900   /   100 XP"%n,0,468,798,38,16,g.MUTED)
  else:life.label(ending(),0,290,798,235,17)
 if n>0:
  life.btn(t("Mas maaga","Previous"),0,542,225,read_clue.bind(n-1 if history<0 else history-1),false,history==0)
  life.btn(t("Kasunod","Next"),242,542,220,read_clue.bind(history+1),false,history<0 or history>=n-1)
  if n==11 and history==-1:life.btn(t("Mga kaso   [H]","Cases   [H]"),480,542,261,g.ext.casebook,true)
  else:life.btn(t("Kasalukuyan","Current"),480,542,261,read_clue.bind(-1),history==-1)
func read_clue(i):
 history=i
 life.open("case")

const GHOSTS={
 "sari_lane":["Cora","Alas-kuwatro akong naglalako ng pandesal. Noong baha, naipit sa bubong ang parol ko. Akala ng anak ko, nagtampo ako dahil nahulog ang basket. Naiwan ko lang ang ilaw para makita niya ang daan.","I sold bread at four every morning. My lantern caught on a roof in the flood. My son thought I was angry he dropped the basket. I left that light to guide him home.","Isabit ang parol","Hang the lantern","Itago ang basket","Hide the basket","May ilaw na sa eskinita. Umuwi na ang anak ko.","The alley is lit. My son has come home."],
 "road":["Jun","Pinara ko ang huling jeep para sa limang kapitbahay. Puno na. Tumakbo ako sa unahan para ipakitang sira ang tulay. Hanggang ngayon akala nila sumasakay ako.","I flagged the last jeep for five neighbors. It was full. I ran ahead to warn them the bridge had collapsed. They still think I wanted a ride.","Mag-abot ng pamasahe","Offer a fare","Mag-iwan ng babala","Leave a warning","Huminto ang drayber. Ngayon lang niya nakita ang kamay ko.","The driver stopped. At last he saw my hand."],
 "parking":["Tomas","Sa likod ng upuan may baong kanin. Binalikan ko iyon nang tumaas ang tubig. Hindi pa kasi nakakakain ang bunso kong kapatid. Kahit malamig na, hinahati ko pa rin sa dalawa.","A lunch box lay behind the seat. I went back as the water rose. My little sister had not eaten. Even cold, I still split the rice in two.","Paghatian ang baon","Share the lunch","Ibalik ang susi","Return the key","Naalala pa niya ang kalahating itlog. Busog na kaming dalawa.","She remembered the half egg. We have both eaten."],
 "junk_shadow":["Mila","Gumagawa ako ng mga latang may tali para makapag-usap ang mga bata sa magkatabing bahay. Noong huling gabi, tatlong katok ang senyas naming ligtas na. Dalawa lang ang narinig ko.","I made tin-can phones for the children next door. On the last night three taps meant safe. I only heard two.","Putulin ang tali","Cut the string","Kumatok nang minsan","Tap once more","Tatlo. Naririnig ko na ang tawanan sa kabilang bahay.","Three. I can hear laughter next door."],
 "court_side":["Ben","Tagatala ako ng puntos. Sa likod ng scoreboard ko isinulat ang pangalan ng bawat pamilyang sumilong dito. Nabura ng ulan ang huli. Apelyido ng nanay ko. Reyes.","I kept score. Behind the scoreboard I wrote down the families sheltering here. Rain washed away the last name. It was my mother’s. Reyes.","Isulat ang Reyes","Write Reyes","Burahin ang puntos","Erase the score","Nabasa ni Inay ang pangalan niya. Nandito na siya.","Mother read her name. She found me."],
 "store_wisp":["Luningning","May utang akong dalawang kandila kay Nena. Ipinailaw ko sa hagdan ng eskuwela. Nang balikan ko ang tindahan, pangalan ko na ang nasa kandila sa labas.","I owed Nena two candles. I used them on the school stairs. When I returned, my name was on the candles outside her store.","Mag-iwan ng barya","Leave coins","Magsindi ng dalawa","Light two candles","Hindi pala ako sinisingil ni Nena. Inaalaala niya ako.","Nena never wanted payment. She was remembering me."]}
func ghost(key:String):
 if not GHOSTS.has(key) or key in g.cleared_spirits or not is_instance_valid(g.haunting) or not g.haunting.visible:return
 var data=GHOSTS[key]
 var box=g.mission.card(data[0]+"   /   "+g.tr(H.SPIRIT_NAMES[key]),796,"v60_soul_"+key)
 g.text(box,p(data,1),19)
 for i in 2:g.button(box,p(data,3+i*2),respond.bind(key,i))
 g.button(box,t("Bumalik","Back"),g.close_modal)
func respond(key,i):
 if key in g.cleared_spirits:return
 if i!=GHOSTS.keys().find(key)%2:
  life.fright(8)
  g.mission.sounds.play("wind")
  life.toast(t("Makinig ulit sa hinihiling niya.","Listen again to what they need."))
  return
 g.ext.ritual(key)

func settle(key):
 if key in g.cleared_spirits or not is_instance_valid(g.haunting) or not g.haunting.dissipate(key):return
 g.cleared_spirits.append(key)
 selected=key
 life.earn(25,1,GHOSTS[key][0])
 life.fright(-20)
 g.mission.sounds.play("release")
 life.save()
 if g.cleared_spirits.size()==6:g.ext.award("spirits")
 life.open("ghosts")
 g.mission.voice.speak("v60_peace_"+key)
# Field notes on San Isidro, in the order of the cases.
const CHRONICLE={
 "elena":["Elena Reyes","Court ng San Isidro","San Isidro court","Noong malaking baha, naging evacuation center ang court. Doon nagbilang si Elena ng mga batang isasakay sa bangka. Naiwan ang ID niya sa sahig. Hanggang ngayon, may bumibilang pa rin kapag namatay ang ilaw.","The court served as a shelter during the flood. Elena counted the children boarding the rescue boat. Her ID was left on the floor. When the lights go out, someone still counts.","Sa court lang siya nagpapakita. Sundan ang tunog ng bola sa gabi.","She only appears inside the court. Follow the sound of the ball at night."],
 "sinta":["Sinta Reyes","Terminal sa Avenida","Avenida terminal","Nasa tala ng konduktora ang pamasahe ng mga lumikas. May isang upuan sa huling jeep na laging basa. Sabi ng mga drayber, kapatid ni Elena ang dating nakaupo roon.","The conductor's ledger lists the evacuees' fares. One seat on the last jeep is always wet. The drivers say Elena's sister used to sit there.","Kaso 002    /    Pakinggan ang huling pasahero.","Case 002    /    Listen to the last passenger."],
 "tala":["Maestra Tala","Lumang paaralan","Old school","May sariling wika ang kampana ng paaralan. Tinuruan ni Maestra Tala ang mga bata kung kailan titigil, makikinig at aakyat. Putol na ang lubid sa tore pero dinig pa rin ang hudyat.","The school bell had a language of its own. Teacher Tala taught the children when to stop, listen and climb. The rope in the tower is cut, but the signal still sounds.","Kaso 003    /    Itala ang pagitan ng tunog.","Case 003    /    Note the pauses between rings."],
 "white":["White Lady","Liwasan Mall","Liwasan Mall","May puting damit na bumabalik sa patahian kahit ilang ulit nang inuwi. Nang ipakita ni Nina ang manggas, isang babaeng maputla ang sumilip sa salamin. Wala siyang repleksiyon sa kabilang salamin.","A white dress keeps returning to the tailor. When Nina showed the sleeve, a pale woman appeared in one mirror. In the mirror opposite, there was nobody.","005    /    Hanapin ang burda.","005    /    Look for the embroidery."],
 "wing":["Manananggal","Pabrika ng Tela","Textile mill","Noong gabi ng paglikas, ginamit na pananda ang mga retaso. May pakpak na humahampas sa yero tuwing may sinulid na napuputol. Itinuturo ng anino ang daan patungo sa kanal.","Scraps of cloth served as markers during the evacuation. Whenever a thread snaps, wings beat against the tin roof. Their shadow points to the drain.","006    /    Alalahanin ang kulay ng sinulid.","006    /    Remember the color of the thread."],
 "child":["Tiyanak","Daungan ng Isda","Fish port","Sa ilalim ng pantalan nanggagaling ang iyak na naririnig ni Belen. Tuwing tumitigil iyon, may lumulutang na sapin sa tabi ng bangka ng tatay niya. May bakas ng maliliit na daliri sa basang kahoy.","Belen hears crying under the pier. Whenever it stops, a sheet floats beside her father's boat. Tiny fingerprints mark the wet wood.","007    /    Bilangin ang busina.","007    /    Count the horn blasts."],
 "horse":["Tikbalang","Tulay ng Ilog","River bridge","May konduktor na nag-aabang sa tulay kahit wala nang biyahe. Ang mga sumusunod sa kanya ay bumabalik sa pinanggalingan. Tanging mga gulong sa putik ang hindi umiikot sa iisang lugar.","A conductor waits on the bridge after the last ride. People who follow him end up where they started. Only the tire tracks in the mud lead away.","008    /    Sa lupa tumingin.","008    /    Watch the ground."],
 "giant":["Kapre","Mansiyon ng mga Vergara","Vergara mansion","Bago pa tinawag na mansiyon ang bahay, kanlungan iyon ng mga pamilyang inilikas. Sa bawat susi sa lumang singsing, may aninong kasingtaas ng puno na nagbabantay sa isang pinto.","Before the house became a mansion, evacuated families sheltered there. For every key on the old ring, a shadow as tall as a tree guards a door.","009    /    May nakaaalala pa sa kanlungan.","009    /    Someone still remembers the shelter."],
 "shade":["Anino","Lumang paaralan","Old school","Isang sulat ang naiwan sa pagitan ng mga pahina ng talaan. Tuwing bubuklatin iyon, may aninong humahawak sa papel. Hindi ito umaalis hangga’t hindi binabasa ang mga pangalang binura.","A letter lies between the pages of the school register. A shadow holds the paper each time it is opened. It waits for someone to read the erased names.","010    /    Suriin ang mga bilog sa talaan.","010    /    Study the circles in the ledger."]
}
const LOCATIONS=[
 ["Eskinita sa tabi ni Nena","Lane beside Nena's store"],["Kalsada sa kanan ng hall","Road east of the hall"],["Paradahan ng jeep","Jeepney parking area"],
 ["Tabi ng junk shop","Beside the junk shop"],["Labas ng court sa kanto","Outside the court on the corner"],["Loob ng tindahan ni Nena","Inside Nena's store"]]
const SECTIONS=[["Mga unang kaso","First cases"],["Mga taga-kanto","Neighbors"],["Mga nilalang","Apparitions"]]
const KEYS=[["elena","sinta","tala"],["sari_lane","road","parking","junk_shadow","court_side","store_wisp"],["white","wing","child","horse","giant","shade"]]
func select_ghost(key):
 selected=key
 life.open("ghosts")

func paper(x,y,wid,hei,col):
 var item=ColorRect.new()
 item.color=col if col is Color else Color(col)
 item.mouse_filter=Control.MOUSE_FILTER_IGNORE
 life.panel.add_child(item)
 g.place(item,Rect2(x,y,wid,hei))

func collection():
 if selected not in GHOSTS and selected not in CHRONICLE:selected="elena"
 var section=1 if selected in GHOSTS else (0 if selected in KEYS[0] else 2)
 var entries=KEYS[section]
 var row=entries.find(selected)
 for i in 3:
  life.btn(p(SECTIONS[i],0),i*272,80,262,select_ghost.bind(KEYS[i][0]),i==section)
 var ink=Color("#372c25")
 var red=Color("#863c2f")
 var moss=Color("#26564e")
 paper(0,143,804,436,"77533c")
 paper(4,139,796,434,"bc9063")
 paper(8,135,788,431,"e6d3a7")
 paper(285,135,511,431,"f3e4c1")
 for i in 8:
  paper(274+i,136,1,429,Color("#744833",.36*i/8.0))
  paper(282+i,136,2,429,Color("#764536",.35*(8-i)/8.0))
 for i in 5:paper(270,165+i*91,24,4,"93704c")
 paper(735,135,23,58,"944633")
 paper(743,143,7,7,"f7d392")
 life.label("SAN ISIDRO",28,148,212,38,19,red)
 paper(27,192,220,1,"aa835c")
 for i in entries.size():
  var key=entries[i]
  var spirit_title=GHOSTS[key][0] if key in GHOSTS else CHRONICLE[key][0]
  var b=life.btn("%02d    "%(i+1)+spirit_title,23,208+i*50,232,select_ghost.bind(key),selected==key,false,44)
  b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  b.add_theme_font_size_override("font_size",16)
  for state in ["normal","hover","pressed","focus"]:
   var active=key==selected or state!="normal"
   b.add_theme_stylebox_override(state,g.style(Color("#245349") if active else Color("#e6d3a7"),Color.TRANSPARENT,9))
   b.add_theme_color_override("font_"+state+"_color",Color("#fff0c3") if active else ink)
  b.add_theme_color_override("font_color",Color("#fff0c3") if key==selected else ink)
 var optional=section==1
 var data=GHOSTS[selected] if optional else CHRONICLE[selected]
 var site_label=p(LOCATIONS[row],0) if optional else p(data,1)
 var history_text=p(data,1 if optional else 3)
 var footer=p(data,7) if optional else p(data,5)
 if optional and selected not in g.cleared_spirits:
  footer=t("Pagkatapos ng 001, lumapit sa gabi. Manatili roon sandali at pindutin ang E kapag lumitaw ang multo.","After 001, visit at night. Wait nearby and press E when the spirit appears.")
 life.label(t("Napayapa  ","At peace  ")+"%d / 6"%g.cleared_spirits.size(),30,514,213,36,16,moss)
 life.label(t("TALA NG BARANGAY","BARANGAY RECORDS")+"    /    %02d"%(1+row+[0,3,9][section]),316,151,419,29,14,red)
 life.label(data[0],315,188,451,47,29,ink)
 life.label(site_label,317,234,450,32,17,moss)
 paper(317,277,439,2,"c6ab76")
 var body=life.label(history_text,317,292,440,163,18,ink)
 body.vertical_alignment=VERTICAL_ALIGNMENT_TOP
 paper(317,466,439,1,"bba276")
 life.label(footer,317,475,443,81,16,red)
 life.label(t("Mga ligaw na anino","Wandering shadows")+"   %d     ·     "%st().encounters+t("Gamitin ang [T] kapag malapit sa anino.","Use [T] near a shadow."),0,584,794,29,15,g.MINT)
