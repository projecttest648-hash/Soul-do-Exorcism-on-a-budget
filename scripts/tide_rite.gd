extends Control
## The last rite is reversible until all eight tolls or delivery to the boat.
const INK=Color("0b1b2afa")
const MINT=Color("8af3d3")
const AMBER=Color("ffcf7b")
const GRID=["..##...#.","#....#...","..##.#.#.",".#...#.#.","...#...#."]
const HANDOFF=Rect2(478,514,420,48)
const BELL_AREA=Rect2(362,254,652,196)
var tide
var g
var path
var step=0
var elapsed=0.
var lock=0.
var paused=false
var boat=Vector2i(0,4)
var hint
var miss=0.

func start(owner,choice):
	tide=owner
	g=owner.g
	path=choice
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var heading=g.text(self,tide.book.t("Walong kalembang","Eight tolls") if path==0 else tide.book.t("Ang tiket ni Luz","Luz’s ticket"),26,AMBER)
	heading.position=Vector2(208,190)
	heading.size=Vector2(960,42)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint=g.text(self,"",18,g.PAPER)
	hint.position=Vector2(198,506)
	hint.size=Vector2(980,85)
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	show_hint()

func show_hint():
	var action=g.vigil.hint(5)+" / A"
	hint.position.y=506
	if paused:
		hint.text=tide.book.t("Nakahinto","Paused")+"    ·    "+action+"  "+tide.book.t("Ituloy","Resume")
		return
	if path==0:
		hint.text=action+"    "+tide.book.t("Pumindot sa berdeng bahagi.","Strike inside the green band.")+"     %d / 8"%step
		if miss>0:hint.text=tide.book.t("Bitawan. Hintaying muling magberde.","Release. Wait for green before striking again.")
	else:
		hint.text="D-pad / "+tide.movement_hint()+"    "+tide.book.t("Ilapit sa bangka ang tiket. Iwasan ang mga bato.","Guide the ticket to the boat. Avoid the rocks.")
		if boat==Vector2i(8,0):
			hint.position.y=536
			hint.text=tide.book.t("Permanente ang pasya.","This decision is permanent.")+"     ·     Esc / B   "+tide.book.t("Bumalik","Back")
			return
	hint.text+="\n"+tide.pause_hint()+"   "+tide.book.t("Hinto","Pause")+"      ·      Esc / B   "+tide.book.t("Bumalik","Back")
func complete():
	return step==8 if path==0 else step==1 and boat==Vector2i(8,0)
func swing():
	return sin(elapsed*2.35)
func center():
	return [-.45,.43,0.,.61,-.29,.24,-.61,0.][mini(step,7)]
func set_paused(value):
	paused=value
	show_hint()
	queue_redraw()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_instance_valid(g) and g.modal==self:
		set_paused(true)

func handle(e):
	var pad=e is InputEventJoypadButton and e.pressed
	var key=e is InputEventKey and e.pressed and not e.echo
	var tap=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if not (pad or key or tap):return true
	if (key and e.keycode==KEY_ESCAPE) or (pad and e.button_index==JOY_BUTTON_B):
		tide.link()
		return true
	# A click outside the action cannot choose an ending or cost a bell.
	var click_action=tap and (BELL_AREA if path==0 else HANDOFF).has_point(e.position)
	var space=key and e.keycode==KEY_SPACE and KEY_SPACE not in g.ext.input.bindings.slice(0,4)
	var use=click_action or space or (pad and e.button_index==JOY_BUTTON_A) or (key and e.keycode in [g.ext.input.bindings[5],KEY_ENTER])
	if (key and e.keycode==tide.pause_key()) or (pad and e.button_index==JOY_BUTTON_START) or (paused and use):
		set_paused(not paused)
		return true
	if paused:return true
	if path==1 and boat!=Vector2i(8,0):
		var k=-1
		if pad:k=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT].find(e.button_index)
		if key:
			k=g.ext.input.bindings.slice(0,4).find(e.keycode)
			if k<0:k=[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT].find(e.keycode)
		var dest=boat
		if k>=0:dest+=[Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT][k]
		if tap:
			var cell=Vector2i(((e.position-Vector2(463,248))/50.).floor())
			if (cell-boat).length_squared()==1:dest=cell
		if dest!=boat and Rect2i(0,0,9,5).has_point(dest) and GRID[dest.y][dest.x]==".":
			boat=dest
			g.mission.sounds.play("key",-7,.91+dest.x*.03)
		show_hint()
		queue_redraw()
		return true
	if not use:return true
	if path==0 and (lock>0. or miss>0.):
		# One strike per swing. Repeated taps cannot ride the cooldown.
		lock=.38
		miss=.38
		show_hint()
		return true
	if path==0 and absf(swing()-center())>.25:
		step=maxi(0,step-1)
		miss=.45
		g.mission.sounds.play("knock",-6)
	else:
		miss=0.
		lock=.38
		step+=1
		g.mission.sounds.play("bell145",-3,.82+step*.055)
	show_hint()
	if complete():tide.resolve(9,path)
	return true
func _process(dt):
	if paused or g.modal!=self:return
	elapsed+=dt
	lock=maxf(0.,lock-dt)
	if miss>0:
		miss-=dt
		if miss<=0:show_hint()
	queue_redraw()
func _draw():
	draw_rect(Rect2(0,0,1376,768),Color("03091685"))
	draw_rect(Rect2(190,164,996,441),INK)
	draw_rect(Rect2(190,164,996,441),Color("a48558"),false,2.)
	if path==0:
		var offset=roundf(swing()*300)
		for i in 8:
			var x0=408+80*i
			var c=AMBER if i<step else Color("475461")
			draw_rect(Rect2(x0-11,282,22,31),c)
			draw_rect(Rect2(x0-16,307,32,6),c)
			draw_rect(Rect2(x0-4,313,8,6),c.lightened(.2))
			draw_rect(Rect2(x0-3,275,6,7),c)
			if i<step:
				draw_circle(Vector2(x0,300),30,Color("fca34c21"))
				draw_rect(Rect2(x0-8,286,4,16),Color("fff4bf"))
		draw_rect(Rect2(382,392,612,27),Color("284153"))
		draw_rect(Rect2(613+center()*300,392,150,27),MINT if lock<=0 and miss<=0 else Color("506775"))
		draw_rect(Rect2(683+offset,380,10,52),Color("e1554d") if miss>0 else AMBER)
		draw_rect(Rect2(687+offset,380,2,52),INK)
	else:
		if boat==Vector2i(8,0) and not paused:
			var caption=g.vigil.hint(5)+" / A    "+tide.book.t("Iabot kay Ramon","Give it to Ramon")
			draw_rect(HANDOFF,MINT if HANDOFF.has_point(get_local_mouse_position()) else AMBER)
			draw_rect(HANDOFF.grow(-4),Color("9e6e3a"),false,2.)
			draw_string(ThemeDB.fallback_font,HANDOFF.position+Vector2(0,31),caption,HORIZONTAL_ALIGNMENT_CENTER,HANDOFF.size.x,20,INK)
		for row in 5:
			for col in 9:
				var p=Vector2(463+50*col,248+50*row)
				draw_rect(Rect2(p,Vector2(48,48)),Color("16334a"))
				var rock=GRID[row][col]=="#"
				if rock:
					draw_rect(Rect2(p+Vector2(7,18),Vector2(34,19)),Color("505a72"))
					draw_rect(Rect2(p+Vector2(14,11),Vector2(21,15)),Color("767d8b"))
				else:
					draw_rect(Rect2(p+Vector2(13+5*sin(2*elapsed+row+col),32),Vector2(21,2)),Color("346583"))
				if col==8 and row==0:
					draw_rect(Rect2(p+Vector2(5,23),Vector2(38,7)),MINT)
					draw_rect(Rect2(p+Vector2(10,29),Vector2(28,6)),MINT.darkened(.3))
					draw_rect(Rect2(p+Vector2(15,13),Vector2(14,10)),Color.WHITE)
				if Vector2i(col,row)==boat:
					draw_rect(Rect2(p+Vector2(8,14),Vector2(32,20)),AMBER)
					draw_rect(Rect2(p+Vector2(13,19),Vector2(14,3)),INK)
					for i in 3:draw_rect(Rect2(p+Vector2(30,15+6*i),Vector2(2,3)),INK)
					draw_rect(Rect2(p,Vector2(48,48)),AMBER,false,2.)
