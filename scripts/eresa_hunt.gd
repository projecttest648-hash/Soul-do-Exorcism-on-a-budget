extends Control

# Real room coordinates. Walking respects the furniture, but a shadow can pass through it.
const S=Vector2(6.88,3.84)
const TRAIL=[Vector2(154,214),Vector2(520,215),Vector2(344,148)]
const SEALS=[Vector2(190,226),Vector2(496,226),Vector2(344,313),Vector2(344,148)]
const HOOD=[
	"      aa       ",
	"    aabbaa     ",
	"   abbccbaa    ",
	"   ab1111ba    ",
	"  abb1111bba   ",
	"  ab111111ba   ",
	"  ab1ee1ee1a   ",
	"  ab111111ba   ",
	"  abb1111bba   ",
	" aabbb11bbbaa  ",
	" ab111bb111ba  ",
	"abb11dbbd11bba ",
	"ab1111dd1111ba ",
	"ab1111gg1111ba ",
	"ab11b1dg1b11ba ",
	"a11bb1111bb11a ",
	"a1bbb1111bbb1a ",
	"a1abb1111bba1a ",
	" abb111111bba  ",
	" abb111111bba  ",
	" abb111b11bba  ",
	" ab1111b111ba  ",
	" a1111bbb111a  ",
	" a11bbbab111a  ",
	" a1aaba aba1a  ",
	" aa  a   a aa  ",
	" a       a  a  "
]
const COLORS={"1":Color("100f20"),"a":Color("060d19"),"b":Color("31253b"),"c":Color("67445a"),"e":Color("ffdf90"),"g":Color("ffd46b"),"d":Color("ad6642")}
var book
var g
var boss:bool
var targets:Array
var step=0
var shield=0.
var elapsed=0.
var stalker:Vector2
var phase="follow"
var timer=0.
var aim:Vector2
var hearts=2
var grace=0.
var done=false
var frozen=false
var ui_text:Label

func start(owner,final):
	book=owner
	g=book.g
	boss=final
	targets=SEALS if boss else TRAIL
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	g.prompt.hide()
	g.world.wild.settle(g.mission.sounds)
	g.pos=Vector2(344,278)/S
	g.update_sprite(false)
	stalker=Vector2(344,146)
	var diff=book.v.prefs.danger
	hearts=[4,3,2][diff]
	grace=1.0
	timer=2.4
	ui_text=g.text(self,"",17,g.GOLD)
	ui_text.position=Vector2(270,698)
	ui_text.size=Vector2(836,44)
	ui_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	ui_text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	g.mission.sounds.play("wind",-3)
	caption()

func caption():
	var task=book.t("Tatak","Seals") if boss else book.t("Ilaw","Lights")
	ui_text.text=task+"   %d / %d     ·     "%[step,targets.size()]+book.t("Buhay","Life")+"   %d     ·     "%hearts+book.v.key(4)+book.t("  Takbo     ·     Esc  Umatras","  Sprint     ·     Esc  Retreat")
	if phase=="warn":ui_text.text=book.t("UMIWAS SA PULANG GUHIT","DODGE THE RED LINE")
	if frozen:ui_text.text=book.t("Huminto ang laro    ·    Enter  Magpatuloy    ·    Esc  Umatras","Paused    ·    Enter  Resume    ·    Esc  Retreat")

func handle(e):
	var retreat=false
	var proceed=false
	if e is InputEventJoypadMotion or e is InputEventJoypadButton:g.ext.input.device=e.device
	if e is InputEventJoypadButton and e.pressed:
		retreat=e.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]
		proceed=e.button_index==JOY_BUTTON_A
	if e is InputEventKey and e.pressed and not e.echo:
		retreat=e.keycode==KEY_ESCAPE
		proceed=e.keycode==KEY_ENTER
	if retreat:
		if frozen:finish(false)
		else:frozen=true
	elif proceed:frozen=false
	caption()
	return e is InputEventKey or e is InputEventJoypadButton

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(ui_text):
		frozen=true
		caption()

func finish(won):
	if done:return
	done=true
	set_process(false)
	book.hunted(self,won)

func _process(delta):
	if done or frozen or g.modal!=self:return
	var dt=minf(delta,.05)
	elapsed+=dt
	var control=g.ext.input
	var dir:Vector2=control.direction()
	var move=dir*dt*(155. if control.sprint() else 105.)
	var at:Vector2=g.pos*S
	var w=g.world.wild
	for offset in [Vector2(move.x,0),Vector2(0,move.y)]:
		if w.walkable(at+offset) and at.y+offset.y<=335:at+=offset
	g.pos=at/S
	if dir!=Vector2.ZERO:
		g.facing=g.HumanWalk.direction_row(dir)
		g.anim+=dt*(1.55 if control.sprint() else 1.)
	g.update_sprite(dir!=Vector2.ZERO)
	if at.distance_to(targets[step])<20:
		g.mission.sounds.play("bell145",-3,1.+.14*step)
		step+=1
		shield=.55
		if step==targets.size():
			finish(true)
			return
		caption()
	grace-=dt
	shield-=dt
	if grace<=0:
		pursue(dt,at)
		if at.distance_to(stalker)<21 and shield<=0:
			hearts-=1
			shield=1.65
			g.mission.sounds.play("wind")
			if hearts==0:
				finish(false)
				return
			stalker=Vector2(120 if at.x>344 else 565,152)
			phase="follow"
			timer=2.1
			caption()
	queue_redraw()

func pursue(dt,at):
	timer-=dt
	var pace=[.74,1.,1.16][book.v.prefs.danger]
	match phase:
		"follow":
			stalker=stalker.move_toward(at,dt*(64 if boss else 49)*pace)
			if boss and timer<=0:
				phase="warn"
				aim=(stalker+stalker.direction_to(at)*290).clamp(Vector2(84,140),Vector2(595,326))
				timer=.92
				g.mission.sounds.play("wind",-6)
				caption()
		"warn":
			if timer<=0:
				phase="dash"
				timer=.72
				caption()
		"dash":
			stalker=stalker.move_toward(aim,dt*410)
			if timer<=0 or stalker.distance_to(aim)<1:
				phase="follow"
				timer=1.9

func _draw():
	if done or not g or step>=targets.size():return
	draw_rect(Rect2(265,696,846,48),Color("091723f6"))
	draw_rect(Rect2(265,696,846,2),Color("9d8556"))
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	if phase=="warn":
		draw_line(stalker,aim,Color("d04b5944"),38)
		draw_dashed_line(stalker,aim,Color("ff9479"),2.,8.)
		draw_arc(aim,18,0,TAU,24,Color("ff9479"),2)
	for j in targets.size():
		var center:Vector2=targets[j]
		if j<step:
			draw_arc(center,10,0,TAU,22,Color("72c5b877"),1)
			continue
		if j>step:continue
		for i in 6:draw_circle(center,12+4*i,Color(.36,.98,.87,.08))
		for i in 4:
			var a=elapsed+i*PI/2
			draw_arc(center,18,a,a+1.2,9,Color("a0f7e5"),2)
		center.y-=9+3*sin(elapsed*4)
		draw_rect(Rect2(center-Vector2(3,6),Vector2(6,11)),Color("ffd588"))
		draw_rect(Rect2(center-Vector2(1,9),Vector2(2,10)),Color("fffae8"))
	if shield>0:draw_arc(g.pos*S,20,0,TAU,30,Color("ffeda3"),2)
	var unit=2.5 if boss else 2.
	for j in 6:draw_circle(stalker-Vector2(0,26),22+j*5,Color(.31,.06,.17,.095))
	var origin=(stalker-Vector2(7.5,27)*unit+Vector2(0,2*sin(elapsed*5))).floor()
	for y in HOOD.size():
		for i in HOOD[y].length():
			var k=HOOD[y][i]
			if k!=" ":draw_rect(Rect2((origin+Vector2(i,y)*unit).floor(),Vector2.ONE*ceilf(unit)),COLORS[k])
	for j in 14:
		var z=fposmod(j*.386+elapsed*.63,1.)
		draw_rect(Rect2((stalker+Vector2(20*sin(j*3+z),-z*56)).floor(),Vector2(2,3)),Color(.89,.48,.36,.55*sin(z*PI)))
