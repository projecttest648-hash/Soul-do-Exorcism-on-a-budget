extends Node2D
## Ghost-driven props. Their texels occupy otherwise unused space in the
## furniture layer. The map can still show the whole sheet at rest.
## Entries: motion, cutout in room coordinates, physical pivot.
const OBJECTS={
	"eresa_hall":[
		["vase",Rect2(240,84,43,64),Vector2(262,145)],
		["paper",Rect2(218,151,22,22),Vector2(231,162)],
		["paper",Rect2(243,153,22,21),Vector2(253,163)]],
	"eresa_landing":[
		["frame",Rect2(155,55,55,53),Vector2(182,59)],
		["frame",Rect2(479,53,56,48),Vector2(507,57)]],
	"eresa_suite":[
		["letter",Rect2(226,99,26,18),Vector2(239,108)],
		["paper",Rect2(225,176,23,20),Vector2(236,186)],
		["paper",Rect2(268,176,22,20),Vector2(278,184)]],
	"eresa_nursery":[
		["horse",Rect2(453,81,74,59),Vector2(490,135)],
		["teddy",Rect2(531,86,26,32),Vector2(544,106)]],
	"eresa_library":[
		["book",Rect2(148,89,31,32),Vector2(163,102)],
		["stack",Rect2(116,87,31,23),Vector2(132,100)],
		["stack",Rect2(179,90,31,22),Vector2(194,102)]],
	"eresa_chapel":[
		["book",Rect2(327,92,36,22),Vector2(344,103)],
		["candle",Rect2(282,76,15,34),Vector2(289,83)],
		["candle",Rect2(392,76,15,34),Vector2(399,83)]]
}
var pieces:Array[Sprite2D]=[]
var arrangement:Array
var room:String
var age:=0.
var onset:=0.
var closing:=false
var active:=false
var strength:=0.
var main_point:=Vector2.ZERO
var direction:=1.
var lighting:ShaderMaterial

func setup(key:String,_atlas:Texture2D,shader:ShaderMaterial):
	room=key
	lighting=shader
	arrangement=OBJECTS[key]
	z_index=-3
	for entry in arrangement:
		var cut:Rect2=entry[1]
		var pivot:Vector2=entry[2]
		var piece:=Sprite2D.new()
		piece.texture=load("res://assets/"+("ereza-hall" if key=="eresa_hall" else key.replace("_","-"))+".png")
		piece.region_enabled=true
		piece.region_rect=Rect2(cut.position+Vector2(0,384),cut.size)
		piece.centered=false
		piece.offset=cut.position-pivot
		piece.position=pivot
		piece.material=shader
		add_child(piece)
		pieces.append(piece)

func begin(spirit_pos:Vector2):
	active=true
	closing=false
	age=0.
	strength=0.
	direction=1. if spirit_pos.x>=arrangement[0][2].x else -1.
	main_point=arrangement[0][1].get_center()
	onset=clampf(spirit_pos.distance_to(main_point)/760.,.13,.36)

# Only the apparition drives the clock. Pausing, reading a clue or leaving
# the room cannot leave a timer or tween running in the next scene.
func move_objects(elapsed:float,vanishing:bool,fade:float,sounds):
	if not active:return
	if not vanishing:
		if age<onset and elapsed>=onset:
			match room:
				"eresa_hall","eresa_landing","eresa_nursery":sounds.play("knock",-7.,.71)
				"eresa_chapel":sounds.play("bell145",-12.,.73)
				_:sounds.play("paper",-4.,.81)
		age=elapsed
	elif not closing:
		closing=true
		if age>onset+.28:
			sounds.play("paper" if room in ["eresa_suite","eresa_library"] else "knock",-10.,.88)
	# Freeze the pose at the start of the dissolve, then settle onto the
	# original supports. Do not restart when the ghost's phase resets.
	var release:=1.-fade if vanishing else 1.
	strength=smoothstep(0.,.45,age)*release
	for j in pieces.size():
		var spec:Array=arrangement[j]
		var kind:String=spec[0]
		var home:Vector2=spec[2]
		var p:=pieces[j]
		var t:=maxf(0.,age-onset-.19*j)
		var side:=direction if j==0 else (-1. if j==1 else 1.)
		var amount:=smoothstep(0.,.46,t)*release
		var offset:=Vector2.ZERO
		var tilt:=0.
		match kind:
			"vase":
				var lift:=smoothstep(.35,1.22,t)
				tilt=side*(.23*sin(18.*t)*(1.-lift)+.22*sin(t*3.1)*lift)
				offset=Vector2(side*(14.+7.*sin(t*2.4)),-33.-7.*sin(t*3.2))*lift
			"paper","letter":
				# A loose page spins up from the floor, then turns edge on.
				var flutter:=sin(t*5.+j)
				tilt=side*(.47*flutter+.16*cos(2.7*t))
				offset.x=side*((38. if j==0 else 20.)+11.*sin(t*2.9))
				offset.y=-(26. if j==0 else 44.)+9.*sin(3.3*t+j)
				p.scale.y=1.-amount*.62*absf(flutter)
			"frame":
				# The top nail stays fixed as the frame swings.
				tilt=side*(.46*sin(t*6.1)*exp(-.34*t)+.17*sin(t*2.4))
			"horse":
				# Roll along the curved rocker, keeping its contact on the floor.
				tilt=.33*sin(t*6.7)*(.84+.16*cos(t*2.))
				offset=Vector2(tilt*23.,-tilt*tilt*39.)
			"teddy":
				tilt=.28*cos(t*3.)
				offset=Vector2(14.+8.*cos(t*2.2),-32.+5.*sin(t*3.))
			"book","stack":
				offset.x=side*(9.+5.*sin(t*2.8))
				offset.y=-(38. if j==0 else 26.)+6.*cos(t*3.+j)
				tilt=side*(.23*sin(t*3.2)+.19)
			"candle":
				offset=Vector2(side*(6.+5.*sin(t*2.3)),-21.+6.*cos(t*3.4+j))
		p.position=home+(offset*amount).round()
		p.rotation=tilt*amount
		p.self_modulate=Color(1.-amount,1.,1.)
	main_point=pieces[0].transform*pieces[0].get_rect().get_center()
	if room=="eresa_chapel":
		var l:=pieces[1].position
		var r:=pieces[2].position
		lighting.set_shader_parameter("candles",Vector4(l.x,l.y,r.x,r.y))
	if vanishing and fade>=1.:active=false

# A small wake of cold dust leads the eye from the apparition to the object.
func draw_dust(canvas:Node2D,origin:Vector2):
	if not active:return
	for j in 13:
		var f:=(age-.023*j)/(onset+.24)
		if f<=0. or f>=1.:continue
		var p:=origin.lerp(main_point,f)
		p.y-=(12.+8.*sin(j*3.7))*sin(PI*f)
		canvas.draw_rect(Rect2(p.round(),Vector2(2,1)),Color(.67,.99,.94,.83*sin(f*PI)*strength))
	for j in 9:
		var q:=fposmod(age*.54+j*.381,1.)
		var p:=main_point+Vector2(sin(j*3.54+age)*18.,17.-q*40.)
		canvas.draw_rect(Rect2(p.round(),Vector2(1,2)),Color(.59,.94,.9,.68*sin(PI*q)*strength))
