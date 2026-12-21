extends Control

const ROLE_DATA := {
	"Raketero": {"weapon":"DIY Vacuum + Tsinelas", "portrait":"res://assets/char-raketero.webp"},
	"Albularyo": {"weapon":"Tawas + Orasyon", "portrait":"res://assets/char-albularyo.webp"},
	"Drayber": {"weapon":"Buntot Pagi + Flashlight", "portrait":"res://assets/char-drayber.webp"}
}
const INTERIOR_DATA := {
	"Tindahan ni Aling Nena": {"image":"res://assets/interior-tindahan.webp", "npc":"ALING NENA", "text":"3-in-1 coffee, SkyFlakes, pancit canton at kandila—kumpleto dito."},
	"Barangay Hall": {"image":"res://assets/interior-hall.webp", "npc":"TANOD DADO", "text":"Nasa Raket Board ang mga gig. Tingnan mo ang board sa dingding."},
	"Hardware": {"image":"res://assets/interior-hardware.webp", "npc":"MANG EDDIE", "text":"Pako, kandila, baterya, duct tape—sabihin mo lang."},
	"Junk Shop": {"image":"res://assets/interior-junk.webp", "npc":"MANG BOY", "text":"Bakal, bote, lumang TV—binibili ko lahat dito."}
}
const STORIES := [
	{"who":"ALING BEBANG", "text":"Libre ang tsinelas, singko ang asin, libre rin ang orasyon. Pero minsan mali-mali ang lyrics ko."},
	{"who":"KUYA JUN", "text":"Sakay ka na, libre ka sa akin. Ingatan mo yang gamit mo—ako ang pinakamabilis dito."},
	{"who":"GABI SA KANTO", "text":"Magsimula ka sa apartment. Sundan ang gabay papuntang Barangay Hall at tingnan ang Raket Board."}
]

var player_name := "Dan"
var player_role := "Raketero"
var story_index := 0
var quest_step := 0 # 0: board, 1: White Lady, 2: complete
var board_visited := false
var world_position := Vector2(0.50, 0.78)
var marker: Label
var arrow: Label
var current_screen := ""
var interior_name := ""
var intro_index := 0
var intro_texts := [
	"Alas-dose na. Tahimik ang barangay—yung nakakakabang tahimik. Maliit ang apartment mo, ilang hakbang mula sa kanto.",
	"Paalala ng landlady: RENTA ₱3,500 — 3 ARAW NA LANG. Ang laman ng bulsa mo: ₱120.",
	"Kailangan mo ng raket. Pero teka—sino ka pag kaharap mo na ang multo?"
]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	show_title()

func _process(delta: float) -> void:
	if current_screen != "hub" and current_screen != "apartment_map":
		return
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): direction.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): direction.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): direction.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): direction.y += 1
	if direction != Vector2.ZERO:
		world_position += direction.normalized() * delta * 0.12
		world_position.x = clampf(world_position.x, 0.04, 0.96)
		world_position.y = clampf(world_position.y, 0.08, 0.90)
		_update_marker()

func _base(title: String, background: String = "") -> VBoxContainer:
	_clear()
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)
	if background != "":
		var tex := TextureRect.new()
		tex.texture = load(background)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.z_index = -1
		add_child(tex)
	var head := Label.new()
	head.text = title
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_size_override("font_size", 28)
	root.add_child(head)
	return root

func _clear() -> void:
	for child in get_children():
		child.queue_free()
	marker = null
	arrow = null

func _label(parent: Node, value: String, size := 20) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label

func _button(parent: Node, value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(220, 54)
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color("#ffe484"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#0a1f24")
	normal.border_color = Color.WHITE
	normal.border_width_left = 2
	normal.border_width_top = 2
	normal.border_width_right = 2
	normal.border_width_bottom = 2
	normal.content_margin_left = 12
	normal.content_margin_top = 8
	normal.content_margin_right = 12
	normal.content_margin_bottom = 8
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#12343b")
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func show_title() -> void:
	var box := _base("SOUL-DO ★ DEMO", "res://assets/slide-court.jpg")
	box.add_spacer(false)
	_label(box, "Barangay • Alas-dose • Barya system", 20)
	box.add_spacer(false)
	_button(box, "PRESS START", show_menu)
	current_screen = "title"

func show_menu() -> void:
	var box := _base("ANO’NG RAKET NATIN NGAYON?")
	_label(box, "Pili ka lang — magsisimula ang bagong gig.")
	_button(box, "BAGONG LARO", start_intro)
	_button(box, "RAKET BOARD", func(): _message("RAKET BOARD", "Sa loob ng Barangay Hall mo makikita ang unang quest."))
	_button(box, "PARTY", func(): _message("PARTY MO", "Ikaw ang lead. Kasama mo sina Aling Bebang at Kuya Jun sa kuwento."))
	current_screen = "menu"

func start_intro() -> void:
	intro_index = 0
	show_apartment_intro()

func show_apartment_intro() -> void:
	var box := _base("APARTMENT MO • %d / 3" % (intro_index + 1), "res://assets/apartment-full.webp")
	box.add_spacer(false)
	_label(box, intro_texts[intro_index], 24)
	box.add_spacer(false)
	_button(box, "SUSUNOD", func():
		intro_index += 1
		if intro_index >= intro_texts.size(): show_character_select()
		else: show_apartment_intro()
	)
	current_screen = "apartment_intro"

func show_character_select() -> void:
	var box := _base("SINO KA?")
	_label(box, "Pumili ng role at pangalan.")
	var name_input := LineEdit.new()
	name_input.placeholder_text = "Pangalan ng character"
	name_input.text = player_name
	name_input.max_length = 16
	box.add_child(name_input)
	for role in ROLE_DATA.keys():
		var data: Dictionary = ROLE_DATA[role]
		var row := HBoxContainer.new()
		box.add_child(row)
		var portrait := TextureRect.new()
		portrait.texture = load(data.portrait)
		portrait.custom_minimum_size = Vector2(110, 90)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(portrait)
		_button(row, "%s\n%s" % [role, data.weapon], func(): player_role = role)
	_button(box, "ITO NA AKO — SIMULAN ANG KWENTO", func():
		player_name = name_input.text.strip_edges()
		if player_name.is_empty(): player_name = "Dan"
		story_index = 0
		show_story()
	)
	current_screen = "character_select"

func show_story() -> void:
	var item: Dictionary = STORIES[story_index]
	var box := _base("KWENTO • %d / 3" % (story_index + 1), "res://assets/story-step1-bebang.webp" if story_index == 0 else ("res://assets/story-step2-jun.webp" if story_index == 1 else "res://assets/story-court.webp"))
	box.add_spacer(false)
	_label(box, item.who, 22)
	_label(box, item.text.replace("{name}", player_name), 24)
	box.add_spacer(false)
	_button(box, "SUSUNOD", func():
		story_index += 1
		if story_index >= STORIES.size():
			world_position = Vector2(0.34, 0.78)
			show_world(false)
		else: show_story()
	)
	current_screen = "story"

func show_world(is_hub: bool) -> void:
	var scene_name := "hub" if is_hub else "apartment_map"
	var image := "res://assets/hub-user-map.jpg" if is_hub else "res://assets/apartment-map.jpg"
	var box := _base("KANTO NI ALING NENA" if is_hub else "APARTMENT MAP", image)
	current_screen = scene_name
	var info := _label(box, "WASD / arrow keys para maglakad • %s" % player_name, 18)
	info.add_theme_color_override("font_color", Color.WHITE)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	marker = Label.new()
	marker.text = "▼ %s" % player_name
	marker.add_theme_font_size_override("font_size", 20)
	marker.add_theme_color_override("font_color", Color.YELLOW)
	marker.set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(marker)
	arrow = Label.new()
	arrow.add_theme_font_size_override("font_size", 26)
	arrow.add_theme_color_override("font_color", Color.GOLD)
	add_child(arrow)
	_update_marker()
	var nav := HFlowContainer.new()
	box.add_child(nav)
	if is_hub:
		_button(nav, "BARANGAY HALL", func(): open_interior("Barangay Hall"))
		_button(nav, "TINDAHAN / WHITE LADY", func():
			if quest_step == 1:
				quest_step = 2
				_message("WHITE LADY SA KANTO", "Malamig ang hangin. Narating mo ang kanto—kumpleto na ang unang gig mo.")
			else: open_interior("Tindahan ni Aling Nena")
		)
		_button(nav, "HARDWARE", func(): open_interior("Hardware"))
		_button(nav, "JUNK SHOP", func(): open_interior("Junk Shop"))
		_button(nav, "APARTMENT", func(): show_world(false))
	else:
		_button(nav, "BALIK SA HUB", func(): show_world(true))
		_button(nav, "LOOB NG APARTMENT", func(): show_apartment_intro())
	var progress := "Quest: %s" % ("Kumpleto ✓" if quest_step == 2 else ("Puntahan ang White Lady" if quest_step == 1 else ("Tanggapin ang gig sa Raket Board" if board_visited else "Pumunta sa Raket Board")))
	_label(box, progress, 18)

func _update_marker() -> void:
	if marker == null: return
	var size := get_viewport_rect().size
	marker.position = Vector2(world_position.x * size.x - 25, world_position.y * size.y - 45)
	if arrow != null:
		arrow.text = "★ → " + ("KANTO" if quest_step == 1 else "BARANGAY HALL" if quest_step == 0 else "QUEST COMPLETE")
		arrow.position = Vector2(24, 70)

func open_interior(name: String) -> void:
	interior_name = name
	var data: Dictionary = INTERIOR_DATA[name]
	var box := _base(name.to_upper(), data.image)
	box.add_spacer(false)
	_label(box, data.npc, 22)
	_label(box, data.text, 24)
	if name == "Barangay Hall":
		_button(box, "Buksan ang Raket Board", func():
			board_visited = true
			show_quest_card()
		)
	box.add_spacer(false)
	_button(box, "LABAS DITO", func(): show_world(true))
	current_screen = "interior"

func show_quest_card() -> void:
	board_visited = true
	var box := _base("RAKET BOARD • UNANG GIG")
	_label(box, "WHITE LADY SA KANTO — ₱500", 25)
	var accept_mark := "✓" if quest_step >= 1 else "☐"
	var arrival_mark := "✓" if quest_step >= 2 else "☐"
	_label(box, "Task 1: Tingnan ang Raket Board ✓\nTask 2: Tanggapin ang quest %s\nTask 3: Puntahan ang tindahan sa kanto %s" % [accept_mark, arrival_mark], 21)
	_button(box, "TANGGAPIN ANG QUEST", func():
		quest_step = 1
		show_world(true)
	)
	_button(box, "ISARA", func(): open_interior("Barangay Hall"))
	current_screen = "quest_card"

func _message(title: String, message: String) -> void:
	var box := _base(title)
	box.add_spacer(false)
	_label(box, message, 24)
	box.add_spacer(false)
	_button(box, "TULOY", func(): show_world(true) if quest_step > 0 else show_menu())
	current_screen = "message"



