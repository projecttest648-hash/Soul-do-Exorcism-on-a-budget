extends Button
## Seconds of active play correspond to minutes in San Isidro.
const START := 21.0*60
const DAY := 1440.0
var minute := -1
var is_night := true
var phase := ""
var daylight := 0.0
var icon_color := Color("#ffd486")

func _init() -> void:
	name = "BarangayClock"
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_font_size_override("font_size",16)
	add_theme_color_override("font_color",Color("#f4ede1"))
	add_theme_color_override("font_hover_color",Color("#ffda91"))
	add_theme_color_override("font_pressed_color",Color("#91d8bb"))
	alignment = HORIZONTAL_ALIGNMENT_CENTER
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

func refresh(minutes: float) -> void:
	minute = int(minutes)
	var hour := floori(minute/60.0)
	is_night = hour<6 or hour>=18
	daylight = smoothstep(285.,425.,minutes)*(1.0-smoothstep(995.,1155.,minutes))
	if hour<5: phase="Madaling-araw"
	elif hour<6: phase="Bukang-liwayway"
	elif hour<12: phase="Umaga"
	elif hour<13: phase="Tanghali"
	elif hour<17: phase="Hapon"
	elif hour<18: phase="Takipsilim"
	else: phase="Gabi"
	text = "%d:%02d %s  ·  %s" % [12 if hour%12==0 else hour%12,minute%60,"AM" if hour<12 else "PM",tr(phase)]
	var face:=get_theme_font("font")
	var px:=16
	while px>11 and face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>148:px-=1
	add_theme_font_size_override("font_size",px)
	tooltip_text = tr("Baguhin ang oras")
	icon_color = Color("#ffcf76") if not is_night else Color("#ffe0a0")
	queue_redraw()

func _draw() -> void:
	var c := Vector2(24,size.y*0.5)
	if is_night:
		for y in range(-9,10):
			for x in range(-9,10):
				if x*x+y*y<=81 and (x-4)*(x-4)+(y+4)*(y+4)>66:
					draw_rect(Rect2(c+Vector2(x,y),Vector2.ONE),icon_color)
		draw_rect(Rect2(c+Vector2(4,-8),Vector2(2,6)),icon_color)
		draw_rect(Rect2(c+Vector2(2,-6),Vector2(6,2)),icon_color)
	else:
		draw_circle(c,6,icon_color)
		for i in range(8):
			var d := Vector2.from_angle(i*TAU/8)
			draw_line(c+d*8,c+d*11,icon_color,2)
