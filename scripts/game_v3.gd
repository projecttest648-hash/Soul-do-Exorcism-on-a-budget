extends Control
const D=preload("res://scripts/district_data.gd")
const District=preload("res://scripts/district.gd")
var district:=District.new()
var vigil=preload("res://scripts/vigil.gd").new()
var saves:=preload("res://scripts/ledger.gd").new()
var life:=preload("res://scripts/journey.gd").new()
const World = preload("res://scripts/pixel_world.gd")
const Story = preload("res://scripts/story_data.gd")
const Haunting = preload("res://scripts/haunting.gd")
const IndoorResidents = preload("res://scripts/indoor_residents.gd")
const Townsfolk = preload("res://scripts/townsfolk.gd")
# Minigames also access this motion API via g.HumanWalk.
const HumanWalk = preload("res://scripts/walk_frames.gd")
const QuestGuide = preload("res://scripts/quest_guide.gd")
const FieldKit = preload("res://scripts/field_kit.gd")
var kit := FieldKit.new()
var checklist: QuestGuide
const DailyOutfit = preload("res://scripts/daily_outfit.gd")
const FAST_WALK_MULTIPLIER := 1.65
const TitleAtmosphere = preload("res://scripts/title_atmosphere.gd")
const TitleTagline = preload("res://scripts/title_tagline.gd")
const Languages = preload("res://scripts/languages.gd")
const BarangayClock = preload("res://scripts/barangay_clock.gd")
const StreetGame = preload("res://scripts/street_game.gd")
var game_minutes := BarangayClock.START
var court_seconds := 3.2
var time_button: BarangayClock
var street_game: StreetGame
var area_time: Label
var language := "tl"
var current_screen := "title"
var player_name := "Dan"
var player_role := "Raketero"
var quest_step := 0
var board_visited := false
var intro_index := 0
var story_index := 0
var interior_name := ""
var world: Node2D
var clues: Array = []
var ending_choice := ""
var objective_label: Label
var quest_status: Label
var quest_player: Label
var haunting: Haunting
var indoor_residents: IndoorResidents
var population: Townsfolk
var nearby_resident: Townsfolk.Resident
var resident_message: PanelContainer
var resident_line: Label
var night_material: ShaderMaterial
var spirit_progress: Label
var cleared_spirits: Array[String] = []
const MissionOne = preload("res://scripts/mission_one.gd")
const Step = Story.Step
var mission := MissionOne.new()
var audio := preload("res://scripts/soundscape.gd").new()
## Native UI and exploration layer. Coordinates use a 1376 x 768 canvas.
const Silay=preload("res://scripts/silay.gd")
const GOLD := Color("#f5ce87")
const MINT := Color("#89e1c4")
const MUTED := Color("#aac2ca")
const PAPER := Color("#f4f0df")
const ROLES := ["Raketero","Albularyo","Drayber","Maya","Nico"]
const ROLE_SLUG := {"Raketero":"raketero","Albularyo":"albularyo","Drayber":"drayber","Maya":"maya","Nico":"nico"}
const DESCRIPTIONS := ["Diskarte at tapang. DIY vacuum at tsinelas.","Tawas, insenso at mga lumang orasyon.","Flashlight at buntot pagi. Kabisa ang kanto.","Barangay volunteer. Mapagmasid at mahinahon.","Night courier. Handang tumulong sa bawat gig."]
const NAMES := {"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Apartment","court":"Basketball Court"}
const NPCS := {"store":[0,Vector2(37.5,47.91)],"hall":[1,Vector2(50,41.4)],"hardware":[2,Vector2(50,37.5)],"junk":[3,Vector2(52.3,51.04)]}
var ui: Control
var art: Control
var modal: Control
var avatar: Sprite2D
var gesture
var actor: Node2D
var prompt: Button
var quest_drawer: PanelContainer
var quest_toggle: Button
var nearby := ""
var pos := Vector2(34,78)
var hub_pos := Vector2(50,79)
var facing := 0
var anim := 0.0
var coins := 120
var cache := {}
var foot_cache := {}
var player_height_cache := {}
var selected_label: Label

var ext=preload("res://scripts/season.gd").new()
var city=preload("res://scripts/city.gd").new()
var favor_note:Button
var expansion=preload("res://scripts/salina.gd").new()
func _ready() -> void:
	get_tree().auto_accept_quit=false
	language = Languages.setup()
	get_window().title = "Soul-do — " + TitleTagline.TAGLINES[language]
	district.game = self
	kit.game = self
	mission.game = self
	add_child(mission)
	mission.add_child(audio)
	audio.setup(self)
	saves.g=self
	mission.add_child(life)
	life.setup(self)
	ext.setup(self)
	expansion.setup(self)
	city.setup(self)
	mission.add_child(vigil)
	vigil.setup(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t := Theme.new()
	t.default_font_size = 20
	theme = t
	show_title()

func tex(file: String) -> Texture2D:
	if not cache.has(file):
		var loaded: Texture2D = load("res://assets/"+file)
		if "walk-v" in file:
			var img := loaded.get_image()
			img.resize(256,256,Image.INTERPOLATE_NEAREST)
			loaded = ImageTexture.create_from_image(img)
		cache[file] = loaded
	return cache[file]

func place(c: Control, r: Rect2) -> void:
	c.position = r.position
	c.size = r.size

func style(fill: Color, line := Color("#3b5556"), pad := 18) -> StyleBoxFlat:
	return Silay.skin(fill,line,pad)

func panel(parent: Node, r: Rect2) -> PanelContainer:
	var p := PanelContainer.new()
	place(p,r)
	p.add_theme_stylebox_override("panel",Silay.slate())
	Silay.attach(p,"panel")
	parent.add_child(p)
	return p

func column(parent: Node, gap := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation",gap)
	parent.add_child(v)
	return v

func text(parent: Node, content: String, font_size := 20, color := PAPER) -> Label:
	var l := Label.new()
	l.text = content
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",font_size)
	if is_instance_valid(modal) and modal.is_ancestor_of(parent) and font_size in range(17,24):l.add_theme_font_size_override("font_size",font_size+2*(vigil.prefs.type-1))
	if font_size>=25:l.add_theme_font_override("font",Silay.bold())
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func button(parent: Node, title: String, callback: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size.y = 48
	b.add_theme_font_size_override("font_size",19)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	Silay.dress(b,primary,9)
	audio.wire(b,primary)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func image(parent: Node, file: String, r: Rect2, contain := false) -> TextureRect:
	var im := TextureRect.new()
	im.texture = tex(file)
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if contain else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(im,r)
	parent.add_child(im)
	return im

func screen(screen_id: String, file := "", shade := 0.0) -> void:
	vigil.atmosphere.hide()
	if screen_id in ["title","menu"] and saves.active() and not mission.locked: save_progress(true)
	expansion.leave()
	city.leave()
	ext.leave()
	life.leave_area()
	kit.clear_scene()
	mission.clear_scene()
	for child in get_children():
		if child == mission: continue
		remove_child(child)
		child.queue_free()
	modal = null
	avatar = null
	prompt = null
	quest_drawer = null
	quest_toggle = null
	objective_label = null
	quest_status = null
	quest_player = null
	spirit_progress = null
	haunting = null
	indoor_residents = null
	population = null
	nearby_resident = null
	resident_message = null
	resident_line = null
	night_material = null
	time_button = null
	street_game = null
	area_time = null
	current_screen = screen_id
	art = Control.new()
	art.z_index = -1000
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	if file != "": image(art,file,Rect2(0,0,1376,768))
	if shade > 0:
		var dim := ColorRect.new()
		dim.size = Vector2(1376,768)
		dim.color = Color(0.015,0.04,0.06,shade)
		dim.z_index = 600
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(dim)
	ui = Control.new()
	ui.size = Vector2(1376,768)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)

func language_picker(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "LanguagePicker"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",6)
	parent.add_child(row)
	var group := ButtonGroup.new()
	for locale in ["tl","en"]:
		var pick := button(row,"Tagalog" if locale == "tl" else "English",change_language.bind(locale))
		pick.name = locale
		pick.toggle_mode = true
		pick.button_group = group
		pick.pressed.connect(pick.release_focus)
		pick.button_pressed = language == locale
		pick.custom_minimum_size = Vector2(116,36)
		pick.add_theme_font_size_override("font_size",15)
		pick.add_theme_stylebox_override("normal",style(Color("#10242bf5"),Color("#476465"),6))
		pick.add_theme_stylebox_override("hover",style(Color("#213d42"),MINT,6))
		pick.add_theme_stylebox_override("pressed",style(GOLD,GOLD,6))
		pick.add_theme_stylebox_override("hover_pressed",style(GOLD,GOLD,6))
		pick.add_theme_color_override("font_pressed_color",Color("#10242b"))
		pick.add_theme_color_override("font_hover_pressed_color",Color("#10242b"))
		pick.add_theme_color_override("font_focus_color",PAPER)
	return row

func change_language(locale: String) -> void:
	if language == locale: return
	mission.voice.leave()
	language = locale
	TranslationServer.set_locale(locale)
	get_window().title = "Soul-do — " + TitleTagline.TAGLINES[locale]
	if Languages.save(locale) != OK:
		push_warning("Could not save language preference")
	if is_instance_valid(quest_drawer):
		sync_time()
		update_world()

func show_title() -> void:
	screen("title")
	art.size = Vector2(1376,768)
	art.clip_contents = true
	# Fill the viewport past the narrow photographed border in the supplied artwork.
	var cover := image(art,"soul-do-title-cover-v12.jpg",Rect2(-14,-12,1404,792))
	cover.name = "TitleCover"
	cover.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var atmosphere := TitleAtmosphere.new()
	atmosphere.name = "TitleAtmosphere"
	atmosphere.attach_to(cover)
	art.add_child(atmosphere)
	atmosphere.set_meta("steady",not vigil.prefs.flash)
	art.add_child(TitleTagline.new())
	var start := button(ui,"SIMULAN ANG LARO",show_menu,true)
	start.name = "TitleStart"
	var normal = Silay.slate(11)
	normal.border_color=GOLD
	normal.set_border_width_all(2)
	start.add_theme_stylebox_override("normal",normal)
	start.add_theme_color_override("font_color",GOLD)
	start.add_theme_color_override("font_pressed_color",Color("#101e27"))
	place(start,Rect2(524,665,328,56))
	var enter := text(ui,"PINDUTIN ANG ENTER",12,PAPER)
	enter.autowrap_mode = TextServer.AUTOWRAP_OFF
	enter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place(enter,Rect2(548,728,280,22))
	place(language_picker(ui),Rect2(30,694,238,36))

func menu_caption(parent: Control, line: String, y: int, height: int, font_size: int, tint: Color) -> void:
	var caption := text(parent,"",font_size,tint)
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	place(caption,Rect2(0,y,parent.size.x,height))
	caption.text = line

func menu_rule(parent: Control, rect: Rect2, tint: Color) -> void:
	var line := ColorRect.new()
	line.color = tint
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(line,rect)
	parent.add_child(line)

func show_menu() -> void:
	screen("menu","",0.29)
	build_world("hub")
	Silay.attach(ui,"stage")
	var card := Panel.new()
	card.name = "MenuCard"
	var card_size := Vector2(472,650)
	place(card,Rect2((ui.size-card_size)/2,card_size))
	var frame := style(Color("#0d192bfc"),Color("#947d57"),0)
	frame.set_corner_radius_all(8)
	frame.set_border_width_all(2)
	frame.shadow_color = Color("#030913a6")
	frame.shadow_size = 24
	frame.shadow_offset = Vector2(0,7)
	card.add_theme_stylebox_override("panel",frame)
	ui.add_child(card)
	Silay.attach(card,"menu")
	var logo := TextureRect.new()
	logo.name = "MenuWordmark"
	logo.texture = TitleAtmosphere.WORDMARK
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(logo,Rect2(38,17,396,132))
	card.add_child(logo)
	card.add_child(TitleTagline.new(true))
	menu_caption(card,"ANG ILAW SA COURT",177,32,18,MINT)
	menu_caption(card,"May naghihintay sa court.\nNgayong gabi, may makikinig.",213,64,19,PAPER)
	menu_caption(card,"SIMULAN ANG RAKET",285,24,14,GOLD)
	for x in [50,328]:
		menu_rule(card,Rect2(x,298,94,1),Color("#796a47"))
	var actions := column(card,12)
	place(actions,Rect2(50,327,372,298))
	var start := button(actions,"BAGONG LARO",saves.show.bind("new"),true)
	var resume := button(actions,"MAGPATULOY",saves.show.bind("load"))
	resume.disabled = not saves.any_save()
	var controls := button(actions,"CONTROLS",vigil.controls)
	var back := button(actions,"BALIK SA TITLE",show_title)
	var leave := button(actions,life.t("ISARA ANG LARO","EXIT GAME"),_notification.bind(NOTIFICATION_WM_CLOSE_REQUEST))
	for b: Button in [start,resume,controls,back,leave]:
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size",17)
		b.custom_minimum_size.y = 50
	start.add_theme_color_override("font_focus_color",Color("#172527"))
	start.grab_focus()
	vigil.fade(card)

func start_intro(carry:=false) -> void:
	if not carry:
		player_role=ROLES[0]
		player_name=Story.ORIGINS[player_role].name
	vigil.reset()
	life.reset()
	ext.reset()
	city.reset()
	expansion.reset()
	game_minutes = BarangayClock.START
	court_seconds = 3.2
	quest_step = Step.HALL
	mission.reset()
	kit.reset()
	district.reset()
	board_visited = false
	clues.clear()
	cleared_spirits.clear()
	ending_choice = ""
	coins = 120
	intro_index = 0
	story_index = 0
	hub_pos = Vector2(50,79)
	show_character_select()

func chapter(step: int) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation",26)
	panel(ui,Rect2(32,22,648,54)).add_child(h)
	Silay.attach(h,"chapter",self,step)
	for i in range(3):
		var label := text(h,["01  CHARACTER","02  PINANGGALINGAN","03  PAPUNTANG KANTO"][i],15,GOLD if step == i else MUTED)
		label.custom_minimum_size.x = 180
		label.autowrap_mode = TextServer.AUTOWRAP_OFF

func dialogue(who: String, line: String, callback: Callable, cta := "SUSUNOD") -> void:
	var v := column(panel(ui,Rect2(64,564,1248,172)),8)
	text(v,who,15,GOLD)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation",28)
	v.add_child(h)
	text(h,line,22).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := button(h,cta,callback,true)
	b.custom_minimum_size.x = 260
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func origin() -> Dictionary:
	if not city.s.get("house","") in ROLES:return Story.ORIGINS[player_role]
	var data=Story.ORIGINS[player_role].duplicate()
	var chosen=Story.ORIGINS[city.s.house]
	for k in ["home","door","room"]:data[k]=chosen[k]
	return data

func doorstep() -> Vector2:
	var door: Vector2 = origin().door
	return (door+Vector2(0,9))/Vector2(6.88,3.84)

func show_origin_intro() -> void:
	screen("origin_intro")
	build_world(origin().room)
	chapter(1)
	text(panel(ui,Rect2(32,90,325,54)),origin().home,17,GOLD)
	pos = Vector2(50,58)
	facing = 0
	spawn_player()
	if intro_index==0 and ext.x.reply>=0:
		var note=life.t("Sino ang may hawak ng ikalawang pahina?","Who has the second page?") if ext.x.reply==0 else life.t("Tatlong talbog. Huwag lilingon.","Three bounces. Don’t look back.")
		text(panel(ui,Rect2(865,90,470,58)),note,16,MINT)
	var page: Array = origin().intro[intro_index]
	dialogue(page[0],page[1],advance_intro)
	audio.prologue(player_role,intro_index)

func advance_intro() -> void:
	intro_index += 1
	if intro_index == origin().intro.size(): story_index = 0; show_story()
	else: show_origin_intro()

func show_character_select() -> void:
	screen("character_select","",0.62)
	build_world("hub")
	preload("res://scripts/fitting.gd").new().build(self)

func show_story() -> void:
	screen("story")
	var last: bool = story_index == origin().opening.size()-1
	build_world("apartment_map" if last else origin().room)
	chapter(2)
	pos = doorstep() if last else Vector2(50,58)
	facing = 0
	spawn_player()
	var page: Array = origin().opening[story_index]
	if story_index==0: mission.voice.after_phone("sms",mission.sounds.play("sms"))
	else: mission.voice.speak("opening_"+player_role)
	dialogue(page[0],page[1],advance_story,"LUMABAS NG BAHAY" if last else "SUSUNOD")

func advance_story() -> void:
	story_index += 1
	if story_index == origin().opening.size(): pos = doorstep(); show_world(false)
	else: show_story()

var counter_life
func build_world(which: String,view:="") -> void:
	world = World.new()
	art.add_child(world)
	world.build(which,view)
	counter_life=preload("res://scripts/gawi.gd").new()
	world.add_child(counter_life)
	counter_life.setup(self)
	if world.unit:world.unit.bind_game(self)
	if world.wild:world.wild.estate=vigil.estate
	if which == "hub" and current_screen == "hub" and quest_step == Step.HALL and not mission.heard:
		world.add_night_light(Vector2(166,177),69,0.76)
	if which == "court" and quest_step >= Step.ELENA:
		world.add_night_light(Vector2(344,207),163.0,0.98)
		world.add_night_light(Vector2(351,60),12.0,1.1)
	var outdoors:bool = not world.is_indoor()
	var haunted := mission_active() and current_screen in ["hub","apartment_map","interior","court","district"]
	var haunted_store := haunted and which == "store"
	if haunted_store:
		world.add_night_light(Vector2(258,191),184.0,0.81)
		world.add_night_light(Vector2(430,164),118.0,0.65)
		world.add_night_light(Vector2(344,316),94.0,0.53)
	if outdoors or haunted_store or which in D.PORTS or which in ["bank","cemetery","campo_lane","wing_cemetery","subdi","woods","village","pier","drain"]:
		var darkness: ColorRect = world.night_layer()
		night_material = darkness.material as ShaderMaterial
		night_material.set_shader_parameter("haunted",haunted)
		# The flood reads the street before traffic. Refresh the screen again for dusk.
		if which in D.ROUTE:
			var copy:=BackBufferCopy.new()
			copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
			copy.z_index=579
			art.add_child(copy)
		art.add_child(darkness)
	if (haunted and which=="court") or (quest_step==Step.DONE and which in ["hub","store"] and not mission.teaser_pending):
		haunting = Haunting.new()
		art.add_child(haunting)
		haunting.populate(which,cleared_spirits,quest_step == Step.ELENA,world.adult_height())
	if current_screen in ["title","menu","character_select","origin_intro","story"]:
		for node in world.get_children():
			if node is Label: node.hide()

func mission_active() -> bool:
	return quest_step >= Step.STORE and quest_step <= Step.PHOTO

func quiet_night() -> bool:
	return is_instance_valid(time_button) and time_button.is_night and (mission_active() or (quest_step>=Step.REPORT and quest_step<Step.DONE) or mission.teaser_pending or (city.cases.active() and city.cases.progress()%3==1))

func spirit_progress_text() -> String:
	return tr("Mga multong napayapa  %d/%d") % [cleared_spirits.size(),Haunting.SPIRIT_NAMES.size()]

func sync_time() -> void:
	time_button.refresh(game_minutes)
	var hour := floori(game_minutes/60.0)
	var player := pos*Townsfolk.ROOM_SIZE
	if not world.is_indoor():
		population.quiet=quiet_night()
	if not world.is_indoor() and population.hour!=hour:
		var activity = world.get_node("BarangayActivity")
		activity.sync_hour(hour,population.first_profile(hour)+population.visitors(hour))
		population.stationary.clear()
		for resident in activity.idles: population.stationary.append(resident.home)
		for child in activity.children_playing: population.stationary.append(child.position)
		if current_screen=="hub" and quest_step==Step.HALL and not mission.heard:
			population.stationary.append_array(MissionOne.WITNESS_SPOTS)
	population.sync_hour(hour,player,life.state.day)
	if world.is_indoor(): population.update_people(0.0,player)
	var night := time_button.is_night
	var light := time_button.daylight
	for surface in world.water_surfaces:surface.set_shader_parameter("dusk",1.0-light)
	if world.passage:world.passage.set_daylight(light)
	var furnishings=world.get_node_or_null("RoomDetails")
	if furnishings:furnishings.daylight(light)
	var room_light=world.get_node_or_null("Silaw")
	if room_light:room_light.material.set_shader_parameter("sunlight",light)
	time_button.reset_size()
	time_button.size = Vector2(198,44)
	area_time.text = tr("Barangay San Isidro  ·  Maynila")+"  ·  "+tr(time_button.phase)
	if is_instance_valid(night_material):
		night_material.set_shader_parameter("daylight",light if not world.is_indoor() or world.kind in ["bank","cemetery","campo_lane","wing_cemetery","subdi","woods","village","pier","drain"] else smoothstep(.07,.91,light))
		night_material.set_shader_parameter("haunted",night and mission_active())
		if not world.is_indoor():
			var rain:float=clampf(ext.view.level*.36,0.,1.) if is_instance_valid(ext.view) else 0.
			world.daylight_cast(game_minutes,light,rain,night_material,vigil.prefs.low)
	if is_instance_valid(haunting):
		haunting.visible = night
		if not night:haunting.rest()
		haunting.set_process(night)
	if is_instance_valid(street_game):
		var was_playing := street_game.visible
		street_game.visible = Townsfolk.court_open(hour)
		if street_game.visible and not was_playing: street_game.update_game(court_seconds,0.0,pos*IndoorResidents.ROOM_SIZE)
		for piece in world.get_children():
			if piece is World.BasketballCourt: piece.set_lit(night)
	if is_instance_valid(world.driver): world.driver.visible=night
	if is_instance_valid(world.town_clock):
		world.town_clock.minute=int(game_minutes)
		world.town_clock.queue_redraw()
	expansion.community.shutters(night)
	mission.sync_time()
	refresh_quest_drawer()

func wait_until(hour: int) -> void:
	mission.sounds.play("dawn" if hour==7 else "roam")
	if hour*60.0<game_minutes: life.new_day()
	game_minutes = hour*60.0
	close_modal()
	sync_time()
	update_world()
	save_progress(true)

func set_weather(value:int) -> void:
	if value < -1 or value > 3 or not is_instance_valid(ext.view):return
	ext.x.weather=value
	ext.view.refresh()
	ext.view.update_layer(0.)
	ext.view.queue_redraw()
	close_modal()
	sync_time()
	save_progress(true)

func choose_time() -> void:
	if mission.locked or is_instance_valid(modal): return
	var v = mission.card(tr("ORAS SA BARANGAY"),670)
	var strip=Control.new()
	strip.custom_minimum_size.y=82
	v.add_child(strip)
	Silay.attach(strip,"hours",self)
	text(v,ext.view.calendar()+"    ·    "+ext.view.forecast(),19,GOLD)
	var skies:=HBoxContainer.new()
	skies.name="WeatherChoices"
	v.add_child(skies)
	var labels:=["Auto","Maaliwalas","Ulan","Bagyo","Baha"] if language=="tl" else ["Auto","Clear","Rain","Storm","Flood"]
	for i in labels.size():
		var choice:=button(skies,labels[i],set_weather.bind(i-1),ext.x.weather==i-1)
		choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		choice.add_theme_font_size_override("font_size",16)
	button(v,expansion.gear_caption(),expansion.cycle_gear.bind(true))
	text(v,"Isang minuto sa laro ang bawat segundo. Mula 6 PM hanggang bago mag-6 AM lang nagpapakita ang mga multo.",20)
	button(v,"HINTAYIN ANG UMAGA  ·  7:00 AM",wait_until.bind(7))
	button(v,"HINTAYIN ANG GABI  ·  9:00 PM",wait_until.bind(21))
	Silay.glyph(button(v,"BALIK SA LARO",close_modal,true),"lamp",true)

func hud(title: String) -> void:
	if world.is_indoor():
		indoor_residents = IndoorResidents.new()
		world.add_child(indoor_residents)
		var key: String = world.kind
		indoor_residents.populate(key,world,NPCS[key][0] if NPCS.has(key) else -1)
		population = indoor_residents
	else:
		population = Townsfolk.new()
		world.add_child(population)
		population.setup(world)
	time_button = BarangayClock.new()
	audio.wire(time_button)
	time_button.pressed.connect(choose_time)
	ui.add_child(time_button)
	for state in ["normal","pressed","hover"]:
		var bg = Silay.button_face(false,7,state)
		bg.content_margin_left = 37
		time_button.add_theme_stylebox_override(state,bg)
	place(time_button,Rect2(28,24,198,44))
	if world.kind in ["hub","court"]:
		street_game = StreetGame.new()
		world.add_child(street_game)
		street_game.setup(world)
		street_game.hide()
	kit.hud()
	vigil.atmosphere.mount()
	quest_toggle = button(ui,"QUESTS  [Q]",toggle_quest_drawer)
	quest_toggle.name = "QuestToggle"
	Silay.glyph(quest_toggle,"quest")
	quest_toggle.focus_mode = Control.FOCUS_NONE
	quest_toggle.custom_minimum_size.y = 42
	quest_toggle.add_theme_font_size_override("font_size",14)
	quest_toggle.add_theme_color_override("font_color",GOLD)
	place(quest_toggle,Rect2(1070,24,168,42))
	var pause := button(ui,"Ⅱ  PAUSE",pause_menu)
	pause.custom_minimum_size.y = 42
	pause.add_theme_font_size_override("font_size",15)
	place(pause,Rect2(1248,24,100,42))

	quest_drawer = panel(ui,Rect2(962,77,386,0))
	quest_drawer.name = "QuestDrawer"
	quest_drawer.custom_minimum_size.x=386
	# Autowrap can initially measure a label before the column has its full width.
	quest_drawer.minimum_size_changed.connect(quest_drawer.reset_size,CONNECT_DEFERRED)
	quest_drawer.add_theme_stylebox_override("panel",Silay.slate(15))
	var list := column(quest_drawer,5)
	var top := HBoxContainer.new()
	list.add_child(top)
	var heading := text(top,"Ang Ilaw sa Court",20,PAPER)
	heading.name="QuestHeading"
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	quest_status=text(top,"",16,MINT)
	quest_status.autowrap_mode=TextServer.AUTOWRAP_OFF
	quest_status.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var focus:=panel(list,Rect2())
	focus.add_theme_stylebox_override("panel",style(Color("#1c3941"),Color("#426260"),10))
	Silay.attach(focus,"highlight")
	objective_label=text(focus,"",15,GOLD)
	checklist=QuestGuide.new()
	list.add_child(checklist)
	var stats:=HBoxContainer.new()
	list.add_child(stats)
	quest_player=text(stats,"",13,GOLD)
	quest_player.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	spirit_progress=text(stats,"",13,MINT)
	spirit_progress.autowrap_mode=TextServer.AUTOWRAP_OFF
	var details := column(list,2)
	text(details,title.capitalize() if title == title.to_upper() else title,14,PAPER)
	area_time = text(details,"",12,MUTED)
	var links:=HBoxContainer.new()
	list.add_child(links)
	var index_button:=button(links,life.t("MGA KASO","CASES"),open_dossier)
	index_button.custom_minimum_size.y=34
	index_button.add_theme_font_size_override("font_size",13)
	index_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var notes := button(links,life.t("TALA  [TAB]","NOTES  [TAB]"),notebook)
	notes.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	notes.custom_minimum_size.y=34
	notes.add_theme_font_size_override("font_size",13)
	Silay.glyph(notes,"book")
	favor_note=button(list,"",city.favors,true)
	favor_note.custom_minimum_size.y=34
	favor_note.add_theme_font_size_override("font_size",13)
	favor_note.clip_text=true
	favor_note.hide()
	var favors:=button(list,"MGA PABOR   [J]",city.favors)
	Silay.glyph(favors,"heart")
	favors.custom_minimum_size.y=32
	favors.add_theme_font_size_override("font_size",13)
	quest_drawer.hide()
	sync_time()

	prompt = button(ui,"",interact,true)
	Silay.attach(prompt,"tag")
	prompt.add_theme_font_size_override("font_size",17)
	prompt.clip_text=true
	place(prompt,Rect2(460,28,610,48))
	prompt.visible = false
	life.hud()
	ext.mount()
	city.mount()

func refresh_quest_drawer() -> void:
	quest_status.text = ("%d / %d" % [quest_step,Step.DONE]) if quest_step<Step.DONE else tr("TAPOS NA")
	quest_toggle.text = "ISARA  [Q]" if quest_drawer.visible else tr("GAWAIN  %d/%d  [Q]") % [quest_step,Step.DONE]
	objective_label.text=mission.objective()
	checklist.refresh(quest_step,mission.found,mission.SEARCH)
	quest_player.text = player_name+" / "+tr(player_role)+"  ·  ₱%d" % coins
	spirit_progress.text = tr("Katibayan  %d/4") % clues.size() + ("  ·  50 XP" if quest_step==Step.DONE else "")
	kit.refresh()
	life.update_quests()
	vigil.tracker()
	quest_toggle.text=tr(quest_toggle.text).replace("[Q]",vigil.hint(6))
	if is_instance_valid(favor_note):
		favor_note.visible=city.focus()!=""
		favor_note.text=city.guidance()

func open_dossier():
	preload("res://scripts/dossier.gd").new().open(self)

func toggle_quest_drawer() -> void:
	if not is_instance_valid(quest_drawer) or is_instance_valid(modal) or mission.locked: return
	quest_drawer.visible = not quest_drawer.visible
	if quest_drawer.visible:
		mission.learned(mission.QUEST_OPENED)
		quest_drawer.modulate.a=.2
		quest_drawer.position.x=989
		var tw=quest_drawer.create_tween().set_parallel()
		tw.tween_property(quest_drawer,"modulate:a",1.,.13)
		tw.tween_property(quest_drawer,"position:x",962.,.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	refresh_quest_drawer()

func show_world(is_hub: bool) -> void:
	screen("hub" if is_hub else "apartment_map")
	build_world("hub" if is_hub else "apartment_map")
	var street := "HANAY NG PAUPAHAN" if player_role == "Raketero" else "HANAY NG MGA BAHAY"
	if is_hub:
		pos = hub_pos if world.free_at(hub_pos) else Vector2(50,79)
	hud("KANTO NI ALING NENA" if is_hub else street)
	spawn_player()
	mission.on_map()
	update_world()

func spawn_player() -> void:
	# Migrate old saves whose stored feet now overlap a redesigned building.
	if world.kind in ["hub","apartment_map"] and not world.free_at(pos):
		var scale_px:=Vector2(6.88,3.84)
		var legacy_feet:=pos*scale_px
		for radius in range(4,180,4):
			for direction in [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:
				var candidate:Vector2=(legacy_feet+direction*radius)/scale_px
				if world.free_at(candidate):
					pos=candidate
					break
			if world.free_at(pos):break
		if not world.free_at(pos):pos=Vector2(50,64)
	var adult_height := (world as World).adult_height()
	var visible_height := adult_height*2.0
	var frame_height := visible_height+12.0
	actor = Node2D.new()
	art.add_child(actor)
	if not world.is_indoor(): actor.modulate = Color(0.94,0.95,0.93)
	var shadow := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(16): points.append(Vector2(cos(i*TAU/16)*frame_height*0.19,sin(i*TAU/16)*frame_height*0.045))
	shadow.name="FootShadow"
	shadow.polygon = points
	shadow.color = Color(0.02,0.04,0.04,0.35)
	shadow.z_index = -1
	actor.add_child(shadow)
	avatar = Sprite2D.new()
	avatar.texture = ext.dress(player_sheet(player_role))
	avatar.hframes = 4
	avatar.vframes = HumanWalk.rows(avatar.texture)
	avatar.scale = Vector2.ONE*(visible_height/float(player_sprite_height()))
	avatar.offset.y = -32
	actor.add_child(avatar)
	gesture=preload("res://scripts/field_motion.gd").new()
	actor.add_child(gesture)
	gesture.setup(self,visible_height)
	var label := text(actor,player_name,14,GOLD)
	label.name="PlayerTag"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var name_width := maxf(42.0,label.get_theme_font("font").get_string_size(player_name,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_stylebox_override("normal",style(Color("#0d1d2ada"),Color("#6b836d97"),0))
	label.reset_size()
	label.size = Vector2(name_width,22)
	label.position = Vector2(-name_width/2,-frame_height-21)
	update_sprite(false)
	expansion.mount()

func update_sprite(moving: bool) -> void:
	if not is_instance_valid(avatar): return
	avatar.frame = HumanWalk.player_pose(avatar.texture,facing,anim,moving)
	avatar.offset.y = 32-frame_baseline(avatar.frame)
	actor.position = pos*Vector2(13.76,7.68)
	var tag:Label=actor.get_node("PlayerTag")
	if world.passage:
		world.passage.follow(actor,pos*Townsfolk.ROOM_SIZE,night_material)
	tag.visible = actor.position.y+tag.position.y>=74.0 and not (is_instance_valid(modal) and modal.name=="EresaHunt")
	if tag.visible and is_instance_valid(counter_life) and counter_life.aim.is_finite() and counter_life.aim.distance_to(actor.position*.5+Vector2(0,-world.adult_height()-10))<37.:tag.hide()
	if is_instance_valid(counter_life) and counter_life.kind in ["ice","fan","lamp","air","drink","bread","pc"]:tag.hide()
	if tag.visible and is_instance_valid(indoor_residents):
		var tag_box:=Rect2(actor.position+tag.position,tag.size)
		var h:float=world.adult_height()*2.0
		for person in indoor_residents.people:
			if not person.feet.visible:continue
			var feet:Vector2=person.feet.position*2.0
			if tag_box.intersects(Rect2(feet-Vector2(h*.25,h),Vector2(h*.5,h))):
				tag.hide()
				break
		if world.design and world.design.cast and world.design.cast.covers_tag(Rect2(tag_box.position*.5,tag_box.size*.5)):
			tag.hide()
		if world.wild and world.wild.spirit.visible:
			var feet:Vector2=world.wild.spirit.position*2.0
			if tag_box.intersects(Rect2(feet-Vector2(h*.25,h),Vector2(h*.5,h))):tag.hide()
	if is_instance_valid(time_button):
		time_button.modulate.a = 0.24 if actor.position.x < time_button.size.x+54 and actor.position.y < 135 and not time_button.is_hovered() else 1.0
	actor.z_index = int(pos.y*3.84)
	world.update_pole_visibility(actor.position/2.0)
	if world.wild: world.wild.follow(actor.position/2.0,facing)
	if night_material != null and mission_active():
		var direction: Vector2 = [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][facing]
		var light_origin := actor.position/2.0+Vector2(0,-10)+direction*6.0
		night_material.set_shader_parameter("flashlight",Vector4(light_origin.x,light_origin.y,direction.x,direction.y))

func _process(delta: float) -> void:
	if closing:return
	if not current_screen in ["hub","apartment_map","interior","court","district"] or is_instance_valid(modal) or mission.locked: return
	if world.kind=="med_icu" and expansion.x.get("discharged",true)==false:
		expansion.community.care.recover(expansion.community)
		return
	if world.wild:world.wild.tick(delta,pos*IndoorResidents.ROOM_SIZE,mission.sounds)
	vigil.advance(delta)
	if is_instance_valid(modal):return
	expansion.tick(delta)
	city.tick(delta)
	if is_instance_valid(modal):return
	ext.tick(delta)
	if is_instance_valid(modal):return
	if life.match_game.active:
		life.match_game.tick(delta)
		return
	saves.tick(delta)
	if game_minutes+delta>=BarangayClock.DAY: life.new_day()
	game_minutes = fposmod(game_minutes+delta,BarangayClock.DAY)
	if int(game_minutes)!=time_button.minute: sync_time()
	if is_instance_valid(street_game) and street_game.visible:
		court_seconds += delta
		street_game.update_game(court_seconds,delta,pos*IndoorResidents.ROOM_SIZE)
	var direction:Vector2=ext.input.direction()
	if world.wild and world.wild.watch and world.wild.watch.hiding!="":return
	if city.cases.hidden:return
	if city.daily.moving>=0:
		city.daily.adjust(direction,delta)
		return
	if city.road.driving:
		city.road.advance(delta,direction,Input.is_key_pressed(ext.input.bindings[20]))
		population.update_people(delta,pos*Townsfolk.ROOM_SIZE)
		return
	var hurry:bool=direction!=Vector2.ZERO and ext.input.sprint() and not expansion.community.rolling
	var running:bool=hurry and life.can_run()
	life.tick(delta,running)
	if world.unit:world.unit.tick(delta)
	var walking := false
	if direction != Vector2.ZERO:
		if is_instance_valid(counter_life) and counter_life.seated>0.:counter_life.stand()
		if quest_drawer.visible: toggle_quest_drawer()
		facing = HumanWalk.direction_row(direction)
		var pace:float=1.04 if expansion.community.rolling else life.speed(running,hurry)*ext.pace()
		var step := direction.normalized()*delta*pace*HumanWalk.SPEED/IndoorResidents.ROOM_SIZE
		# Movement, footfalls and the character retain the courtyard's pixel scale.
		var metric:Vector2=world.passage.STEP if world.passage else Vector2.ONE
		step/=metric
		var before:=pos
		var area:=world
		move_player(step)
		if area==world:
			var stride=(pos-before)*Townsfolk.ROOM_SIZE*metric
			walking = not stride.is_zero_approx()
			if walking:
				anim += stride.length()/HumanWalk.SPEED
				mission.learned(mission.WALKED)
			if not expansion.community.rolling:audio.walked(stride.length(),world.is_indoor())
			gesture.travel(stride,running)
	update_sprite(walking)
	population.update_people(delta,pos*Townsfolk.ROOM_SIZE)
	update_world()

func free_at(p: Vector2) -> bool:
	return is_instance_valid(world) and world.free_at(p) and (not is_instance_valid(counter_life) or not counter_life.blocks(p*Townsfolk.ROOM_SIZE)) and (not world.unit or not world.unit.blocks(p*Townsfolk.ROOM_SIZE)) and (not is_instance_valid(indoor_residents) or not indoor_residents.blocks(p*IndoorResidents.ROOM_SIZE))

func move_player(step: Vector2) -> void:
	# Test the feet in small steps so a long frame cannot skip over a wall.
	var segments := maxi(1,ceili((step*Vector2(6.88,3.84)).length()/3.0))
	var part := step/segments
	for i in range(segments):
		var next_x := pos+Vector2(part.x,0)
		if free_at(next_x): pos.x = next_x.x
		elif part.x != 0.0 and cross_street_edge(next_x,part.x): return
		var next_y:=pos+Vector2(0,part.y)
		if part.y!=0 and district.cross_trail(next_y,part.y):return
		if part.x==0. and part.y!=0.:
			var pixels:=Vector2(6.88,3.84)
			if world.wild:next_y=world.wild.follow_bend(pos*pixels,part.y*pixels.y)/pixels
			elif part.y<0. and world.kind in ["apartment_map","hub"]:
				next_y=world.design.north_step(pos*pixels,part.y*pixels.y)/pixels
		if free_at(next_y):pos=next_y
		elif world.wild and part.x==0. and part.y!=0.:
			var scale_px:=Vector2(6.88,3.84)
			var slide:Vector2=world.wild.trail_step(pos*scale_px,part.y*scale_px.y)/scale_px
			if free_at(slide):pos=slide

func cross_street_edge(next_pos: Vector2, direction_x: float) -> bool:
	# Only an outward step on the shared road or sidewalk changes maps.
	var feet := next_pos*World.S/100.0
	if feet.y < 172.0 or feet.y > 238.0: return false
	var bounds := World.OUTDOOR_BOUNDS
	var index:=D.ROUTE.find(world.kind)
	if index<0: return false
	var east:=direction_x>0 and feet.x>=bounds.end.x
	var west:=direction_x<0 and feet.x<bounds.position.x
	if not east and not west: return false
	var next:=index+(1 if east else -1)
	if next<0 or next>=D.ROUTE.size(): return false
	feet.x=bounds.position.x+5.0 if east else bounds.end.x-5.0
	feet.y=clampf(feet.y,181.0,222.0)
	district.arrive(D.ROUTE[next],feet)
	return true

func update_world() -> void:
	if city.cases.hunting:
		nearby=""
		nearby_resident=null
		if is_instance_valid(prompt):prompt.hide()
		kit.track()
		return
	if city.road.driving:
		nearby=""
		nearby_resident=null
		return
	nearby = ""
	nearby_resident = null
	var local_pos := pos*Vector2(6.88,3.84)
	var closest := 45.0
	if current_screen == "hub":
		hub_pos = pos
		for key in world.exits:
			var distance: float = local_pos.distance_to(world.exits[key])
			if distance < closest: closest = distance; nearby = key
	elif current_screen == "apartment_map":
		var room: String = origin().room
		if local_pos.distance_to(world.exits[room]) < 48: nearby = room
	elif current_screen == "interior":
		if local_pos.distance_to(world.exits.exit) < 32: nearby = "exit"
		if world.exits.has("rest") and local_pos.distance_to(world.exits.rest)<34:
			nearby = "rest"
		elif nearby == "" and is_instance_valid(indoor_residents):
			nearby_resident = indoor_residents.closest_to(local_pos)
			if mission.needs_host() and indoor_residents.people[0].stopped:
				nearby_resident=indoor_residents.people[0]
			if nearby_resident != null: nearby = nearby_resident.action
	elif current_screen == "court":
		if local_pos.distance_to(world.exits.exit) < 28: nearby = "exit"
	if is_instance_valid(haunting) and haunting.visible and quest_step==Step.DONE:
		haunting.observer=local_pos
		var limit := closest if current_screen == "hub" else Haunting.REACH
		if current_screen == "interior" and nearby != "": limit = 18.0
		var spirit := haunting.nearby_spirit(local_pos,limit)
		if spirit != "" and nearby!=mission.destination() and not (nearby=="npc" and mission.needs_host()):
			nearby = "spirit:"+spirit
			nearby_resident = null
	district.nearby(local_pos)
	life.near(local_pos)
	var evidence := mission.action_at(local_pos)
	if evidence != "":
		nearby = evidence
		nearby_resident = null
	expansion.near(local_pos)
	if world.design:world.design.near(self,local_pos)
	if world.is_indoor() and is_instance_valid(counter_life):counter_life.nearby(local_pos)
	if world.wild:
		nearby=world.wild.action_at(local_pos)
		if nearby!="":
			var line:Array=world.wild.CLUES[nearby]
			world.place_names[nearby]=life.t(line[0],line[1])
	# Give doors, mission items, spirits and the TODA stop priority over street talk.
	if nearby=="" and not world.is_indoor() and is_instance_valid(population):
		nearby_resident=population.closest_to(local_pos)
		if nearby_resident!=null: nearby="guest"
	kit.track()
	if is_instance_valid(resident_message):
		update_resident_message()
	if is_instance_valid(prompt):
		var toward_trail:bool=(facing==3 and local_pos.y<78) or (facing==0 and local_pos.y>322)
		var hint:String=district.trail_hint(local_pos) if nearby=="" and toward_trail else ""
		prompt.visible = (nearby != "" or hint!="") and not mission.locked
		if is_instance_valid(life.badge): life.badge.visible=not prompt.visible and not mission.locked and not life.match_game.active
		var action: String = world.place_names.get(nearby,{"board":"Kausapin si Dado","npc":"Kausapin ang may-ari","elena":"Kausapin si Elena"}.get(nearby,""))
		if nearby=="exit" and action.strip_edges()=="":action=life.t("Lumabas","Exit")
		if nearby_resident != null and nearby != "board":
			action = life.t("Kausapin ang bisita","Talk to visitor") if nearby_resident.display_name=="Bisita" else tr("Kausapin si %s") % nearby_resident.display_name
		if nearby in expansion.HOURS and expansion.closed(nearby):
			action=life.t("Sarado    ","Closed    ")+expansion.schedule(nearby)
		if nearby.begins_with("spirit:"):
			action = tr("Payapain: %s") % tr(Haunting.SPIRIT_NAMES[nearby.trim_prefix("spirit:")])
		prompt.text = hint if hint!="" else vigil.hint(5)+"  "+tr(action)
		if prompt.visible:
			var font := prompt.get_theme_font("font")
			var px:=17
			while px>12 and font.get_string_size(prompt.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>446:px-=1
			if prompt.get_theme_font_size("font_size")!=px:prompt.add_theme_font_size_override("font_size",px)
			var prompt_width := clampf(font.get_string_size(prompt.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+38,208,486)
			prompt_width=minf(prompt_width,486)
			place(prompt,Rect2(733-prompt_width/2,24,prompt_width,44))

func resident_dialogue() -> Array:
	if interior_name in expansion.community.HOMES and nearby_resident.action in ["district_host","relative101"]:
		var hello=expansion.community.family_line(interior_name,nearby_resident.action=="relative101")
		return [hello[1],hello[2]]
	match nearby_resident.action:
		"guest":
			var echo=vigil.estate.testimony(nearby_resident.profile)
			if echo[0]!="":return echo
			var guest:String=nearby_resident.display_name
			if guest=="Bisita":
				guest=Townsfolk.NEIGHBORS[nearby_resident.profile%Townsfolk.NEIGHBORS.size()][0]
			return [nearby_resident.greeting,"guest_"+guest.to_lower().replace(" ","_")]
		"district_host":
			if interior_name in D.PORTS:
				var id=D.PORTS.keys().find(interior_name)
				return [life.pair(expansion.Data.FILES[id],6),"line90_%d_0"%id] if expansion.at_case() else [nearby_resident.greeting,""]
			if D.patient(interior_name) or (interior_name in D.HOSPITAL and interior_name!="hospital"):
				return [D.ward_line(interior_name,life.t("tl","en")=="en"),interior_name if D.patient(interior_name) else ""]
			if interior_name=="doctor_office":return [life.t("Kumusta ang pakiramdam mo?","How are you feeling?"),"celia_hello"]
			if interior_name=="triage_er":return [life.t("Dito ang agarang lunas.","Emergency care is available here."),""]
			if D.LUNTIAN.find(interior_name)>=2:
				return [life.t("Nasa kanan ang elevator, sa tabi ng orasan.","The elevator is on the right, by the clock."),""]
			if interior_name.begins_with("wing_"):
				var site=interior_name.substr(5)
				return [ext.line("site_"+site),"v60_site_"+site]
			if interior_name in D.NEW:return [life.pair(D.NEW[interior_name],2),"v73_"+interior_name]
			return [tr(nearby_resident.greeting),"v60_site_"+interior_name if interior_name in D.SITES else "room_"+interior_name]
	return mission.host_message(nearby_resident.greeting)

func update_resident_message() -> void:
	resident_message.visible = nearby_resident != null and not is_instance_valid(modal)
	if is_instance_valid(modal) or mission.locked: return
	if nearby_resident==null:
		mission.voice.approach("")
		return
	if nearby_resident.action=="guest" and life.neighbors.heard_today(nearby_resident.display_name):
		resident_message.hide()
		mission.voice.approach("")
		return
	var message := resident_dialogue()
	mission.voice.approach(message[1])
	var greeting := tr(message[0])
	if resident_line.text != greeting:
		resident_line.text = greeting
		resident_message.reset_size()
	var feet := nearby_resident.feet.position*2.0
	var width := resident_message.size.x
	var overhead := maxf(119.0, world.adult_height()*2.0+resident_message.size.y+10.0)
	resident_message.position = Vector2(clampf(feet.x-width/2,26.0,1350.0-width),maxf(82.0,feet.y-overhead))

func interact() -> void:
	if city.cases.hunting:city.cases.hide_or_escape();return
	if city.road.driving:return
	if is_instance_valid(modal) or mission.locked: return
	if world.wild:
		world.wild.interact(self,nearby)
		return
	if is_instance_valid(nearby_resident) and is_instance_valid(nearby_resident.feet):
		var offset=nearby_resident.feet.position-pos*IndoorResidents.ROOM_SIZE
		if offset.length()>1:
			facing=HumanWalk.direction_row(offset)
			update_sprite(false)
			nearby_resident.sprite.face(-offset)
			gesture.perform("talk")
	if nearby=="use_object":
		counter_life.interact()
		return
	if world.design and world.design.interact(self,nearby):return
	if expansion.interact(nearby):return
	if life.interact(nearby): return
	if nearby == "guest" and nearby_resident != null:
		var response=vigil.estate.rumor(nearby_resident.profile)
		life.social(nearby_resident.display_name,nearby_resident.greeting if response=="" else response,resident_dialogue()[1])
		return
	if district.interact(nearby): return
	if mission.interact(nearby): return
	if nearby.begins_with("spirit:"):
		life.cases.ghost(nearby.trim_prefix("spirit:"))
		return
	if current_screen == "hub":
		if nearby == "home": pos = Vector2(92,53.6); show_world(false)
		elif nearby == "court": show_court()
		elif nearby in NPCS: open_interior(nearby)
	elif current_screen == "apartment_map":
		if nearby == origin().room: open_interior(nearby)
	elif current_screen == "interior":
		if nearby == "exit":
			if world.exits.has("rest"):
				pos = doorstep()
				show_world(false)
			else: show_world(true)
		elif nearby == "rest": life.open("day")
	elif current_screen == "court":
		if nearby == "exit": show_world(true)

func open_interior(key: String,entry:=Vector2(50,78),view:="") -> void:
	interior_name = key
	screen("interior")
	build_world(key,view)
	pos = entry if world.free_at(entry) else Vector2(50,78)
	if key=="garage90" and not world.free_at(pos):
		pos=world.Isidro.GARAGE_ENTRY/IndoorResidents.ROOM_SIZE
	hud(district.label(key) if D.extra(key) else NAMES.get(key,origin().home))
	resident_message = PanelContainer.new()
	resident_message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resident_message.add_theme_stylebox_override("panel",style(Color("#142628f5"),MINT,10))
	ui.add_child(resident_message)
	resident_line = text(resident_message,"",15,PAPER)
	resident_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resident_line.autowrap_mode = TextServer.AUTOWRAP_OFF
	facing = 3
	spawn_player()
	mission.on_map()
	update_world()

func show_court() -> void:
	screen("court")
	build_world("court")
	pos = Vector2(50,81)
	hud("BARANGAY COURT")
	spawn_player()
	mission.on_map()
	update_world()

func modal_box(title: String, clip := "") -> VBoxContainer:
	if is_instance_valid(modal): close_modal()
	mission.voice.speak(clip)
	if is_instance_valid(resident_message): resident_message.hide()
	modal = Control.new()
	modal.size = Vector2(1376,768)
	ui.add_child(modal)
	var dim := ColorRect.new()
	dim.size = modal.size
	Silay.veil(dim)
	modal.add_child(dim)
	var v := column(panel(modal,Rect2(353,126,670,516)),18)
	var heading:=text(v,title,28,GOLD)
	heading.custom_minimum_size.y=45
	Silay.attach(heading,"head")
	return v

func close_modal() -> void:
	ext.clear_event()
	mission.voice.silence()
	kit.page=""
	if is_instance_valid(modal):
		modal.hide()
		# A replacement can be opened in the same frame, before queue_free releases the name.
		if modal.name in ["Silangan","Excursion","Gabi","Haunt112","EresaHunt","EresaWalk","TideLens","TideRite","CoastPhoto","LaotRun","Practice","Daybreak","Phone"]:
			modal.name="Retired_%d"%modal.get_instance_id()
		modal.queue_free()
		modal = null

func info(title: String, line: String, callback: Callable, clip := "") -> void:
	var v := mission.card(title,720,clip)
	text(v,line,23)
	button(v,"TULOY",func(): close_modal(); callback.call(),true)


func pause_menu() -> void:
	var v := mission.card("PAHINGA SANDALI",770)
	v.add_theme_constant_override("separation",10)
	var where:=text(v,kit.location()+"    ·    "+time_button.text+"    ·    "+life.t("Araw ","Day ")+str(life.state.day),18,MINT)
	where.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	where.max_lines_visible=1
	button(v,"BALIK SA LARO",close_modal,true)
	Silay.glyph(button(v,"I-SAVE ANG PROGRESO",func(): save_progress(); close_modal()),"save")
	var tools_row:=HBoxContainer.new()
	v.add_child(tools_row)
	for pair in [[life.t("Buhay  [V]","Life   [V]"),ext.menu],[life.t("Mga save","Save slots"),saves.show.bind("copy")],[life.t("Gabay at kakayahan","Guide and skills"),life.open.bind("hero")]]:
		var link=button(tools_row,pair[0],pair[1])
		link.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		link.custom_minimum_size.y=38
		link.add_theme_font_size_override("font_size",16)
	vigil.pause_row(v)
	var settings := language_picker(v)
	var space := Control.new()
	space.custom_minimum_size.x = 12
	settings.add_child(space)
	var voices := CheckButton.new()
	voices.name = "Voices"
	voices.text = "Boses"
	voices.button_pressed = mission.voice.enabled
	voices.add_theme_font_size_override("font_size",16)
	voices.add_theme_color_override("button_checked_color",MINT)
	voices.add_theme_color_override("font_pressed_color",MINT)
	voices.add_theme_color_override("font_hover_pressed_color",GOLD)
	voices.add_theme_color_override("font_color",MUTED)
	voices.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	settings.add_child(voices)
	audio.wire(voices)
	voices.toggled.connect(mission.voice.set_enabled)
	audio.controls(v)
	Silay.glyph(button(v,"MAIN MENU",show_menu),"home")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F11:
		var win:=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(modal) and modal.name=="Prologue":
		if event is InputEventKey and event.pressed and event.keycode in [KEY_E,KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:
			get_viewport().set_input_as_handled()
			if not event.echo:
				if event.keycode==KEY_ESCAPE:modal.finish()
				elif event.keycode==KEY_E:modal.advance()
				else:
					var focus=get_viewport().gui_get_focus_owner()
					if focus is Button and modal.is_ancestor_of(focus):focus.pressed.emit()
					else:modal.advance()
		return
	if vigil.handle(event):
		get_viewport().set_input_as_handled()
		return
	if expansion.iv.handle(event):
		get_viewport().set_input_as_handled()
		return
	if ext.input.handle(event):
		get_viewport().set_input_as_handled()
		return
	if district.travelling:
		get_viewport().set_input_as_handled()
		return
	if life.match_game.active:
		if event is InputEventKey and not event.echo:
			life.match_game.handle(event)
			get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or not event.pressed or event.echo: return
	if city.hotkey(event.keycode):
		get_viewport().set_input_as_handled()
		return
	if ext.shortcut(event.keycode):
		get_viewport().set_input_as_handled()
		return
	if life.handle(event.keycode):
		get_viewport().set_input_as_handled()
		return
	if  mission.handle_key(event.keycode):
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(quest_drawer) and event.keycode in [KEY_M,KEY_B,KEY_I]:
		get_viewport().set_input_as_handled()
		kit.toggle("map" if event.keycode==KEY_M else "bag")
		return
	if event.keycode==KEY_J and is_instance_valid(quest_drawer):
		get_viewport().set_input_as_handled()
		if is_instance_valid(modal):
			if modal.name=="Errands": close_modal()
			elif kit.page!="": district.journal()
		else: city.favors()
		return
	if event.keycode == KEY_Q and is_instance_valid(quest_drawer):
		get_viewport().set_input_as_handled()
		if not is_instance_valid(modal): mission.sounds.play("page",-3)
		toggle_quest_drawer()
		return
	if event.keycode in [KEY_E,KEY_ENTER] and nearby.begins_with("spirit:") and is_instance_valid(haunting) and not is_instance_valid(modal) and not mission.locked:
		get_viewport().set_input_as_handled()
		interact()
		return
	# Reserve the notebook shortcut before Control uses Tab for focus navigation.
	if event.keycode == KEY_TAB and current_screen in ["hub","apartment_map","interior","court","district"]:
		get_viewport().set_input_as_handled()
		if mission.locked: return
		if is_instance_valid(modal): close_modal()
		else: notebook()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or mission.locked: return
	if not is_instance_valid(modal) and current_screen in ["hub","apartment_map","interior","court","district"] and event.keycode in [KEY_7,KEY_8,KEY_9] and event.keycode not in ext.input.bindings:
		vigil.estate.town.quick(event.keycode-KEY_7)
		return
	if event.keycode == KEY_ESCAPE:
		mission.sounds.play("back")
		if is_instance_valid(modal): close_modal()
		elif current_screen in ["hub","apartment_map","interior","court","district"]: pause_menu()
		elif current_screen=="menu": show_title()
		else: show_menu()
	elif event.keycode == KEY_F5 and current_screen in ["hub","apartment_map","interior","court","district"]: save_progress()
	elif event.keycode == KEY_E or event.keycode == KEY_ENTER:
		if is_instance_valid(modal): return
		if current_screen == "title":
			mission.sounds.play("start")
			show_menu()
		elif current_screen in ["origin_intro","story"]:
			mission.sounds.play("tap",-5)
			if current_screen=="story": advance_story()
			else: advance_intro()
		elif is_instance_valid(time_button): interact()

func save_progress(silent := false) -> bool:
	if not saves.active(): return false
	var data={"version":9,"preview":vigil.thumbnail,"gabi":vigil.data,"salina":expansion.x,"city":city.s,"season":ext.x,"life":life.state,"where":world.kind,"feet":[pos.x,pos.y],"district":district.save_state(),"case":mission.save_state(),"bag":kit.inventory.save_state(),"minutes":game_minutes,"court_seconds":court_seconds,"name":player_name,"role":player_role,"quest":quest_step,"board":board_visited,"coins":coins,"clues":clues,"ending":ending_choice,"x":hub_pos.x,"y":hub_pos.y,"cleared_spirits":cleared_spirits}
	if not saves.commit(data):
		life.toast(life.t("Hindi naisulat ang save. Suriin ang folder.","Save failed. Check folder access."))
		return false
	if silent: return true
	mission.sounds.play("save")
	var l := text(ui,"NOTEBOOK AT PROGRESO NA-SAVE" ,15,GOLD)
	if vigil.data.haunt>0:vigil.atmosphere.stain(l)
	place(l,Rect2(550,720,450,32))
	l.create_tween().tween_interval(3).finished.connect(l.queue_free)
	return true

func load_progress() -> bool:
	if saves.slot==0: saves.slot=1
	var data:=saves.read_slot(saves.slot)
	if data.is_empty(): return false
	saves.loading=true
	var photos_ok:bool=ext.input.archive.restore_evidence(data,saves.slot)
	vigil.restore(data.get("gabi",{}))
	if data.get("preview","") is String:vigil.thumbnail=data.get("preview","")
	game_minutes = fposmod(float(data.get("minutes",BarangayClock.START)),BarangayClock.DAY)
	court_seconds = maxf(0,float(data.get("court_seconds",3.2)))
	player_name = str(data.get("name","Dan"))
	player_role = str(data.get("role","Raketero"))
	if not player_role in ROLES: player_role = "Raketero"
	cleared_spirits.clear()
	var saved_spirits = data.get("cleared_spirits",[])
	if saved_spirits is Array:
		for id in saved_spirits:
			if id is String and Haunting.SPIRIT_NAMES.has(id) and id not in cleared_spirits: cleared_spirits.append(id)
	board_visited = bool(data.get("board",false))
	coins = int(data.get("coins",120))
	mission.restore(data)
	kit.inventory.restore(data.get("bag",{}))
	kit.unread=false
	ending_choice = str(data.get("ending",""))
	hub_pos = Vector2(float(data.get("x",50)),float(data.get("y",79)))
	life.restore(data.get("life",{}))
	ext.restore(data.get("season",{}))
	city.restore(data.get("city",{}))
	expansion.restore(data.get("salina",{}))
	var located:=district.restore(data.get("district",{}))
	if not located:
		var kind:=str(data.get("where","hub"))
		var xy=data.get("feet",[])
		var here:=Vector2(xy[0],xy[1]) if xy is Array and xy.size()==2 else hub_pos
		if mission.teaser_pending: show_world(true)
		elif kind=="court":
			show_court()
			if world.free_at(here):pos=here
		elif kind=="apartment_map":
			pos=here
			show_world(false)
			if not world.free_at(pos): pos=doorstep()
		elif kind==origin().room or NPCS.has(kind): open_interior(kind,here)
		else: show_world(true)
		update_sprite(false)
		update_world()
	saves.loading=false
	saves.elapsed=0
	if vigil.data.room>=0 and expansion.finished():vigil.book.resume_trip.call_deferred()
	if not photos_ok:life.toast(life.t("May kulang na larawan. Suriin ang lokal na reserba.","Some photos are missing. Check local recovery."))
	return true


func sheet_file(role: String) -> String:
	return ROLE_SLUG[role]+("-walk-v2.png" if role in ["Maya","Nico"] else "-walk-v3.png")

func outfit_key(role: String) -> String:
	return ("daily/" if quest_step < Step.STORE else "job/")+role

func player_sheet(role: String, duty: bool = quest_step >= Step.STORE) -> Texture2D:
	if role == "Raketero":
		return tex("isidro/dan-raket.png" if duty else "isidro/dan-araw.png")
	var job := tex(sheet_file(role))
	if duty: return job
	var key := "daily/"+role
	if not cache.has(key): cache[key] = DailyOutfit.new().build(role,job)
	return cache[key]

func equip_for_quest() -> void:
	avatar.texture = ext.dress(player_sheet(player_role))
	avatar.vframes = HumanWalk.rows(avatar.texture)
	avatar.scale = Vector2.ONE * (world.adult_height()*2.0/float(player_sprite_height()))
	update_sprite(false)

func frame_baseline(frame_id: int) -> int:
	if HumanWalk.has_stride(avatar.texture): return 59
	var key := outfit_key(player_role)+str(frame_id)
	if not foot_cache.has(key):
		var img := avatar.texture.get_image()
		var bottom := 63
		var found := false
		for y in range(63,-1,-1):
			for x in range(64):
				if img.get_pixel((frame_id%4)*64+x,(int(frame_id/4.0))*64+y).a > 0.7:
					bottom = y
					found = true
					break
			if found: break
		foot_cache[key] = bottom
	return foot_cache[key]

func player_sprite_height() -> int:
	if HumanWalk.has_stride(avatar.texture): return 55
	var key := outfit_key(player_role)
	if not player_height_cache.has(key):
		var pixels := avatar.texture.get_image()
		var bottom := frame_baseline(1)
		for y in range(bottom+1):
			for x in range(64,128):
				if pixels.get_pixel(x,y).a > 0.7:
					player_height_cache[key] = bottom-y+1
					return player_height_cache[key]
		player_height_cache[key] = 64
	return player_height_cache[key]

func notebook() -> void:
	if life.cases.ready() and quest_step==Step.DONE: life.open("case")
	else: mission.notebook()

var closing=false
func _notification(what: int) -> void:
	if what!=NOTIFICATION_WM_CLOSE_REQUEST or closing or not is_node_ready():return
	closing=true
	if saves.active() and not mission.locked:save_progress(true)
	set_process(false)
	set_process_input(false)
	audio.set_process(false)
	mission.voice.silence()
	halt_audio()
	var until=Time.get_ticks_msec()+320
	while Time.get_ticks_msec()<until:
		await get_tree().process_frame
	get_tree().quit()
func halt_audio():
	for sound in find_children("*","",true,false):
		if sound is AudioStreamPlayer or sound is AudioStreamPlayer2D:
			sound.stream_paused=false
			sound.stop()
			sound.stream=null
func _exit_tree():
	halt_audio()
