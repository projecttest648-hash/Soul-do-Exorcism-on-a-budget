extends Control

# Real room coordinates. Walking respects the furniture, but a shadow can pass through it.
const S=Vector2(6.88,3.84)
const TRAIL=[Vector2(154,214),Vector2(520,215),Vector2(344,148)]
const SEALS=[Vector2(190,226),Vector2(496,226),Vector2(344,313),Vector2(344,197)]
var slots
var start_energy
var start_tired
var start_meals=0
var start_fear
var layer:Node2D
var banish=0.
var pulse=0.
var ring_center=Vector2.ZERO
var attack_no=0
var rank=1
var transform_time=0.
var wave=-1.
var origin=Vector2.ZERO
var status:Label
var ash=[]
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
	start_energy=g.life.state.energy
	start_tired=g.life.tired
	start_fear=g.life.state.fear
	start_meals=g.kit.inventory.extra.get("meal",0)
	targets=SEALS if boss else TRAIL
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	g.prompt.hide()
	g.world.wild.settle(g.mission.sounds)
	g.pos=Vector2(344,278)/S
	g.update_sprite(false)
	stalker=Vector2(344,146)
	layer=Node2D.new()
	layer.scale=Vector2(2,2)
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	g.art.add_child(layer)
	layer.z_index=g.actor.z_index-2
	layer.draw.connect(draw_enemy)
	tree_exiting.connect(layer.queue_free)
	tree_exiting.connect(reset_pose)
	g.world.wild.queue_redraw()
	var diff=book.v.prefs.danger
	hearts=[4,3,2][diff]
	if boss and book.x.memories&4:shield=2.8
	grace=.08 if boss else 1.0
	timer=.1 if boss else 1.45
	ui_text=g.text(self,"",17,g.GOLD)
	ui_text.position=Vector2(270,660)
	ui_text.size=Vector2(836,30)
	ui_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	ui_text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	slots=preload("res://scripts/combat_slots.gd").mount(self,false,g,self)
	if boss:
		status=g.text(self,"",16,g.GOLD)
		status.position=Vector2(409,83)
		status.size=Vector2(558,31)
		status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		status.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		status.add_theme_stylebox_override("normal",g.style(Color("0e1925ef"),Color("8e704a"),0))
	g.mission.sounds.play("wind",-3)
	caption()

func caption():
	var task=book.t("Tatak","Seals") if boss else book.t("Ilaw","Lights")
	ui_text.text=task+"   %d / %d     ·     "%[step,targets.size()]+book.t("Buhay","Life")+"   %d     ·     "%hearts+book.v.key(4)+book.t("  Takbo     ·     Esc  Umatras","  Sprint     ·     Esc  Retreat")
	if pulse>0:ui_text.text=book.t("LUMABAS SA PULANG BILOG","LEAVE THE RED CIRCLE")
	if phase=="warn":ui_text.text=book.t("UMIWAS SA PULANG GUHIT","DODGE THE RED LINE")
	if boss:
		var titles=[book.t("Ang katiwala","The keeper"),book.t("Ang may utang","The debtor"),book.t("Ang anino ni Isabel","Isabel’s shadow")]
		status.text=book.t("Maniningil","Collector")+"   ·   "+["I","II","III"][rank-1]+"   /   "+titles[rank-1]+"    ·    "+task+" "+str(step)+"/4    ·    "+book.t("Buhay ","Life ")+str(hearts)
		if pulse<=0 and phase!="warn":ui_text.text=book.t("Daanan ang nagliliwanag na tatak","Reach the glowing seal")
		if wave>=0:ui_text.text=book.t("LUMAYO O TUMAKBO SALUBONG SA ALON","OUTRUN THE WAVE OR SPRINT THROUGH IT")
		if transform_time>0.:ui_text.text=book.t("Nagpapalit ng anyo ang Maniningil…","The Collector changes form…")
	if book.tide.pause_key()!=KEY_P and phase!="warn" and pulse<=0:
		ui_text.text+="   ·   "+book.tide.pause_hint()+book.t(" Hinto"," Pause")
	if banish>0:ui_text.text=book.t("NABASAG ANG TATAK","THE SEAL BREAKS")
	if frozen:ui_text.text=book.t("Hinto    ·    %s   Ituloy    ·    Esc / B   Umatras","Paused    ·    %s   Resume    ·    Esc / B   Retreat")%book.tide.pause_hint()

func handle(e):
	var retreat=false
	var proceed=false
	if e is InputEventJoypadMotion or e is InputEventJoypadButton:g.ext.input.device=e.device
	if e is InputEventJoypadButton and e.pressed:
		if e.button_index==JOY_BUTTON_START and banish<=0:
			frozen=not frozen
			slots.charging=false
			caption()
			queue_redraw()
			return true
		retreat=e.button_index==JOY_BUTTON_B
		proceed=e.button_index==JOY_BUTTON_A
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==book.tide.pause_key() and banish<=0:
			frozen=not frozen
			slots.charging=false
			caption()
			queue_redraw()
			return true
		retreat=e.keycode==KEY_ESCAPE
		proceed=e.keycode==KEY_ENTER
	if banish>0:return true
	if retreat:
		slots.charging=false
		if frozen:finish(false)
		else:frozen=true
	elif proceed:frozen=false
	caption()
	queue_redraw()
	return e is InputEventKey or e is InputEventJoypadButton

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and banish<=0 and is_instance_valid(ui_text):
		if slots:slots.charging=false
		frozen=true
		caption()

func reset_pose():
	if is_instance_valid(g) and is_instance_valid(g.avatar):
		g.avatar.rotation=0.
		g.avatar.modulate=Color.WHITE

func finish(won):
	if done:return
	done=true
	set_process(false)
	reset_pose()
	book.hunted(self,won)

func _process(delta):
	if done or frozen or g.modal!=self:return
	var dt=minf(delta,.05)
	elapsed+=dt
	layer.queue_redraw()
	if banish>0.:
		banish+=dt
		if banish>.86:finish(true)
		return
	for mote in ash:mote.age+=dt
	while not ash.is_empty() and ash[0].age>.6:ash.pop_front()
	var control=g.ext.input
	var dir:Vector2=control.direction()
	slots.step_time(dt)
	var running=slots.sprint()
	var dodging=slots.dodge>0
	if dodging:dir=slots.vector
	var move=dir.normalized()*dt*(265. if dodging else (155. if running else 105.))
	var at:Vector2=g.pos*S
	var w=g.world.wild
	for offset in [Vector2(move.x,0),Vector2(0,move.y)]:
		if w.walkable(at+offset) and at.y+offset.y<=335:at+=offset
	var moved=at.distance_to(g.pos*S)>.001
	slots.move_cost(dt,running and not dodging,moved)
	if dodging:slots.stride=moved
	g.pos=at/S
	if moved:
		g.facing=g.HumanWalk.direction_row(dir)
		g.anim+=dt*(2. if dodging else (1.55 if running else 1.))
	g.update_sprite(moved)
	g.avatar.rotation=dir.x*.28 if dodging and moved else 0.
	g.avatar.modulate=Color("ff8979") if slots.hurt>.32 else Color.WHITE
	layer.z_index=g.actor.z_index-2
	if transform_time>0.:
		transform_time=maxf(0.,transform_time-dt)
		if transform_time<=0.:caption()
		queue_redraw()
		return
	if boss and rank==2 and pulse>0 and slots.salt>0 and ring_center.distance_to(slots.point)<50:
		pulse=0.
		slots.salt=0.
		slots.counter=1.35
		g.mission.sounds.play("counter189")
	var protected_seal=boss and slots.vulnerable<=0. and ((rank==1 and attack_no==0) or (rank==3 and (attack_no<2 or (wave>=0. and wave<1.1))))
	if at.distance_to(targets[step])<20 and not protected_seal:
		g.mission.sounds.play("bell145",-3,1.+.14*step)
		step+=1
		shield=.55
		if step==targets.size():
			banish=.001
			caption()
			queue_redraw()
			return
		if boss and step in [1,3]:
			rank+=1
			transform_time=.75
			grace=.06
			shield=.52
			pulse=0.
			wave=-1.
			phase="follow"
			timer=.08
			attack_no=1
			g.mission.sounds.play("appear",-5,.82)
		caption()
	grace-=dt
	shield-=dt
	if grace<=0:
		if slots.stun<=0.:pursue(dt*(.24 if slots.perfect>0 else 1.),at)
		var burst=false
		if pulse>0:
			pulse-=dt
			if pulse<=0:
				burst=ring_center.distance_to(at)<55.
				g.mission.sounds.play("knock",-4,.74)
				caption()
		if wave>=0.:
			wave+=dt*(.24 if slots.perfect>0 else 1.)
			var gap=absf(at.distance_to(origin)-wave*105.)
			if wave>.35 and gap<6:
				if not slots.stride:burst=true
				else:slots.perfect_evade()
			if wave>2.6:
				wave=-1.
				caption()
		if (burst or at.distance_to(stalker)<21) and shield<=0 and not slots.blocked():
			slots.hurt=.58
			hearts-=1
			shield=1.65
			g.mission.sounds.play("wind")
			if hearts==0:
				finish(false)
				return
			ash.append({"age":.02,"pos":stalker})
			pulse=0.
			wave=-1.
			stalker=Vector2(120 if at.x>344 else 565,152)
			phase="follow"
			timer=2.1
			caption()
	queue_redraw()

func pursue(dt,at):
	timer-=dt
	var pace=[.72,1.,1.18][book.v.prefs.danger]*slots.pace(stalker)
	match phase:
		"follow":
			stalker=stalker.move_toward(at,dt*(56+rank*7 if boss else 49)*pace)
			if boss and timer<=0:
				attack_no+=1
				if rank==3 and attack_no%2==0:
					wave=0.
					origin=stalker
					timer=3.
					g.mission.sounds.play("bell145",-3,.59)
					caption()
					return
				if rank==2 and attack_no%2==0:
					pulse=1.15
					ring_center=at
					timer=2.15
					g.mission.sounds.play("wind",-7,.65)
					caption()
					return
				phase="warn"
				aim=(stalker+stalker.direction_to(at)*290).clamp(Vector2(84,140),Vector2(595,326))
				timer=(.68 if rank==1 else .92)*[1.22,1.,.88][book.v.prefs.danger]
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
				timer=.68

func _draw():
	if done or not g:return
	if boss and elapsed<1.25:
		var fade_in=sin(PI*elapsed/1.25)
		var band=roundf(41*fade_in)
		if not book.v.prefs.low:
			for side in [-1,1]:
				var reach=roundf(180.*fade_in)
				var x=688+side*144
				var end_x=x+side*reach
				draw_line(Vector2(x,730),Vector2(end_x,730),Color("c29156",fade_in),2.)
				draw_rect(Rect2(end_x-3,727,6,6),Color("ffe3ac",fade_in))
		for y in [0.,768./1.-band]:
			draw_rect(Rect2(0,y,1376./1.,band),Color("06121cee"))
		draw_string(ThemeDB.fallback_font,Vector2(0,738./1.),book.t("ANG MANININGIL","THE COLLECTOR"),HORIZONTAL_ALIGNMENT_CENTER,1376./1.,24,Color(1.,.82,.51,fade_in))
	var half=280 if boss and not frozen else 425
	draw_rect(Rect2(688-half,659,half*2,33),Color("091723f6"))
	draw_rect(Rect2(688-half,659,half*2,2),Color("9d8556"))
	if boss:
		draw_rect(Rect2(409,113,558,11),Color("0b121e"))
		for segment in 3:
			var completed=segment<rank
			draw_rect(Rect2(837+segment*36,130,31,6),Color("ecaa73") if completed else Color("40384c"))
		var max_hearts=[4,3,2][book.v.prefs.danger]
		draw_rect(Rect2(426,129,120,10),Color("091520"))
		for j in max_hearts:
			var unit=116./max_hearts
			draw_rect(Rect2(428+j*unit,131,unit-2,6),Color("79deb7") if j<hearts else Color("38263a"))
		for i in 4:
			draw_rect(Rect2(412+138*i,115,136,6),Color("ce6256") if i<4-step else Color("392530"))
			if i<4-step:draw_rect(Rect2(412+138*i,115,136,2),Color("ffba80"))
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	slots.paint(self,g.pos*S,elapsed)
	if banish>0.:return
	if wave>=0.:
		for band in 3:
			draw_arc(origin,maxf(1.,wave*105.-band*4),0,TAU,74,[Color("ffdda2"),Color("f5694b"),Color("a7495d99")][band],2)
	if pulse>0.:
		draw_circle(ring_center,55,Color("b6254026"))
		draw_arc(ring_center,55,0,TAU,40,Color("fe8368"),2.)
		draw_arc(ring_center,55.*pulse/1.15,0,TAU,40,Color("ffcc85"),1.)
	if phase=="warn":
		draw_line(stalker,aim,Color("d04b5944"),38)
		draw_dashed_line(stalker,aim,Color("ff9479"),2.,8.)
		draw_arc(aim,18,0,TAU,24,Color("ff9479"),2)
		var forward=stalker.direction_to(aim)
		if forward!=Vector2.ZERO:
			var front=stalker.lerp(aim,.6)
			for side in [-1,1]:
				draw_line(front-forward.rotated(.6*side)*9.,front,Color("ffe2ab"),2.)
		draw_rect(Rect2(aim-Vector2(1,7),Vector2(3,9)),Color("ffe3b2"))
		draw_rect(Rect2(aim+Vector2(-1,4),Vector2(3,3)),Color("ffe3b2"))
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
	if shield>0:draw_arc(g.pos*S,15,0,TAU,30,Color("ffeda3"),2)

func draw_enemy():
	if done:return
	var body=stalker+Vector2(0,2*sin(4*elapsed))
	var state="chant" if pulse>0. else phase
	var height=62+rank*8 if boss else 56
	var fade=clampf(banish/.84,0.,1.)
	if boss and elapsed<.72 and banish<=0. and not book.v.prefs.low:fade=maxf(fade,.95*(1.-elapsed/.72))
	if boss and elapsed<1.25 and rank==1 and banish<=0 and not book.v.prefs.low:
		var u=elapsed/1.25
		var ink=Color("f5ab6e",sin(u*PI)*.86)
		for j in 12:
			var dir=Vector2.UP.rotated(TAU*j/12.+u*.45)
			var seal=body-Vector2(0,27)
			var tip=seal+dir*(32+18*(1.-u))
			layer.draw_line(tip.round(),(tip+dir*(9 if j%3==0 else 4)).round(),ink,2.)
			layer.draw_rect(Rect2((tip+dir*12-Vector2(1,2)).round(),Vector2(2,4)),ink)
	var glow=1.-fade
	for j in 5:layer.draw_circle(body-Vector2(0,28),20+j*5,Color(.51,.07,.16,.095*glow))
	if phase=="dash":
		var back=aim.direction_to(stalker)
		for j in range(1,6):layer.draw_circle(body+back*(j*9)-Vector2(0,31),18-j,Color(.72,.25,.24,.09*glow))
	for cloud in ash:book.cast.paint(layer,"Maniningil",cloud.pos,elapsed,height,cloud.age/.6)
	if rank>1 and fade<1.:
		var reveal=clampf(1.-transform_time/.75,0.,1.)*(1.-fade)
		var center=body-Vector2(0,height*.61)
		for j in 9:
			var axis=Vector2.UP.rotated(-1.42+j*.355)
			var pt=center+axis*(37+3*sin(elapsed*4+j))*reveal
			layer.draw_line(center,pt,Color("62273a"),4)
			layer.draw_line(center,pt,Color("ed8757"),1)
			layer.draw_rect(Rect2(pt-Vector2(2,2),Vector2(4,4)),Color("ffdf88"))
		if rank==3:
			for side in [-1,1]:
				for i in 8:
					var end=center+Vector2(side*(63-5*i),i*6-23+sin(elapsed*4+i)*4)*reveal
					layer.draw_line(center+Vector2(0,i*4),end,Color("261930"),9)
					layer.draw_line(center+Vector2(0,i*4-1),end,Color("b54e52"),2)
	if transform_time>0.:fade=.55*sin(transform_time/.75*PI)
	book.cast.paint(layer,"Maniningil",body,elapsed,height,fade,state)
	for j in 17:
		var z=fposmod(j*.386+elapsed*.63,1.)
		layer.draw_rect(Rect2((stalker+Vector2(20*sin(j*3+z),-z*56)).floor(),Vector2(2,3)),Color(.89,.48,.36,.55*sin(z*PI)*glow))
