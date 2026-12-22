extends Node2D
const Walk=preload("res://scripts/human_walk.gd")
const D=preload("res://scripts/district_data.gd")
const SHIFT=[[6,8,16,20],[7,9,15,19],[5,7,17,18],[8,9,17,19],[4,6,14,16],[6,7,15,17],[5,6,18,20]]
var g
var w
var x
var age=0.
var day=1
var delivery=0.
var accident=0.
var point=Vector2.ZERO
var actors=[]
var blink=0.
var last_slot=-1
var cut=0.
var street=false
var van
func setup(game):
	g=game
	w=g.world
	x=g.expansion.x
	z_index=369
	street=w.kind in D.ROUTE
	if w.kind=="apartment_map":
		for i in SHIFT.size():
			var worker=Walk.new([1,4,2,3,6,1,3][i],w.adult_height())
			w.add_child(worker)
			worker.hide()
			actors.append(worker)
	if w.kind=="palengke":van=w.atlas(w.STREET_PROPS,3)
	routines()
func routines():
	day=g.life.state.day
	var hour=g.game_minutes/60.
	var i=g.expansion.community.HOMES.keys().find(w.kind)
	if i>=0 and is_instance_valid(g.population) and g.population.people.size()>1:
		var duty=SHIFT[i]
		g.population.people[1].feet.visible=hour<duty[0] or hour>=duty[3] or w.downpour
	for j in actors.size():
		var duty=SHIFT[j]
		var a=actors[j]
		var was_visible=a.visible
		a.visible=not w.downpour and ((hour>=duty[0] and hour<duty[1]) or (hour>=duty[2] and hour<duty[3]))
		if not a.visible:continue
		var door=g.expansion.community.HOMES.values()[j]+Vector2(0,19)
		var outward=hour<duty[1]
		var elapsed=(hour-duty[0]) if outward else (duty[3]-hour)
		var dest=door+Vector2([26,-25,15,31,-22,19,19][j],[-1,2,0,-2,0,0,0][j])
		# The two southern households leave along the footpath, away from traffic.
		if j>=5:dest=Vector2(317 if j==5 else 379,324)
		var p=door.lerp(dest,clampf(elapsed*7.,0.,1.))
		if not was_visible or p.distance_to(a.position)>100.:a.face(dest-door)
		elif p.is_equal_approx(a.position):a.face(Vector2.DOWN)
		else:a.walk(p-a.position)
		a.position=p
		a.z_index=int(p.y)
func crash(p):
	if accident>0:return
	point=p
	accident=10.
	x.injury=mini(2,x.injury+1)
	g.life.tiredness(-18)
	g.life.toast(g.life.t("May paparating na saklolo. Magpatingin sa ospital.","Help is on the way. Get checked at the hospital."))
	g.expansion.scene.effect("siren90",p,-12)
func advance(dt):
	age+=dt
	blink+=dt
	if blink<.07 and last_slot==int(g.game_minutes/60.) and day==g.life.state.day:return
	var darkness=g.time_button.is_night and is_instance_valid(g.ext.view) and g.ext.view.level==3 and x.restored!=g.life.state.day
	var update=cut>0 or darkness or accident>0 or delivery>0
	cut=move_toward(cut,.44 if darkness else 0.,blink*.45)
	delivery=maxf(0,delivery-blink)
	accident=maxf(0,accident-blink)
	blink=0.
	if last_slot!=int(g.game_minutes/60.) or day!=g.life.state.day or not actors.is_empty():
		last_slot=int(g.game_minutes/60.)
		if day!=g.life.state.day:update=true
		routines()
	if update or not actors.is_empty() or street and ((day-1)%360 in [300,301] or x.book>0):queue_redraw()
func b(a,y,width,height,c):draw_rect(Rect2(roundf(a),roundf(y),width,height),Color(c))
func _draw():
	if not is_instance_valid(g):return
	if cut>0:draw_rect(Rect2(0,0,688,384),Color(.01,.04,.10,cut))
	if street:
		if (day-1)%360 in [300,301]:
			for j in 10:
				var a=32+j*68
				b(a,161,3,7,"efddbe")
				b(a,158+sin(age*6+j),3,3,"ffc05d")
		if x.book>0 and w.kind in ["hub","palengke","avenida","apartment_map"]:
			for j in mini(10,x.book):
				var p=w.sidewalk(286+j*8,-1,12)
				b(p.x,p.y-6,4,6,"eed9b5")
				draw_circle(p-Vector2(-2,8),1.6,Color("83ffe3" if x.verdict4==1 else "ffbc59"))
				if g.time_button.is_night:draw_circle(p-Vector2(-2,9),6+sin(age*4+j),Color(1,.72,.3,.18))
	for j in actors.size():
		if not actors[j].visible:continue
		var p=actors[j].position
		match (day+j)%3:
			0:
				var tip=p+Vector2(11+6*sin(age*5),0)
				draw_line(p+Vector2(5,-14),tip,Color("9c6845"),2)
				b(tip.x-3,tip.y-2,8,3,"eabe68")
			1:
				b(p.x+8,p.y-20,34,1,"4c3939")
				for k in 3:b(p.x+10+k*10+sin(age*2),p.y-19,8,9,["9d6484","bfc1dc","558eb5"][k])
			2:
				b(p.x+7,p.y-7,17,8,"663c31")
				b(p.x+9,p.y-12,13,6,"adb5b1")
				for k in 3:b(p.x+11+k*3+sin(age*4),p.y-14-fposmod(age*9+k*4,9),2,3,"deeceaa1")
	if delivery>0 and van:
		var a=40+42*smoothstep(0,3,14-delivery)-172*(1.-smoothstep(0,4,delivery))
		draw_texture_rect(van,Rect2(a,243,85,42),false)
		for k in 3:
			b(a+84+10*k,274,9,9,"a06636")
			b(a+85+10*k,275,7,3,"e5b974")
	if accident>0:
		var a=lerpf(-50,point.x-47,smoothstep(0.,3.,10-accident))*smoothstep(0.,1.7,accident)-55*(1-smoothstep(0.,1.7,accident))
		var y=point.y+20
		b(a-24,y-24,39,23,"d2dddd")
		b(a+13,y-16,13,15,"e0e4d8")
		b(a-24,y-6,49,3,"ce4942")
		b(a+14,y-15,9,7,"1b3b53")
		b(a-10,y-21,4,12,"bf353d")
		b(a-14,y-17,12,4,"bf353d")
		b(a,y-27,10,4,"ff6968" if sin(age*12)>0 else "589ef1")
		for k in [-16,16]:draw_circle(Vector2(a+k,y),5,Color("1a1923"))
		if accident<7 and accident>1.7:
			var dx=34*smoothstep(0,1.6,minf(7-accident,accident-1.7))
			var frame=8+(int(age*7)%4 if dx<34 else 1)
			draw_texture_rect_region(Walk.SHEET,Rect2(a+dx-5,y-32,30,30),Rect2(64*(frame%4),128,64,64))
