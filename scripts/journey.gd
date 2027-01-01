extends Node
const Himay=preload("res://scripts/himay.gd")
## Campaign state. UI nodes are recreated on each map, persistent values live in state.
const D=preload("res://scripts/district_data.gd")
const S=preload("res://scripts/story_data.gd").Step
const ITEMS=preload("res://scripts/inventory.gd")
const SCALE=Vector2(6.88,3.84)
const SKILLS=[
	["Hininga","Breath","Bawas ng 35% ang pagod sa pagtakbo.","Running uses 35% less energy.",-1],
	["Bilis","Stride","Mas mabilis nang 15% ang takbo.","Sprint 15% faster.",0],
	["Tatag","Resolve","Kalahati ang dagdag na takot.","Halves new fear.",-1],
	["Panatag","Composure","Kumakalma kahit sa dilim.","Recover calm even in darkness.",2],
	["Suki","Regular","Diskuwentong 20% sa mga bilihin.","20% off supplies.",-1],
	["Kasundo","Partner","Dagdag na 25% sa kita sa trabaho.","Earn 25% more on daily jobs.",4]]
const ROLES={
	"Raketero":["Diskarte","Resourceful","Gumawa ng baterya mula sa mga lumang piyesa.","Salvage spare parts for a battery.","hardware","tower","Radyo ni Eddie","Eddie’s radio","Kunin ang piyesa ni Eddie sa hardware. Ayusin ang radyong naiwan sa gusali.","Pick up Eddie’s spare at the hardware store. Fix the radio in the empty building."],
	"Albularyo":["Orasyon","Prayer","Pawiin ang 40 takot at protektahan ang sarili sa loob ng 20 segundo.","Clear 40 fear and ward off fear for 20 seconds.","church","cemetery","Dasal ni Lola","Grandma’s prayer","Kunin ang talaan sa simbahan at ipagdasal ang walang pangalan sa sementeryo.","Recover the parish register at church and pray at the unmarked grave."],
	"Drayber":["Pasada","On duty","Libreng biyahe mula sa kalsada, kahit umaga.","Free ride from any street, even by day.","terminal","hospital","Biyahe ng nars","Nurse on call","Hanapin ang nars sa terminal at ihatid ang bag niya sa ospital.","Meet a nurse at the terminal and deliver her bag to the hospital."],
	"Maya":["First aid","First aid","Dagdag na 48 lakas at bawas na 18 takot.","Restore 48 energy and relieve 18 fear.","municipio","hospital","Bag ng ayuda","Relief kit","Ihatid sa ospital ang mga benda mula sa munisipyo.","Bring dressings from town hall to the hospital."],
	"Nico":["Habol","Express","Tumakbo nang walang pagod sa loob ng 20 segundo.","Run without fatigue for 20 seconds.","net","505","Nawalang demo","Lost demo","Ihatid sa Radyo Isidro, silid 505, ang recording mula sa internet café.","Deliver the internet café recording to Radio Isidro in room 505."]}
const GOODS={"coffee":[10,36,5],"bread":[15,28,0],"meal":[42,75,10],"tea":[25,12,35],"cell":[35,0,0]}
const JOBS=[
	["palengke","Aling Rosa","Magbuhat ng prutas","Unload fruit",440,32,2],
	["terminal","Oca","Magbilang ng pasada","Log jeepney trips",520,28,3],
	["net","Kit","Mag-encode ng resibo","Encode receipts",480,24,2],
	["hospital","Paz","Maghatid ng kumot","Deliver blankets",420,20,2]]
const TOOLS=[["Radyo","Radio"],["Kamera","Camera"],["Ilawan","Lamp"]]
var g
var cases:=preload("res://scripts/case_two.gd").new()
var neighbors=preload("res://scripts/neighbors.gd").new()
var match_game:=preload("res://scripts/pickup_game.gd").new()
var state:Dictionary
var badge:Button
var note:Label
var panel
var info_area
var page:=""
var tired:=false
var encounter:Himay
var encounter_left:=0.0
var until_next:=53.0
var last_minute:=-1
var last_voice:=""
var section:=0
var opening:=0

func setup(game):
	g=game
	neighbors.setup(self)
	cases.life=self
	cases.g=g
	match_game.g=g
	match_game.life=self
	reset()

func t(a:String,b:String) -> String:
	return b if g.language=="en" else a

func pair(data:Array,i:int) -> String:
	return data[i+int(g.language=="en")]

func reset():
	state={"day":1,"xp":0,"skills":[],"energy":100.0,"fear":0.0,"gear":[1,1,1],"tool":0,"battery":6,"rep":0,"friends":{},"paid":false,"jobs":[],"personal":0,"cool":0.0,"buff":0.0,"q":0,"clues":[],"choices":{},"ending":"","encounters":0,"hoops":0,"wins":0,"scans":[],"boost":0.0,"late":false,"gift":{},"talks":{}}
	tired=false
	section=0
	until_next=randf_range(32,65)
	cases.reset()

func restore(data):
	reset()
	if data is Dictionary:
		for key in state:
			if data.has(key):
				if state[key] is int: state[key]=int(data[key])
				elif state[key] is float: state[key]=float(data[key])
				elif typeof(state[key])==typeof(data[key]):state[key]=data[key]
	if g.quest_step==S.DONE:state.xp=maxi(50,state.xp)
	state.q=clampi(state.q,0,cases.STEPS.size())
	state.tool=clampi(state.tool,0,2)
	if state.gear.size()!=3:state.gear=[1,1,1]
	for i in 3:state.gear[i]=clampi(int(state.gear[i]),1,3)
	for collection in [state.skills,state.scans]:
		for i in collection.size():collection[i]=int(collection[i])
	for key in state.friends:state.friends[key]=int(state.friends[key])

func leave_area():
	badge=null
	clear_encounter(false)
	note=null
	page=""
	cases.marker=null
	last_voice=""

func level() -> int:
	return mini(50,31+floori((state.xp-1500)/125.0)) if state.xp>=1500 else 1+floori(state.xp/50.0)

func cap() -> int:
	return 100+5*(level()-1)

func tiredness(amount:float):
	state.energy=clampf(state.energy+amount*g.ext.effort()*[.5,1.,1.25][g.vigil.prefs.fatigue] if amount<0 else state.energy+amount,0,cap())
	if state.energy<1:tired=true
	if state.energy>=18:tired=false

func fright(change:float):
	if change>0:
		change*=g.ext.scare()
		if g.vigil.data.get("eresa",{}).get("haunt",0)>=50:change*=1.35
		if state.buff>0 and g.player_role=="Albularyo":return
		if 2 in state.skills:change*=.5
		if state.tool==2:change*=1.0-.16*state.gear[2]
	state.fear=clampf(state.fear+change,0,100)

func can_run() -> bool:
	return minf(g.city.s.hunger,g.city.s.thirst)>5 and not tired and state.energy>0.5 and state.fear<90

func speed(running:bool, hurry:bool=false) -> float:
	# An exhausted player can still walk briskly. Only a run uses stamina and Stride.
	var pace:float=1.65 if running else (1.4 if hurry else 1.0)
	if running and 1 in state.skills:pace*=1.15
	if state.boost>0:pace*=1.1
	if state.buff>0 and g.player_role=="Nico":pace*=1.34
	if state.fear>=75:pace*=.84
	return pace*(.82 if g.expansion.x.injury>0 else 1.)

func tick(dt:float,fast:bool):
	for k in ["boost","cool","buff"]:state[k]=maxf(0,state[k]-dt)
	if fast:
		if not (g.player_role=="Nico" and state.buff>0):tiredness(-dt*(6.5 if 0 in state.skills else 10.0))
	else:tiredness(g.expansion.iv.recovery()*dt)
	var risk:bool=g.time_button.is_night and (g.world.kind in ["tower","old","bank","cemetery"] or (g.world.kind=="court" and g.mission_active()))
	fright(dt*(1.5 if risk else (-.6 if g.time_button.is_night else -2.4)))
	if 3 in state.skills:fright(-dt*2)
	if is_instance_valid(encounter):
		encounter_left-=dt
		var p:Vector2=encounter.get_meta("anchor")
		encounter.position=p+Vector2(sin(encounter_left*2)*6,cos(encounter_left*2.7)*3)
		var age:=19.-encounter_left
		var leaving:=encounter_left<Himay.FALL
		var power:=smoothstep(0.,Himay.FALL,encounter_left) if leaving else smoothstep(0.,Himay.RISE,age)
		encounter.pose(age,power,leaving)
		if encounter_left<=0 or not g.time_button.is_night:clear_encounter(encounter_left>0.)
	elif not g.world.is_indoor() and g.time_button.is_night and g.world.kind!="court" and g.quest_step>=S.DONE and not g.quiet_night() and g.world.kind!="hub":
		until_next-=dt
		if until_next<=0:haunt()
	update_badge()
	if int(g.game_minutes)!=last_minute:
		last_minute=int(g.game_minutes)
		if last_minute%15==0:cases.refresh()

func haunt():
	if g.quest_step<S.DONE or g.quiet_night() or is_instance_valid(encounter):return
	until_next=randf_range(52,100)
	var here:Vector2=g.pos*SCALE
	for i in 16:
		var p:=here+Vector2.from_angle(randf()*TAU)*randf_range(48,100)
		if not g.world.free_at(p/SCALE):continue
		encounter=Himay.new()
		encounter.configure(randi_range(0,5),g.world.adult_height())
		encounter.position=p
		encounter.z_index=591
		encounter.set_meta("anchor",p)
		encounter_left=19
		g.world.add_child(encounter)
		g.mission.sounds.play("appear",-6)
		fright(19)
		toast(t("May anino! Lumapit at gamitin ang gamit [T].","A shadow! Move closer and use your tool [T]."))
		return

func clear_encounter(fade:=true):
	var ghost:=encounter
	encounter=null
	if not is_instance_valid(ghost):return
	if not fade or ghost.strength<=0. or not ghost.is_inside_tree():
		ghost.queue_free()
		return
	# Stop tool and reward checks immediately. Let the world own the last wisps.
	var start:=ghost.age
	var power:=ghost.strength
	var exit:=ghost.create_tween()
	exit.tween_method(func(u:float):ghost.pose(start+u*Himay.FALL,power*(1.-smoothstep(0.,1.,u)),true),0.,1.,Himay.FALL)
	exit.tween_callback(ghost.queue_free)

func use_tool():
	if state.battery<=0:
		toast(t("Walang karga. Magpahinga o gumamit ng baterya sa bag.","Out of charge. Sleep or use a battery from the bag."))
		return
	var i:int=state.tool
	if not g.expansion.iv.use_tool(i):return
	g.gesture.perform(["radio","camera","lamp"][i])
	var reach:float=43+state.gear[i]*17
	var here:Vector2=g.pos*SCALE
	if is_instance_valid(encounter) and encounter.position.distance_to(here)<reach:
		clear_encounter()
		state.encounters+=1
		earn(15,1)
		g.coins+=80
		fright(-18)
		toast(t("Naitala ang anino","Shadow recorded")+"   +15 XP   ·   ₱80")
	elif cases.scan(i,reach):pass
	elif i==2:
		fright(-12*state.gear[i])
		toast(t("Lumiwanag ang paligid. Humupa ang takot.","The light steadied your nerves."))
	else:
		var message:String=cases.reading(i)
		toast(message)
		return
	state.battery-=1
	g.mission.sounds.play("torch")
	g.save_progress(true)

func earn(xp:int,rep:int,person:=""):
	var old:=level()
	state.xp+=xp
	state.rep+=rep
	if person!="":state.friends[person]=maxi(0,int(state.friends.get(person,0))+rep)
	if level()>old:
		tiredness(25)
		toast(t("Tumaas ang antas! Buksan ang mga kakayahan [R].","Level up! Open your skills [R]."))
		g.mission.sounds.play("release",-3)

func new_day():
	state.day+=1
	g.expansion.morning()
	g.ext.month()
	state.jobs=[]
	state.hoops=0
	if (g.player_role=="Raketero" or g.city.s.house!="") and not state.paid and state.day>g.ext.due() and not state.late:
		state.late=true
		earn(0,-2,"Dado")
		toast(t("Lampas na sa upa. Puwede pa ring magbayad sa bahay.","Rent is overdue. You can still pay at home."))

func hours(n:int):
	if g.game_minutes+60*n>=1440:new_day()
	g.game_minutes=fposmod(g.game_minutes+60*n,1440)
	g.sync_time()
	g.update_world()

func skill():
	if state.cool>0:
		toast(t("Hintay pa ng %d segundo.","Ready in %d seconds.")%ceili(state.cool))
		return
	match g.player_role:
		"Raketero":
			g.kit.inventory.add_pickup("cell")
			g.kit.unread=true
		"Albularyo":
			fright(-40)
			state.buff=20.0
		"Maya":
			tiredness(48)
			fright(-18)
		"Nico":state.buff=20.0
		"Drayber":
			if not g.world.kind in D.ROUTE:
				toast(t("Lumabas muna sa kalsada.","Step out onto the street first."))
				return
			open("routes")
			return
	state.cool=g.ext.cooldown()
	g.mission.sounds.play("charm")
	toast(pair(ROLES[g.player_role],0)+"   ·   "+pair(ROLES[g.player_role],2))
	save()

func save():
	g.refresh_quest_drawer()
	g.save_progress(true)
	update_badge()

func toast(line:String):
	if not is_instance_valid(g.ui):return
	if is_instance_valid(note):note.queue_free()
	note=g.text(g.ui,"",16,g.PAPER)
	note.z_index=900
	note.add_theme_stylebox_override("normal",g.style(Color("#10242af7"),g.MINT,9))
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	g.place(note,Rect2(338,690,700,58))
	note.clip_text=true
	note.text=line
	var tw=note.create_tween()
	tw.tween_interval(2.8)
	tw.tween_property(note,"modulate:a",0.0,.35)
	tw.tween_callback(note.queue_free)

func hud():
	badge=g.kit.button(g.ui,"",Rect2(521,24,431,44),open.bind("hero"),false,13)
	badge.name="Journal"
	g.Silay.attach(badge,"status",g).name="Vitals"
	badge.focus_mode=Control.FOCUS_NONE
	badge.tooltip_text=t("R  Tala   /   F  Kakayahan   /   T  Siyasat","R  Journal   /   F  Ability   /   T  Investigate")
	update_badge()
	cases.setup_map()
	var here:int=g.world.get_instance_id()
	get_tree().process_frame.connect(func():
		if is_instance_valid(g.world) and here==g.world.get_instance_id() and not g.mission.locked and g.saves.active():
			g.save_progress(true)
	,CONNECT_ONE_SHOT)

func update_badge():
	if not is_instance_valid(badge):return
	var line:String="%s %d    ·    Lv %d    ·    %s %d    ·    %s %d    [R]"%[t("Araw","Day"),state.day,level(),t("Lakas","Energy"),int(state.energy),t("Takot","Fear"),int(state.fear)]
	line+="\n"+g.expansion.community.vitals()
	if badge.get_meta("readout","")!=line:
		badge.set_meta("readout",line)
		badge.tooltip_text=line+"\n"+t("R  Tala   /   F  Kakayahan   /   T  Siyasat","R  Journal   /   F  Ability   /   T  Investigate")
		badge.get_node('Vitals').queue_redraw()

func update_quests():
	if not is_instance_valid(g.quest_drawer):return
	if g.quest_step==S.DONE and not g.mission.teaser_pending:
		var head=g.quest_drawer.find_child("QuestHeading",true,false)
		if head:head.text=t("Ang Huling Pasahero","The Last Passenger")
		g.checklist.hide()
		g.quest_status.text="%d / %d"%[state.q,cases.STEPS.size()]
		if not g.quest_drawer.visible:g.quest_toggle.text=t("GAWAIN 002  [Q]","CASE 002  [Q]")
		g.spirit_progress.text="%d XP"%state.xp
		g.objective_label.text=cases.checklist()
		g.quest_drawer.reset_size()
	if is_instance_valid(badge):update_badge()
	if state.q>=11:g.ext.tracker()

func near(p:Vector2):
	if is_instance_valid(badge):badge.visible=not g.mission.locked
	if g.mission.locked:return
	if g.world.kind=="court" and g.street_game.visible and p.distance_to(g.street_game.center)<60:
		g.nearby="play"
		g.world.place_names.play=t("Sumali sa 5 laban sa 5","Join 5 on 5")
		g.nearby_resident=null
	cases.near(p)
	g.ext.near(p)

func interact(key:String) -> bool:
	if key=="trail":
		g.ext.casebook()
		return true
	if key=="play":
		match_game.offer()
		return true
	if key=="inspect":
		cases.inspect()
		return true
	return false

func handle(k:int) -> bool:
	if not is_instance_valid(g.time_button) or g.mission.locked:return false
	if is_instance_valid(g.modal):
		if (k==KEY_R or (k==KEY_G and page=="ghosts")) and g.modal.name=="Journey":
			g.close_modal()
			return true
		return false
	match k:
		KEY_R:open("hero")
		KEY_T:use_tool()
		KEY_F:skill()
		KEY_G:open("ghosts")
		KEY_P:
			if g.world.kind!="court":return false
			match_game.offer()
		_:return false
	return true

const PAGES={"hero":["Karakter","Character"],"tools":["Mga gamit","Equipment"],"day":["Araw at upa","Day & rent"],"work":["Mga raket","Jobs"],"shop":["Pamilihan","Trade"],"case":["Mga kaso","Cases"],"ghosts":["Aklat ng Multo   [G]","Spirit Guide   [G]"],"routes":["Mga lugar","Travel"],"guide":["Paano maglaro","How to play"]}
func label(s:String,x,y,w,h,size:=17,color:=Color("#eff2e5")):
	var node=Label.new()
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",color)
	node.clip_text=true
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.size=Vector2(w,h)
	node.position=Vector2(x,y)
	panel.add_child(node)
	node.text=s
	node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return node

func btn(s:String,x,y,w,action:Callable,on:=false,disabled:=false,h:=40):
	var b=g.kit.button(panel,s,Rect2(x,y,w,h),action,on,16)
	b.disabled=disabled
	if disabled:b.modulate.a=.96
	return b

func rule(y):
	g.menu_rule(panel,Rect2(0,y,805,1),Color("#365052"))

func open(id:String):
	if g.mission.locked or match_game.active:return
	if is_instance_valid(g.quest_drawer):g.quest_drawer.hide()
	g.close_modal()
	page=id
	g.mission.voice.leave()
	g.modal=Control.new()
	g.modal.name="Journey"
	g.modal.size=Vector2(1376,768)
	g.ui.add_child(g.modal)
	var shade=ColorRect.new()
	shade.size=g.modal.size
	g.Silay.veil(shade)
	g.modal.add_child(shade)
	var root=Control.new()
	var frame=g.panel(g.modal,Rect2(120,56,1136,656))
	frame.add_child(root)
	g.Silay.attach(root,"folder")
	g.kit.caption(root,"SOUL-DO",Rect2(10,4,211,48),30,g.GOLD)
	g.kit.caption(root,"%s   /   %s %d"%[g.player_name.left(12),t("Araw","Day"),state.day],Rect2(12,56,213,42),15,g.MINT)
	var n:=0
	for key in PAGES:
		var tab=g.kit.button(root,pair(PAGES[key],0),Rect2(9,106+n*49,208,41),open.bind(key),id==key,16)
		g.Silay.glyph(tab,["person","gear","time","case","coin","quest","spirit","map","book"][n],id==key)
		n+=1
	g.kit.button(root,t("Isara","Close")+"  [Esc]",Rect2(9,563,208,43),g.close_modal,false,16)
	g.menu_rule(root,Rect2(239,6,1,601),Color("#385459"))
	panel=Control.new()
	root.add_child(panel)
	g.place(panel,Rect2(268,0,808,616))
	var heading:=pair(PAGES[id],0)
	if id=="shop" and g.world.kind=="kapehan":heading=t("Menu ng kapehan","Café menu")
	label(heading,0,0,385,52,28,g.GOLD)
	label("Lv %d    /    %d XP      ·      ₱%d      ·      %s %d"%[level(),state.xp,g.coins,t("Tiwala","Trust"),state.rep],395,4,420,45,17,g.MINT)
	rule(60)
	match id:
		"hero":hero()
		"tools":equipment()
		"day":calendar()
		"work":work()
		"shop":shop()
		"case":cases.journal()
		"ghosts":cases.collection()
		"routes":routes()
		"guide":guide()

func hero():
	var r=ROLES[g.player_role]
	var identity=["",t("Lalaki","Male"),t("Babae","Female"),"Nonbinary"][g.ext.x.gender]
	label(g.player_name+"   /   "+g.tr(g.player_role)+"     ·     "+pair(r,0)+"   [F]",0,72,675,41,19,g.MINT)
	label(identity,683,72,122,41,15,g.MUTED)
	label(pair(r,2),0,117,785,36)
	label(t("Lakas %d/%d     Takot %d/100     Libreng puntos %d","Energy %d/%d     Fear %d/100     Points available %d")%[state.energy,cap(),state.fear,level()-1-state.skills.size()-g.ext.spent()],0,157,795,32,17,g.GOLD)
	for i in 6:
		var data=SKILLS[i]
		var x:=int(i/2.0)*273
		var y:=211+int(i%2)*176
		var owned:bool=i in state.skills
		var blocked:bool=data[4]>=0 and data[4] not in state.skills
		var c=Color("#143944") if owned else Color("#17283e")
		g.menu_rule(panel,Rect2(x,y,257,164),c)
		g.menu_rule(panel,Rect2(x,y,257,2),g.MINT if owned else Color("#365462"))
		var glyph=TextureRect.new()
		glyph.texture=g.Silay.stamp(["heart","star","lamp","spirit","coin","person"][i])
		glyph.mouse_filter=Control.MOUSE_FILTER_IGNORE
		glyph.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		glyph.modulate=g.GOLD if owned else (g.MUTED if blocked else g.MINT)
		g.place(glyph,Rect2(x+14,y+13,20,20))
		panel.add_child(glyph)
		if i%2==1:g.menu_rule(panel,Rect2(x+127,y-12,3,12),g.MINT if not blocked else Color("3a526d"))
		label(pair(data,0),x+47,y+7,197,31,18,g.MINT if owned else g.PAPER)
		label(pair(data,2),x+14,y+37,229,71,15,g.MUTED)
		var tag:String=t("Aktibo","Active") if owned else (t("Kailangan ","Needs ")+pair(SKILLS[i-1],0) if blocked else t("Kunin   ·   1 pt","Learn   ·   1 pt"))
		btn(tag,x+12,y+112,232,learn.bind(i),owned,owned or blocked or state.skills.size()+g.ext.spent()>=level()-1)
	btn(t("Buhay sa San Isidro   [V]","Life in San Isidro   [V]"),0,567,276,g.ext.menu,true)
	btn(t("Espesyalisasyon","Specialization"),288,567,284,g.ext.menu.bind(1))
	btn(t("Mga kakilala","Contacts"),590,567,208,contacts)

func learn(i:int):
	if i in state.skills or state.skills.size()+g.ext.spent()>=level()-1:return
	if SKILLS[i][4]>=0 and SKILLS[i][4] not in state.skills:return
	state.skills.append(i)
	g.mission.sounds.play("charm")
	save()
	open("hero")

func tile_icon(key,x,y,span=54,lit=false):
	var box=Rect2(x,y,span,span)
	g.menu_rule(panel,box,g.MINT if lit else Color("354e68"))
	g.menu_rule(panel,box.grow(-2),Color("164152") if lit else Color("102035"))
	g.mission.item(panel,key,box.get_center(),span/42.0)
func equipment():
	label(t("Karga %d/6    ·    Gamitin ang napiling kagamitan sa pamamagitan ng [T].","Charge %d/6    ·    Press [T] near a trace to use your equipped tool.")%state.battery,0,68,805,54)
	var details=[t("Makinig sa nakatagong boses.","Listen for hidden voices."),t("Kunan ang bakas na hindi nakikita.","Photograph hidden traces."),t("Bawasan ang takot at ilantad ang sulat.","Ease fear and expose writing.")]
	for i in 3:
		var y:=126+i*119
		var rank:int=state.gear[i]
		tile_icon(["recorder","lens","torch"][i],1,y+9,70,state.tool==i)
		label(pair(TOOLS[i],0),88,y,173,37,20,g.MINT)
		for tier in 3:g.menu_rule(panel,Rect2(276+34*tier,y+17,29,6),g.GOLD if rank>tier else Color("354962"))
		label(details[i],88,y+36,301,57,16)
		btn(t("Suot","Equipped") if state.tool==i else t("Gamitin","Equip"),399,y+22,136,equip.bind(i),state.tool==i)
		btn(t("Pinakamataas","Max rank") if rank==3 else t("Pagandahin","Upgrade")+"   ₱%d"%(rank*120),547,y+22,254,upgrade.bind(i),false,rank>=3 or g.coins<rank*120)
		rule(y+105)
	label(t("Mas malayo ang abot ng mas mataas na ranggo. Bumili ng baterya o matulog para magkarga.","Upgrades extend tool range. Buy batteries or sleep to recharge."),0,481,800,64,16,g.MUTED)
	btn(t("Buksan ang bag","Open bag"),0,558,245,use_bag)
	btn(t("Mga bakas","Case notes"),263,558,241,open.bind("case"))

func equip(i):
	state.tool=i
	save()
	open("tools")

func upgrade(i):
	var cost:int=state.gear[i]*120
	if g.coins<cost or state.gear[i]>=3:return
	g.coins-=cost
	state.gear[i]+=1
	equip(i)

func use_bag():
	g.close_modal()
	g.kit.show_bag()

func calendar():
	var home:bool=g.world.kind==g.origin().room
	label("%s %d     /     %s"%[t("Araw","Day"),state.day,g.time_button.text],0,74,805,44,22,g.MINT)
	for i in 7:
		var day:int=1+int((state.day-1)/7)*7+i
		var x:=i*115
		g.menu_rule(panel,Rect2(x,131,106,84),Color("#355653") if state.day==day else Color("#1b3136"))
		label([t("Lun","Mon"),t("Mar","Tue"),t("Miy","Wed"),t("Huw","Thu"),t("Biy","Fri"),t("Sab","Sat"),t("Lin","Sun")][i],x+13,136,90,24,14,g.MUTED)
		label("%02d"%day,x+13,161,84,48,25,g.GOLD if day==g.ext.due() and g.player_role=="Raketero" else g.PAPER)
	label(t("Tulugan","Sleep")+"   /   "+g.tr(g.origin().home),0,227,800,40,19,g.MINT)
	label(t("Sa bahay, matulog hanggang 7 AM bukas. Puno ang lakas at baterya at mawawala ang takot.","At home, sleep until 7 AM tomorrow to fully recover energy, charge and calm."),0,266,799,62)
	btn(t("Matulog","Sleep") if home else t("Umuwi muna","Go home to sleep"),0,338,244,sleep_home,true,not home)
	btn(t("Maghintay","Wait"),260,338,216,wait_menu)
	btn(t("I-save","Save"),493,338,208,manual_save)
	rule(395)
	if g.player_role=="Raketero" or g.city.s.house!="":
		var due:String=t("Bayad na","Paid") if state.paid else (t("Huli na","Overdue") if state.day>g.ext.due() else t("Hanggang araw ","Due by day ")+str(g.ext.due()))
		label(t("Upa sa apartment","Apartment rent")+"   ₱%d    ·    "%g.ext.rental()+due,0,414,805,45,21,g.GOLD)
		label(t("Magbayad sa bahay. May dagdag na tiwala kung maagap. May kaltas na 2 sa tiwala pag lumampas.","Pay at home. Earn extra trust for paying on time. Missing the deadline costs 2 trust."),0,462,788,63,16)
		btn(t("Magbayad","Pay rent"),0,548,248,rent,true,not home or state.paid or g.coins<g.ext.rental())
		btn(t("Mga raket","Jobs"),264,548,232,open.bind("work"))
	else:
		label(t("Sariling misyon","Personal mission")+"   ·   "+pair(ROLES[g.player_role],6),0,418,786,52,21,g.GOLD)
		label(pair(ROLES[g.player_role],8),0,480,780,92)

func wait_menu():
	g.close_modal()
	g.choose_time()

func manual_save():
	g.close_modal()
	g.save_progress()

func sleep_home():
	if g.world.kind!=g.origin().room:return
	if state.fear>=70 or g.vigil.estate.x.haunt>=70:
		g.expansion.iv.nightmare()
		return
	finish_sleep()
func finish_sleep():
	new_day()
	state.energy=cap()
	state.fear=0
	state.battery=6
	state.cool=0
	state.buff=0
	state.boost=0
	tired=false
	g.expansion.play_action("sleep")
	g.game_minutes=420
	g.close_modal()
	g.sync_time()
	g.update_world()
	save()
	g.mission.sounds.play("dawn")
	toast(t("Magandang umaga! Araw ","Good morning! Day ")+str(state.day))

func rent():
	if (g.player_role!="Raketero" and g.city.s.house=="") or state.paid or g.world.kind!=g.origin().room or g.coins<g.ext.rental():return
	g.ext.award("rent")
	g.coins-=g.ext.rental()
	g.ext.x.arrears=0
	state.paid=true
	earn(40,1 if state.late else 4,t("May-ari","Landlord"))
	save()
	open("day")

func work():
	var r=ROLES[g.player_role]
	var done:bool=state.personal==2
	label(pair(r,6)+"    ·    "+(t("Tapos","Done") if done else "₱600   /   50 XP"),0,69,805,36,21,g.GOLD)
	label(pair(r,8),0,104,789,57,16)
	if not done:
		var place:String=r[4+state.personal]
		btn((t("Kunin","Collect") if state.personal==0 else t("Tapusin","Finish"))+"   ·   "+g.district.label(place),0,167,376,personal,true,place!=g.world.kind)
	else:label(t("Mas mabilis na magagamit muli ang kakayahan mo.","Your ability now recharges faster."),0,164,790,42,17,g.MINT)
	label(t("Arawang trabaho   /   isang beses bawat araw","Paid work   /   once per day"),0,218,800,38,18,g.MINT)
	for i in JOBS.size():
		var j=JOBS[i]
		var y:=262+i*71
		rule(y)
		label(pair(j,2)+"    ·    "+g.district.label(j[0]),0,y+2,542,31,17)
		label("%s   +%d   ·   %d h   ·   −%d %s"%[j[1]+("  %02d–%02d"%g.expansion.SHIFTS[i]),state.friends.get(j[1],0),j[6],j[5],t("lakas","energy")],0,y+30,552,31,15,g.MUTED)
		var completed:bool=j[0] in state.jobs
		btn(t("Tapos","Done") if completed else t("Trabaho","Work")+"   ₱%d"%pay(j),575,y+13,224,g.ext.start_job.bind(i),false,completed or not g.expansion.on_shift(i) or g.world.kind!=j[0] or state.energy<j[5])
	label(t("Pumunta sa lugar at buksan ang R para magtrabaho. Mas malaki ang kita kapag suki.","Open R at the listed location to work. Regulars receive a pay bonus."),0,549,798,60,16,g.MUTED)

func pay(j) -> int:
	return roundi(j[4]*g.ext.wage()*(1.25 if 5 in state.skills else 1.0))+mini(80,int(state.friends.get(j[1],0))*10)

func job(i:int):
	var j=JOBS[i]
	if not g.expansion.on_shift(i) or j[0] in state.jobs or g.world.kind!=j[0] or state.energy<j[5]:return
	state.jobs.append(j[0])
	g.coins+=pay(j)
	tiredness(-j[5])
	earn(18,2,j[1])
	hours(j[6])
	save()
	open("work")

func personal():
	var r=ROLES[g.player_role]
	if state.personal>=2 or g.world.kind!=r[4+state.personal]:return
	state.personal+=1
	if state.personal==2:
		g.coins+=600
		earn(50,3,g.district.label(g.world.kind))
	save()
	open("work")

func trading() -> bool:
	if g.world.kind in g.expansion.HOURS and g.expansion.closed(g.world.kind):return false
	if is_instance_valid(g.ext.view) and g.ext.view.level>=2 and g.world.kind in ["store","botika","hardware","kapehan"]:return false
	return g.world.kind in ["store","botika","hardware","kapehan","net","terminal","med_rx"]

func price(id:String) -> int:
	var base:int=ITEMS.MEDICINE[id] if id in ITEMS.MEDICINE else GOODS[id][0]
	var rx=.75 if is_instance_valid(g.world) and g.world.kind=="med_rx" and g.expansion.x.get("ward_rx","")==id else 1.
	return maxi(1,roundi(base*rx*(.8 if 4 in state.skills else 1.)*(.9 if state.rep>=10 else 1.)))

func pharmacy():
	var supplies=g.kit.inventory
	var available:=trading()
	label(t("Botika ng ospital","Hospital pharmacy") if g.world.kind=="med_rx" else t("Botika ni Ate Tess","Ate Tess’s Pharmacy"),0,73,435,41,23,g.GOLD)
	label(g.expansion.iv.carry_label(),536,73,259,41,17,g.MINT).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	label(t("Ang binili mo ay mapupunta sa Bag. Gamitin dito o dalhin sa biyahe.","Purchases go in your bag. Use them now or carry them with you.") if available else t("Sarado ang bilihan habang may bagyo.","Sales are suspended during the storm."),0,117,795,40,17,g.MINT)
	var y:=166
	for id in ITEMS.MEDICINE:
		var data:Array=ITEMS.ITEMS[id]
		var count:int=supplies.extra.get(id,0)
		var cost:=price(id)
		var full:bool=g.expansion.iv.load_weight()+g.expansion.iv.weight(id)>g.expansion.iv.capacity()
		rule(y)
		g.menu_rule(panel,Rect2(1,y+17,68,69),Color("#1f3d40"))
		g.mission.item(panel,data[0],Vector2(35,y+51),1.62)
		label(("Rx   " if g.world.kind=="med_rx" and g.expansion.x.ward_rx==id else "")+g.tr(data[1])+"    ×%d"%count,85,y+8,391,33,19,g.GOLD)
		label(g.tr(data[2]),85,y+40,379,55,16,g.PAPER)
		var buy=btn(t("Bili","Buy")+"   ₱%d"%cost,483,y+29,147,buy_remedy.bind(id),available and not full and g.coins>=cost,not available or full or g.coins<cost,46)
		buy.name="Buy_"+id
		if full:buy.tooltip_text=t("Puno na ang bag.","Your bag is full.")
		elif g.coins<cost:buy.tooltip_text=t("Kulang ang barya.","Not enough money.")
		var use=btn(t("Gamitin","Use"),644,y+29,151,use_remedy.bind(id),false,count==0 or not needs_remedy(id),46)
		use.name="Use_"+id
		if count>0 and not needs_remedy(id):use.tooltip_text=t("Hindi pa kailangan.","Not needed now.")
		y+=104
	rule(y)
	label(g.expansion.community.vitals(),0,489,799,42,16,g.MINT)
	if g.world.kind=="med_rx":btn(t("Isara","Close"),0,547,389,g.close_modal)
	else:btn(t("Kausapin si Ate Tess","Talk to Ate Tess"),0,547,389,g.district.talk.bind("botika"))
	btn(t("Buksan ang bag","Open bag"),405,547,390,use_bag)

func needs_remedy(id:String) -> bool:
	match id:
		"fever":return g.expansion.x.ill
		"wrap":return g.expansion.x.injury>0
		"rehydrate":return g.city.s.thirst<100 or g.expansion.x.heat
	return false

func buy_remedy(id:String):
	if g.world.kind not in ["botika","med_rx"] or not trading() or id not in ITEMS.MEDICINE:return
	var actual=price(id)
	if not g.expansion.iv.can_carry(id) or not g.ext.spend(actual):return
	if g.world.kind=="med_rx":
		var c=g.expansion.community
		c.care.record(c,id,actual)
		if c.x.ward_rx==id:c.x.ward_rx=""
	g.kit.inventory.add_pickup(id)
	if is_instance_valid(g.counter_life):g.counter_life.purchase()
	save()
	open("shop")
	toast(t("Nailagay sa bag ang ","Added to bag  ·  ")+g.tr(ITEMS.ITEMS[id][1]))

func use_remedy(id:String):
	if not needs_remedy(id) or not remove_one(id):return
	var x=g.expansion.x
	if x.ward_rx==id:x.ward_rx=""
	var status:String
	match id:
		"fever":
			x.ill=false
			status=t("Wala ka nang lagnat.","Fever cleared.")
		"wrap":
			x.injury=0
			status=t("Magaling na ang pilay mo.","Sprain healed.")
		"rehydrate":
			g.city.s.thirst=minf(100.,g.city.s.thirst+45.)
			x.heat=false
			status=t("Tubig  %d%%","Hydration  %d%%")%g.city.s.thirst
	save()
	if g.kit.page=="bag":g.kit.show_bag()
	else:open("shop")
	toast(status)

func cafe():
	label("Kape ni Kiko",0,72,343,43,23,g.GOLD)
	label(t("Para sa biyahe","Takeaway"),395,74,400,41,18,g.MINT).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	label(t("Diretso sa Bag ang order mo. Puwede mo ring kainin o inumin dito.","Your order goes in your bag. Enjoy it here or take it with you.") if trading() else t("Sarado muna dahil sa bagyo.","Closed for the storm."),0,114,797,35,16,g.MUTED)
	var y:=155
	for id in ["coffee","bread","meal","tea"]:
		var count:int=g.kit.inventory.extra.get(id,0)
		var rec:Array=ITEMS.ITEMS[id]
		rule(y)
		g.menu_rule(panel,Rect2(1,y+13,63,63),Color("#44342b"))
		g.mission.item(panel,rec[0],Vector2(32,y+44),1.44)
		label(g.tr(rec[1])+"    ×%d"%count,82,y+8,377,34,19,g.GOLD)
		label(g.tr(rec[2]) if id!="coffee" else t("Bilis sa 45 s, +36 lakas","Speed for 45 s, +36 energy"),82,y+42,365,38,16,g.PAPER)
		btn(t("Umorder","Order")+"   ₱%d"%price(id),458,y+20,177,trade.bind(id,true),true,not trading() or g.coins<price(id),46).name="Order_"+id
		var use_label:=t("Inumin","Drink") if id in ["coffee","tea"] else t("Kainin","Eat")
		btn(use_label,650,y+20,145,consume.bind(id),false,count==0,46)
		y+=90
	rule(y)
	btn(t("Kausapin si Mang Kiko","Talk to Mang Kiko"),0,546,391,g.district.talk.bind("kapehan"))
	btn(t("Buksan ang bag","Open bag"),405,546,390,use_bag)

func shop():
	if g.world.kind=="kapehan":
		cafe()
		return
	if g.world.kind in ["botika","med_rx"]:
		pharmacy()
		return
	label(t("Sa palengke, kausapin ang tindero sa puwesto. Nasa Bayong ang iyong pinamili.","At the market, talk to each vendor at their stall. Purchases go into your market bag.") if g.world.kind=="palengke" else t("Magpalit ng gamit sa tindahan, terminal, botika, hardware, net shop o kapehan.","Trade at the store, terminal, pharmacy, hardware store, internet café or café."),0,68,802,64,17,g.MINT)
	for i in GOODS.size():
		var key:String=GOODS.keys()[i]
		var y:=145+i*79
		var count:int=g.kit.inventory.extra.get(key,0)
		var price_tag:=price(key)
		var details=[t("Bilis sa 45 s, +36 lakas","Speed for 45 s, +36 energy"),t("+28 lakas","+28 energy"),t("+75 lakas, −10 takot","+75 energy, −10 fear"),t("−35 takot","−35 fear"),t("+3 karga","+3 charge")][i]
		rule(y)
		tile_icon(ITEMS.ITEMS[key][0],1,y+10,51,count>0)
		label(g.tr(ITEMS.ITEMS[key][1])+"   ×%d"%count,68,y+3,251,30,17,g.GOLD)
		label(details,68,y+32,251,33,15,g.MUTED)
		btn(t("Bili","Buy")+" ₱%d"%price_tag,330,y+14,142,trade.bind(key,true),false,not trading() or g.coins<price_tag)
		btn(t("Benta","Sell")+" ₱%d"%int(GOODS[key][0]/2),483,y+14,155,trade.bind(key,false),false,not trading() or count==0)
		btn(t("Gamitin","Use"),650,y+14,146,consume.bind(key),count>0,count==0)
	label(t("May 10% diskuwento kapag 10 ang tiwala. Gamitin ang pagkain kahit saan.","10% off at 10 trust. You can use supplies anywhere."),0,548,794,47,16,g.MUTED)

func remove_one(id):
	var extra=g.kit.inventory.extra
	if not extra.has(id):return false
	extra[id]-=1
	if extra[id]<=0:
		extra.erase(id)
		g.kit.inventory.items.erase(id)
	else:g.kit.inventory.items[id]=extra[id]
	return true

func trade(id,buy):
	if g.world.kind in ["botika","med_rx"] or not trading() or not GOODS.has(id):return
	if g.world.kind=="kapehan" and (id=="cell" or not buy):return
	if buy:
		if not g.expansion.iv.can_carry(id) or g.coins<price(id):return
		g.coins-=price(id)
		g.kit.inventory.add_pickup(id)
		if is_instance_valid(g.counter_life):g.counter_life.purchase()
	elif remove_one(id):g.coins+=int(GOODS[id][0]/2)
	save()
	open("shop")

func consume(id,quick=false):
	if not GOODS.has(id):return
	if id=="cell" and state.battery>=6:
		toast(t("Puno ang baterya.","Fully charged."))
		return
	if not remove_one(id):return
	g.city.daily.eat(id)
	if is_instance_valid(g.gesture):g.gesture.perform("cell" if id=="cell" else "sip" if id in ["tea","coffee"] else "eat")
	tiredness(GOODS[id][1])
	fright(-GOODS[id][2])
	if id=="coffee":state.boost=45.0
	if id=="cell":state.battery=mini(6,state.battery+3)
	g.mission.sounds.play("coffee" if id!="cell" else "torch")
	save()
	if not quick:
		if g.kit.page=="bag":g.kit.show_bag()
		else:open("shop")
	toast("%s +%d   ·   %s −%d   ·   %s %d/6"%[t("Lakas","Energy"),GOODS[id][1],t("Takot","Fear"),GOODS[id][2],t("Karga","Charge"),state.battery])

func routes():
	var free:bool=g.ext.x.ride>0 or (g.player_role=="Drayber" and state.cool<=0)
	label(t("Sakayan sa bawat kalsada. May bus at tren din sa N.","Main roads have stops. Press N for bus and rail."),0,59,804,32,16,g.MINT)
	for i in D.ROUTE.size():
		var area:String=D.ROUTE[i]
		var y:=94+i*30
		var stops:=PackedStringArray()
		if area in D.DOORS:
			for key in D.DOORS[area]:
				stops.append(g.district.label(key)+(" ×" if key=="old" and not cases.school_open() else ""))
		var same:bool=area==g.world.kind
		var cost:=fare(area)
		rule(y)
		label(g.district.label(area),0,y,218,32,14,g.MINT if area==D.district(g.world.kind) else g.PAPER)
		var full="  /  ".join(stops)
		var summary=full
		if area in D.NEW_STREETS:summary=t("Tingnan sa mapa   [M]","Open the map   [M]")
		elif stops.size()>4:summary="  /  ".join(stops.slice(0,3))+"    +%d"%(stops.size()-3)
		var destinations=label(summary,218,y,453,30,13,g.MUTED)
		destinations.autowrap_mode=TextServer.AUTOWRAP_OFF
		destinations.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		if full!=summary and full!="":
			destinations.mouse_filter=Control.MOUSE_FILTER_PASS
			destinations.tooltip_text=full
		btn(t("Dito","Here") if same else (t("Libre","Free") if free else "₱%d"%cost),684,y+1,115,ride.bind(area),same,same or g.world.kind not in D.ROUTE or cost>g.coins or g.city.road.driving,28)
	label(t("Lumabas para sumakay. Ang × ay sarado pa. Libre ang paglalakad.","Go outside to ride. × means locked. Walking is free."),0,576,790,39,15,g.MUTED)

func fare(area:String) -> int:
	if g.ext.x.ride>0:return 0
	if g.player_role=="Drayber" and state.cool<=0:return 0
	return 6+4*absi(D.ROUTE.find(g.world.kind)-D.ROUTE.find(area))

func ride(area:String):
	if g.district.travelling or g.city.road.driving or g.world.kind not in D.ROUTE or area not in D.ROUTE or area==g.world.kind:return
	var cost:=fare(area)
	if cost>g.coins:return
	if cost>0:
		g.district.show_trip(area,cost,true)
		return
	if g.ext.x.ride==0:state.cool=g.ext.cooldown()
	g.coins-=cost
	g.mission.sounds.play("motor",-4)
	g.close_modal()
	g.district.alight(area)
	save()

func guide():
	var text_pairs=[
	["WASD  /  Shift","Hawakan ang Shift para tumakbo. Kapag pagod, mabilis pa rin ang lakad.","Hold Shift to run. When tired, you still walk faster."],
	["E  /  Enter","Makipag-usap, siyasatin o pumasok sa pinto.","Talk, examine a clue or enter a door."],
	["R  /  F","Buksan ang tala o gamitin ang sariling kakayahan.","Open this journal or use your unique ability."],
	["T  /  G","Gamitin ang napiling kagamitan o tingnan ang mga multo.","Use the equipped tool or read the spirit journal."],
	["Q  /  J  /  Tab","Pangunahing kaso, mga pabor at ebidensiya ni Elena.","Main case, errands and Elena’s evidence."],
	["B  /  M","Bag at mapa. Pindutin ang orasan para maghintay.","Bag and map. Click the clock to wait."],
	["P  /  Space","Sumali sa court bago magtanghali. Diinan at bitawan para tumira.","Join at the court before noon. Hold and release to shoot."],
	["F5  /  Esc","I-save o magpahinga. May tatlong save slot.","Save or pause. There are three slots."],
	["75  /  90","Bumabagal sa takot. Sa 90, hindi makatakbo. Mag-ilaw o uminom ng salabat.","Fear slows walking and stops sprints at 90. Use a lamp or ginger tea."]]
	for i in text_pairs.size():
		var row=text_pairs[i]
		label(row[0],0,66+i*59,175,56,17,g.GOLD)
		label(pair(row,1),183,66+i*59,613,56,16)
		rule(123+i*59)

func prologue(i:int):
	opening=i
	if i==0:g.ext.x.reply=-1
	var story=[
	[t("Ang baha","The flood"),t("Noong gabing nilamon ng ilog ang San Isidro, gumuhit ng bilog ang mga drayber sa tabi ng bawat pangalang naihatid nila. Sa kabilang pahina, may mga batang wala pang bilog.","The night the river swallowed San Isidro, drivers drew circles beside the names of everyone they brought home. On the next page, some children still had none.")],
	[t("Ang huling pasada","The last run"),t("Bawat pamilyang nakauwi, naghulog ng barya sa lumang kahon ng pamasahe. Ipinambili nila ng gasolina ang kalahati. Ang natira, ipambabayad daw sa sinumang babalik para maghanap.","Each family that made it home dropped coins into an old fare box. Half paid for fuel. The rest was set aside for whoever would go back to search.")],
	[t("Suweldo ng kaluluwa","Wages of the soul"),t("‘Suweldo pa rin ba kung kaluluwa ang nagpapasahod?’ biro ng konduktor. SOUL-DO ang isinulat niya sa kahon. Kinaumagahan, nawala ang ikalawang pahina. Taon ang lumipas bago lumitaw ang unang itim na sobre.","‘Is it still a salary if a soul pays you?’ the conductor joked. He wrote SOUL-DO on the box, a play on suweldo, or pay. By morning the second page was missing. Years passed before the first black envelope appeared.")]]
	preload("res://scripts/first_rain.gd").new().begin(g,i,story)

func next_page():
	if is_instance_valid(g.modal) and g.modal.name=="Prologue":g.modal.advance()
	elif opening<3:prologue(opening+1)
	else:g.modal.advance()

func social(person:String,greeting:String,clip:String):
	if neighbors.heard_today(person) and not clip.begins_with("v75_story"):
		var ref=neighbors.story_key(person)
		if ref in neighbors.NAMES:clip="v75_story%d_%d"%[neighbors.NAMES.find(ref),int(state.talks[neighbors.chat_id(person)][1])-1]
	if person=="Bisita":
		var visitor=g.mission.card(t("Bisita","Visitor"),710,clip)
		neighbors.conversation(visitor,person,greeting)
		g.button(visitor,t("Paalam","Goodbye"),g.close_modal,true)
		return
	if not state.friends.has(person):state.friends[person]=0
	var box=g.mission.card(person,710,clip)
	box.add_theme_constant_override("separation",12)
	neighbors.conversation(box,person,greeting)
	g.expansion.recognize(box,person)
	var points:int=state.friends.get(person,0)
	var status=t("Kakilala","Acquaintance") if points<4 else t("Kaibigan","Friend")
	g.text(box,status+"   ·   "+t("Tiwala ","Trust ")+str(points),18,g.MINT)
	if points>=4 and not g.ext.x.visits.has(person):g.button(box,t("Makipagkuwentuhan","Spend time together"),g.ext.visit.bind(person),true)
	neighbors.options(box,person)
	if state.gift.get(person,0)!=state.day:
		var rolls=int(g.kit.inventory.extra.get("bread",0))+int(g.expansion.x.purchases.get("bakery0",0))
		var gift=g.button(box,t("Magbigay ng pandesal","Offer bread")+"   ×%d"%rolls,give.bind(person))
		gift.disabled=rolls<1
	else:g.text(box,t("Nakakuwentuhan mo na ngayong araw.","You spent time together today."),16,g.MUTED)
	g.button(box,t("Paalam","Goodbye"),g.close_modal,true)

func give(person):
	if state.gift.get(person,0)==state.day:return
	if g.expansion.x.purchases.get("bakery0",0)>0:g.expansion.x.purchases.bakery0-=1
	elif not remove_one("bread"):return
	state.gift[person]=state.day
	earn(5,2,person)
	if state.friends[person]>=4:
		tiredness(30)
		fright(-15)
	g.close_modal()
	save()
	toast(person+t("   ·   Salamat sa pandesal!   +2 tiwala","   ·   Thanks for the bread!   +2 trust"))

func contacts(page_num:=0):
	neighbors.directory(page_num)
