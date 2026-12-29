extends Node2D
## People at fixed stations use the same face, blink and gesture frames as
## walkers. Background scenery stays behind them, counters and chairs in front.
const Walk=preload("res://scripts/human_walk.gd")
const PARISH=[
	["Sister Cely","Dito sa may pintuan, dinig pa rin ang kampana kahit walang humihila.","You can still hear the bell by this door, even when no one pulls the rope."],
	["Padre Luis","Nasa loob ang talaan. Ingatan mo ang mga pahinang nabasa ng baha.","The register is inside. Be careful with the pages the flood soaked."],
	["Sister Rosa","Dati, dito naghihintay ang mga batang sinusundo mula sa paaralan.","Children used to wait here for someone to walk them home from school."],
	["Sister Luzviminda","Dahan-dahan sa pagbuklat. Magkakadikit na ang lumang papel.","Turn the pages slowly. The old sheets stick together."],
	["Padre Tomas","Nag-iwan kami ng ilaw para sa mga hindi pa nakakauwi.","We left a light on for those who have yet to find their way home."],
	["Sister Fe","Sa huling hanay ko siya nakitang nagdarasal kahapon.","I saw her praying in the last row yesterday."],
	["Sister Ines","Bago ka lumabas, pakinggan mo muna ang katahimikan dito.","Before you leave, take a moment to listen to the silence here."]
]
const OUTSIDE=[Vector2(282,202),Vector2(400,183),Vector2(486,225)]
const INSIDE=[Vector2(193,176),Vector2(368,190),Vector2(490,176),Vector2(190,311)]
var id:String
var actors:Array[Walk]=[]
var clerk:Walk
var speaking:Walk
var disturbance:=Vector2.INF
var handover:=0.
var clock:=0.
var background:Texture2D

# The altar staff keep their own faces, hair, posture and breathing.
class Habit extends Node2D:
	var priest:bool
	func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),Color(c))
	func _draw():
		var hem="f2e5bf" if priest else "253550"
		var fold="bea679" if priest else "152239"
		var edge="271f2a"
		for i in 4:
			box(-7-i,-28+i*5,14+i*2,6,edge)
			box(-6-i,-28+i*5,12+i*2,5,hem)
			box(-6-i,-28+i*5,2,5,fold)
			box(3+i,-28+i*5,2,5,fold)
		box(-10,-8,20,2,edge)
		box(-9,-9,18,1,fold)
		if priest:
			for x in [-5,3]:
				box(x,-28,2,18,"864438")
				box(x,-13,2,1,"efc75b")
			box(-3,-29,6,2,"fff8e8")
		else:
			box(-8,-29,16,2,"eee8d4")
			box(-5,-27,10,2,"b1b7b6")
			box(-11,-47,2,18,fold)
			box(9,-47,2,18,fold)
			box(-10,-49,20,4,hem)
			box(-7,-51,14,3,hem)
			box(-8,-45,16,2,"fff1cf")
		box(-1,-24,2,8,"eec877")
		box(-3,-22,6,2,"ffdd90")

class Station extends Node2D:
	var identity:int
	var time:=0.
	var occupied:=true
	var chairs:Texture2D
	func _process(dt):
		if not occupied:return
		var before:=floori(time*6.)
		time+=dt
		if before!=floori(time*6.):queue_redraw()
	func _draw():
		if occupied:
			var phase:=fposmod(time,6.7)
			var typing:=phase<3.9 or phase>5.8
			var nod:=roundf(sin(time*1.9)) if typing else 1.
			var key:=floori(time*6.)%2 if typing else 0
			var shirt=Color(Walk.SHIRTS[identity])
			for side in [-1,1]:
				var hand=Vector2(15*side,-37+(key if side>0 else 1-key))
				if not typing and side==1:hand+=Vector2(5+roundf(sin(time*4.)),3)
				draw_line(Vector2(side*7,-29),hand,Color("211c2e"),6)
				draw_line(Vector2(side*7,-29),hand,shirt,4)
				draw_rect(Rect2(hand.x-2,hand.y-2,4,3),Color("e7a06c"))
			draw_texture_rect_region(Walk.tile(identity,35),Rect2(-27,-62+nod,54,38),Rect2(0,0,64,42))
			draw_arc(Vector2(0,-45+nod),10.5,PI,TAU,12,Color("101728"),3)
			for side in [-1,1]:
				draw_rect(Rect2(side*10-2,-47+nod,5,7),Color("1e2232"))
				draw_rect(Rect2(side*10,-46+nod,2,4),Color("6ccebe"))
		draw_texture_rect_region(chairs,Rect2(-30,-33,61,45),Rect2(224,172,61,45))

static func robes(person:Walk,priest:bool):
	var uniform=Habit.new()
	uniform.priest=priest
	person.add_child(uniform)

func actor(identity:int,point:Vector2,height:=48.)->Walk:
	var a=Walk.new(Walk.Look.PEDESTRIAN,height)
	a.set_identity(identity)
	a.position=point
	var shadow=Polygon2D.new()
	var ring:=PackedVector2Array()
	for i in 12:ring.append(Vector2.from_angle(i*TAU/12)*Vector2(12,3))
	shadow.polygon=ring
	shadow.color=Color("17132460")
	shadow.show_behind_parent=true
	a.add_child(shadow)
	a.z_index=int(point.y)
	add_child(a)
	actors.append(a)
	return a

# Use adjacent repeats of the venue's tiles behind each live actor.
func patch(x:int,y:int,width:int,height:int,from_x:int,from_y:int,depth:=-29):
	var panel:=Sprite2D.new()
	panel.centered=false
	panel.texture=background
	panel.region_enabled=true
	panel.region_rect=Rect2(from_x,from_y,width,height)
	panel.position=Vector2(x,y)
	panel.z_index=depth
	add_child(panel)
	return panel

func install(design):
	id=design.id
	background=design.backdrop.texture
	if id=="center7":
		var chairs=design.motion.texture
		design.motion.hide()
		var shifts=[7,-1,15,11,22,24,-1,18]
		for j in 8:
			var station=Station.new()
			station.identity=shifts[j]
			station.occupied=station.identity>=0
			station.time=j*.47
			station.chairs=chairs
			station.position=Vector2([127,255,433,561][j%4],205 if j<4 else 315)
			station.z_index=int(station.position.y)
			add_child(station)
		set_process(false)
	elif id in ["convent","cloister"]:
		if id=="convent":
			patch(264,159,36,8,232,159)
			patch(264,167,36,43,304,167)
			patch(384,137,32,30,272,137).flip_h=true
			patch(384,167,32,25,325,167)
			patch(470,184,34,50,184,184).flip_h=true
		else:
			patch(175,131,36,53,218,131)
			patch(350,148,36,52,302,148).flip_h=true
			patch(472,131,36,53,425,131)
			patch(172,269,36,51,217,269)
		var sites=OUTSIDE if id=="convent" else INSIDE
		for j in sites.size():
			var who:int=j+(0 if id=="convent" else 3)
			var a=actor([4,7,12,24,13,10,8][who],sites[j])
			robes(a,j==1)
			a.set_meta("parish",who)
			design.block(sites[j].x-15,sites[j].y-10,30,42 if id=="convent" else 28)
	elif id in design.FLOORS:
		var k:int=design.FLOORS.find(id)
		# The entrance trim and the twenty-two pixel floor repeats meet at y=168.
		patch(228,158,34,10,426,158).flip_h=true
		patch(228,168,34,49,184,168)
		patch(423,171,37,42,467,171)
		patch(423,213,37,14,379,213)
		actor([17,7,8,18][k],Vector2(244,211))
		actor([18,10,23,12][k],Vector2(442,221))
		if k<3:
			for j in 2:
				var x:int=111+28*k+382*j
				var clean:int=x+(28 if k==0 else -28)
				patch(x-17,217,35,24,x-17,283)
				patch(x-14,241,28,32,clean-14,241)
				actor(5+k*4+j,Vector2(x,267),44.).sit(1.,1 if j==0 else -1,true)
		else:
			# Food court window staff stand behind the serving ledge.
			for j in 4:
				var x:int=[79,200,487,611][j]
				var backing=Polygon2D.new()
				backing.polygon=PackedVector2Array([Vector2(-14,0),Vector2(14,0),Vector2(14,27),Vector2(-14,27)])
				backing.position=Vector2(x,74)
				backing.color=Color("233545")
				backing.z_index=-29
				add_child(backing)
				actor([17,11,8,22][j],Vector2(x,113),36.)
				patch(x-16,101,33,22,x-16,101,121)
	else:
		var food:=id.begins_with("mall4_")
		patch(328,98,33,46,291,98)
		var index:int=design.FLOORS.find(id.get_slice("_",0))*4+int(id.right(1))
		clerk=actor([24,10,17,11,8,19,15,21,25,12,7,18,4,23,26,6][index],Vector2(344,156 if food else 152))
		if food:
			for x in [146,542]:
				patch(x-15,99,31,51,265,99)
				actor(7 if x==146 else 21,Vector2(x,157))
			patch(51,150,586,47,51,150,193)
		else:patch(265,144,159,45,265,144,188)

class Receipt extends Node2D:
	var age:=0.
	func _process(dt):
		age+=dt
		position.y=roundf(172.+11.*smoothstep(0.,.38,age))
		modulate.a=1.-smoothstep(.85,1.15,age)
		if age>=1.15:queue_free()
	func _draw():
		draw_rect(Rect2(-6,-10,12,16),Color("31283a"))
		draw_rect(Rect2(-5,-9,10,14),Color("fff3d6"))
		for y in [-7,-5,-3]:draw_rect(Rect2(-3,y,6,1),Color("72605c"))
		draw_rect(Rect2(-3,1,4,2),Color("348377"))

func sale():
	if not clerk:return
	handover=1.15
	var slip:=Receipt.new()
	slip.position=Vector2(clerk.position.x+17,172)
	slip.z_index=195
	add_child(slip)

func _process(dt):
	clock+=dt
	handover=maxf(0.,handover-dt)
	for i in actors.size():
		var a=actors[i]
		if a.sitting>0.:
			a.sit(dt,1 if a.position.x<344 else -1,true)
		else:
			var phase:=fposmod(clock+float(a.identity)*.58,7.4+float(a.identity%5)*.47)
			var nearby:bool=a.position.distance_squared_to(disturbance)<(28000. if a.startled else 22500.)
			if nearby:
				a.startled=true
				a.face(disturbance-a.position)
				a.rest(dt,false)
				continue
			if a.startled:
				a.startled=false
				a.face(Vector2.DOWN)
			var talking:bool=a==speaking or (a!=clerk and phase<1.2)
			if a==clerk:
				# Check the till, glance at the stock, return to the customer.
				var busy:=not talking and handover<=0.
				var side:=Vector2.RIGHT if a.identity%2 else Vector2.LEFT
				a.face(side if busy and phase>5.6 and phase<6.9 else Vector2.DOWN)
				if handover>.7 or (busy and phase>2.2 and phase<2.65):
					a.rest(dt,false)
					a.display(36+Walk.MOODS[a.identity]*4+3)
					continue
			a.rest(dt,talking)

func react(origin:Vector2,active:bool):
	disturbance=origin if active else Vector2.INF

func covers_tag(rect:Rect2)->bool:
	for a in actors:
		var h:=a.scale.x*56.
		if rect.intersects(Rect2(a.position-Vector2(h*.3,h),Vector2(h*.6,h))):return true
	return false

func near(game,point:Vector2):
	speaking=clerk if game.nearby=="mall_service" else null
	if id not in ["convent","cloister"] or game.nearby!="":return
	for a in actors:
		if point.distance_to(a.position)>40.:continue
		speaking=a
		game.nearby="parish_talk"
		game.world.place_names.parish_talk=game.life.t("Kausapin si ","Talk to ")+PARISH[a.get_meta("parish")][0]
		break

func talk(game):
	if not is_instance_valid(speaking) or not speaking.has_meta("parish"):return
	var row=PARISH[speaking.get_meta("parish")]
	var v=game.expansion.card(row[0],"",638)
	game.text(v,game.life.pair(row,1),20,game.PAPER)
	game.expansion.btn(v,game.life.t("Salamat","Thank you"),game.close_modal,true)
