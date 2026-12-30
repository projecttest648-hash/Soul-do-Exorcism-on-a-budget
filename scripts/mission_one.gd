extends Node
## The first chapter has one forward-only progression. Map props and evidence
## are derived from it so a save cannot pay twice or lose an acquired clue.
const Story = preload("res://scripts/story_data.gd")
const Step = Story.Step
const Art = preload("res://scripts/case_art.gd")
const D=preload("res://scripts/district_data.gd")
const Audio = preload("res://scripts/case_sound.gd")
const Walk = preload("res://scripts/human_walk.gd")
const Spirits = preload("res://scripts/haunting.gd")
const World = preload("res://scripts/pixel_world.gd")
const Ball=preload("res://scripts/basketball.gd")
const Elena=preload("res://scripts/elena.gd")
const MIST=preload("res://scripts/court_mist.gdshader")
const GOLD := Color("#edc77b")
const MINT := Color("#91d8bb")
const MUTED := Color("#adc4bf")
const BENCH := Vector2(84,224)
const CENTER := Vector2(344,225)
const BOARD_MAIL := Vector2(445,64.5)
const WITNESS_SPOTS: Array[Vector2] = [Vector2(150,160),Vector2(182,160)]
const SEARCH := {
	"cabinet":[1,"Lumang kabinet",Vector2(147,172),Vector2(147,121),""],
	"carton":[2,"Karton",Vector2(509,301),Vector2(540,292),"crate"],
	"table":[4,"Sirang mesa",Vector2(236,231),Vector2(253,209),"key"],
	"folder":[8,"Nakataling folder",Vector2(488,166),Vector2(488,129),"file"]
}
const CONTACTS := {
	"hall":[Step.HALL,"dado"],"store":[Step.STORE,"nena"],
	"hardware":[Step.EDDIE,"eddie"],"junk":[Step.BOY,"boy"]
}
const ITEMS := {
	"phone":"DI-KILALANG NUMERO", "id":"ID NG VOLUNTEER   /   01", "page":"BASANG PAPEL   /   02", "file":"TALAAN NG PAGLIKAS", "letter":"SULAT NG MGA BATA   /   04",
	"receipt":"RESIBO", "key":"SUSI", "school":"LUMANG PAARALAN", "secret":"LIHIM NA LITRATO", "voice":"TINIG SA DILIM"
}
var game
var sounds := Audio.new()
var voice:=preload("res://scripts/cast_voice.gd").new()
var heard := false
var found := 0
var teaser_pending := false
var locked := false
var points := {}
var props: Node2D
var court_ball:Ball
var ball_glint:Node2D
var blackout: ColorRect
var power_tween:Tween
var power:=1.0
var scene_id := ""
var line_id := 0
var when_done: Callable
var choices: Array[Button] = []
var witnesses := {}
var heard_counting := false
var visible_ui: Array[Control] = []

func _ready() -> void:
	add_child(sounds)
	voice.name="CharacterVoice"
	add_child(voice)

const WALKED := 1
const MAP_OPENED := 2
const QUEST_OPENED := 4
const BAG_OPENED := 8
const GUIDE_OFF := 16
var lessons := 0

func learned(flag: int) -> void:
	if game.quest_step < Step.DONE and (lessons & GUIDE_OFF)==0:
		lessons |= flag

func reset() -> void:
	lessons = 0
	heard = false
	found = 0
	teaser_pending = false

func clear_scene() -> void:
	voice.leave()
	locked = false
	scene_id = ""
	when_done = Callable()
	choices.clear()
	points.clear()
	witnesses.clear()
	visible_ui.clear()
	blackout = null
	power_tween=null
	power=1.0
	props = null
	court_ball=null
	ball_glint=null

func save_state() -> Dictionary:
	return {"rumor":heard,"found":found,"epilogue":teaser_pending,"xp":50 if game.quest_step==Step.DONE else 0,"souls":int(game.quest_step>=Step.PHOTO),"lessons":lessons}

func restore(data: Dictionary) -> void:
	reset()
	var old := int(data.get("quest",0))
	if int(data.get("version",0)) < 6:
		var legacy := [Step.HALL,Step.STORE,Step.FIRST,Step.BOY,Step.ELENA,Step.REPORT,Step.DONE]
		game.quest_step = legacy[clampi(old,0,legacy.size()-1)]
		heard = game.quest_step > Step.HALL
	else:
		game.quest_step = clampi(old,Step.HALL,Step.DONE)
		var state = data.get("case",{})
		if state is Dictionary:
			lessons = clampi(int(state.get("lessons",0)),0,31)
			heard = bool(state.get("rumor",false))
			found = int(state.get("found",0)) & 7
			teaser_pending = game.quest_step==Step.DONE and bool(state.get("epilogue",false))
	if game.quest_step >= Step.ELENA: found = 15
	if game.quest_step < Step.SEARCH: found = 0
	rebuild_clues()

func rebuild_clues() -> void:
	game.clues.clear()
	for threshold in [Step.FIRST,Step.EDDIE,Step.BOY,Step.ELENA]:
		if game.quest_step >= threshold: game.clues.append(game.clues.size())

func destination() -> String:
	if game.quest_step>=Step.DONE: return ""
	return Story.TASKS[game.quest_step][2]

func needs_host() -> bool:
	return game.world.kind==destination() and game.quest_step in [Step.HALL,Step.STORE,Step.EDDIE,Step.BOY,Step.REPORT]

func remaining() -> String:
	var todo:=PackedStringArray()
	for entry in SEARCH.values():
		if entry[0]!=8 and not (found & entry[0]): todo.append(tr(entry[1]))
	return ", ".join(todo)

func objective() -> String:
	var step: int = game.quest_step
	if step==Step.DONE and not teaser_pending: return game.life.cases.objective()
	if step != Step.DONE:
		if D.extra(game.world.kind): return "Bumalik sa kanto. Sundan ang kalsada pakaliwa o sumakay sa TODA sa gabi."
		if game.current_screen=="apartment_map": return "Sundin ang daan pakanan papunta sa kanto."
		if game.current_screen=="interior" and game.world.exits.has("rest"): return "Lumabas ng bahay at sundin ang daan pakanan papunta sa kanto."
	if step in [Step.FIRST,Step.ELENA] and not game.time_button.is_night:
		return "Sa gabi mo lang maririnig ang bola. Pindutin ang orasan para maghintay." if step == Step.FIRST else "Sa gabi lang makikita si Elena. Pindutin ang orasan para maghintay."
	if step == Step.SEARCH:
		if found==7: return "Buksan ang nakataling folder sa kanang itaas ng junk shop."
		if game.world.kind=="junk": return tr("Kulang pa")+"  ·  "+remaining()
		if found!=0: return tr("Balikan ang junk shop. Kulang pa ang mga ito.")+" "+remaining()
	if teaser_pending: return "Umalis sa hall para makita ang huling eksena."
	return Story.OBJECTIVES[step]

func advance(to: int) -> void:
	if game.quest_step+1 != to: return
	game.quest_step = to
	rebuild_clues()
	refresh_props()
	game.refresh_quest_drawer()
	unlock()
	game.save_progress(true)

# One small pointer, shared with the map. A glint already marks pickups.
func route_point() -> Vector2:
	if game.quest_step==Step.DONE: return game.life.cases.route()
	var area:=destination()
	if area=="": return Vector2.INF
	var kind:String=game.world.kind
	if kind=="apartment_map": return Vector2(653,205)
	if kind=="hub": return game.world.exits[area]
	if kind in D.DOORS: return Vector2(28,202)
	if kind!=area: return game.world.exits.exit
	if needs_host():
		var host=game.indoor_residents.people[0]
		return host.feet.position
	match game.quest_step:
		Step.ENVELOPE,Step.PAY: return Vector2(445,121)
		Step.FIRST,Step.ELENA:
			if not game.time_button.is_night: return Vector2.INF
			return BENCH if game.quest_step==Step.ELENA else CENTER
		Step.PAPER: return CENTER
		Step.PHOTO: return BENCH
		Step.SEARCH:
			for entry in SEARCH.values():
				if not (found & entry[0]): return entry[2]
	return Vector2.INF

func host_message(fallback: String) -> Array:
	# Keep the greeting and the corresponding take together as the quest advances.
	if game.interior_name=="hall":
		match game.quest_step:
			Step.ENVELOPE: return ["Balikan ang board sa kanan ko.","host_board"]
			Step.REPORT: return ["May itatanong ka tungkol sa paaralan?","host_report"]
			Step.PAY: return ["Kunin ang bayad sa sobre sa kanan ko.","host_pay"]
			Step.DONE: return ["Salamat sa pakikinig kay Elena.","host_done"]
	if game.interior_name=="junk" and game.quest_step==Step.SEARCH:
		return ["Dito mo puwedeng suriin ang mga gamit.","host_search"]
	if game.interior_name=="store" and game.quest_step==Step.FIRST:
		return ["Kailangan ka sa court. Nasa iyo pa ba ang ID?","host_first"]
	return [fallback,"host_"+game.interior_name]

func on_map() -> void:
	if game.current_screen=="hub":
		if teaser_pending:
			finale()
			return
		if not heard and game.quest_step==Step.HALL:
			rumor()
			return
	if game.current_screen=="court":
		if game.quest_step==Step.ELENA:
			var elena = game.haunting.spirits.elena
			elena.anchor = BENCH
			elena.holder.position = BENCH
		if game.quest_step in [Step.PAPER,Step.PHOTO]: lights_out()
	refresh_props()
	sync_time()

func sync_time() -> void:
	if game.current_screen!="court": return
	var night: bool = game.time_button.is_night
	if is_instance_valid(props) and game.quest_step==Step.FIRST: props.visible = night
	if is_instance_valid(blackout): apply_power(power)

func item(parent: Node, kind: String, at: Vector2, factor := 1.0) -> Node2D:
	var obj := Art.new(kind)
	obj.position = at
	obj.scale = Vector2.ONE*factor
	parent.add_child(obj)
	return obj

func marker(id: String, label: String, stand: Vector2, at: Vector2, icon: String, reach := 39.0) -> void:
	points[id] = [stand,reach]
	game.world.place_names[id] = label
	if icon=="ball":
		court_ball=Ball.new(7.5,30.0,true)
		court_ball.position=at
		props.add_child(court_ball)
		ball_glint=item(props,"glint",at+Vector2(0,-23),0.68)
		return
	if icon=="pinned_mail":
		item(props,icon,at)
		item(props,"glint",at+Vector2(8,-6.5),0.5)
		return
	if icon != "":
		var size: float = {"crate":0.81,"key":0.55}.get(icon,0.6)
		item(props,icon,at,size)
	if id!="elena" and (id!="folder" or found==7): item(props,"glint",at+Vector2(0,-15),0.86)

func refresh_props() -> void:
	points.clear()
	if is_instance_valid(props):
		props.hide()
		props.queue_free()
	props = Node2D.new()
	props.name = "MissionEvidence"
	props.z_index = 594
	game.world.add_child(props)
	var step: int = game.quest_step
	match game.world.kind:
		"hall":
			if step in [Step.HALL,Step.ENVELOPE,Step.PAY]:
				if step == Step.HALL: item(props,"pinned_mail",BOARD_MAIL)
				else: marker("mail","Kunin ang bayad" if step==Step.PAY else "Buksan ang itim na sobre",Vector2(445,121),BOARD_MAIL,"pinned_mail",45)
		"junk":
			if step == Step.SEARCH:
				for key in SEARCH:
					var entry: Array = SEARCH[key]
					if found & entry[0]: continue
					marker(key,entry[1],entry[2],entry[3],entry[4])
		"court":
			match step:
				Step.FIRST: marker("ball","Sundan ang tunog",CENTER,CENTER,"ball",62)
				Step.PAPER: marker("paper","Pulutin ang papel",CENTER,CENTER,"page",53)
				Step.ELENA: marker("elena","Kausapin si Elena",BENCH,BENCH,"",47)
				Step.PHOTO: marker("photo","Tingnan ang litrato",BENCH,Vector2(68,224),"secret",47)

func action_at(at: Vector2) -> String:
	if locked: return ""
	if game.current_screen=="court" and game.quest_step in [Step.FIRST,Step.ELENA] and not game.time_button.is_night: return ""
	var nearest := INF
	var result := ""
	for id in points:
		var d := at.distance_to(points[id][0])
		if d < points[id][1] and d < nearest:
			result = id
			nearest = d
	return result

func interact(id: String) -> bool:
	if id in ["board","npc"] and game.current_screen=="interior":
		var area: String = game.interior_name
		if area=="hall" and game.quest_step==Step.REPORT:
			say("report",advance.bind(Step.PAY))
		elif CONTACTS.has(area) and game.quest_step==CONTACTS[area][0]:
			if area=="hall": game.board_visited=true
			say(CONTACTS[area][1],advance.bind(game.quest_step+1))
		else:
			var person = game.indoor_residents.people[0]
			var message := host_message(person.greeting)
			if area=="hall" and game.quest_step==Step.ENVELOPE:
				message=["Nasa board sa kanan ang sobre mo.","host_envelope"]
			elif game.quest_step==Step.HALL and area!="hall":
				message=["Sa hall ka muna magtanong. Nandoon si Dado.","host_ask_"+area]
			else:
				message[0]=tr(message[0])+"\n\n"+tr(objective())
			game.info(person.display_name,message[0],game.close_modal,message[1])
		return true
	if not points.has(id): return false
	if action_at(game.pos*Vector2(6.88,3.84))!=id: return true
	match id:
		"mail": envelope()
		"ball": first_visit()
		"paper": say("paper",receive_page)
		"elena":
			var player:Vector2=game.actor.position*0.5
			var spirit=game.haunting.spirits.elena
			# Move clear of the player's name tag when approached from behind.
			var side:=1.0 if player.x<BENCH.x else -1.0
			var where:=Vector2(clampf(player.x+side*32,60,149),player.y)
			if absf(where.x-player.x)<26: where.x=player.x+32
			game.world.create_tween().tween_property(spirit,"anchor",where,0.36).set_trans(Tween.TRANS_SINE)
			lights_out(true)
			say("meeting",choose_response)
		"photo": say("photo",advance.bind(Step.REPORT))
		"folder":
			if found!=7: game.info("Nakataling folder",tr("Kulang pa")+"  ·  "+remaining(),game.close_modal)
			else: say("folder",collect.bind(id))
		_:
			if SEARCH.has(id): say(id,collect.bind(id))
	return true

func receive_page() -> void:
	if game.world.kind!="court" or game.quest_step!=Step.PAPER: return
	advance(Step.EDDIE)
	lights_return()
	# World ownership removes the fog immediately when leaving the court.
	var fog:=ColorRect.new()
	fog.name="CourtMist"
	fog.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fog.size=World.S
	fog.z_index=590
	var mat:=ShaderMaterial.new()
	mat.shader=MIST
	mat.set_shader_parameter("origin",CENTER/World.S)
	fog.material=mat
	game.world.add_child(fog)
	sounds.play("wind")
	var t:=fog.create_tween()
	t.tween_method(func(age:float): mat.set_shader_parameter("age",age),0.0,3.9,3.9)
	t.tween_callback(fog.queue_free)

func collect(id: String) -> void:
	found |= int(SEARCH[id][0])
	if id=="folder":
		advance(Step.ELENA)
	else:
		refresh_props()
		game.refresh_quest_drawer()
		unlock()
		game.save_progress(true)

# A story panel owns input until its last line or a deliberate choice.
func lock() -> void:
	if locked: return
	locked = true
	game.kit.track()
	for c in game.ui.get_children():
		if c is Control and c.visible:
			visible_ui.append(c)
			c.hide()
	game.update_sprite(false)

func dismiss() -> void:
	choices.clear()
	if is_instance_valid(game.modal): game.modal.hide()
	game.close_modal()

func unlock() -> void:
	dismiss()
	locked = false
	scene_id = ""
	when_done = Callable()
	for c in visible_ui:
		if is_instance_valid(c): c.show()
	visible_ui.clear()
	game.refresh_quest_drawer()
	game.update_world()

func handle_key(key: Key) -> bool:
	if not locked: return false
	if choices.is_empty(): return true
	var focus := get_viewport().gui_get_focus_owner()
	var i := maxi(0,choices.find(focus))
	if key in [KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_TAB]:
		choices[posmod(i+(-1 if key in [KEY_UP,KEY_W] else 1),choices.size())].grab_focus()
	elif key in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		choices[i].pressed.emit()
	elif key==KEY_ESCAPE and scene_id=="offer":
		unlock()
	return true

func option(parent: Control, title: String, action: Callable, primary := true) -> Button:
	var b: Button = game.button(parent,title,action,primary)
	choices.append(b)
	return b

func say(key: String, done: Callable) -> void:
	lock()
	scene_id = key
	line_id = 0
	when_done = done
	show_line()

func next_line() -> void:
	dismiss()
	line_id+=1
	if line_id<Story.SCENES[scene_id].size():
		show_line()
	else:
		var finish := when_done
		when_done = Callable()
		scene_id = ""
		finish.call()

func portrait(parent: Control, who: String) -> void:
	var space := PanelContainer.new()
	space.custom_minimum_size = Vector2(120,118)
	space.add_theme_stylebox_override("panel",game.style(Color("#1b3437"),Color("#3a5953"),0))
	parent.add_child(space)
	game.Silay.attach(space,"portrait")
	var npc: Sprite2D
	match who:
		"Bogs","Jepoy":
			npc = Art.witness(who,91,Vector2.DOWN)
		"Dado","Aling Nena","Mang Eddie","Mang Boy":
			npc = Walk.new(["Aling Nena","Dado","Mang Eddie","Mang Boy"].find(who),92)
		"you":
			# A dialogue portrait uses the dressed frames without the in-world rain controller.
			npc = Sprite2D.new()
			npc.texture = game.avatar.texture
			npc.hframes = game.avatar.hframes
			npc.vframes = game.avatar.vframes
			npc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			npc.frame = 1
			npc.offset.y = 32-game.frame_baseline(1)
			npc.scale = Vector2.ONE*92.0/game.player_sprite_height()
		"Elena":
			var face:=Elena.new(true)
			face.change(game.haunting.spirits.elena.body.mood)
			face.position=Vector2(60,59)
			space.add_child(face)
			return
		"voice":
			var icon:=Ball.new(36.0,52.0)
			icon.position=Vector2(60,59)
			space.add_child(icon)
			return
		_:
			item(space,who,Vector2(60,59),2.6)
			return
	npc.position = Vector2(60,108)
	space.add_child(npc)
	game.vigil.atmosphere.expression(space,npc,scene_id,line_id)

func ask_witnesses(counting: bool) -> void:
	heard_counting=counting
	next_line()

func dialogue_cue() -> String:
	if scene_id=="rumor" and line_id>=4:
		var alternate := heard_counting or line_id>=7
		return "v75_rumor"+str(line_id-4+(3 if alternate else 0))
	var key := scene_id+str(line_id)
	if Story.SCENES[scene_id][line_id][0]=="you": key += "_"+game.player_role
	return key

func show_line() -> void:
	dismiss()
	var lines: Array = Story.SCENES[scene_id]
	var line: Array = lines[line_id]
	if scene_id=="rumor" and heard_counting and line_id in [4,5,6]:
		line=Story.RUMOR_OTHER[line_id-4]
	var who: String = line[0]
	var cue: String = line[2]
	var title: String = ITEMS.get(who,who)
	if who=="you": title = game.player_name
	if who=="file" and scene_id=="eddie": title="SALAYSAY   /   03"
	if cue=="eddie":
		title="Mang Eddie"
		cue="incoming"
	if cue in ["incoming","sms"]:
		voice.after_phone(dialogue_cue(),sounds.play(cue))
	else:
		if cue!="": sounds.play(cue)
		voice.speak(dialogue_cue())
	if cue=="flicker":
		flicker()
		if scene_id=="accept": sounds.play("wind")
	if cue=="appear":
		var player: Vector2 = game.pos*Vector2(6.88,3.84)
		game.haunting.add_elena(player+Vector2(36 if player.x<=CENTER.x else -36,0))
	# Respond to the completed handover, not to picking up the clue or selecting a choice.
	if who=="Elena" and scene_id in ["gentle","evidence"]:
		game.haunting.comfort_elena()
		sounds.play("release",-5)
		game.audio.peaceful=true
		lights_return()
	if scene_id=="twist" and line_id==1:
		game.haunting.spirits.elena.body.change(Elena.Mood.LISTENING)
	if scene_id=="rumor":
		for id in witnesses:
			witnesses[id].modulate = Color(1.55,1.45,1.22) if who==id else Color.WHITE
			witnesses[id].get_node("Pointer").visible = who==id
	game.modal = Control.new()
	game.modal.size = Vector2(1376,768)
	game.ui.add_child(game.modal)
	var high: bool = game.actor.position.y>564 and game.current_screen!="hub"
	var frame: PanelContainer = game.panel(game.modal,Rect2(103,32 if high else 571,1170,159))
	frame.add_theme_stylebox_override("panel",game.Silay.slate(18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",22)
	frame.add_child(row)
	portrait(row,who)
	var body: VBoxContainer = game.column(row,7)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var heading: Label = game.text(body,title,19,GOLD)
	heading.add_theme_font_override("font",game.Silay.bold())
	if who=="you": heading.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var red := who=="secret" and line_id==1
	game.text(body,line[1],22,Color("#ff9081") if red else Color("#f1f0e4"))
	var edge: VBoxContainer = game.column(row,12)
	edge.custom_minimum_size.x = 151
	edge.alignment = BoxContainer.ALIGNMENT_CENTER
	if scene_id=="rumor" and line_id==3:
		edge.custom_minimum_size.x=246
		for index in 2:
			var question := option(edge,tr(["Saan mo nakita?","Ano’ng narinig mo?"][index]),ask_witnesses.bind(index==1),index==0)
			question.add_theme_font_size_override("font_size",16)
		choices[0].grab_focus()
		return
	var page: Label = game.text(edge,"001    •    %02d / %02d" % [line_id+1,lines.size()],14,MINT)
	page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := option(edge,game.vigil.hint(5)+"  "+tr("Ituloy"),next_line)
	b.add_theme_font_size_override("font_size",16)

func card(title: String, width: float, clip := "") -> VBoxContainer:
	var v: VBoxContainer = game.modal_box(title,clip)
	var panel: PanelContainer = v.get_parent()
	var center := CenterContainer.new()
	center.size = game.modal.size
	game.modal.add_child(center)
	panel.custom_minimum_size.x = width
	panel.reparent(center,false)
	return v

func envelope() -> void:
	lock()
	dismiss()
	sounds.play("paper")
	var pay: bool = game.quest_step==Step.PAY
	scene_id = "pay" if pay else "offer"
	var v := card("TAPOS ANG MISYON 001" if pay else "MISYON 001   /   KUMPIDENSIYAL",642,scene_id)
	v.add_theme_constant_override("separation",14)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",17)
	v.add_child(row)
	var slot := Control.new()
	slot.custom_minimum_size = Vector2(68,58)
	row.add_child(slot)
	item(slot,"envelope",Vector2(34,29),2.0)
	var caption: VBoxContainer = game.column(row,4)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	game.text(caption,"ANG ILAW SA COURT",22,MINT)
	game.text(caption,tr("Para kay %s   ·   Hindi kilala ang nagpadala") % game.player_name,16,MUTED)
	game.text(v,"Magaling. Pinili mong makinig sa halip na matakot. Isa na ang nakapagpahinga. Marami pa silang naghihintay." if pay else "May kaluluwang hindi makaalis sa court. Alamin kung bakit siya nananatili. Huwag mo siyang sasaktan. Pakinggan mo siya.",21)
	game.text(v,(tr("GANTIMPALA")+"     ₱500") + ("                         — S." if pay else ""),21,GOLD)
	if pay:
		option(v,"TANGGAPIN ANG ₱500",pay_once)
	else:
		option(v,"TANGGAPIN ANG MISYON" if game.time_button.is_night else "TANGGAPIN AT MAGHINTAY NG 9 PM",accept)
		option(v,"MAMAYA NA",unlock,false)

func accept() -> void:
	if game.quest_step!=Step.ENVELOPE or game.world.kind!="hall": return
	if not game.time_button.is_night:
		game.game_minutes = 21*60.0
		game.sync_time()
	advance(Step.STORE)
	game.equip_for_quest()
	say("accept",unlock)

func choose_response() -> void:
	scene_id = "choice"
	var v := card("Elena Reyes",630)
	game.text(v,Story.SCENES.meeting[1][1],20,MINT)
	option(v,"BASAHIN ANG 12 PANGALAN",answer.bind("gentle"))
	option(v,"IPAKITA ANG ID AT SULAT",answer.bind("evidence"),false)

func answer(which: String) -> void:
	game.ending_choice = which
	say(which,say.bind("twist",farewell))

func pay_once() -> void:
	if game.quest_step!=Step.PAY: return
	sounds.play("save",-4)
	game.coins += 500
	game.life.earn(50,3,"Dado")
	game.quest_step = Step.DONE
	teaser_pending = true
	refresh_props()
	game.refresh_quest_drawer()
	game.save_progress(true)
	say("paid",summary)

func summary() -> void:
	scene_id = "reward"
	var outro=game.ext.outro()
	var v := card("TAPOS ANG MISYON 001",652,outro[0])
	game.text(v,"+ ₱500     /     + 50 XP",28,MINT)
	game.text(v,"Napayapang kaluluwa   1     /     Ebidensiya   4 sa 4",19)
	game.text(v,outro[1],19,MUTED)
	game.text(v,game.life.cases.elena_result(),17,MINT)
	option(v,"LUMABAS NG HALL",leave_hall)

func leave_hall() -> void:
	unlock()
	game.show_world(true)

func notebook() -> void:
	sounds.play("page",-4)
	var v := card("Kabanata 1   /   Kuwaderno",792)
	v.add_theme_constant_override("separation",12)
	game.text(v,tr("ANG ILAW SA COURT")+"      •      %d / 4" % game.clues.size(),20,MINT)
	game.text(v,objective(),18)
	if game.clues.is_empty(): game.text(v,"Wala pang nakuhang ebidensiya.",18,MUTED)
	for n in game.clues:
		game.text(v,"%02d    " % (int(n)+1)+tr(Story.CLUES[n]),18)
	if game.quest_step==Step.SEARCH:
		for key in SEARCH:
			var obj: Array=SEARCH[key]
			game.text(v,("✓   " if found & obj[0] else "–   ")+tr(obj[1]),16,MINT if found & obj[0] else MUTED)
	if game.quest_step>=Step.REPORT:
		game.text(v,"KUMPIDENSIYAL   /   LIHIM NA EBIDENSIYA",15,GOLD)
		game.text(v,"ANG NAWAWALANG PANGALAWANG LISTAHAN",19)
		game.text(v,Story.SCENES.photo[1][1],18,Color("#ff9081"))
	if game.quest_step==Step.DONE: game.text(v,"50 XP     /     "+tr("Napayapang kaluluwa   1     /     Ebidensiya   4 sa 4"),17,MINT)
	if game.mission_active(): game.text(v,tr("Opsyonal · Mga multo  %d/%d") % [game.cleared_spirits.size(),Spirits.SPIRIT_NAMES.size()],15,MINT)
	game.text(v,game.origin().note,15,MUTED)
	game.button(v,"BALIK SA LARO",game.close_modal,true)

# Short in-world animations. Bind each tween to the active map so switching
# scenes cancels any unfinished movement or effects.
func curtain(alpha: float, layer: int) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size = Vector2(1376,768)
	c.z_index = layer
	c.color = Color(0.005,0.025,0.05,alpha)
	game.art.add_child(c)
	return c

func flicker() -> void:
	if not game.vigil.prefs.flash:return
	var shade := curtain(0,585)
	var t := shade.create_tween()
	for a in [0.54,0.0,0.64,0.0]:
		t.tween_property(shade,"color:a",a,0.09)
	t.tween_callback(shade.queue_free)

func rumor() -> void:
	heard_counting=false
	for who in ["Bogs","Jepoy"]:
		var left: bool = who=="Bogs"
		var npc = Art.witness(who,game.world.adult_height(),Vector2.RIGHT if left else Vector2.LEFT)
		npc.name = who
		npc.position = WITNESS_SPOTS[0 if left else 1]
		npc.z_index = int(npc.position.y)
		game.world.add_child(npc)
		var pointer := item(npc,"glint",Vector2(0,-68),1.55)
		pointer.name="Pointer"
		witnesses[who]=npc
	say("rumor",walk_away)

func walk_away() -> void:
	heard = true
	for spot in WITNESS_SPOTS: game.population.stationary.erase(spot)
	for who in witnesses:
		var npc: Sprite2D = witnesses[who]
		npc.get_node("Pointer").hide()
		npc.modulate = Color.WHITE
		var t := npc.create_tween()
		var end := npc.position.x+(-91.0 if who=="Bogs" else 75.0)
		t.tween_method(move_witness.bind(npc),npc.position.x,end,1.95)
		t.tween_property(npc,"modulate:a",0.0,0.38)
		t.tween_callback(npc.queue_free)
	witnesses.clear()
	unlock()

func move_witness(x: float, npc: Sprite2D) -> void:
	var at: Vector2 = game.world.sidewalk(x,-1)
	npc.walk(at-npc.position)
	npc.position=at
	npc.z_index=int(at.y)

func apply_power(level:float) -> void:
	power=level
	var night:bool=game.time_button.is_night
	game.night_material.set_shader_parameter("lamp_power",power if night else 1.0)
	blackout.visible=night
	blackout.color.a=(1.0-power)*0.28
	for node in game.world.get_children():
		if node is World.BasketballCourt: node.set_lit(night and power>0.22)

func lights_out(audible:=false) -> void:
	if power_tween and power_tween.is_valid(): power_tween.kill()
	if not is_instance_valid(blackout): blackout=curtain(0,588)
	if audible:
		sounds.play("flicker")
		sounds.play("power",-2)
	apply_power(0.0)

func lights_return() -> void:
	if not is_instance_valid(blackout): return
	if power_tween and power_tween.is_valid(): power_tween.kill()
	power_tween=game.world.create_tween()
	power_tween.tween_method(apply_power,power,1.0,1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func first_visit() -> void:
	lock()
	ball_glint.hide()
	lights_out(true)
	var t:=court_ball.create_tween()
	var side:=1.0 if game.actor.position.x*0.5<=CENTER.x else -1.0
	var dx:=0.0
	for i in 3:
		var duration:float=[0.56,0.45,0.34][i]
		var distance:=duration*50.0
		t.tween_method(bounce_ball.bind(dx,distance,duration,side,i),0.0,1.0,duration)
		t.tween_callback(sounds.play.bind("ball"))
		dx+=distance
	t.tween_method(roll_ball.bind(dx,side),0.0,1.0,0.30)
	t.tween_callback(say.bind("count",first_fade))

func bounce_ball(u:float,start:float,distance:float,duration:float,side:float,index:int) -> void:
	var dx:=(start+distance*u)*side
	var height:=535.0*duration*duration*u*(1.0-u)
	court_ball.position=CENTER+Vector2(dx,0)
	court_ball.pose(height,-0.58+dx*0.098,1.0 if index==0 else u*duration/0.21)

func roll_ball(u:float,start:float,side:float) -> void:
	var dx:=(start+7.5*u*(2-u))*side
	court_ball.position=CENTER+Vector2(dx,0)
	court_ball.pose(0,-0.58+dx*0.098,u*1.42)

func first_fade() -> void:
	court_ball.create_tween().tween_property(court_ball,"modulate:a",0.0,0.38)
	game.haunting.dissipate("elena")
	var t: Tween = game.world.create_tween()
	t.tween_interval(Spirits.ELENA_FADE_SECONDS+0.1)
	t.tween_callback(advance.bind(Step.PAPER))

func farewell() -> void:
	lights_out(true)
	game.haunting.dissipate("elena")
	var t: Tween = game.world.create_tween()
	for n in range(3):
		t.tween_interval(0.48)
		t.tween_callback(sounds.play.bind("knock"))
	t.tween_interval(0.45)
	t.tween_callback(advance.bind(Step.PHOTO))

func finale() -> void:
	lock()
	if not game.time_button.is_night:
		game.game_minutes = 21*60.0
		game.sync_time()
	var jeep: Sprite2D = game.world.object("pinoy-props-v5.png",3,Vector2(59,283),Vector2(67,51))
	jeep.name = "LastRide"
	jeep.z_index = 593
	jeep.modulate=Color("#b7c8d6")
	var halo := Node2D.new()
	halo.z_index=594
	game.world.add_child(halo)
	item(halo,"shine",Vector2(35,271),0.82)
	item(halo,"shine",Vector2(48,272),0.92)
	var t := halo.create_tween()
	halo.modulate.a=0.0
	t.tween_property(halo,"modulate:a",1.0,0.32)
	t.tween_callback(sounds.play.bind("horn"))
	t.tween_interval(1.08)
	t.tween_callback(say.bind("jeep",fade_out))

func fade_out() -> void:
	var shade := curtain(0.0,640)
	var t := shade.create_tween()
	t.tween_property(shade,"color:a",1.0,1.0)
	t.tween_callback(end_card)

func end_card() -> void:
	scene_id = "end"
	game.modal = Control.new()
	game.modal.size=Vector2(1376,768)
	game.ui.add_child(game.modal)
	var v: VBoxContainer = game.column(game.modal,20)
	game.place(v,Rect2(363,237,650,306))
	for entry in [["KATAPUSAN NG KABANATA 1",22,GOLD],["SUSUNOD",15,MUTED],["ANG HULING PASAHERO",37,MINT]]:
		var l: Label = game.text(v,entry[0],entry[1],entry[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	option(v,"BALIK SA KANTO",return_to_street,false)

func return_to_street() -> void:
	teaser_pending = false
	game.save_progress(true)
	game.show_world(true)
	game.life.open("case")
