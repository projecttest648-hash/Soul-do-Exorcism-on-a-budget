extends Control
## A small, non-modal companion to the full quest drawer.
const Brief=preload("res://scripts/quest_brief.gd")
const Step=preload("res://scripts/story_data.gd").Step
const WIDTH=286
const GOLD=Color("f4ce85")
const MINT=Color("95e2cb")
const IVORY=Color("fcf5df")
const RULE=Color("395463")
const SCALE=Vector2(6.88,3.84)
var g
var info=Brief.new()
var lower:=false
var title:Label
var distance:Label
var action:Label
var leg:Label
var guide:Label
var lesson:Label
var heading:Button
var skip:Button
var minimize:Button
var separator:=0
var tip_top:=0
var last_lessons:=-1
var last_kind:=""
var last_text:=""
var next_poll:=0
var last_metres:=-2
var yielding_space:=false
var expanded_area:=Rect2()

func t(a,b):return g.life.t(a,b)
func key(i):return g.vigil.hint(i)
func label_at(id:String,w:int,font:int,colour:Color,strong:=false)->Label:
	var line:Label=g.text(self,"",font,colour)
	line.name=id
	line.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
	if strong:line.add_theme_font_override("font",g.Silay.bold())
	line.size=Vector2(w,0)
	line.add_theme_constant_override("line_spacing",1)
	return line

func chip(id:String,rect:Rect2,call:Callable)->Button:
	var b:Button=g.kit.button(self,"",rect,call,false,12)
	b.name=id
	b.focus_mode=Control.FOCUS_NONE
	b.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_color_override("font_color",MINT)
	return b

func setup(game,at_bottom:bool):
	g=game
	name="QuestGlance"
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	lower=at_bottom
	heading=chip("OpenQuests",Rect2(9,3,128,26),g.toggle_quest_drawer)
	heading.alignment=HORIZONTAL_ALIGNMENT_LEFT
	heading.add_theme_font_override("font",g.Silay.bold())
	heading.add_theme_font_size_override("font_size",13)
	heading.add_theme_color_override("font_color",GOLD)
	minimize=chip("Collapse",Rect2(WIDTH-33,3,26,25),collapse)
	minimize.add_theme_font_size_override("font_size",17)
	title=label_at("Destination",WIDTH-90,15,IVORY,true)
	distance=label_at("Distance",66,15,GOLD,true)
	distance.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	distance.autowrap_mode=TextServer.AUTOWRAP_OFF
	distance.position=Vector2(WIDTH-78,38)
	leg=label_at("NextStop",WIDTH-24,13,MINT)
	action=label_at("Task",WIDTH-24,14,Color("e1ebef"))
	guide=label_at("Progress",WIDTH-120,12,MINT,true)
	lesson=label_at("Tip",WIDTH-24,13,Color("d0e4e2"))
	skip=chip("Tutorial",Rect2(WIDTH-119,3,82,25),toggle_tips)
	size=Vector2(WIDTH,32)

func collapse():
	g.kit.brief_closed=not g.kit.brief_closed
	refresh()
	arrange()

func toggle_tips():
	var m=g.mission
	m.lessons=0 if (m.lessons & m.GUIDE_OFF) else m.GUIDE_OFF
	g.kit.brief_closed=false
	refresh()
	g.save_progress(true)

func arrange():
	var kit=g.kit
	visible=not kit.folded
	var map=kit.small_map
	var h:float=map.size.y*map.scale.y
	var y:=roundf(745-h-size.y-7) if lower and visible else (667.0 if lower else 77.0)
	map.position.y=y
	var right=map.position.x+roundf(map.size.x*map.scale.x)
	var x=right+(3 if lower else -26)
	kit.fold.position=Vector2(x,y+1)
	kit.strip.get_node("Zoom").position=Vector2(x,y+26)
	position=Vector2(28,y+ceilf(h)+7)

func put(line:Label,value:String,y:int)->int:
	line.visible=value!=""
	if not line.visible:return y
	line.text=value
	line.position=Vector2(12,y)
	line.size.y=0
	# Wrapped labels report their actual line count after their width is set.
	line.size.y=line.get_line_count()*(line.get_line_height()+1)
	return y+ceili(line.size.y)

func lesson_text():
	var m=g.mission
	var step:int=g.quest_step
	var held:int=m.lessons
	var n:=0
	var text:=""
	if not (held & m.WALKED):
		n=1
		var move=" ".join([g.vigil.key(0),g.vigil.key(1),g.vigil.key(2),g.vigil.key(3)])
		text=t("Maglakad gamit ang %s. Hawakan ang %s habang naglalakad para bumilis.","Move with %s. Hold %s while walking to speed up.")%[move,key(4)]
	elif not (held & m.MAP_OPENED):
		n=2
		text=t("Buksan ang Mapa %s. Ikaw ang bilog. Ang metro ay layo sa susunod na marka. Esc para bumalik.","Open Map %s. You’re the dot. Metres show the distance to your next marker. Esc returns to play.")%key(9)
	elif not (held & m.QUEST_OPENED):
		n=3
		text=t("Pindutin ang %s para makita ang mga hakbang. Ang may tsek ay tapos na.","Press %s for the full list of steps. A check means you’ve finished that step.")%key(6)
	elif not (held & m.BAG_OPENED):
		n=4
		text=t("Buksan ang Bag %s. Sa Suplay makikita at makakain ang biniling prutas. Esc para bumalik.","Open Bag %s. Select Supplies to find and eat fruit you buy. Esc returns to play.")%key(8)
	else:
		match step:
			Step.HALL:
				if g.world.kind in g.district.D.ROUTE and g.world.kind!="hub":
					text=t("Lumakad hanggang sa dulo ng kalsada. Awtomatiko kang lilipat sa susunod na lugar.","Walk off the end of the road to reach the next area automatically.")
				else:text=t("Sundan ang gintong marka. Puwede ring i-click ang utos na lalabas sa itaas.","Follow the gold marker. You can also click the prompt at the top of the screen.")
			Step.ENVELOPE:
				text=t("Gamitin ang %s sa sobre. Pumili ng sagot para tanggapin ang unang kaso.","Use %s on the envelope. Choose a reply to accept your first case.")%key(5)
			Step.STORE,Step.EDDIE,Step.BOY:
				text=t("Pindutin ang %s para balikan ang mga clue at usapan sa kuwaderno.","Press %s to review clues and conversations in your notebook.")%key(19)
			Step.FIRST,Step.ELENA:
				text=t("Gabi mula 6 PM hanggang 6 AM. Pindutin ang orasan para pumili ng oras.","Night runs from 6 PM to 6 AM. Click the clock to choose a time.")
			Step.PAPER,Step.SEARCH,Step.PHOTO:
				text=t("Lumapit sa kislap at pindutin ang %s. Tingnan ang ebidensiya sa Bag %s.","Stand by the glint and press %s. Check your evidence in Bag %s.")%[key(5),key(8)]
			_:
				text=t("Mag-save gamit ang %s. Sa Esc makikita ang mga opsyon at kontrol.","Save with %s. Press Esc for settings and controls.")%key(18)
	return [t("GABAY","GUIDE")+("    %d / 4"%n if n else ""),text]

func refresh():
	var m=g.mission
	var first:bool=g.quest_step<Step.DONE
	var tips:bool=first and (m.lessons & m.GUIDE_OFF)==0
	var compact:bool=g.kit.brief_closed or yielding_space
	last_lessons=m.lessons
	last_kind=g.world.kind
	next_poll=Time.get_ticks_msec()+300
	info.read(g)
	var help=lesson_text() if tips else ["",""]
	var state=str(info.code,info.place,info.hours,info.via,info.task,help,compact,first,g.language,key(6))
	if state==last_text:return
	last_text=state
	heading.text=t("GAWAIN","QUESTS")+"    "+key(6)
	minimize.text="+" if compact else "−"
	minimize.tooltip_text=t("Palawakin","Expand") if compact else t("Paliitin","Minimize")
	skip.visible=first and not compact
	skip.text=t("Laktawan","Skip tips") if tips else t("Gabay","Guide")
	skip.tooltip_text=t("Itago ang gabay","Hide tutorial") if tips else t("Ulitin ang gabay","Replay tutorial")
	for node in [title,distance,leg,action,guide,lesson]:node.hide()
	tip_top=0
	last_metres=-2
	var y:=32
	if not compact:
		var caption=info.code+"  |  "+info.place
		if info.hours!="":caption+=" ("+info.hours+")"
		y=put(title,caption,38)+6
		if info.via!="":y=put(leg,info.via,y-3)+6
		separator=y
		y=put(action,info.task,y+7)+9
		if tips:
			tip_top=y
			skip.position=Vector2(WIDTH-90,y+1)
			y=put(guide,help[0],y+6)+5
			y=put(lesson,help[1],y)+10
		else:skip.position=Vector2(WIDTH-119,3)
	size=Vector2(WIDTH,y)
	arrange()
	if not compact:expanded_area=get_global_rect()
	queue_redraw()

func track(point:Vector2):
	if g.mission.lessons!=last_lessons or g.world.kind!=last_kind or Time.get_ticks_msec()>=next_poll:refresh()
	# Compare the full body to the expanded card even while it is collapsed.
	# Keep the manual minimize setting intact and avoid flicker along the edge.
	var height:float=g.world.adult_height()*2.
	var body:=Rect2(g.actor.position-Vector2(height*.35,height+6.),Vector2(height*.7,height+10.))
	var hover:=get_global_rect().has_point(get_global_mouse_position())
	var hide_tips:bool=not g.kit.brief_closed and not hover and expanded_area.grow(12. if yielding_space else 3.).intersects(body)
	if hide_tips!=yielding_space:
		yielding_space=hide_tips
		refresh()
	modulate.a=.12 if get_global_rect().intersects(body) and not hover else 1.
	if g.kit.brief_closed or yielding_space:return
	var metres:=-1
	if info.target!="" and point.is_finite():
		# Local map pixels, not viewport pixels. Indoors characters are drawn larger.
		var offset:Vector2=(point-g.pos*SCALE)
		if g.world.passage:offset*=g.world.passage.STEP
		metres=roundi(offset.length()*1.7/maxf(1.,g.world.adult_height()))
	if metres==last_metres:return
	last_metres=metres
	distance.visible=metres>=0 or (info.target!="" and info.target==g.world.kind)
	distance.text="(%d m)"%metres if metres>=0 else t("Dito","Here")

func _draw():
	draw_style_box(g.style(Color("0c1c2aed"),Color("405f6b"),0),Rect2(Vector2.ZERO,size))
	if g.kit.brief_closed or yielding_space:return
	draw_rect(Rect2(12,31,WIDTH-24,1),RULE)
	draw_rect(Rect2(12,31,38,1),GOLD)
	draw_rect(Rect2(12,separator,WIDTH-24,1),RULE)
	if tip_top:
		draw_rect(Rect2(1,tip_top,WIDTH-2,size.y-tip_top-2),Color("16363dd9"))
		draw_rect(Rect2(1,tip_top,2,size.y-tip_top-3),MINT)
