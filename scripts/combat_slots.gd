extends Control
## Common skill bar for the estate, tower and ritual encounters.
const PRICE=[10,14,16,20,0,24]
const DELAY=[2.4,5.,6.,8.,10.,12.]
const NAMES=["Ilag|Dodge","Tanglaw|Beacon","Asin|Salt","Kalasag|Ward","Hininga|Breathe"]
const UNIQUE={"Raketero":"Diskarte|Scrap kit","Albularyo":"Orasyon|Prayer","Drayber":"Busina|Horn","Maya":"Lunas|First aid","Nico":"Habol|Rush"}
var g
var field
var mode
var cool=[0.,0.,0.,0.,0.,0.]
var focus=0
var notice=""
var linger=0.
var label
var rush=0.
var slow=0.
var ward=0.
var dodge=0.
var vector=Vector2.ZERO
var point=Vector2.ZERO
var salt=0.
var flash=0.
var hurt=0.
var readout=-1
var redraw_in=0.
var stride=false
var slot_pad=false
var drain_lock=0.
const ICONS=[
	["   ##    ","  ##  ## "," ##  ##  ","##  ##   "," ##  ##  ","  ##  ## ","   ##    "],
	["   ###   ","  #   #  "," ####### ","  # * #  ","  #***#  ","  # * #  "," ####### "],
	["    *    ","   ***   ","  **#**  "," *#***** ","*********"," ####### ","  #####  "],
	["    #    "," ####### "," #  *  # "," # *** # ","  # * #  ","   # #   ","    #    "],
	["     ##  ","       # "," ######  ","         ","######## ","     #  #","      ## "],
	["    *    ","    #    ","  # # #  ","*##*#*##*","  # # #  ","    #    ","    *    "]]

const COUNT=6
static func mount(parent,compact=false,game=null,arena=null,kind="estate"):
	var bar=new()
	bar.name="CombatSlots"
	bar.mouse_filter=Control.MOUSE_FILTER_STOP
	bar.focus_mode=Control.FOCUS_NONE
	bar.size=Vector2(360,66)
	bar.pivot_offset=Vector2(180,66)
	bar.position=Vector2(508,690)
	if compact:bar.scale=Vector2(.76,.76)
	bar.z_index=4
	parent.add_child(bar)
	if game:bar.setup(game,arena,kind)
	return bar

func cut(x,y,w,h,c,corner=3):
	draw_rect(Rect2(x+corner,y,w-2*corner,h),c)
	draw_rect(Rect2(x,y+corner,w,h-2*corner),c)
	draw_rect(Rect2(x+2,y+2,w-4,h-4),c)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	cut(0,3,180,30,Color("07101bad"),6)
	cut(0,0,180,31,Color("08101a"),6)
	cut(1,1,178,29,Color("806448"),5)
	cut(2,2,176,27,Color("182d34"),4)
	for x in [2,176]:
		draw_rect(Rect2(x,8,2,15),Color("af8459"))
		draw_rect(Rect2(x,13,2,5),Color("ffe2a0"))
	for j in COUNT:
		var x=7+28*j
		cut(x,3,26,26,Color("050d19"),4)
		cut(x,3,26,25,Color("ae8757"),4)
		cut(x+1,4,24,23,Color("394852"))
		cut(x+2,5,22,21,Color("080f1d"))
		cut(x+3,7,20,18,Color("0f1d29"))
		draw_rect(Rect2(x+4,22,18,2),Color("162b37"))
		draw_rect(Rect2(x+4,3,18,1),Color("ffd991"))
		draw_rect(Rect2(x+4,26,18,1),Color("62757a"))
		for dx in [2,22]:
			for y in [5,24]:
				draw_rect(Rect2(x+dx,y,2,2),Color("a67a50"))
				draw_rect(Rect2(x+dx,y,1,1),Color("ffe8ad"))

		if not g:continue
		var ink=[Color("89e9cf"),Color("ffd371"),Color("d5e6fa"),Color("93bdff"),Color("9be99e"),Color("f0a3ad")][j]
		if cool[j]>0 or PRICE[j]>g.life.state.energy:ink=ink.darkened(.6)
		for r in 7:
			for k in 9:
				var cell=ICONS[j][r][k]
				if cell!=" ":draw_rect(Rect2(x+4+k*2,8+r*2,2,2),ink.lightened(.34) if cell=="*" else ink)
		if cool[j]>0:draw_rect(Rect2(x+3,24,20.*cool[j]/DELAY[j],2),Color("62bfa6"))
		if j==focus:draw_rect(Rect2(x,3,26,26),Color("f9d994"),false,1)
	if not g:return
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for j in COUNT:
		var caption=str(ceili(cool[j])) if cool[j]>0 else str(j+1)
		if cool[j]>0:draw_rect(Rect2(21+56*j,16,38,30),Color("071326e8"))
		draw_string(ThemeDB.fallback_font,Vector2(14+56*j,38 if cool[j]>0 else 21),caption,HORIZONTAL_ALIGNMENT_CENTER if cool[j]>0 else HORIZONTAL_ALIGNMENT_LEFT,52,18 if cool[j]>0 else 13,Color.WHITE)

func setup(game,arena,kind):
	g=game
	mode=kind
	field=arena
	label=g.text(self,"",15,g.PAPER)
	label.position=Vector2(366,1)
	label.size=Vector2(294,62)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_stylebox_override("normal",g.style(Color("091822ed"),Color("526469"),0))
	refresh()

func name_for(i):
	var pair=UNIQUE[g.player_role] if i==5 else NAMES[i]
	return pair.split("|")[int(g.language=="en")]

func refresh():
	if readout!=int(g.life.state.energy):
		readout=int(g.life.state.energy)
		g.life.update_badge()
	var msg=name_for(focus)+"    ·    "+str(PRICE[focus])+"  ⚡"
	if linger>0:msg=notice
	var caption=msg+"\n"+str(int(g.life.state.energy))+"  /  "+str(g.life.cap())+"    ·    "+("RB  /  R3" if slot_pad else "1 – 6")
	if label.text!=caption:label.text=caption
	redraw_in=.08
	queue_redraw()

func ready_now():
	if not is_instance_valid(field) or not is_instance_valid(g.modal) or get_parent()!=g.modal:return false
	if mode=="estate":return not field.frozen and not field.done and field.banish<=0 and field.transform_time<=0
	return field.running if mode=="tower" else not field.done and field.frozen<=0

func _gui_input(e):
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
		focus=clampi(floori((e.position.x-12.)/56.),0,5)
		slot_pad=false
		if e is InputEventMouseButton:use(focus)
		else:refresh()

func handle(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode>=KEY_1 and e.keycode<=KEY_6:
		slot_pad=false
		use(e.keycode-KEY_1)
		return true
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK]:
		slot_pad=true
		g.ext.input.device=e.device
		if e.button_index==JOY_BUTTON_RIGHT_SHOULDER:
			focus=(focus+1)%COUNT
			linger=0
			refresh()
		else:use(focus)
		return true
	return false

func use(i):
	if not ready_now() or i<0 or i>=COUNT:return false
	focus=i
	linger=1.
	if cool[i]>0 or g.life.state.energy<PRICE[i]:
		notice=g.life.t("Nagpapalamig","Cooling down") if cool[i]>0 else g.life.t("Kulang ang lakas","Low energy")
		refresh()
		return false
	vector=g.ext.input.direction().normalized()
	if vector==Vector2.ZERO:vector=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][g.facing]
	cool[i]=DELAY[i]
	g.life.state.energy-=PRICE[i]
	g.life.tiredness(0)
	notice=name_for(i)
	g.mission.sounds.play(["wind","bell145","paper","key","wind","eresa_piano"][i],-4,1.+i*.07)
	match i:
		0:dodge=.21
		1:
			flash=.5
			slow=2.4
		2:
			point=position_in_room()
			salt=4.5
		3:ward=1.95
		4:g.life.tiredness(36.)
		5:
			match g.player_role:
				"Raketero":
					for k in 5:cool[k]=0.
					g.life.tiredness(12.)
				"Albularyo":
					ward=3.6
					g.life.fright(-15.)
				"Drayber":
					slow=5.
					flash=.48
				"Maya":
					if mode=="estate":field.hearts=mini([4,3,2][g.vigil.prefs.danger],field.hearts+1)
					elif mode=="tower":field.possession=maxf(0.,field.possession-65.)
					else:field.grace=4.
					g.life.fright(-9.)
				"Nico":rush=5.
	refresh()
	return true

func position_in_room():
	if mode=="estate":return g.pos*field.S
	return field.hand if mode=="tower" else field.hero

func step_time(dt):
	for i in COUNT:cool[i]=maxf(0.,cool[i]-dt)
	for k in ["linger","rush","dodge","slow","ward","flash","hurt","salt","drain_lock"]:
		set(k,maxf(0.,get(k)-dt))
	redraw_in-=dt
	if redraw_in<=0 or readout!=int(g.life.state.energy):refresh()

func sprint():
	return rush>0 or (g.ext.input.sprint() and g.life.can_run())

func move_cost(dt,running,moved):
	stride=running and moved
	if stride and rush<=0:
		g.life.tiredness(-dt*(6.5 if 0 in g.life.state.skills else 10.))
		drain_lock=.6
	elif drain_lock<=0:g.life.tiredness(dt*4.)

func blocked():
	return ward>0 or (dodge>0 and stride)

func pace(enemy):
	if salt>0 and enemy.distance_to(point)<50:return .18
	return .43 if slow>0 else 1.

func paint(canvas,p,elapsed):
	if salt>0:
		for i in 32:
			var dot=point+Vector2.from_angle(i*TAU/32.)*(47+i%4)
			canvas.draw_rect(Rect2(dot.round(),Vector2(2,2)),Color("f0e1bf"))
	if ward>0 or flash>0:
		canvas.draw_arc(p-Vector2(0,20),32+sin(elapsed*7)*2,0,TAU,30,Color("79fce9b0"),2.)
	if dodge>0 and stride:
		for i in 5:
			var a=p-vector*14+Vector2(-vector.y,vector.x)*(i-2)*6-Vector2(0,17)
			canvas.draw_line(a,a-vector*(24-i*3),Color("abf6ddab"),2)
	if hurt>0:
		canvas.draw_string(ThemeDB.fallback_font,p-Vector2(9,82-hurt*29),"−1",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ff8574"))
