extends Node2D
const Walk=preload("res://scripts/human_walk.gd")
const D=preload("res://scripts/district_data.gd")
const SHIFT=[[6,8,16,20],[7,9,15,19],[5,7,17,18],[8,9,17,19],[4,6,14,16],[6,7,15,17],[5,6,18,20],[7,8,14,15],[9,10,18,19]]
const WORK=["hub","bayan","palengke","hub","palengke","bayan","palengke","hub","bayan"]
const LOOK=[1,4,2,3,6,1,3,5,4]
const DEST=[201,311,251,349,571,479,414,535,199]
var commuters={}
var family_time=""
var mats=[]
class Banig extends Node2D:
	func _draw():
		draw_rect(Rect2(-58,-16,67,32),Color("31232a"))
		draw_rect(Rect2(-56,-15,63,29),Color("ab7442"))
		for i in 15:
			draw_rect(Rect2(-55+4*i,-14,2,27),Color("c59858"))
		for y in [-13,10]:
			draw_rect(Rect2(-56,y,63,2),Color("793c3a"))
		draw_rect(Rect2(-53,-12,23,25),Color("9b7660"))
		draw_rect(Rect2(-52,-12,21,22),Color("f0ddbb"))
		draw_rect(Rect2(-51,-11,19,2),Color("fff2db"))
var stage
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
	if w.kind=="apartment_map" or w.kind in WORK:
		for i in SHIFT.size():
			var worker=Walk.new(LOOK[i],w.adult_height())
			w.add_child(worker)
			worker.hide()
			actors.append(worker)
	if w.kind=="palengke":van=w.atlas(w.STREET_PROPS,3)
	stage=preload("res://scripts/night_stage.gd").new()
	w.add_child(stage)
	stage.setup(g)
	routines()

func path_at(points,u):
	var length=0.
	for i in range(1,points.size()):length+=points[i-1].distance_to(points[i])
	var left=length*clampf(u,0,1)
	for i in range(1,points.size()):
		var segment=points[i-1].distance_to(points[i])
		if left<=segment:return points[i-1].move_toward(points[i],left)
		left-=segment
	return points.back()

func route(j,u):
	var south=j in [5,6]
	var side=1 if south else -1
	var stop_x=555 if south else 165
	if w.kind=="apartment_map":
		var door=g.expansion.community.HOMES.values()[j]+Vector2(0,18)
		var path=[door]
		if south:
			path.append(Vector2(332,346))
			path.append(Vector2(339,279))
		else:
			if j==7:
				path.append(Vector2(78,119))
				path.append(Vector2(103,98))
			if j==8:path.append(Vector2(598,117))
			if j==8:path.append(Vector2(566,98))
			path.append(Vector2(166,98))
			path.append(w.sidewalk(stop_x+side*8*(j%3),side,31))
			return path_at(path,u/.43)
		path.append(w.sidewalk(343,side,31))
		var progress=u/.43
		if progress<.62:return path_at(path,progress/.62)
		return w.sidewalk(lerpf(343,stop_x+side*8*(j%3),clampf((progress-.62)/.38,0,1)),side,31)
	return w.sidewalk(lerpf(stop_x,DEST[j],clampf((u-.74)/.26,0,1)),side,31)

# One outbound and one return ticket per resident, kept across map changes.
func ticket(j):
	return 1<<(j*2+int(g.game_minutes>=SHIFT[j][2]*60))

func board(side):
	for j in commuters:
		if commuters[j]==side and actors[j].visible:
			x.boarded|=ticket(j)
			actors[j].hide()
			return LOOK[j]
	return -1

func routines():
	day=g.life.state.day
	if x.board_day!=day:
		x.board_day=day
		x.boarded=0
	var hour=g.game_minutes/60.
	var i=g.expansion.community.HOMES.keys().find(w.kind)
	if i>=0 and is_instance_valid(g.population) and g.population.people.size()>1:
		var duty=SHIFT[i]
		g.population.people[1].feet.visible=hour<duty[0] or hour>=duty[3] or w.downpour
		family_time="sleep" if hour>=22 or hour<4 else ("meal" if hour>=20 and hour<21 else ("chat" if hour>=21 and hour<22 else ""))
		for member in g.population.people.slice(0,2):
			member.feet.set_meta("at_home",family_time)
			if family_time=="":member.sprite.rotation=0.
		if mats.is_empty():
			for j in 2:
				var mat=Banig.new()
				mat.position=w.home_plan.point(Vector2(202,193 if j==0 else 263))
				mat.scale.x=-1 if w.home_plan.mirrored else 1
				mat.z_index=10
				w.add_child(mat)
				mats.append(mat)
		for mat in mats:mat.visible=family_time=="sleep"
		queue_redraw()
	commuters.clear()
	for j in actors.size():
		var duty=SHIFT[j]
		var a=actors[j]
		var was_visible=a.visible
		a.hide()
		if w.downpour or w.kind not in ["apartment_map",WORK[j]]:continue
		var back=hour>=duty[2]
		if hour<duty[0] or hour>=duty[3] or (hour>=duty[1] and not back):continue
		var u=(duty[3]-hour)/(duty[3]-duty[2]) if back else (hour-duty[0])/(duty[1]-duty[0])
		var local=w.kind=="apartment_map"
		if (local and u>.59) or (not local and u<.68):continue
		if (local and not back and u>=.43) or (not local and back and u<=.74):
			if x.boarded & ticket(j):continue
			commuters[j]=1 if j in [5,6] else 0
		a.show()
		var p=route(j,u)
		if not was_visible or p.distance_to(a.position)>100.:a.face(Vector2.DOWN)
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
	stage.advance(dt)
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
	if update or family_time!="" or not actors.is_empty() or street and ((day-1)%360 in [300,301] or x.book>0):queue_redraw()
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
	if family_time!="" and is_instance_valid(g.population):
		for j in mini(2,g.population.people.size()):
			var member=g.population.people[j]
			if not member.feet.visible or member.stopped:continue
			var pt=member.feet.position
			if family_time=="sleep" and member.sprite.rotation!=0.:
				var left=pt.x-4 if w.home_plan.mirrored else pt.x-29
				b(left-1,pt.y-12,35,25,"312d34")
				b(left,pt.y-11,33,22,["32736d","586684"][j])
				b(left,pt.y-11,33,2,["5b9c88","8596b5"][j])
				b(left+(29 if w.home_plan.mirrored else 1),pt.y-11,3,22,"dbc390")
				for k in 2:
					var top=pt.y-23-8*k+2*sin(age*2+j)
					b(pt.x+6+5*k,top,5,1,"a4ccee")
					b(pt.x+6+5*k,top+4,5,1,"a4ccee")
					for u in 3:b(pt.x+9+5*k-u,top+1+u,1,1,"a4ccee")
			elif family_time=="meal" and absf(pt.x-344)>90:
				var y=pt.y-18-maxf(0,sin(age*4+j))*7
				b(pt.x-6,y,12,4,"a6d6d5")
				b(pt.x-4,y+4,8,2,"527679")
				b(pt.x-4,y-2,8,3,"fff0c4")
			elif family_time=="chat" and int(age*.6)%2==j:
				b(pt.x-9,pt.y-54,18,8,"253336")
				for k in 3:b(pt.x-5+k*4,pt.y-51,2,2,"f7d494")
	for j in actors.size():
		if not actors[j].visible or j not in commuters:continue
		var p=actors[j].position
		var side=1 if commuters[j]==0 else -1
		var height=16+roundi(2*sin(age*5))
		draw_line(p+Vector2(5*side,-12),p+Vector2(side*10,-height),Color("3d2c24"),3)
		b(p.x+side*10-1,p.y-height-1,3,3,"ecaf75")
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
