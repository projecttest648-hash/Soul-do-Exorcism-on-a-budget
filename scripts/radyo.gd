extends RefCounted
## Radyo San Isidro. Each recovered tape carries a lead to the next site.
# Site, district, title, witness, instruction, switches, mode, solution, transcript.
const TAPES=[
	["terminal","avenida","Huling Biyahe|Last Trip",
	"Mang Ely: Patay na ang makina pero may babae sa radyo. Tinatawag niya ang dyip ko sa plaka.|Ely: The engine was off. A woman on the radio called my jeep by its plate.",
	"Buoin ang plaka. Nauuna ang pito sa apat. Huli ang isa.|Rebuild the plate. Seven comes before four. One comes last.",
	["1","4","7"],"order",[2,1,0],
	"Mila: Ely, isakay mo ang mga bata. Nasa ilalim sila ng tulay. Huwag mong hintayin ang utos.|Mila: Ely, take the children. They’re under the bridge. Don’t wait for orders."],
	["bank","bridge","Sa Ilalim ng Tulay|Under the Bridge",
	"Teban: Dito niya ibinaba ang mikropono. May dalawang kawad na nangingitim sa putik.|Teban: She lowered the mic here. Two wires blackened in the mud.",
	"Ikabit ang dalawang dulo. Iwanang patay ang gitna. Pindutin ang mga titik para baguhin ang ilaw.|Light both ends. Leave the middle dark. Switches flip the listed lamps.",
	["A+B","B+C","B"],"switch",[3,6,2,5],
	"Bata: Ate Mila, huwag mo akong bitawan. Hindi ko makita ang asul na ilaw ng ospital.|Child: Mila, hold on to me. I can’t see the blue hospital light."],
	["hospital","central","Pulseras na Papel|Paper Wristband",
	"Nars Lina: Dalawa ang dinala ni Mila. Tatlo ang pulseras. May gumamit ng pangalan ng bata.|Nurse Lina: Mila brought two children. There were three wristbands. Someone used a child’s name.",
	"Hanapin ang huwad. Pumasok si Ana nang alas-dos at umalis pagkalipas ng dalawampung minuto.|Find the forgery. Ana arrived at two and left twenty minutes later.",
	["Ana   02:00","Ana   02:45","Ana   02:18"],"pick",[1],
	"Lina: Ako ang pumirma. Pinagtago ko si Ana sa lumang paaralan. May naghahanap sa kanya.|Lina: I signed it. I hid Ana at the old school. Someone was looking for her."],
	["old","bridge","Ang Batang Nagbilang|The Child Who Counted",
	"Ana: Sa ilalim ng mesa, binilang ko ang pagitan ng mga tawag ni Nanay. Boses niya ang nasa radyo.|Ana: Under a desk, I counted the gaps between Mother’s calls. She was the voice on the radio.",
	"Itakda ang tatlong bilang. Una ay dalawa. Kasunod ang doble nito. Huli ang kalahati ng una.|Set the intervals. Start with two. Double it. End with half the first.",
	["I","II","III"],"dial",[2,4,1],
	"Ana: Akala ko iniwan ako ni Nanay. Sa sinehan pala siya tumakbo. May bubong pa roon.|Ana: I thought Mum left me. She ran to the cinema. It still had a roof."],
	["cinema","avenida","Putol na Pelikula|The Missing Frames",
	"Sa puting tabing, umuurong ang baha. May lalaking nagtatanggal ng rolyo sa likod ni Mila.|On the screen, the flood runs backwards. A man unspools the film behind Mila.",
	"Ibalik sa tamang oras ang kuha mula sa unang patak hanggang sa paglikas.|Restore the footage from the first drops to the evacuation.",
	["Balsa|Raft","Ambon|Drizzle","Baha|Flood"],"order",[1,2,0],
	"Mila: Kit, kopyahin mo agad ang tunog. Binubura nila ang babala ko sa pelikula.|Mila: Kit, copy the audio now. They’re cutting my warning out of the film."],
	["net","avenida","Ang Kopya ni Kit|Kit’s Copy",
	"Kit: May dalawang boses sa file. Isa lang ang narinig sa buong bayan.|Kit: The file has two voices. The town heard only one.",
	"Ihiwalay ang boses sa gitna. Patayin ang ulan sa kaliwa at ugong sa kanan.|Isolate the middle voice. Silence rain on the left and hum on the right.",
	["A+B","A+C","C"],"switch",[3,5,4,2],
	"Hepe: Sabihin mong ligtas ang tulay. Mila: Hindi ko sasabihin ’yan. Ireklamo mo ako sa presinto.|Chief: Say the bridge is safe. Mila: I won’t. File a complaint against me."],
	["police","central","Reklamo Blg. 17|Complaint No. 17",
	"Ramos: Nakapirma raw si Mila rito. Pero nasa radyo pa siya mula alas-dos hanggang alas-tres.|Ramos: They say Mila signed here. But she was live on air from two to three.",
	"Aling oras ng pagpirma sa presinto ang sumasalungat sa pag-ere?|Which signing time at the station conflicts with her broadcast?",
	["02:35","01:50","03:15"],"pick",[0],
	"Ramos: Ako ang inutusan niyang gumaya ng pirma. Ipinabaon sa akin ang orihinal sa puntod ni Mila.|Ramos: He made me forge her name. I had to bury the original in Mila’s grave."],
	["cemetery","rosario","Nitso ng Buhay|An Empty Niche",
	"Ana: Walang laman ang nitso ni Nanay. May kaha lang at tatlong petsang inukit sa takip.|Ana: Mum’s niche is empty. There’s a lockbox with three dates scratched into the lid.",
	"Itapat ang huling numero ng bawat taon sa kandado. 1963 · 1981 · 1994.|Set each dial to the last digit of its year. 1963 · 1981 · 1994.",
	["I","II","III"],"dial",[3,1,4],
	"Mila: Anak, nasa tore ang tunay na tape. Kapag narinig mo ang paghinga ko, huwag mong patayin.|Mila: The real tape is in the tower, anak. When you hear me breathing, don’t switch it off."],
	["tower","central","Huling Hininga|Last Breath",
	"May humihinga sa patay na mikropono. Sa bawat hinga, kumukurap ang ilaw ng transmiter.|A dead microphone picks up breathing. The transmitter light blinks with every breath.",
	"Buksan ang tatlong ilaw para maipadala ang boses ni Mila sa kampanaryo.|Light all three lamps to relay Mila’s voice to the bell tower.",
	["A+C","A+B","A"],"switch",[5,3,1,7],
	"Mila: Hindi ako ang tumatawag gabi-gabi. Si Ana iyon. Tatlumpung taon na niyang hinihintay ang sagot ko.|Mila: I’m not the one calling every night. It’s Ana. She’s waited thirty years for my answer."],
	["church","rosario","Sa Kabilang Dulo|The Other End",
	"Ana: Nanay? Ako ito. May anak na rin ako. Mila: Alam ko. Naririnig ko kayong kumakanta.|Ana: Mum? It’s me. I have a daughter now. Mila: I know. I hear you sing.",
	"Ikonekta ang mikropono sa radyo gamit ang kable. Magsimula sa pinagmulan ng boses.|Connect the microphone to the radio using the cable. Start at the voice source.",
	["Kable|Cable","Radyo|Radio","Mikropono|Mic"],"order",[2,0,1],
	"Ana: Isang beses lang puwedeng patugtugin ang tape. Para sa bayan ba ito o para sa amin?|Ana: We can play the tape just once. Is this for the town or for us?"]
]
const ENDINGS=[
	"Sa ere, narinig ng bayan ang utos ng hepe. Muling binuksan ang kaso. Sa bawat biyahe ni Ely, pangalan na ni Mila ang tawag sa hintuan.|The town hears the chief’s order. The case reopens. On every run, Ely calls the stop by Mila’s name.",
	"Sa lumang radyo, kinantahan ni Mila ang apo niya. Nakatulog si Ana nang walang hinihintay na tawag. Nasa kanya pa rin ang orihinal na reklamo.|Mila sings her granddaughter to sleep over the old radio. Ana sleeps without waiting for a call. She still holds the original complaint."
]
class Receiver extends Control:
	var locked=false
	var clock=0.0
	func _ready():
		custom_minimum_size.y=72
		mouse_filter=Control.MOUSE_FILTER_IGNORE
	func _process(delta):
		clock+=delta
		if int(clock*16)!=int((clock-delta)*16):queue_redraw()
	func _draw():
		var w=floori(size.x)
		draw_rect(Rect2(0,0,w,72),Color("081921"))
		draw_rect(Rect2(0,0,w,72),Color("34535a"),2)
		for x in range(14,w-12,8):
			var tall=(x-14)%40==0
			draw_rect(Rect2(x,6,2,9 if tall else 4),Color("557579"))
		var center=floori(w*0.5)
		var needle=center if locked else center+roundi(28*sin(clock*2))
		draw_rect(Rect2(needle-1,3,3,16),Color("efc075"))
		for x in range(86,w-86,5):
			var amp=sin(x*0.045-clock*3)*sin(x*0.13+clock*4)
			var h=2+floori(absf(amp)*(19 if locked else 10))
			draw_rect(Rect2(x,43-h,3,h*2),Color("87dfc7" if locked else "55888a"))
		for cx in [43,w-43]:
			var at=Vector2(cx,40)
			draw_circle(at,21,Color("415766"))
			draw_circle(at,18,Color("132d38"))
			for i in 3:
				var spoke=Vector2.RIGHT.rotated(i*TAU/3+clock*1.3)
				draw_circle(at+spoke*11,4,Color("75999c"))
			draw_circle(at,4,Color("efc075"))

var owner
var b:
	get:return owner.get_ref()
var v:
	get:return b.v
var g:
	get:return b.g
var x:
	get:return b.x
var n:
	get:return x.radio

func active():
	return b.finished() and n<10

func title(i):
	return "%03d   ·   "%(71+i)+b.p(TAPES[i][2])

func here():
	return active() and g.world.kind==TAPES[n][0]

func place():
	return g.district.label(TAPES[n][0])

func solved(i,value):
	var tape=TAPES[i]
	match tape[6]:
		"order":return value==3
		"switch":return value==tape[7][3]
		"dial":return value==tape[7][0]*100+tape[7][1]*10+tape[7][2]
	return value==1

func valid(record):
	var i=record.get("radio",0)
	var value=record.get("signal_code",0)
	var fate=record.get("broadcast",-1)
	if not g.saves.whole(i,0,10) or not g.saves.whole(value,0,444) or not g.saves.whole(fate,-1,1):return false
	if record.get("coast",0)!=10 and (i!=0 or value!=0):return false
	if i==10:return value==0 and fate>=0
	if fate!=-1:return false
	match TAPES[int(i)][6]:
		"order":return value<=3
		"switch":return value<=7
		"dial":return int(value)%10<=4 and floori(value/10.0)%10<=4
	return value<=1

func objective():
	if n==10:return b.t("080   ·   Tapos na ang Radyo San Isidro","080   ·   Radio San Isidro complete")
	var action=b.t("Suriin ang tape","Examine tape")
	if solved(n,x.signal_code):action=b.t("Pakinggan ang tape","Play tape")
	return g.district.label(TAPES[n][1])+"   /   "+place()+"\n"+v.hint(15)+"  "+action

func tracker():
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(mini(n,9))
	g.quest_status.text="%d / 10"%n
	g.objective_label.text=objective()
	g.spirit_progress.text=b.t("Mga tape   ","Tapes   ")+"%d / 10"%n
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(80,71+n)
	g.quest_drawer.reset_size()

func desk(feedback=""):
	if not b.finished():return
	var card=v.panel("Radyo San Isidro    /    %02d · 10"%n,930)
	if n==10:
		g.text(card,title(9),23,g.GOLD)
		v.note(card,b.p(ENDINGS[x.broadcast]))
		v.note(card,b.t("80 / 100   ·   New Game + sa pagtatapos ng 100.","80 / 100   ·   New Game + unlocks after 100."))
	else:
		var tape=TAPES[n]
		g.text(card,title(n)+"    /    "+place(),22,g.GOLD)
		if n==0:
			v.note(card,b.p(["Sa likod ng walong pangalan sa plaza, may nakasulat na plaka.|A plate number is written behind the eight names in the square.","Paglayag nina Ramon at Luz, may radyo sa pantalan na tumawag sa isang dyip.|As Ramon and Luz sail away, a radio on the pier calls for a jeep."][x.verdict]),16)
		if not here():
			v.note(card,objective())
			v.btn(card,b.t("Ituro sa mapa","Pin route"),v.pin.bind(tape[1]),true)
		else:
			var receiver=Receiver.new()
			receiver.locked=solved(n,x.signal_code)
			card.add_child(receiver)
			g.text(card,b.p(tape[3]),19)
			if solved(n,x.signal_code):
				v.note(card,b.p(tape[8]))
				if n==9:
					v.btn(card,b.t("Iparinig sa bayan","Broadcast to the town"),finish.bind(n,0),true)
					v.btn(card,b.t("Ibigay kay Ana","Give it to Ana"),finish.bind(n,1))
				else:v.btn(card,b.t("Itala ang ebidensiya","File evidence"),finish.bind(n,0),true)
			else:
				v.note(card,b.p(tape[4]))
				controls(card,tape,feedback)
	var row=v.row(card)
	v.col(row,b.t("Mga tape","Tape archive"),archive.bind(0),false,n==0)
	v.col(row,"061–070   ·   "+b.t("Laot","Sea"),b.tide.desk)
	v.col(row,b.t("Isara","Close"),g.close_modal)

func controls(card,tape,feedback):
	var labels=tape[5].duplicate()
	var value=x.signal_code
	var display="REC   ·   %03d"%(71+n)
	match tape[6]:
		"switch":
			display="  "
			for j in 3:display+="     "+["A","B","C"][j]+("  ON" if value&(1<<j) else "  –")
		"order":
			display="REC    "
			for j in 3:display+="   [ "+(b.p(labels[tape[7][j]]) if j<value else "–")+" ]"
		"dial":
			display="0 – 4     /     %03d"%value
			for j in 3:labels[j]+="   +"
	g.text(card,display+"     "+feedback,19,g.GOLD)
	var row=v.row(card)
	for j in 3:v.col(row,b.p(labels[j]),press.bind(n,j,value))

func press(i,j,expected):
	if not here() or n!=i or j not in [0,1,2] or x.signal_code!=expected or solved(i,expected):return
	var tape=TAPES[i]
	var answer=tape[7]
	var miss=false
	match tape[6]:
		"order":
			miss=answer[expected]!=j
			x.signal_code=0 if miss else expected+1
		"switch":x.signal_code=expected^answer[j]
		"dial":
			var unit=[100,10,1][j]
			x.signal_code+=unit*(-4 if floori(float(expected)/unit)%10==4 else 1)
		"pick":
			miss=j!=answer[0]
			if not miss:x.signal_code=1
	g.mission.sounds.play("release" if solved(i,x.signal_code) else "paper")
	g.life.save()
	desk(b.t("Hindi tugma. Subukan ulit.","Mismatch. Try again.") if miss else "")

func finish(i,choice):
	if not here() or n!=i or not solved(i,x.signal_code) or choice not in [0,1] or (i<9 and choice!=0):return
	var pay=900+100*i
	var xp=300+15*i
	if i==9:x.broadcast=choice
	x.radio+=1
	x.signal_code=0
	v.data.pin=""
	g.coins+=pay
	g.life.earn(xp,5 if i==9 and choice==0 else 2)
	g.mission.sounds.play("release")
	g.life.save()
	var card=v.panel(title(i))
	v.note(card,b.p(ENDINGS[choice]) if i==9 else title(n)+"    /    "+place())
	g.text(card,"+₱%d     ·     +%d XP"%[pay,xp],22,g.GOLD)
	v.btn(card,b.t("Mga tala","Case files"),desk,true)
	v.btn(card,b.t("Isara","Close"),g.close_modal)

func archive(i):
	if not b.finished() or i<0 or i>=n:return
	var card=v.panel(title(i))
	g.text(card,g.district.label(TAPES[i][0]),20,g.GOLD)
	v.note(card,b.p(TAPES[i][3]))
	g.text(card,b.p(TAPES[i][8]),20)
	if i==9:v.note(card,b.p(ENDINGS[x.broadcast]))
	var row=v.row(card)
	v.col(row,b.t("Nakaraan","Previous"),archive.bind(i-1),false,i==0)
	v.col(row,b.t("Susunod","Next"),archive.bind(i+1),false,i+1>=n)
	v.btn(card,b.t("Bumalik","Back"),desk)
