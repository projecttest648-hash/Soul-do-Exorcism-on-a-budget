extends Control
## A live viewfinder and sweep receiver over the current room.
var file
var g
var index
var mode
var target
var dial=Vector2(5,3)
var elapsed=0.
var hold=0.
var paused=false
var phase=0
var band=0
var reverse=false
var vertical_held=false
var hint
var failed=0.
var tick=0.
const INK=Color("071522ed")
const MINT=Color("80efd2")
const GOLD=Color("ffca77")

func start(owner,which):
	file=owner
	g=file.g
	g.gesture.perform("camera" if which==0 else "radio")
	index=file.x.coast
	mode=which
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	target=Vector2([1,8,2,7,4,0,9,6,3,10][index],[2,1,4,3,0,5,2,4,1,3][index])
	if mode==0 and file.x.exposed==1 and index in [1,4,7]:
		phase=1
		target=Vector2(10,5)-target
	if mode==1:
		target=Vector2([12,3,16,6,18,2,13,8,15,4][index],3)
		dial.x=10
		if index in [3,6]:g.mission.voice.backwards("tide"+str(index))
	hint=g.text(self,"",18,g.PAPER)
	hint.position=Vector2(234,684)
	hint.size=Vector2(908,48)
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var top=g.text(self,file.title(index),20,g.GOLD)
	top.position=Vector2(275,86)
	top.size=Vector2(826,34)
	top.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	update_hint()

func aligned():
	if mode==1 and index in [2,5,8] and band!=[2,1,2][[2,5,8].find(index)]:return false
	if mode==1 and index in [3,6] and not reverse:return false
	return dial==target

func update_hint():
	var controls="D-pad / "+file.movement_hint()+file.book.t("  Tutok","  Aim") if mode==0 else file.book.t("Kaliwa / Kanan  Timpla","Left / Right  Tune")
	var action=file.book.t("Kunan","Shoot") if mode==0 else file.book.t("Irekord","Record")
	if mode==1 and index in [2,5,8]:
		controls+=file.book.t("    Taas / Baba   Linaw %d/3","    Up / Down   Filter %d/3")%(band+1)
	if mode==1 and index in [3,6]:
		controls+=file.book.t("    Taas   Baligtarin","    Up   Reverse")+"   "+("◀" if reverse else "▶")
	if mode==0 and index in [1,4,7]:controls+="   %d/2"%(phase+1)
	hint.text=controls+"      ·      "+g.vigil.hint(5)+" / A  "+action+"     ·     Esc / B  "+file.book.t("Balik","Back")
	if file.pause_key()!=KEY_P:hint.text+="     ·     "+file.pause_hint()+"  "+file.book.t("Hinto","Pause")
	if failed>0:hint.text=file.book.t("Mahina ang signal. Hanapin ang luntiang ilaw.","Weak signal. Find the mint light.")
	hint.modulate=MINT if aligned() else Color.WHITE

func set_paused(value):
	paused=value
	if mode==1 and index in [3,6]:g.mission.voice.stream_paused=paused
	update_hint()
	if paused:hint.text=file.book.t("Nakahinto","Paused")+"    ·    "+file.pause_hint()+"   "+file.book.t("Ituloy","Resume")
	queue_redraw()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_instance_valid(g) and g.modal==self:
		set_paused(true)

func handle(e):
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:g.ext.input.device=e.device
	var pad=e is InputEventJoypadButton and e.pressed
	var key=e is InputEventKey and e.pressed and not e.echo
	if (pad and e.button_index==JOY_BUTTON_START) or (key and e.keycode==file.pause_key()) or (paused and ((pad and e.button_index==JOY_BUTTON_A) or (key and e.keycode==KEY_ENTER))):
		set_paused(not paused)
		return true
	if (pad and e.button_index==JOY_BUTTON_B) or (key and e.keycode==KEY_ESCAPE):
		if mode==1 and index in [3,6]:g.mission.voice.silence()
		g.close_modal()
		g.update_world()
		return true
	if paused:return true
	if (pad and e.button_index==JOY_BUTTON_A) or (key and e.keycode in [KEY_ENTER,g.ext.input.bindings[5]]):
		if aligned() and phase==0 and mode==0 and index in [1,4,7]:
			phase=1
			file.x.exposed=1
			g.life.save()
			target=Vector2(10,5)-target
			g.mission.sounds.play("paper")
			update_hint()
		elif aligned():file.record(self)
		else:
			failed=.85
			g.mission.sounds.play("knock",-6)
			update_hint()
		return true
	if pad or key:
		var k=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT].find(e.button_index) if pad else g.ext.input.bindings.slice(0,4).find(e.keycode)
		if key and k<0:k=[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT].find(e.keycode)
		if k>=0:move([Vector2.UP,Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT][k])
	return true

func move(d):
	hold=.175
	var before=dial
	if mode==1:
		dial.x=clampf(dial.x+d.x,0,20)
		if d.y!=0:
			vertical_held=true
			if index in [2,5,8]:band=posmod(band-int(d.y),3)
			elif index in [3,6]:
				reverse=not reverse
				if reverse:g.mission.voice.speak("tide"+str(index))
				else:g.mission.voice.backwards("tide"+str(index))
	else:dial=(dial+d).clamp(Vector2.ZERO,Vector2(10,5))
	failed=0.
	if dial!=before:g.mission.sounds.play("key",-10,1.3-dial.distance_to(target)*.046)
	update_hint()

func _process(dt):
	if g.modal!=self or paused:return
	elapsed+=dt
	hold-=dt
	tick-=dt
	if failed>0:
		failed=maxf(0.,failed-dt)
		if failed<=0:update_hint()
	var d=g.ext.input.direction()
	# Tuning and aiming repeat. Reverse and filter take one step per press or tilt.
	if absf(d.y)<.25:vertical_held=false
	if hold<=0 and d.length()>.35:
		if absf(d.x)>absf(d.y):move(Vector2(signf(d.x),0))
		elif mode==0 or not vertical_held:move(Vector2(0,signf(d.y)))
	if mode==1 and tick<=0:
		tick=.6+absf(dial.x-target.x)*.065
		g.mission.sounds.play("static145",-19 if not aligned() else -13,.85+.02*dial.x)
	queue_redraw()

func _draw():
	if not g:return
	draw_rect(Rect2(0,0,1376,768),Color("07122366"))
	draw_rect(Rect2(264,81,848,49),INK)
	draw_rect(Rect2(216,677,944,61),INK)
	if paused:
		draw_rect(Rect2(0,0,1376,674),Color("031322ac"))
		return
	var ink=MINT if aligned() else GOLD
	var strength=1.-minf(1.,dial.distance_to(target)/11.)
	if mode==1 and dial==target and not aligned():strength=.61
	draw_rect(Rect2(380,653,616,12),INK)
	draw_rect(Rect2(384,656,608*strength,6),ink)
	if mode==0:
		var p=Vector2(278,195)+dial*Vector2(82,79)
		var q=Vector2(278,195)+target*Vector2(82,79)
		for i in 7:draw_circle(q,9+6*i,Color(MINT,.07+.02*sin(elapsed*3)))
		draw_trace(q,aligned())
		for s in [Vector2.ONE,Vector2(-1,1),Vector2(1,-1),-Vector2.ONE]:
			var edge=p+s*Vector2(60,55)
			draw_line(edge,edge-Vector2(19*s.x,0),ink,4)
			draw_line(edge,edge-Vector2(0,19*s.y),ink,4)
		if not aligned():draw_arc(p,9,0,TAU,16,ink,2)
	else:
		draw_rect(Rect2(187,190,1002,392),INK)
		for i in 21:
			var px=248+i*44
			draw_line(Vector2(px,236),Vector2(px,526),Color("233945"),1)
			draw_rect(Rect2(px,499,2,17 if i%5==0 else 9),MINT)
		for i in 214:
			var px=252+i*4
			var offset=sin(elapsed*4+i*.22)*sin(i*.07)
			draw_rect(Rect2(px,370-77*offset,4,3),MINT)
			draw_rect(Rect2(px,370-77*offset*cos(((target.x-dial.x) if strength!=.61 else 4.)*i*.018),4,3),ink)
		draw_rect(Rect2(246+dial.x*44,487,6,40),ink)
		draw_string(ThemeDB.fallback_font,Vector2(223,558),"FM     %.1f MHz   /   %d%%"%[88.+dial.x,strength*100],HORIZONTAL_ALIGNMENT_CENTER,930,21,ink)

# The camera resolves a different object in each location.
const TRACES=[
	["             ","  +++++++++  "," ++%##+##%++ ","  +%##+#%%+  ","   %##+##%   ","  +%##+#%%+  "," ++%##+##%++ ","  +++++++++  "],
	["     +++     ","   %%+*+%%   ","  %*******%  ","     +++     ","    +***+    ","   +*%%%*+   ","   +*%#%*+   ","   +**%**+   ","  %+++++++%  "],
	["      *      ","  *       *  ","    +++++    ","   +**%%%+   ","   +*%%%%+   "," * +*%%%%+ * ","   +%%%%%+   ","  %+++++++%  ","  *********  "],
	["      *      ","    * * *    ","    * * * *  ","    * % * *  ","  * *******  ","   *******   ","    *****    ","     ***     "],
	[" +++++++++++ "," +#########+ "," +#**###%%#+ "," +#**###%%#+ "," +#####%%%#+ "," +****#%%%%+ "," +++++++++++ "," +++++++%%%+ "],
	["      +++    ","     +***+   ","     +*#*+   ","     +***+   ","      +++    ","       +     ","       +++   ","       +     ","       +++   "],
	["  *********  ","  *%*%%***+  ","  ********+  ","  *%%%%%%*+  ","  *****%%%+  ","  *%%%*+#+*  ","  *****%%%+  ","  * * * * *  "],
	["      *      ","     +++     ","    +***+    ","   +**%%%+   ","   +*%%%%+   ","  +**%%%%%+  ","  +++++++++  ","     +%+     "],
	["     **      ","    *++ *    ","   *  + *    ","   * *  *  * ","  * +  * **  ","  **  * *  * "," *     *     ","   ++++++++  "],
	["   +++++++   ","  +#*****#+  "," +#*#####*#+ "," +#*#***#*#+ "," +#*#**##*#+ "," +#*#***#*#+ "," +#*#####*#+ ","  +#*****#+  ","   +++++++   "]]
func draw_trace(at,locked):
	var sprite=TRACES[index]
	var start_at=at-Vector2(39,sprite.size()*3)+Vector2(0,round(sin(3*elapsed)*2))
	var colors={"#":Color("172c44"),"+":Color("e9b361"),"%":Color("bc7651"),"*":Color("ffefc0")}
	for row in sprite.size():
		for col in sprite[row].length():
			var pixel=sprite[row][col]
			if pixel==" ":continue
			var pos=start_at+Vector2(col,row)*6
			if not locked:
				if (row+col+floori(elapsed*4))%6==0:continue
				draw_rect(Rect2(pos,Vector2(6,6)),Color(MINT,.28 if pixel=="#" else .74))
			else:
				draw_rect(Rect2(pos-Vector2(2,2),Vector2(10,10)),INK)
	for row in sprite.size() if locked else 0:
		for col in sprite[row].length():
			var pixel=sprite[row][col]
			if pixel!=" ":draw_rect(Rect2(start_at+Vector2(col,row)*6,Vector2(6,6)),colors[pixel])
