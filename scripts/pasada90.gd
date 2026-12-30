extends Control
const Art=preload("res://scripts/shore.gd")
const Bus=preload("res://scripts/city_traffic.gd")
const Walk=preload("res://scripts/human_walk.gd")
const Frames=preload("res://scripts/walk_frames.gd")
var road
var sprite
var actor
var g
var mode=""
var age=0.0
var haunted=false
var rider
var seated
var rail=false
var stage=0
func trip(host,train):
	g=host.g
	rail=train
	set_process(false)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	haunted=g.time_button.is_night and ((host.at_case() and host.x.case==0) or (host.unlocked() and host.x.case==0) or randf()<.06)
	road=Art.art(self,"tracks" if rail else "shelter",Vector2(380,181) if rail else Vector2(159,170),0)
	road.scale=Vector2(2,2)
	if rail:
		sprite=Art.art(self,"depot",Vector2(413,187),1)
		sprite.set_process(false)
		sprite.scale=Vector2(1.52,1.52)
	else:
		sprite=Bus.new(16,false,0)
		add_child(sprite)
		sprite.z_index=1
		sprite.position=Vector2(451,187)
		sprite.scale=Vector2.ONE*2.8
		sprite.lit=g.time_button.is_night
		sprite.seat_ids.assign([-1,3,4,7,1])
	seated=Sprite2D.new()
	sprite.add_child(seated)
	seated.texture=g.avatar.texture
	seated.region_enabled=true
	seated.region_rect=Rect2(77,0,38,35)
	seated.scale=Vector2.ONE*(.37 if not rail else .57)
	seated.position=Vector2(-50,-39) if not rail else Vector2(15,-28)
	seated.z_index=2
	actor=Walk.new(1,72)
	add_child(actor)
	actor.texture=g.avatar.texture
	actor.vframes=Frames.rows(actor.texture)
	actor.first_frame=0
	rider=Walk.new(5,67)
	add_child(rider)
	rider.z_index=3
	actor.z_index=4
	update_trip(0.0)
func update_trip(v):
	age=v
	var door=Vector2(438,191) if rail else Vector2(500,169)
	var offset=-520*(1-smoothstep(0,.74,v))+560*smoothstep(2.68,3.4,v) if v<3.4 else -520*(1-smoothstep(3.4,4.18,v))+500*smoothstep(5.27,5.8,v)
	seated.visible=v>=2.61 and v<4.22
	var shift=offset-(sprite.position.x-(413 if rail else 451))
	sprite.position.x=(413 if rail else 451)+offset
	if not rail:sprite.roll(shift,.025,g.time_button.is_night,absf(shift)<.05)
	var alight=smoothstep(.77,1.56,v)
	rider.visible=v>.76 and v<1.78
	var curb=door+Vector2(24,212-door.y)
	rider.position=door.lerp(curb,smoothstep(.77,1.02,v)).lerp(Vector2(685,212),smoothstep(1.02,1.72,v))
	rider.position.y-=sin(PI*smoothstep(.77,1.02,v))*4+absf(sin(alight*PI*4))*2
	rider.scale=Vector2.ONE*lerpf(.36,1.20,smoothstep(.75,1.03,v))
	if v<1.02:rider.face(Vector2.DOWN)
	else:rider.walk(Vector2(1.9,0))
	rider.modulate.a=1-smoothstep(1.45,1.78,v)
	var entering=smoothstep(1.52,2.65,v)
	var exit_bus=smoothstep(4.18,5.3,v)
	actor.visible=v<2.65 or v>=4.18
	actor.position=Vector2(231,202).lerp(door,entering).lerp(Vector2(269,212),exit_bus)
	actor.scale=Vector2.ONE*lerpf(1.24,.46,smoothstep(2.33,2.66,v)*(1-smoothstep(4.18,4.46,v)))
	actor.position.y-=sin(PI*entering)*5+sin(PI*exit_bus)*5
	if v<1.52:actor.face(Vector2.RIGHT)
	elif v>5.25:actor.face(Vector2.DOWN)
	else:actor.walk(Vector2(-2 if v>4 else 2,0))
	if stage==0 and v>.76:g.mission.sounds.play("door");stage=1
	if stage==1 and v>2.64:
		stage=2
		g.mission.sounds.play("motor",-6)
		if haunted:g.mission.voice.speak("wind90")
	queue_redraw()
func action(game,id):
	g=game
	mode=id
	size=Vector2(1376,768)
	mouse_filter=MOUSE_FILTER_IGNORE
	z_index=955
	age=0
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)
func _process(dt):
	if mode=="":return
	if not is_instance_valid(g) or is_instance_valid(g.modal):
		hide()
		queue_free()
		return
	age+=dt
	if age>1.55:queue_free();return
	queue_redraw()
func b(x,y,w,h,col):draw_rect(Rect2(round(x),round(y),w,h),Color(col))
func _draw():
	if mode!="":
		var u=sin(age*PI/1.55)
		modulate.a=minf(1,u*3)
		b(567,272,242,202,"102329f8")
		b(567,272,242,2,"dfbe78")
		if mode=="sleep":
			b(589,363,195,66,"754537")
			b(598,351,180,62,"deb978")
			b(604,354,61,42,"f8dfbc")
			draw_texture_rect_region(g.avatar.texture,Rect2(607,342+u*3,62,54),Rect2(79,1,34,30))
			b(656,353+u*3,113,53,"338482")
			b(656,359+u*3,113,4,"77b6a8")
			for j in 3:draw_string(ThemeDB.fallback_font,Vector2(680+j*18,349-j*12-u*10),"z",HORIZONTAL_ALIGNMENT_LEFT,-1,14+j*2,Color("#adf5d9"))
		else:
			draw_texture_rect_region(g.avatar.texture,Rect2(610,288,156,156),Rect2(64,0,64,64))
			var h=411-49*u
			draw_line(Vector2(715,391),Vector2(708,h+5),Color("#f2b476"),11)
			if mode in ["water","tea","coffee"]:
				b(685,h,28,31,"a1dcdd")
				b(713,h+7,7,14,"679a9c")
				b(683,h,32,5,"ffe8be")
				for i in 3:b(688+i*7,h-6-5*sin(age*6+i),3,5,"eff8d969")
			else:
				draw_circle(Vector2(699,h+6),14,Color("#9b5638"))
				draw_circle(Vector2(698,h+3),12,Color("#e7a857"))
				b(694,h-4,9,3,"fff0ca")
		return
	b(0,0,800,252,"315960" if g.time_button.is_night else "749e9b")
	for i in 17:
		var top=23+(i*23)%49
		b(49*i,top,48,104,"274150" if i%2 else "395058")
		for k in 4:b(49*i+6+k*10,top+9,5,13,"d9b775" if k%2 else "627683")
	b(0,147,800,102,"454c50")
	b(0,193,800,60,"978e78")
	for i in 25:b(i*34,194,2,56,"766b5b")
	b(0,201,800,3,"e9bf72")
	if haunted and age>1.04 and age<2.39:
		if not has_node("LastPassenger"):
			var face=Sprite2D.new()
			face.name="LastPassenger"
			face.texture=Walk.SHEET
			face.hframes=4
			face.vframes=32
			face.frame=81
			face.position=Vector2(311 if not rail else 366,78 if not rail else 123)
			face.scale=Vector2.ONE*.76
			face.z_index=2
			face.modulate=Color("acffdb")
			add_child(face)
	if age>=2.39 and has_node("LastPassenger"):get_node("LastPassenger").hide()
