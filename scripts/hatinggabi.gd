extends RefCounted
const Himay=preload("res://scripts/himay.gd")
const Files=preload("res://scripts/salaysay.gd")
const Scene=preload("res://scripts/silangan.gd")
var v
var g
var d:
	get:return v.data
var room
var puzzle=-1
var progress=[]
var stop=0
var verdict=""
var generation=0
var paused=false
var diagram
func t(a,b):return v.t(a,b)
func p(msg):return msg.get_slice("|",1) if "|" in msg and g.language=="en" else msg.get_slice("|",0)
func place(i):return p(Files.PLACES[i])
func title(i):return "%03d   ·   "%(41+i)+p(Files.TITLES[i])
func setup(owner):
	v=owner
	g=v.g
func reset():
	generation+=1
	puzzle=-1
	room=null
	progress=[]
	paused=false
func objective():
	if v.estate.open():return v.estate.objective()
	var i=d.episode
	var next=t("Naitala ang limampung kaso.","All 50 cases recorded.") if i==10 else place(i)+"   ·   "+[t("Hanapin ang tala","Find the record"),t("Suriin ang ebidensiya","Examine the evidence"),t("Kausapin ang kaluluwa","Talk to the spirit")][d.stage]
	return next+"\n"+v.hint(15)+"   "+t("Silangan","East district")
func tracker():
	if v.estate.open():
		v.estate.tracker()
		return
	if not g.expansion.finished():return
	var i=d.episode
	g.quest_drawer.find_child("QuestHeading",true,false).text=title(mini(9,i))
	g.quest_status.text="%d / 10"%i
	g.objective_label.text=objective()
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%mini(50,41+i)
	g.quest_drawer.reset_size()
func index_page():
	if v.estate.open():v.estate.desk()
	else:silangan()
func silangan():
	if not g.expansion.finished():
		var card=v.panel(t("Silangan   ·   Sarado","Silangan   ·   Locked"))
		v.note(card,t("Sa huling pahina ng kaso 040 mo makikita ang nawawalang distrito. Buksan ang mga naunang kaso gamit ang ","The missing district appears after case 040. Review current files with ")+v.hint(15))
		v.btn(card,t("Bumalik","Back"),g.close_modal,true)
		return
	var card=v.panel(t("Silangan   /   Huling biyahe","Silangan   /   Last service"),1010)
	if d.episode<10:
		g.text(card,title(d.episode),21,g.GOLD)
		v.note(card,t("May sulat mula sa mga pamilyang binaha. Libre ang biyahe pagkatapos ng alas-sais. Awtomatikong maghihintay kung araw.","A letter arrived from the flooded district. Free service after 6 PM. Daytime departures wait for dusk."),16)
	else:v.btn(card,t("Balikan ang wakas","Replay the ending"),end_page,true)
	for j in 5:
		var r=v.row(card)
		for k in 2:
			var i=2*j+k
			v.col(r,("%03d    "%(41+i))+place(i)+("    ✓" if i<d.episode else ""),travel.bind(i),i==d.episode,i>d.episode)
	var links=v.row(card)
	v.col(links,t("Talaarawan","Diary"),v.journal)
	v.col(links,t("Wakas ng 040","Ending of 040"),g.expansion.iv.epilogue)
	v.col(links,t("Bumalik","Back"),g.close_modal)
func travel(i):
	if i<0 or i>9 or not g.expansion.finished() or i>d.episode:return
	if g.city.road.driving or g.city.cases.hunting:
		g.life.toast(t("Huminto muna sa ligtas na lugar bago bumiyahe.","Reach safety and park before travelling."))
		return
	if g.game_minutes>=360 and g.game_minutes<1080:g.wait_until(18)
	d.room=i
	d.spot=[344,298]
	if place(i) not in d.visits:d.visits.append(place(i))
	if i==2:d.floor=1
	g.mission.sounds.play("horn",-9)
	resume_trip()
	g.life.save()
func resume_trip():
	if d.room<0 or not g.expansion.finished() or not g.saves.active():return
	g.close_modal()
	if is_instance_valid(g.life.note):g.life.note.hide()
	g.modal=Control.new()
	g.modal.name="Silangan"
	g.modal.size=Vector2(1376,768)
	g.ui.add_child(g.modal)
	room=Scene.new()
	room.setup(self)
	g.modal.add_child(room)
	paused=false
func exit_trip():
	d.room=-1
	v.thumbnail=""
	v.captured=0
	room=null
	g.close_modal()
	g.life.save()
func input(e):
	if g.modal.name=="Silangan":
		if e is InputEventJoypadMotion:g.ext.input.device=e.device
		if e is InputEventJoypadButton and e.pressed:
			g.ext.input.device=e.device
			if e.button_index==JOY_BUTTON_A:room.act()
			elif e.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]:trip_menu()
		if e is InputEventKey and e.pressed and not e.echo:
			match v.map_key(e):
				KEY_ESCAPE:trip_menu()
				KEY_E,KEY_ENTER:room.act()
				KEY_F5:g.save_progress()
				KEY_Q,KEY_H:trip_menu()
		return e is InputEventKey or e is InputEventJoypadButton
	if g.modal.name=="Excursion" and e is InputEventKey and e.pressed:
		if e.keycode==KEY_ESCAPE:resume_trip();return true
		if e.keycode in [KEY_TAB,KEY_B,KEY_I,KEY_Q,KEY_M,KEY_J]:return true
	return false
func window(heading):
	var card=v.panel(heading,920)
	if d.room>=0:g.modal.name="Excursion"
	return card
func trip_menu():
	var card=window(place(d.room))
	v.note(card,p(Files.TALES[d.room]))
	v.btn(card,t("Ipagpatuloy","Resume"),resume_trip,true)
	v.btn(card,t("I-save at bumalik sa bayan","Save and return to town"),exit_trip)
func elevator():
	var card=window(t("Trese   /   Elevator","Trese   /   Lift"))
	v.note(card,t("Makikita sa 13F ang bantay at susi. May nakatagong tala sa 7F.","The caretaker and key are on 13F. A hidden record is on 7F."))
	for j in 3:
		var r=v.row(card)
		for f in range(1+j*5,mini(6+j*5,14)):v.col(r,str(f)+"F",floor_to.bind(f),f==d.floor)
	v.btn(card,t("Bumalik","Back"),resume_trip)
func floor_to(f):
	d.floor=f
	d.spot=[344,234]
	g.mission.sounds.play("key")
	resume_trip()
func inspect_spot(kind):
	var i=d.room
	if i<0:return
	if kind==3:elevator();return
	if kind==5 and i==2:
		var hall=window(place(i)+"    ·    %02dF"%d.floor)
		v.note(hall,p(Files.DOORSTEPS[d.floor-1]),21)
		g.mission.sounds.play("knock",-9,.85)
		v.btn(hall,t("Bumalik","Back"),resume_trip,true)
		return
	if kind==0 and i==d.episode and d.stage==1:begin(10+i);return
	if kind==1 and i==d.episode and d.stage==2:
		if i not in d.seen:d.seen.append(i)
		decision();return
	var card=window(title(i))
	if kind==2:
		if i not in d.relics:
			d.relics.append(i)
			g.life.earn(45,1)
			g.mission.sounds.play("paper")
			if d.relics.size()==10:award("Sampung lihim|Ten secrets")
			g.life.save()
		v.note(card,p(Files.SECRET[i]))
	elif kind==0:
		g.text(card,p(Files.DOCS[i]),21,g.GOLD)
		v.note(card,p(Files.TALES[i]))
		if i==d.episode and d.stage==0:
			d.stage=1
			g.life.save()
		if i==d.episode and d.stage==1:v.btn(card,t("Suriin","Investigate"),begin.bind(i+10),true)
	else:
		g.text(card,Files.NAMES[i],22,g.GOLD)
		v.note(card,(t("Hanapin mo muna ang ","First find the ")+p(Files.DOCS[i])) if i==d.episode else p(Files.TALES[i]))
	v.btn(card,t("Bumalik","Back"),resume_trip)
func award(name):
	if not name in d.unlocked:
		d.unlocked.append(name)
		g.life.toast("★  "+p(name))
func decision():
	var i=d.episode
	var card=window(title(i))
	g.text(card,Files.NAMES[i],22,g.GOLD)
	v.note(card,p(Files.TALES[i]))
	if i==9:
		v.note(card,t("Ang mga pamilya ang magpapasya kung kanino mapupunta ang lupa. Ano ang gagawin mo sa kasulatan?","The families will decide who keeps the land. What will you do with the deed?"))
		v.btn(card,t("Ilathala ang lahat ng pangalan","Publish all the names"),close_file.bind(i,0))
		v.btn(card,t("Ibalik ang orihinal sa mga pamilya","Give the original back to the families"),close_file.bind(i,1))
		v.btn(card,t("Itatag ang arkibo ng mga saksi","Found the witnesses’ archive"),close_file.bind(i,2),true,d.relics.size()<7)
		v.note(card,t("Mga lihim para sa arkibo  ","Secrets for the archive  ")+"%d / 7"%d.relics.size(),15)
	else:
		v.note(card,t("Kanino mo ipagkakatiwala ang tala? Ang mga saksi ay nagpapababa ng takot. Ang pamilya ay may maiiwang pabuya.","Who gets the record? Witnesses ease fear. Families leave an extra reward."))
		v.btn(card,t("Ibigay sa mga saksi   ·   −18 takot","Give to witnesses   ·   −18 fear"),close_file.bind(i,0))
		v.btn(card,t("Iuwi sa pamilya   ·   +₱180","Take to the family   ·   +₱180"),close_file.bind(i,1))
	v.btn(card,t("Pag-isipan muna","Decide later"),resume_trip)
func close_file(i,choice):
	if i!=d.room or i!=d.episode or d.stage!=2 or choice<0 or choice>2 or (choice==2 and (i!=9 or d.relics.size()<7)):return
	d.choices.append(choice)
	d.episode+=1
	d.stage=0
	d.room=-1
	v.thumbnail=""
	v.captured=0
	d.haunt=0
	g.coins+=650+i*105+(180 if choice==1 else 0)
	g.life.earn(175+i*10,2,Files.NAMES[i])
	if choice==0:g.life.fright(-18)
	if i==0:award("Tagapakinig|Listener")
	if i==9:
		d.final=choice
		award("Tagapag-ingat|Keeper of names")
		g.city.s.damage=0
		g.life.state.rep+=d.choices.count(0)
	g.close_modal()
	g.life.save()
	g.mission.sounds.play("release")
	if i==9:end_page()
	else:
		var card=v.panel(t("Naisara ang kaso ","Case closed ")+"%03d"%(41+i))
		v.note(card,p(Files.FILES[10+i][3]))
		g.text(card,"+₱%d     ·     +%d XP"%[650+i*105+(180 if choice==1 else 0),175+i*10],21,g.GOLD)
		v.btn(card,title(i+1),index_page,true)
		v.btn(card,t("Umuwi","Return"),g.close_modal)
func end_page():
	if d.final<0:return
	var card=v.panel(t("050   /   Sa pag-ahon","050   /   Above water"))
	var lines=["Nasa pader na ng munisipyo ang mga pangalan. Sa bawat gabing umuulan, sinasagot ng bayan ang tawag sa estero. Libre na ang mga sakay sa TODA.|The names are on the town hall wall. Each rainy night the town answers the call from the drains. Tricycle fares are waived.","Umuwi ang mga pamilya. Naririnig na ang tawanan sa Villa Rosal. May naghahain na ng almusal sa bahay mo araw-araw.|The families returned. Laughter carries through Villa Rosal. Breakfast waits at home each morning.","Bukas ang arkibo sa sinumang nagtataka kung bakit umuulan sa loob ng bahay. Sa wakas, tahimik na ang mga radyo sa gabi.|The archive welcomes anyone who wonders why it rains indoors. At last the radios are quiet at night."]
	g.text(card,p(lines[d.final]),22,g.PAPER)
	v.note(card,t("Sa mga saksi  ","Witnesses  ")+str(d.choices.count(0))+t("     ·     Sa pamilya  ","     ·     Families  ")+str(d.choices.count(1)))
	if v.data.eresa.evidence.is_empty():v.estate.quote_line(card,"deed")
	var next_case=v.estate.title(v.data.eresa.n)
	if v.estate.resolved():
		next_case="071–080   ·   Radyo San Isidro" if v.estate.finished() else v.estate.tide.title(v.data.eresa.coast)
	if v.estate.uling.unlocked():next_case=v.estate.uling.title(mini(9,v.data.eresa.uling))
	if v.estate.finale.unlocked():next_case=v.estate.finale.title(mini(9,v.data.eresa.finale))
	v.btn(card,next_case,v.estate.desk,true)
	v.btn(card,t("Balikan ang distrito","Return to the district"),silangan)
	if v.estate.plus_ready():v.btn(card,"New Game +",g.ext.plus)
	v.btn(card,t("Umuwi","Return home"),g.close_modal)
func begin(n):
	puzzle=n
	progress=[]
	stop=0
	verdict=""
	board()
func board():
	generation+=1
	var task=Files.FILES[puzzle]
	var card=window(title(puzzle-10) if puzzle>=10 else g.expansion.iv.title())
	v.note(card,p(task[0]))
	diagram=preload("res://scripts/pahiwatig.gd").new()
	diagram.setup(self)
	card.add_child(diagram)
	var r=v.row(card)
	var order=task[2]
	for i in order.size():
		var text=p(task[1][progress[i]]) if i<progress.size() else "·  %02d  ·"%(i+1)
		var lbl=g.text(r,text,18,g.GOLD if i<progress.size() else g.MUTED)
		lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		lbl.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		lbl.custom_minimum_size.y=32
	if puzzle in [4,18]:
		var notes=[]
		for i in order:notes.append(task[1][i])
		v.btn(card,t("Pakinggan   ·   ","Listen   ·   ")+"    ".join(notes),chime.bind(generation))
	if puzzle==1:
		v.note(card,t("Hintuan    ","Stop    ")+p(task[1][stop]),21)
		v.btn(card,t("Pumara","Get off"),answer.bind(stop),true)
		v.btn(card,t("Bumiyahe sa susunod na hintuan","Ride to the next stop"),next_stop)
	else:
		for j in task[1].size():
			var i=(j+progress.size())%task[1].size() if puzzle==2 else j
			v.btn(card,p(task[1][i]),answer.bind(i))
	if verdict!="":g.text(card,verdict,17,Color("ffc092"))
	v.btn(card,t("Bumalik","Return"),back_puzzle)
func next_stop():
	stop=(stop+1)%4
	g.mission.sounds.play("horn",-9)
	board()
func chime(token):
	var panel=diagram
	var task=Files.FILES[puzzle]
	for j in task[2].size():
		if generation!=token or not is_instance_valid(panel) or not panel.is_inside_tree():return
		panel.pulse=j
		panel.queue_redraw()
		var note=task[1][task[2][j]]
		g.mission.sounds.play("bell145",0,{"Do":1.,"Mi":1.26,"Sol":1.5}[note])
		await g.get_tree().create_timer(.45).timeout
	if is_instance_valid(panel):panel.pulse=-1;panel.queue_redraw()
func answer(i):
	if puzzle<0:return
	var task=Files.FILES[puzzle]
	if task[2][progress.size()]!=i:
		progress.clear()
		stop=0
		g.life.fright(4)
		g.mission.sounds.play("knock")
		verdict=t("May mali sa tala. Magsimula ulit.  +4 takot","That does not match the record. Start again.  +4 fear")
		board()
		return
	progress.append(i)
	verdict=""
	g.mission.sounds.play("key",-4,.84+.17*i)
	if progress.size()<task[2].size():board();return
	var n=puzzle
	puzzle=-1
	if n<10:
		if n not in d.clues:d.clues.append(n)
		if d.clues.size()==10:award("Masusing mata|Sharp eye")
	else:d.stage=2
	g.life.save()
	var card=window(t("Nakuhang bakas","Recovered trace"))
	v.note(card,p(task[3]),21)
	if n<10:v.btn(card,t("Sundan ang multo","Follow the spirit"),g.expansion.iv.enter,true)
	else:v.btn(card,t("Hanapin si ","Find ")+Files.NAMES[n-10],resume_trip,true)
func back_puzzle():
	puzzle=-1
	generation+=1
	if d.room>=0:resume_trip()
	else:g.expansion.iv.page()

func journal(tab=0,page=0):
	var card=v.panel(t("Talaarawan","Diary")+"    /    "+g.player_name,960)
	var r=v.row(card)
	var tabs=[t("Araw","Log"),t("Multo","Spirits"),t("Ugnayan","Bonds"),t("Mga tala","Files"),t("Parangal","Awards")]
	for i in tabs.size():v.col(r,tabs[i],journal.bind(i,0),tab==i)
	var lines=[]
	if tab==0:
		lines.append(t("Araw ","Day ")+str(g.life.state.day)+"    ·    "+t("Oras ng laro  ","Time played  ")+"%02d:%02d:%02d"%[floori(d.seconds/3600.),floori(d.seconds/60.)%60,d.seconds%60])
		lines.append(g.district.label(g.world.kind)+"    ·    "+g.tr(g.player_role)+"    ·    Lv "+str(g.life.level()))
		lines.append(g.objective_label.text)
		for k in d.memos:lines.append(p(k))
		if not d.visits.is_empty():lines.append(t("Mga napuntahan   ","Visited   ")+str(d.visits.size()))
		v.btn(card,t("Markahan ang ruta","Pin route"),v.pins)
		v.btn(card,t("Radyo ng mga patay","Spirit radio"),v.atmosphere.radio)
	elif tab==1:
		for id in g.Haunting.SPIRIT_NAMES:
			lines.append(("✓   " if id in g.cleared_spirits else "◇   ")+g.tr(g.Haunting.SPIRIT_NAMES[id]))
		for j in d.seen:lines.append(Files.NAMES[j]+"   ·   "+place(j))
		v.btn(card,t("Gabay sa multo","Spirit guide"),v.estate.town.guide)
	elif tab==2:
		for name in g.life.neighbors.NAMES:
			var n=int(g.life.state.friends.get(name,0))
			lines.append(g.player_name+"    ───    "+name+"     ·    "+[t("Di kilala","Stranger"),t("Kakilala","Acquaintance"),t("Kaibigan","Friend"),t("Katiwala","Confidant")][0 if n==0 else (1 if n<4 else (2 if n<9 else 3))]+"   %d"%n)
		v.btn(card,t("Kausapin ang mga kakilala","Contacts"),g.life.contacts)
	elif tab==3:
		if v.estate.open():
			var cases=v.row(card)
			v.col(cases,"051–060   ·   "+t("Hasyenda Eresa","Eresa Estate"),v.estate.estate_files)
			if v.estate.resolved():v.col(cases,"061–070   ·   "+t("Mga Tinig sa Laot","Voices at Sea"),v.estate.tide.desk)
			if v.estate.finished():v.col(cases,"071–080   ·   Radyo San Isidro",v.estate.radio.desk)
			if v.estate.uling.unlocked():v.col(cases,"081–090   ·   "+t("Uling","Charcoal"),v.estate.uling.desk)
			if v.estate.finale.unlocked():v.btn(card,"091–100   ·   "+t("Ang Tunay na Kapalit","The Price We Pay"),v.estate.finale.desk)
		for i in d.clues:lines.append("%03d   "%(31+i)+p(Files.FILES[i][3]))
		for i in d.episode:lines.append(p(Files.DOCS[i])+"   ·   "+p(Files.FILES[10+i][3]))
		for i in d.relics:lines.append("★   "+p(Files.SECRET[i]))
		v.btn(card,t("Mga larawan","Photographs"),g.expansion.album)
	else:
		for id in g.ext.AWARDS:lines.append(("★  " if id in g.ext.x.badges else "◇  ")+g.life.pair(g.ext.AWARDS[id],0))
		for n in d.unlocked:lines.append("★   "+p(n))
	var per=4 if tab==0 else 6
	if lines.size()==0:lines.append(t("Wala pang nakukuhang tala.","No records collected yet."))
	for i in range(page*per,mini(lines.size(),(page+1)*per)):
		if tab==1:
			var hl=v.row(card)
			var face=TextureRect.new()
			var count=g.Haunting.SPIRIT_NAMES.size()
			face.texture=Himay.portrait(i if i<count else Himay.EAST[d.seen[i-count]])
			face.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			face.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			face.custom_minimum_size=Vector2(45,45)
			hl.add_child(face)
			g.text(hl,lines[i],18).size_flags_horizontal=Control.SIZE_EXPAND_FILL
		else:v.note(card,lines[i])
	var links=v.row(card)
	v.col(links,t("Nakaraan","Previous"),journal.bind(tab,page-1),false,page==0)
	v.col(links,t("Susunod","Next"),journal.bind(tab,page+1),false,(page+1)*per>=lines.size())
	v.col(links,t("Isara","Close"),g.close_modal,true)
