extends Node2D
## One manifestation per late shift. No forced detours during the actual 404 investigation.
const Walk=preload("res://scripts/human_walk.gd")
const Art=preload("res://scripts/clinical_art.gd")
const D=preload("res://scripts/district_data.gd")
var unit
var g
var age=0.
var pending=16.
var effect=""
var actor
var sounded=0
var absent=false

func setup(room):
	unit=room
	g=room.g
	z_index=410
	name="NightShift"

func shift_number():
	# Early morning belongs to the night that began before midnight.
	return g.life.state.day+int(g.game_minutes>=1320)

func eligible():
	var c=g.expansion.community
	if g.game_minutes>=240 and g.game_minutes<1320:return false
	return c.x.last_shift!=shift_number() and c.h.complete() and c.x.chapter>=1 and not g.mission.locked

func lift_stop(requested):
	if eligible() and g.expansion.x.chapter>1 and randf()<.075:
		var choices=["ward2","ward3","ward4"]
		choices.erase(requested)
		choices.erase(unit.id)
		g.expansion.x.last_shift=shift_number()
		g.mission.sounds.play("flicker")
		return choices.pick_random()
	return requested

func camera_available():
	return eligible() and (D.patient(unit.id) or unit.id in ["med_morgue","med_icu","med_roof"]) and randf()<.24

func on_camera(frame):
	var p=Walk.new(Walk.Look.PEDESTRIAN,36.)
	frame.add_child(p)
	p.position=Vector2(146 if g.pos.x>45 else 353,184)
	p.face(Vector2.DOWN)
	p.modulate=Color(.56,.92,.88,0)
	g.expansion.x.last_shift=shift_number()
	var tween=p.create_tween()
	tween.tween_property(p,"modulate:a",.83,.65)
	tween.tween_interval(1.3)
	tween.tween_property(p,"modulate:a",.14,.62)

func tick(dt):
	if effect=="":
		pending-=dt
		if pending<=0.:
			pending=25.
			if not eligible() or randf()>.18:return
			var pool=["blackout","nurse"]
			if D.patient(unit.id) and unit.bed and unit.bed.patient and g.facing==0:pool.append("empty")
			if unit.id=="med_files":pool.append("echo")
			if unit.id in D.LEVELS and unit.id!="med_roof":pool.append_array(["wheel","cry"])
			if unit.id in ["med_icu","med_morgue","triage_er"]:pool.append_array(["sleeper","pulse"])
			begin(pool.pick_random())
		return
	age+=dt
	if effect=="empty" and unit.bed and (g.pos*Vector2(6.88,3.84)).distance_to(unit.bed.position)<43:age=5.
	if effect=="wheel":
		actor.position=Vector2(183+age*58,200)
		actor.clock=age
		actor.queue_redraw()
	if effect=="nurse":actor.position.y=191+age*6.
	if effect=="pulse" and sounded<3 and age>[.2,1.45,3.8][sounded]:
		g.mission.sounds.play("ward_beep",-5)
		sounded+=1
	if actor:
		actor.modulate.a=smoothstep(0.,.5,age)*(1.-smoothstep(3.7,4.65,age))*.87
		if actor.position.distance_to(g.pos*Vector2(6.88,3.84))<36:age=5.
	if effect=="blackout":queue_redraw()
	if age>=5.:restore()

func begin(key):
	effect=key
	age=0.
	sounded=0
	g.expansion.x.last_shift=shift_number()
	match key:
		"empty":
			if unit.bed and unit.bed.patient:
				absent=true
				unit.bed.patient=false
				unit.bed.queue_redraw()
				g.mission.sounds.play("wind",-6)
		"echo":
			g.mission.sounds.play("flicker")
			g.info("404    /    03:12",g.life.t("Sa intercom, boses ni Berto. Nasa kabilang dulo ng palapag ang silid niya.","Berto’s voice comes through the intercom. His room is at the other end of the floor."),g.close_modal,"patient401_night")
		"blackout":g.mission.sounds.play("flicker")
		"cry":g.mission.sounds.play("ward_cry",-3)
		"wheel":
			actor=Art.new()
			actor.kind="wheel"
			actor.position=Vector2(183,200)
			add_child(actor)
			g.mission.sounds.play("key",-8,.5)
		"nurse":
			actor=Walk.new(5,49.)
			add_child(actor)
			actor.face(Vector2.DOWN)
			actor.draw.connect(cap)
			actor.position=Vector2(344,192)
			actor.modulate=Color(.65,.94,.93,0)
			g.mission.sounds.play("appear")
		"sleeper":
			var trolley=unit.w.get_node_or_null("Stretcher2" if unit.w.has_node("RecoveryBed") else "Stretcher")
			if not trolley:return
			trolley.room=404
			trolley.profile=trolley.resting_profile()
			trolley.patient=true
			trolley.queue_redraw()
			g.mission.sounds.play("wind")
	if actor:actor.modulate.a=0.

func cap():
	actor.draw_rect(Rect2(-10,-55,20,7),Color("f3f6e7"))
	actor.draw_rect(Rect2(-1,-55,2,6),Color("aa534d"))
	actor.draw_rect(Rect2(-3,-53,6,2),Color("aa534d"))

func restore():
	if absent and unit.bed:
		unit.bed.patient=true
		unit.bed.queue_redraw()
		absent=false
	if actor:
		actor.queue_free()
		actor=null
	if effect=="sleeper":
		var trolley=unit.w.get_node_or_null("Stretcher2" if unit.w.has_node("RecoveryBed") else "Stretcher")
		if trolley:
			trolley.patient=false
			trolley.queue_redraw()
	effect=""
	queue_redraw()

func _draw():
	if effect!="blackout":return
	draw_rect(Rect2(95,42,500,307),Color(.017,.025,.08,.68 if age>.4 or int(age*20)%2==1 else .14))
	for x in [122,556]:
		for i in 9:draw_circle(Vector2(x,80),54-i*5,Color(.99,.18,.08,.046))
		draw_rect(Rect2(x-10,77,20,5),Color("ffc59e"))

func surveillance(c):
	var v=c.h.card("CCTV   /   04   ·   03:12","",784)
	var haunted=eligible()
	var view=Control.new()
	view.custom_minimum_size=Vector2(660,264)
	view.clip_contents=true
	v.add_child(view)
	var bg=Node2D.new()
	bg.scale=Vector2(2,2)
	view.add_child(bg)
	bg.draw.connect(func():
		bg.draw_rect(Rect2(0,0,390,140),Color("1c383b"))
		for side in [-1,1]:
			for i in 5:
				var x=177+side*(48+i*23)
				bg.draw_rect(Rect2(x-9,32-i*6,18,48+i*9),Color("142e34"))
				bg.draw_rect(Rect2(x-6,37-i*6,12,13),Color("537678"))
				bg.draw_line(Vector2(x,80+i*3),Vector2(x+side*24,136),Color("415c60"),1)
		for i in 6:bg.draw_rect(Rect2(150-i*19,80+i*i,55+i*38,1),Color("557274"))
		bg.draw_rect(Rect2(144,36,65,42),Color("325556"))
		bg.draw_string(ThemeDB.fallback_font,Vector2(167,56),"404",HORIZONTAL_ALIGNMENT_CENTER,-1,11,Color("c9ddd3"))
		bg.draw_circle(Vector2(15,11),3,Color("ed7971"))
	)
	if haunted:
		c.x.last_shift=shift_number()
		var figure=Walk.new(Walk.Look.NENA,53.)
		bg.add_child(figure)
		figure.position=Vector2(179,91)
		figure.face(Vector2.DOWN)
		figure.modulate=Color(.72,1.,.89,0.)
		var intro=figure.create_tween()
		intro.tween_interval(.7)
		intro.tween_property(figure,"modulate:a",.78,.6)
		intro.tween_property(figure,"position:y",103.,1.4)
		intro.tween_property(figure,"modulate:a",0.,.34)
		g.mission.sounds.play("ward_cry",-8)
		g.life.save()
	var scan=Node2D.new()
	bg.add_child(scan)
	scan.draw.connect(func():
		for j in 66:scan.draw_rect(Rect2(0,j*2,390,1),Color("091e202e"))
	)
	c.h.note(v,c.t("Pasilyo sa ikaapat na palapag","Fourth floor corridor"))
	c.h.btn(v,c.t("Isara","Close"),g.close_modal,true)
