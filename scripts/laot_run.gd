extends Control
## A trace opens a playable recollection. Only a complete scene unlocks the board.
## Persist the scale result and boss checkpoints, never transient enemy positions.
const WEIGHTS=[2,5,9,13]
const TABLE=[1,6,2,5,0,7,3,4]
const BELLS=[0,2,1]
const ROUTES={
	0:[Vector2(175,164),Vector2(350,265),Vector2(516,165)],
	1:[Vector2(312,149),Vector2(571,266)],
	2:[Vector2(167,151),Vector2(318,278),Vector2(484,150),Vector2(610,219)],
	3:[Vector2(193,271),Vector2(379,163),Vector2(578,252)],
	8:[Vector2(574,172),Vector2(114,172)],
	9:[Vector2(162,169),Vector2(325,257),Vector2(492,166)]
}
const RECORDS=[
	"Guwardiya  ·  Mando\nNasa pantalan ako. Hindi ako umalis sa puwesto ko.|Guard  ·  Mando\nI stayed at the pier. I never left my post.",
	"Kawani  ·  Mila\nSa presinto mismo pumirma si Mando nang 1:15.|Clerk  ·  Mila\nMando signed here at the station at 1:15.",
	"Orasan sa pantalan  ·  1:00–1:30\nTuloy ang kuha ng kamera. Nasa gate si Mando.|Dock camera  ·  1:00–1:30\nUnbroken footage. Mando is at the gate."
]
var file
var g
var art=preload("res://scripts/laot_art.gd").new()
var idx
var stage
var outro=false
var awarded=false
var line_id
var intro=true
var paused=false
var lost=false
var age=0.
var clock=0.
var cue=0.
var step=0
var pick=0
var marks=0
var digits=[0,0,0]
var seen=-1
var last_note=-1
var hero=Vector2(85,215)
var ghost=Vector2(540,225)
var facing=2
var moving=false
var slots
var hearts=3
var grace=0.
var air=100.
var attack=0.
var aim=Vector2.ZERO
var shots=[]
var danger
var ending_page=0
var result=false


func p(s):return file.book.p(s)

func start(coast,final):
	file=coast
	g=file.g
	idx=mini(9,file.x.coast)
	stage=file.x.shore
	danger=g.vigil.prefs.danger
	outro=final
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	z_index=950
	if outro:
		intro=false
		speak(11)
		return
	resume_puzzle()
	if chase() or boss():
		slots=preload("res://scripts/combat_slots.gd").mount(self,false,g,self,"coast")
		slots.visible=false
		hearts=[4,3,2][danger]
		if boss():
			hero=Vector2(180,223)
			ghost=Vector2(478,214)
			slots.maximum=[42,60,78][stage-1]+12*danger
			slots.vitality=slots.maximum
		else:ghost=Vector2(48,235)
	if boss() and stage>1:
		speak(13+stage)
		g.mission.sounds.play("wind",-3,.76)
	else:speak(10 if idx==9 and stage==0 else idx)

func speak(id):
	line_id=id
	g.mission.voice.speak("laot197_"+str(id))

func chase():return (idx==1 and stage==1) or idx==3
func boss():return idx==9 and stage>0 and not outro
func walk():return idx in [0,2,3,9] or (idx==8 and step<2) or chase()
func playing():return g.modal==self and not (paused or intro or lost or outro or result)
func target():return ROUTES[idx][step]
func weight():
	var total=0
	for j in 4:
		if marks&(1<<j):total+=WEIGHTS[j]
	return total
func beam():return fposmod(clock*1.28,TAU)
func aligned():return absf(angle_difference(beam(),.39))<.14
func remaining():return [24.,17.,12.][danger]-clock
func gear(j):return Vector2(218+193*j,211+68*sin(clock*(2.+danger*.32)+j*2.5))
func swell():return Vector2(337+188*cos(clock*1.4),204+57*sin(clock*2.3))
func obstacle(j):return Vector2(226+185*j,202+58*sin(clock*1.7+PI*j))
func flood():return maxf(126.,288.-clock*24.)
func bubble(j):return Vector2(197+175*j,227+37*cos(clock*1.6+j*2.1))
func show_note():
	var pos=floori(clock/.76)
	if pos<3 and fposmod(clock,.76)<.59:return BELLS[pos]
	return -1

# Keep partial work in the active slot. Only durable choices survive a reload.
func resume_puzzle():
	var saved=file.x.get("puzzle",{})
	# A partial solution belongs only to the current investigation, never a chase or boss.
	if stage!=0 or saved.get("case",-1)!=idx:
		file.x.puzzle={}
		return
	pick=int(saved.pick)
	var progress=int(saved.progress)
	match idx:
		1:marks=progress
		4:
			step=progress
			for j in step:marks|=1<<TABLE[j]
		5:
			marks=progress
			seen=int(saved.seen)
			step=int(marks==7)
		6:digits=[floori(progress/100.),floori(progress/10.)%10,progress%10]
		7:step=progress

func remember_puzzle():
	if not playing() or stage!=0 or idx not in [1,4,5,6,7]:return
	var progress=step
	if idx in [1,5]:progress=marks
	if idx==6:progress=digits[0]*100+digits[1]*10+digits[2]
	if progress==0 and pick==0 and seen==-1:
		file.x.puzzle={}
		return
	file.x.puzzle={"case":idx,"pick":pick,"progress":progress,"seen":seen}

func set_paused(value):
	paused=value
	if slots:slots.charging=false
	g.mission.voice.stream_paused=value
	queue_redraw()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_instance_valid(g) and g.modal==self:
		set_paused(true)

func handle(e):
	var key=e is InputEventKey and e.pressed and not e.echo
	var pad=e is InputEventJoypadButton and e.pressed
	var tap=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if e is InputEventJoypadMotion:g.ext.input.device=e.device
	if not key and not pad and not tap:return false
	if pad:g.ext.input.device=e.device
	if (pad and e.button_index==JOY_BUTTON_B) or (key and e.keycode==KEY_ESCAPE):
		g.mission.voice.stream_paused=false
		if not file.x.get("puzzle",{}).is_empty():g.life.save()
		file.desk()
		return true
	if (pad and e.button_index==JOY_BUTTON_START) or (key and e.keycode==file.pause_key()) or (paused and ((pad and e.button_index==JOY_BUTTON_A) or (key and e.keycode==KEY_ENTER))):
		set_paused(not paused)
		return true
	if paused:return true
	var space=key and e.keycode==KEY_SPACE and KEY_SPACE not in g.ext.input.bindings.slice(0,4)
	var ok=space or (key and e.keycode in [KEY_ENTER,g.ext.input.bindings[5]]) or (pad and e.button_index==JOY_BUTTON_A)
	if intro or lost or outro or result:
		if ok or tap:
			if lost:file.adventure()
			elif result:file.link()
			elif outro:file.desk()
			else:
				intro=false
				if slots:slots.visible=true
				g.mission.voice.silence()
				g.mission.sounds.play("paper",-6)
		return true
	if slots and tap:return false
	if walk():return true
	var d=-1
	if pad:d=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT].find(e.button_index)
	if key:
		d=[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT].find(e.keycode)
		if d<0:d=g.ext.input.bindings.slice(0,4).find(e.keycode)
	if tap:
		var at=e.position*.5
		if idx==8:ok=true
		elif idx==6:
			pick=clampi(roundi((at.x-274)/70.),0,2)
			if at.y<156:d=0
			elif at.y>219:d=2
			else:ok=true
		else:
			for j in count_items():
				if at.distance_to(choice(j))<42:
					pick=j
					ok=true
					break
	if d>=0:
		if idx==6 and d in [0,2]:digits[pick]=posmod(digits[pick]+(1 if d==0 else -1),10)
		else:pick=posmod(pick+([-4,-1,4,1] if idx==4 else [-1,-1,1,1])[d],count_items())
		g.mission.sounds.play("paper",-10,1.25)
	if ok:choose()
	if ok or d>=0:remember_puzzle()
	return true

func count_items():return 8 if idx==4 else (4 if idx==1 else 3)
func choice(j):
	match idx:
		1:return Vector2(222+82*j,259)
		4:return Vector2(195+99*(j%4),153 if j<4 else 256)
		5:return Vector2(224+120*j,157)
	return Vector2(231+113*j,181)

func wrong():
	cue=.9
	g.mission.sounds.play("knock",-5,.84)

func ring(j):g.mission.sounds.play("bell145",-4,[.7,1.,1.34][j])
func choose():
	if not playing() or walk():return
	match idx:
		1:
			marks^=1<<pick
			g.mission.sounds.play("key")
			if weight()==24:checkpoint(1)
			elif weight()>24:wrong()
		4:
			if pick!=TABLE[step]:
				wrong()
				return
			marks|=1<<pick
			step+=1
			g.mission.sounds.play("eresa_piano",-4,.82+step*.065)
			if step==8:checkpoint(5)
		5:
			if step==0:
				seen=pick
				marks|=1<<pick
				if marks==7:step=1
				g.mission.sounds.play("paper")
			elif step==1:
				if pick==1:checkpoint(5)
				else:
					wrong()
					seen=-1
					marks=0
					step=0
		6:
			if digits==[8,1,7]:checkpoint(5)
			else:wrong()
		7:
			if clock<2.28:return
			ring(pick)
			if pick==BELLS[step]:
				step+=1
				if step==3:checkpoint(5)
			else:
				step=0
				clock=0.
				last_note=-1
				wrong()
		8:
			if aligned():checkpoint(5)
			else:wrong()

func checkpoint(value):
	if not playing() or not file.here() or idx!=file.x.coast or file.x.capture!=3:return
	file.x.puzzle={}
	file.x.shore=value
	g.life.save()
	g.mission.sounds.play("release",-5,1.06)
	if value==5:
		result=true
		if slots:slots.visible=false
	else:file.adventure()

func lose():
	lost=true
	if slots:slots.visible=false
	g.mission.sounds.play("knock",-4,.64)

func hit():
	if grace>0 or lost or (slots and slots.blocked()):return
	if slots:slots.hurt=.63
	hearts-=1
	grace=1.5
	cue=.4
	g.mission.sounds.play("crack189",-3,.75)
	if hearts<=0:lose()

func _process(dt):
	if paused or g.modal!=self:return
	dt=minf(dt,.05)
	age+=dt
	queue_redraw()
	if outro:
		if age>=6.5 and ending_page==0:
			ending_page=1
			speak(12+file.x.verdict)
			g.mission.sounds.play("bell145" if file.x.verdict==0 else "wind",-5)
		return
	if not playing():return
	clock+=dt
	cue=maxf(0,cue-dt)
	grace=maxf(0,grace-dt)
	if not walk():
		if idx==7 and show_note()!=last_note:
			last_note=show_note()
			if last_note>=0:ring(last_note)
		return
	if slots:
		if boss() and slots.vitality<=0:
			checkpoint(stage+1 if stage<3 else 5)
			return
		slots.step_time(dt)
	var move=g.ext.input.direction()
	var speed=111.
	var running=slots and slots.sprint()
	if slots and slots.dodge>0:
		move=slots.vector
		speed=290.
	elif running:speed=171.
	var prev=hero
	if idx==3 and hero.y>flood():speed*=.8
	hero=(hero+move.normalized()*speed*dt).clamp(Vector2(56,138),Vector2(632,283))
	moving=hero!=prev
	if moving:facing=g.HumanWalk.direction_row(move)
	if slots:
		slots.move_cost(dt,running,moving)
		if slots.dodge>0:slots.stride=moving
	if boss():
		fight(dt*slots.pace(ghost))
		return
	if chase() and clock>.7:
		# Pilo cuts across the aisles. Selya stalks slowly, then lunges on a ripple.
		var pace=dt*slots.pace(ghost)
		var speed_ghost=40.+danger*11.+step*4.
		var focus=hero
		if idx==1:
			focus=(hero+Vector2(34*move.x,18*sin(clock*2))).clamp(Vector2(48,138),Vector2(634,283))
		else:
			attack=fposmod(attack+pace,2.45)
			if attack<1.45:aim=hero
			else:
				focus=aim
				speed_ghost=0. if attack<1.92 else 156.
		ghost=ghost.move_toward(focus,speed_ghost*pace)
		if ghost.distance_to(hero)<22.:
			hit()
			if grace>1.49:ghost.x=maxf(44,hero.x-78)
	if idx==3:
		air=minf(100.,air+dt*(48. if hero.y<flood() else -[8.,11.,14.][danger]))
		for j in 3:
			if hero.distance_to(bubble(j))<32:air=minf(100.,air+dt*99.)
		if air<=0:lose()
	if idx==2:
		for j in 2:
			if hero.distance_to(gear(j))<26:hit()
		if remaining()<=0:lose()
	if idx==1:
		for j in 2:
			if hero.distance_to(obstacle(j))<25:hit()
	if idx in [0,9] and hero.distance_to(swell())<26:hit()
	if idx==9 and remaining()<=0:lose()
	if lost or hero.distance_to(target())>28:return
	step+=1
	g.mission.sounds.play("key" if idx in [2,3,8] else "bell145",-6,.85+.12*step)
	if idx==8:
		clock=0.
		if step==1:hero.y=268
	elif step>=ROUTES[idx].size():checkpoint(1 if idx==9 else 5)

func fight(dt):
	if dt<=0:return
	# Tell, commit, recover. Targets lock before the actual strike.
	var previous=attack
	attack+=dt
	var period=3.25-danger*.24
	if attack>=period:
		attack=0.
		shots.clear()
		return
	if attack<1.25:
		ghost=ghost.move_toward(hero,(52.+stage*13+danger*9)*dt)
		return
	if previous<1.25:
		aim=hero
		for offset in [-80,0,80]:shots.append(aim+Vector2(offset,0))
		g.mission.sounds.play("wind",-5,.78+stage*.1)
	if attack<2.:return
	if previous<2.:g.mission.sounds.play("arc189",-5)
	match stage:
		1:
			ghost=ghost.move_toward(aim,dt*410.)
			if attack<2.62 and hero.distance_to(ghost)<36:hit()
		2:
			if absf((attack-2.)*315.-hero.distance_to(ghost))<14:hit()
		3:
			for at in shots:
				if attack<2.38 and hero.distance_to(at)<37:hit()

func _draw():
	if not file:return
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	art.render(self)
	if boss() and stage==1 and age<1.25:
		var fade_in=sin(PI*age/1.25)
		var band=roundf(41*fade_in)/2.
		if not g.vigil.prefs.low:
			var u=age/1.25
			# A broken wake spreads away from Ramon. Keep the arena and dodge cues visible.
			for row in 3:
				var radius=12.+(u+.14*row)*56.
				for k in 20:
					var angle=TAU*k/20.+row*.35
					var wave=ghost+Vector2(cos(angle)*radius,sin(angle)*radius*.32)
					draw_rect(Rect2(wave.round(),Vector2(3+(k+row)%6,1)),Color("80dcd7",fade_in*(.85-row*.23)))
		for y in [0.,768./2.-band]:
			draw_rect(Rect2(0,y,1376./2.,band),Color("06121cee"))
		draw_string(ThemeDB.fallback_font,Vector2(0,738./2.),p("RAMON   /   MGA TINIG SA LAOT|RAMON   /   VOICES AT SEA"),HORIZONTAL_ALIGNMENT_CENTER,1376./2.,12,Color(1.,.82,.51,fade_in))
