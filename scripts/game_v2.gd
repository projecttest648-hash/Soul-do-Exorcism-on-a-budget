extends Control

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

var current_screen := "title"
var player_name := "Dan"
var player_role := "Raketero"
var quest_step := 0
var board_visited := false
var intro_index := 0
var story_index := 0
var interior_name := ""
var intro_texts := [
	"Alas-dose na. Tahimik ang barangay—yung nakakakabang tahimik. Maliit ang apartment mo, ilang hakbang mula sa kanto.",
	"Paalala ng landlady: RENTA ₱3,500 — 3 ARAW NA LANG. Ang laman ng bulsa mo: ₱120.",
	"Kailangan mo ng raket. Pero teka—sino ka pag kaharap mo na ang multo?"
]


## Native UI and exploration layer. Coordinates use a 1376 x 768 canvas.
const GOLD := Color("#edc77b")
const MINT := Color("#91d8bb")
const MUTED := Color("#a3b8b6")
const PAPER := Color("#eff2e5")
const ROLES := ["Raketero","Albularyo","Drayber","Maya","Nico"]
const ROLE_SLUG := {"Raketero":"raketero","Albularyo":"albularyo","Drayber":"drayber","Maya":"maya","Nico":"nico"}
const DESCRIPTIONS := ["Diskarte at tapang. DIY vacuum at tsinelas.","Tawas, insenso at mga lumang orasyon.","Flashlight at buntot pagi. Kabisa ang kanto.","Barangay volunteer. Mapagmasid at mahinahon.","Night courier. Handang tumulong sa bawat gig."]
const SPOTS := {"store":Vector2(33,38),"hall":Vector2(66,38),"hardware":Vector2(62,73),"junk":Vector2(40,76),"home":Vector2(70,88),"court":Vector2(86,44)}
const NAMES := {"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Apartment","court":"Basketball Court"}
const NPCS := {"store":["aling-nena",Vector2(19.7,50)],"hall":["tanod-dado",Vector2(48,49)],"hardware":["mang-eddie",Vector2(34.7,60)],"junk":["mang-boy",Vector2(39.7,47.8)]}
const BOUNDS := {"store":Rect2(30,43,47,50),"hall":Rect2(12,47,75,46),"hardware":Rect2(11,43,71,50),"junk":Rect2(23,30,52,63)}
const BLOCKS := {"store":[],"hall":[Rect2(22,40,56,25.5),Rect2(5,64,16,28),Rect2(78,62,16,27)],"hardware":[Rect2(3,62.5,38,37.5),Rect2(76.5,40,8,35)],"junk":[Rect2(25.5,42,9.5,19),Rect2(15,28,18,25),Rect2(60,19,24,27.5)]}
var ui: Control
var art: Control
var modal: Control
var avatar: Sprite2D
var actor: Node2D
var prompt: Button
var tracker: Control
var nearby := ""
var pos := Vector2(34,78)
var hub_pos := Vector2(70,87)
var facing := 0
var anim := 0.0
var coins := 120
var journal_on := true
var map_data: Dictionary
var cache := {}
var selected_label: Label

func _ready() -> void:
 map_data = JSON.parse_string(FileAccess.get_file_as_string("res://world_data.json"))
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 var t := Theme.new()
 t.default_font_size = 20
 theme = t
 show_title()

func tex(file: String) -> Texture2D:
 if not cache.has(file):
  var loaded: Texture2D = load("res://assets/"+file)
  if file.ends_with("-walk-v2.png"):
   var img := loaded.get_image()
   img.resize(1024,1024,Image.INTERPOLATE_NEAREST)
   loaded = ImageTexture.create_from_image(img)
  cache[file] = loaded
 return cache[file]

func place(c: Control, r: Rect2) -> void:
 c.position = r.position
 c.size = r.size

func style(fill: Color, line := Color("#3b5556"), pad := 18) -> StyleBoxFlat:
 var s := StyleBoxFlat.new()
 s.bg_color = fill
 s.border_color = line
 s.set_border_width_all(1)
 s.set_corner_radius_all(5)
 s.content_margin_left = pad
 s.content_margin_right = pad
 s.content_margin_top = pad
 s.content_margin_bottom = pad
 return s

func panel(parent: Node, r: Rect2) -> PanelContainer:
 var p := PanelContainer.new()
 place(p,r)
 p.add_theme_stylebox_override("panel",style(Color("#101f25f5")))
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
 b.add_theme_color_override("font_color",Color("#172527") if primary else PAPER)
 b.add_theme_color_override("font_hover_color",Color("#172527") if primary else GOLD)
 b.add_theme_stylebox_override("normal",style(GOLD if primary else Color("#1c3238"),GOLD if primary else Color("#3b5556"),12))
 b.add_theme_stylebox_override("hover",style(Color("#ffe3a3") if primary else Color("#29464a"),GOLD,12))
 b.add_theme_stylebox_override("pressed",style(Color("#c8a35d") if primary else Color("#0d1d24"),MINT,12))
 b.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,MINT,12))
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

func screen(name: String, file := "", shade := 0.0) -> void:
 for child in get_children():
  remove_child(child)
  child.queue_free()
 modal = null
 avatar = null
 prompt = null
 tracker = null
 current_screen = name
 art = Control.new()
 art.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(art)
 if file != "": image(art,file,Rect2(0,0,1376,768))
 if shade > 0:
  var dim := ColorRect.new()
  dim.size = Vector2(1376,768)
  dim.color = Color(0.015,0.04,0.06,shade)
  dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
  art.add_child(dim)
 ui = Control.new()
 ui.size = Vector2(1376,768)
 ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(ui)

func show_title() -> void:
 screen("title","slide-court.jpg")
 text(panel(ui,Rect2(32,28,244,52)),"SOUL-DO  /  CHAPTER 01",15,GOLD)
 var v := column(panel(ui,Rect2(428,607,520,130)),8)
 button(v,"PRESS START",show_menu,true)
 text(v,"ENTER TO BEGIN   •   A FILIPINO GHOST STORY",14,MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func show_menu() -> void:
 screen("menu","slide-office.jpg",0.55)
 var v := column(panel(ui,Rect2(851,85,461,600)),18)
 text(v,"SOUL-DO",48,GOLD)
 text(v,"EXORCISM ON A BUDGET",16,MINT)
 text(v,"Isang gabi. Isang barangay.\nBawat piso, may kuwentong kapalit.",22)
 text(v,"SIMULAN ANG RAKET",14,MUTED)
 button(v,"BAGONG LARO",start_intro,true)
 button(v,"MAGPATULOY",load_progress).disabled = not FileAccess.file_exists("user://soul_do_save.json")
 button(v,"CONTROLS",func(): info("Paano maglaro","WASD / Arrow keys — lakad\nE / Enter — makipag-usap o pumasok\nTab — quest tracker\nF5 — save\nEsc — pause",close_modal))
 button(v,"BALIK SA TITLE",show_title)
 text(v,"2D PIXEL RPG   /   DEVELOPMENT BUILD",13,MUTED)

func start_intro() -> void:
 quest_step = 0
 board_visited = false
 coins = 120
 intro_index = 0
 story_index = 0
 hub_pos = Vector2(70,87)
 show_apartment_intro()

func chapter(step: int) -> void:
 var h := HBoxContainer.new()
 h.add_theme_constant_override("separation",26)
 panel(ui,Rect2(32,28,648,54)).add_child(h)
 for i in range(3):
  var label := text(h,["01  APARTMENT","02  CHARACTER","03  KUWENTO"][i],15,GOLD if step == i else MUTED)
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

func show_apartment_intro() -> void:
 screen("apartment_intro",["apartment-full.webp","apt-step2-door.webp","apt-step3-gear.webp"][intro_index])
 chapter(0)
 dialogue(["ALAS-DOSE NG GABI","PAALALA SA PINTO","ISANG BAGONG SIMULA"][intro_index],intro_texts[intro_index],advance_intro,"PUMILI NG CHARACTER" if intro_index == 2 else "SUSUNOD")

func advance_intro() -> void:
 intro_index += 1
 if intro_index == 3: show_character_select()
 else: show_apartment_intro()

func show_character_select() -> void:
 screen("character_select","apartment-full.webp",0.86)
 chapter(1)
 var title := text(ui,"SINO ANG HAHARAP SA DILIM?",32)
 place(title,Rect2(64,110,1100,46))
 var row := HBoxContainer.new()
 place(row,Rect2(64,176,1248,366))
 row.add_theme_constant_override("separation",16)
 ui.add_child(row)
 var group := ButtonGroup.new()
 for i in range(5):
  var role: String = ROLES[i]
  var card := PanelContainer.new()
  card.custom_minimum_size = Vector2(236,362)
  card.add_theme_stylebox_override("panel",style(Color("#14282bf5"),Color("#3b5556"),12))
  row.add_child(card)
  var v := column(card,10)
  var portrait := TextureRect.new()
  portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  portrait.custom_minimum_size = Vector2(200,185)
  if i < 3: portrait.texture = tex("char-"+ROLE_SLUG[role]+".webp")
  else:
   var a := AtlasTexture.new()
   a.atlas = tex(ROLE_SLUG[role]+"-walk-v2.png")
   var cell := a.atlas.get_size()/4.0
   a.region = Rect2(cell.x,0,cell.x,cell.y)
   portrait.texture = a
  v.add_child(portrait)
  var pick := button(v,role,func(): player_role = role; selected_label.text = "NAPILI: "+role.to_upper())
  pick.toggle_mode = true
  pick.button_group = group
  pick.button_pressed = player_role == role
  text(v,DESCRIPTIONS[i],16,MUTED)
 var h := HBoxContainer.new()
 h.add_theme_constant_override("separation",28)
 panel(ui,Rect2(64,584,1248,136)).add_child(h)
 var left := column(h,8)
 left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 selected_label = text(left,"NAPILI: "+player_role.to_upper(),15,GOLD)
 var input := LineEdit.new()
 input.max_length = 16
 input.text = player_name
 input.custom_minimum_size.y = 44
 left.add_child(input)
 button(h,"SIMULAN ANG KUWENTO",func():
  player_name = input.text.strip_edges()
  if player_name.is_empty(): player_name = player_role
  story_index = 0
  show_story()
 ,true).custom_minimum_size.x = 380

func show_story() -> void:
 screen("story",["story-step1-bebang.webp","story-step2-jun.webp","story-court.webp"][story_index])
 chapter(2)
 dialogue(STORIES[story_index].who,STORIES[story_index].text,advance_story,"LUMABAS SA APARTMENT" if story_index == 2 else "SUSUNOD")

func advance_story() -> void:
 story_index += 1
 if story_index == 3: pos = Vector2(34,78); show_world(false)
 else: show_story()

func map_tiles(file: String) -> void:
 # Real 32px atlas TileMapLayer, 43 columns and 24 rows.
 var img := tex(file).get_image()
 img.resize(1376,768,Image.INTERPOLATE_NEAREST)
 var source := TileSetAtlasSource.new()
 source.texture = ImageTexture.create_from_image(img)
 source.texture_region_size = Vector2i(32,32)
 for y in range(24):
  for x in range(43): source.create_tile(Vector2i(x,y))
 var tiles := TileSet.new()
 tiles.tile_size = Vector2i(32,32)
 var id := tiles.add_source(source)
 var tilemap := TileMapLayer.new()
 tilemap.name = "EnvironmentTileMap"
 tilemap.tile_set = tiles
 art.add_child(tilemap)
 for y in range(24):
  for x in range(43): tilemap.set_cell(Vector2i(x,y),id,Vector2i(x,y))

func hud(title: String) -> void:
 var v := column(panel(ui,Rect2(28,24,430,78)),3)
 text(v,title,23)
 text(v,"BARANGAY SAN ISIDRO   /   12:00 AM",13,MINT)
 var stats := column(panel(ui,Rect2(28,116,230,100)),5)
 text(stats,player_name+" / "+player_role,16,GOLD)
 text(stats,"HP  100/100    KAPE  3",13)
 text(stats,"BARYA  ₱%d" % coins,15,MINT)
 place(button(ui,"II  PAUSE",pause_menu),Rect2(1198,24,150,48))
 tracker = panel(ui,Rect2(1032,90,316,235))
 var q := column(tracker,10)
 text(q,"MAIN QUEST  /  01",14,GOLD)
 text(q,"WHITE LADY SA KANTO",21)
 text(q,("✓" if board_visited else "○")+"  Tingnan ang Raket Board",15,MINT if board_visited else MUTED)
 text(q,("✓" if quest_step > 0 else "○")+"  Tanggapin ang gig",15,MINT if quest_step > 0 else MUTED)
 text(q,("✓" if quest_step > 1 else "○")+"  Puntahan ang kanto",15,MINT if quest_step > 1 else MUTED)
 text(q,"TAB  •  Ipakita / itago",12,MUTED)
 tracker.visible = journal_on
 var help := panel(ui,Rect2(28,714,555,34))
 help.add_theme_stylebox_override("panel",style(Color("#102026e8"),Color("#39534e"),7))
 text(help,"WASD  Lakad     E  Interact     TAB  Quest     F5  Save",13,MUTED)
 prompt = button(ui,"",interact,true)
 place(prompt,Rect2(428,650,520,52))
 prompt.visible = false

func show_world(is_hub: bool) -> void:
 screen("hub" if is_hub else "apartment_map")
 map_tiles("hub-user-map.jpg" if is_hub else "apartment-map.jpg")
 hud("KANTO NI ALING NENA" if is_hub else "HANAY NG PAUPAHAN")
 if is_hub: pos = hub_pos
 spawn_player(64)
 update_world()

func spawn_player(height: float) -> void:
 actor = Node2D.new()
 art.add_child(actor)
 avatar = Sprite2D.new()
 var slug: String = ROLE_SLUG[player_role]
 avatar.texture = tex(slug+"-walk-v2.png" if player_role in ["Maya","Nico"] else slug+("-sprite.png" if quest_step == 1 else "-normal-sprite.png"))
 avatar.hframes = 4
 avatar.vframes = 4
 var cell := avatar.texture.get_height()/4.0
 avatar.scale = Vector2.ONE*height/cell
 avatar.offset.y = -cell/2.0
 actor.add_child(avatar)
 var label := text(actor,player_name,14,GOLD)
 label.position = Vector2(-60,-height-24)
 label.size = Vector2(120,22)
 label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 update_sprite(false)

func update_sprite(moving: bool) -> void:
 if not is_instance_valid(avatar): return
 avatar.frame = facing*4+(int(anim/0.18)%4 if moving else (1 if player_role in ["Maya","Nico"] else 0))
 actor.position = pos*Vector2(13.76,7.68)

func _process(delta: float) -> void:
 if not current_screen in ["hub","apartment_map","interior","court"] or is_instance_valid(modal): return
 var direction := Vector2.ZERO
 if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): direction.x -= 1
 if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): direction.x += 1
 if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): direction.y -= 1
 if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): direction.y += 1
 if direction != Vector2.ZERO:
  if absf(direction.x) > absf(direction.y): facing = 1 if direction.x < 0 else 2
  else: facing = 3 if direction.y < 0 else 0
  var step := direction.normalized()*delta*9.0*Vector2(768.0/1376.0,1)
  if free_at(pos+Vector2(step.x,0)): pos.x += step.x
  if free_at(pos+Vector2(0,step.y)): pos.y += step.y
  anim += delta
 update_sprite(direction != Vector2.ZERO)
 update_world()

func free_at(p: Vector2) -> bool:
 if current_screen == "interior":
  if not BOUNDS[interior_name].has_point(p): return false
  for r in BLOCKS[interior_name]:
   if r.has_point(p): return false
  return true
 if current_screen == "court": return Rect2(10,38,80,54).has_point(p)
 var prefix := "APT_" if current_screen == "apartment_map" else ""
 for b in map_data[prefix+"BLOCKS"]:
  if Rect2(b.x1,b.y1,b.x2-b.x1,b.y2-b.y1).has_point(p): return false
 for r in map_data[prefix+"WALK"]:
  if Rect2(r.x1,r.y1,r.x2-r.x1,r.y2-r.y1).has_point(p): return true
 return false

func update_world() -> void:
 nearby = ""
 var closest := 10.0
 if current_screen == "hub":
  hub_pos = pos
  for key in SPOTS:
   var distance: float = ((pos-SPOTS[key])*Vector2(1376.0/768.0,1)).length()
   if distance < closest: closest = distance; nearby = key
 elif current_screen == "apartment_map":
  if pos.distance_to(Vector2(34,78)) < 8: nearby = "apartment"
  if pos.x > 87 and pos.y > 75: nearby = "hub"
 elif current_screen == "interior":
  if pos.distance_to(Vector2(50,88)) < 9: nearby = "exit"
  if pos.distance_to(NPCS[interior_name][1]) < 22: nearby = "board" if interior_name == "hall" else "npc"
 elif current_screen == "court" and pos.y > 81: nearby = "exit"
 if is_instance_valid(prompt):
  prompt.visible = nearby != ""
  prompt.text = "[E]  "+NAMES.get(nearby,{"apartment":"Magpahinga sa apartment","hub":"Pumunta sa kanto","exit":"Lumabas","board":"Buksan ang Raket Board","npc":"Kausapin ang may-ari"}.get(nearby,""))

func interact() -> void:
 if is_instance_valid(modal): return
 if current_screen == "hub":
  if nearby == "home": pos = Vector2(90,82); show_world(false)
  elif nearby == "court": show_court()
  elif nearby == "store" and quest_step == 1:
   quest_step = 2
   coins += 500
   show_world(true)
   info("NARATING MO ANG KANTO","Malamig ang hangin. Parang may nakatingin mula sa dilim. Kumpleto ang tatlong layunin ng unang gig.\n\nNatanggap: ₱500. Ihahanda pa ang susunod na kabanata.",func(): show_world(true))
  elif nearby in NPCS: open_interior(nearby)
 elif current_screen == "apartment_map":
  if nearby == "hub": hub_pos = Vector2(70,87); show_world(true)
  elif nearby == "apartment": save_progress(); info("PAHINGA MUNA","Puno ang HP at kape mo. Na-save ang kasalukuyang progreso.",func(): show_world(false))
 elif current_screen == "interior":
  if nearby == "exit": show_world(true)
  elif nearby == "board": show_quest_card()
  elif nearby == "npc": info(INTERIOR_DATA[NAMES[interior_name]].npc,INTERIOR_DATA[NAMES[interior_name]].text,close_modal)
 elif current_screen == "court" and nearby == "exit": show_world(true)

func open_interior(key: String) -> void:
 interior_name = key
 screen("interior")
 map_tiles("hall-night-v2.png" if key == "hall" else "interior-"+{"store":"tindahan","hardware":"hardware","junk":"junk"}[key]+".webp")
 hud(NAMES[key])
 var npc := Sprite2D.new()
 npc.texture = tex("npc-"+NPCS[key][0]+".png")
 var full_h := npc.texture.get_height()
 npc.scale = Vector2.ONE*118.0/full_h
 npc.offset.y = -full_h/2.0
 npc.position = NPCS[key][1]*Vector2(13.76,7.68)
 art.add_child(npc)
 if key == "hall":
  var a := AtlasTexture.new()
  a.atlas = npc.texture
  a.region = Rect2(0,0,npc.texture.get_width(),full_h*0.55)
  npc.texture = a
  npc.offset.y = -a.region.size.y/2.0
  place(button(ui,"RAKET BOARD  [E]",show_quest_card),Rect2(505,135,270,48))
 pos = Vector2(50,84)
 facing = 3
 spawn_player(118)
 update_world()

func show_court() -> void:
 screen("court")
 map_tiles("court-night-v2.png")
 hud("BARANGAY COURT")
 pos = Vector2(50,82)
 spawn_player(82)
 update_world()

func modal_box(title: String) -> VBoxContainer:
 close_modal()
 modal = Control.new()
 modal.size = Vector2(1376,768)
 ui.add_child(modal)
 var dim := ColorRect.new()
 dim.size = modal.size
 dim.color = Color(0,0.02,0.03,0.82)
 modal.add_child(dim)
 var v := column(panel(modal,Rect2(353,126,670,516)),18)
 text(v,title,30,GOLD)
 return v

func close_modal() -> void:
 if is_instance_valid(modal):
  modal.queue_free()
  modal = null

func info(title: String, line: String, callback: Callable) -> void:
 var v := modal_box(title)
 text(v,line,23)
 button(v,"TULOY",func(): close_modal(); callback.call(),true)

func show_quest_card() -> void:
 board_visited = true
 var v := modal_box("RAKET BOARD")
 text(v,"GIG 001  •  WHITE LADY SA KANTO",18,MINT)
 text(v,"May nagpapakita sa tindahan ni Aling Nena tuwing alas-dose. Puntahan ang kanto at alamin ang nangyayari.",23)
 text(v,"BAYAD  ₱500    /    LOKASYON  KANTO",17,GOLD)
 text(v,"✓ Tingnan ang board\n"+("✓" if quest_step > 0 else "○")+" Tanggapin ang gig\n"+("✓" if quest_step > 1 else "○")+" Puntahan ang kanto",18)
 if quest_step == 0: button(v,"TANGGAPIN ANG QUEST",func(): quest_step = 1; close_modal(); open_interior("hall"),true)
 button(v,"ISARA",func(): close_modal(); open_interior("hall"))

func pause_menu() -> void:
 var v := modal_box("PAHINGA SANDALI")
 text(v,"Naka-pause ang paglalakad. Balikan ang laro kapag handa ka na.",22)
 button(v,"BALIK SA LARO",close_modal,true)
 button(v,"I-SAVE ANG PROGRESO",func(): save_progress(); close_modal())
 button(v,"MAIN MENU",show_menu)

func _unhandled_key_input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo: return
 if event.keycode == KEY_ESCAPE:
  if is_instance_valid(modal): close_modal()
  elif current_screen in ["hub","apartment_map","interior","court"]: pause_menu()
  else: show_menu()
 elif event.keycode == KEY_TAB and is_instance_valid(tracker): journal_on = not journal_on; tracker.visible = journal_on
 elif event.keycode == KEY_F5: save_progress()
 elif event.keycode == KEY_E or event.keycode == KEY_ENTER:
  if current_screen == "title": show_menu()
  elif current_screen == "apartment_intro": advance_intro()
  elif current_screen == "story": advance_story()
  else: interact()

func save_progress() -> void:
 var f := FileAccess.open("user://soul_do_save.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"name":player_name,"role":player_role,"quest":quest_step,"board":board_visited,"coins":coins,"x":hub_pos.x,"y":hub_pos.y}))
 var l := text(ui,"PROGRESO NA-SAVE",17,GOLD)
 place(l,Rect2(550,720,400,32))
 get_tree().create_timer(3).timeout.connect(func():
  if is_instance_valid(l): l.queue_free()
 )

func load_progress() -> void:
 if not FileAccess.file_exists("user://soul_do_save.json"): return
 var data = JSON.parse_string(FileAccess.get_file_as_string("user://soul_do_save.json"))
 if not data is Dictionary: return
 player_name = str(data.get("name","Dan"))
 player_role = str(data.get("role","Raketero"))
 if not player_role in ROLES: player_role = "Raketero"
 quest_step = clampi(int(data.get("quest",0)),0,2)
 board_visited = bool(data.get("board",false))
 coins = int(data.get("coins",120))
 hub_pos = Vector2(float(data.get("x",70)),float(data.get("y",87)))
 show_world(true)
