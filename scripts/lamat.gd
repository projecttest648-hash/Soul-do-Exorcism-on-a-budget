extends Node2D
var g
var v
var clock=0.
var timer=0.
var event=-1
var wait=72.
var phase=0.
var rain=false
var moved=false
var home=false
var radio_dial=0
var indoor=false
var side=false
var marker=Vector2.ZERO
var next_sound=0.
var dark=false
var was_home=false
var shuffled=false
func setup(parent):
	v=parent
	g=v.g
	v.add_child(self)
	z_index=-15
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
func reset():
	event=-1
	timer=0.
	wait=randf_range(58,111)
	shuffled=false
func mount():
	indoor=g.world.is_indoor()
	home=g.world.kind==g.origin().room
	if was_home and not home:shuffled=false
	was_home=home
	event=-1
	timer=0.
	rain=false
	visible=true
	update_light()
	queue_redraw()
func update_light():
	if not is_instance_valid(g.art):return
	g.art.modulate=Color.WHITE*[.85,1.,1.15][v.prefs.gain]
	g.art.modulate.a=1.
func t(a,b):return v.t(a,b)
func advance(dt):
	clock+=dt
	phase+=dt
	timer=maxf(0,timer-dt)
	if not is_instance_valid(g.actor) or not is_instance_valid(g.ext.view):return
	var night=g.time_button.is_night
	rain=not indoor and g.ext.view.level>=1
	dark=night
	if timer<=0:event=-1
	if night and g.quest_step>=g.Step.DONE and not g.quiet_night() and not g.city.cases.hunting and not g.city.road.driving and v.data.final!=2:
		wait-=dt
		if wait<=0:manifest()
	next_sound-=dt
	if next_sound<=0 and not indoor and g.ext.view.street:
		next_sound=randf_range(4.,10.)
		var dist=150.
		for car in g.ext.view.lanes:
			if car[0].visible:dist=minf(dist,car[0].position.distance_to(g.actor.position*.5))
		if dist<146:g.mission.sounds.play("motor",-17-dist*.14,.89+dist*.0007)
	if phase>(.09 if v.prefs.low else .05):
		phase=0
		queue_redraw()
func manifest():
	wait=randf_range(85,164)
	event=1 if home else (randi()%3 if indoor else 3+randi()%3)
	timer=7.5
	marker=g.actor.position
	v.data.haunt=3
	g.mission.sounds.play("wind",-7,.8)
	if event==1:shuffled=not shuffled
	if event==5 and g.life.state.fear<55:event=4
	var notes=["May nakasilip sa salamin.|Someone watched through the glass.","Kusang nailipat ang larawan.|The frame changed places.","May kaluskos sa likod ko.|A rustle behind me.","May sumunod mula sa kanto.|Something followed from the corner.","Walang anino ang naglalakad.|The walker cast no shadow.","May pangalawang marka sa mapa.|A second marker appeared."]
	v.data.memos.push_front(notes[event])
	if v.data.memos.size()>12:v.data.memos.pop_back()
	g.life.fright(5)
	g.life.toast(v.book.p(notes[event]))
func stain(label):
	label.text+="     ◈"
	label.add_theme_color_override("font_color",Color("8cdaca"))
	if v.prefs.flash:
		var a=label.create_tween()
		a.tween_property(label,"modulate:a",.36,.5)
		a.tween_property(label,"modulate:a",1.,1.)
func expression(container,npc,scene,i):
	if npc.get_script()==preload("res://scripts/human_walk.gd"):
		npc.speaking=true
		npc.worried=scene in ["rumor","reveal","twist","secret","evidence"] or g.life.state.fear>=60
		var pulse=container.create_tween().set_loops()
		pulse.tween_interval(.09)
		pulse.tween_callback(npc.rest.bind(.09,true))
	if scene in ["rumor","reveal","twist","secret","evidence"] or g.life.state.fear>=60:
		npc.rotation=.055 if i%2==0 else -.05
		npc.modulate=Color("ccdbea")
	elif scene in ["gentle","ending","report"]:npc.modulate=Color("ffe4bb")
	if not v.prefs.low:
		var tw=container.create_tween()
		tw.tween_property(npc,"position:y",104.,.18)
		tw.tween_property(npc,"position:y",108.,.3)
func radio():
	var c=v.panel(t("Radyo   /   AM","Radio   /   AM"))
	v.note(c,t("Hanapin ang malinis na signal. Mag-iiba ang himpilan sa bawat araw.","Tune through the static. A different station answers each day."))
	var r=v.row(c)
	for i in 4:v.col(r,str(630+i*90)+" kHz",tune.bind(i),radio_dial==i)
	if v.data.radio>0:v.btn(c,t("I-play ang recording","Play recording"),recorded)
	v.btn(c,t("Isara","Close"),g.close_modal)
func tune(i):
	radio_dial=i
	if i==g.life.state.day%4:
		v.data.radio=1+(g.life.state.day%3)
		v.data.haunt=0
		v.book.award("Tamang dalas|Clear signal")
		g.life.save()
		recorded()
	else:
		radio()
		g.mission.sounds.play("static145")
func recorded():
	var n=v.data.radio-1
	if n<0:return
	var c=v.panel(t("Rekording","Recording")+"    %02d"%(n+1))
	var src=preload("res://scripts/gunita_data.gd").CASES[n]
	v.note(c,g.life.pair(src,4),21)
	g.mission.voice.speak("gunita_%d_0"%n)
	v.btn(c,t("Bumalik sa radyo","Back to radio"),radio)
func box(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func _draw():
	if not is_instance_valid(g.time_button) or not is_instance_valid(g.actor) or g.closing:return
	var feet=g.actor.position
	if dark and not g.world.passage:
		draw_set_transform(feet+Vector2(-8,0),-.3,Vector2(1,.24))
		draw_circle(Vector2.ZERO,18 if not indoor else 26,Color("03061645"))
		draw_set_transform(Vector2.ZERO)
	if rain:
		for x in [179,321,651,944,1164]:
			for j in 3:
				var y=fposmod(clock*183+x*3+34*j,74.)
				box(x+j*4,277+y,2,5,"c0e2ff40")
		if g.expansion.x.gear==0 and is_instance_valid(g.ext.view) and g.ext.view.level>=2:
			for i in 4:box(feet.x-10+i*6,feet.y-25+sin(clock+i)*2,2,6,"44688499")
	if home:
		var x=867 if shuffled else 493
		var n=g.ROLES.find(g.player_role)
		box(x,109,60,43,"211b22");box(x+3,112,54,37,"b89a76");box(x+6,115,48,31,"334953")
		for i in 2+n%2:
			var px=x+9+i*15
			box(px,121+i%2*4,12,12,"302631");box(px+2,125+i%2*4,9,9,"d59c73")
			box(px,135,13,10,[ "618a70","8f5576","947655","994737","bd9754"][(n+i)%5])
		if v.data.haunt>0 and dark:
			box(540,172,30,4,"9ccbbc99")
	if event>=0 and timer>0:
		var f=minf(1.,minf(timer,7.5-timer)*1.8)
		if event in [0,1]:
			var mirror=Vector2(1000 if event==0 else 339,132)
			box(mirror.x-40,91,80,82,"523e33")
			box(mirror.x-35,96,70,72,"263e49")
			draw_texture_rect_region(g.tex("barangay-spirits-v11.png"),Rect2(mirror-Vector2(23,34),Vector2(46,64)),Rect2(g.Haunting.SOURCE_CELLS[2]),Color(.81,.95,1.,.76*f))
		elif event==4:
			var spot=marker+Vector2(140-32*(7.5-timer),-70)
			draw_texture_rect_region(preload("res://scripts/human_walk.gd").SHEET,Rect2(spot,Vector2(58,58)),Rect2(64*(int(clock*5+1)%4),256,64,64),Color(.68,.74,.83,f))
		elif event==5:
			var pt=marker+Vector2(-119,-42)
			for i in 8:box(pt.x-9+i,pt.y+i,18-2*i,1,"dda156")
		else:
			var p=feet+Vector2(-84+sin(clock)*15,-70)
			draw_texture_rect_region(g.tex("barangay-spirits-v11.png"),Rect2(p,Vector2(49,62)),Rect2(g.Haunting.SOURCE_CELLS[2]),Color(.04,.08,.11,.64*f))
	if v.data.haunt>0 and dark and not home:
		var m=feet+Vector2(40+sin(clock*2)*4,-36)
		draw_circle(m,6,Color("61dcb62e"))
		draw_circle(m,2,Color("9fe9c9ad"))
