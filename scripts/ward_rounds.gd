extends RefCounted
## Staggered rounds use walkable floor tiles and replan if a visitor steps in front.
const Walk=preload("res://scripts/human_walk.gd")
const Props=preload("res://scripts/ward_props.gd")
const S=Vector2(6.88,3.84)
const ENTRY=Vector2(344,330)
const GRID=8
var world
var game
var bed
var people=[]
var person
var role=0
var stops=[]
var step=0
var pause=0.
var retry=0.
var path=PackedVector2Array()
var cycle=0
var graph=AStarGrid2D.new()
var shade
var available=false

func setup(b,w):
	bed=b
	world=w
	people=[bed.nurse,Walk.new(Walk.Look.NENA,w.adult_height()),Walk.new((b.room+3)%8,w.adult_height())]
	for i in [1,2]:
		w.add_child(people[i])
		people[i].hide()
	Props.equip_doctor(people[1])
	shade=Polygon2D.new()
	for i in 12:shade.polygon=shade.polygon+PackedVector2Array([Vector2.from_angle(i*TAU/12.)*Vector2(13,4)])
	shade.color=Color("202c3259")
	w.add_child(shade)
	shade.hide()
	graph.region=Rect2i(14,14,58,29)
	graph.cell_size=Vector2.ONE*GRID
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.update()

func blocks(p):
	return available and person.visible and absf(p.y-person.position.y)<13 and absf(p.x-person.position.x)<18

func start():
	var minute=int(game.game_minutes)
	var rounds=(minute>=480 and minute<600) or (minute>=960 and minute<1080)
	var visiting=(minute>=600 and minute<720) or (minute>=840 and minute<1080)
	role=0
	if cycle%2==1:
		if rounds and cycle%4==1:role=1
		elif visiting and not bed.masked:role=2
	# Nursing staff switch shifts at 6, 14 and 22.
	bed.nurse.material.set_shader_parameter("shirt",Color(["99c7cf","e1f3ee","a8c0df"][posmod(int(floor((minute-360)/480.)),3)]))
	available=true
	person=people[role]
	person.position=ENTRY
	person.show()
	person.modulate.a=0.
	steps_for_role()
	step=0
	retry=0.
	path.clear()

func steps_for_role():
	stops=[Vector2(248,216),Vector2(144,208),ENTRY]
	if role==1:stops=[Vector2(192,216),Vector2(144,208),ENTRY]
	if role==2:stops=[Vector2(176,232),ENTRY]

func clear(p):
	if absf(p.x-game.pos.x*S.x)<18 and absf(p.y-game.pos.y*S.y)<13:return false
	if Rect2(278,104,37,107).has_point(p):return false
	for box in world.solids:
		if box.grow(6).has_point(p):return false
	return true

func plan():
	var a=Vector2i((person.position/GRID).round())
	var z=Vector2i((stops[step]/GRID).round())
	for y in range(14,43):
		for x in range(14,72):
			graph.set_point_solid(Vector2i(x,y),not clear(Vector2(x,y)*GRID))
	graph.set_point_solid(a,false)
	if graph.is_point_solid(z):
		# Approach the other side of the bed when the original stop is occupied.
		for delta in [Vector2i(3,0),Vector2i(-3,0),Vector2i(0,2)]:
			if graph.is_in_boundsv(z+delta) and not graph.is_point_solid(z+delta):
				z+=delta
				stops[step]=Vector2(z*GRID)
				break
	if not graph.is_point_solid(z):path=graph.get_point_path(a,z)
	retry=.42

func tick(dt):
	if not available:
		pause-=dt
		if pause<=0. and ENTRY.distance_to(game.pos*S)>32:start()
		return
	shade.show()
	shade.position=person.position
	person.z_index=roundi(person.position.y)
	shade.z_index=person.z_index-1
	person.modulate.a=minf(1.,person.modulate.a+dt*3.)
	if pause>0.:
		pause-=dt
		person.face(Vector2.UP)
		person.rest(dt,role==1)
		if role==1:person.rotation=.04*sin(bed.age*3.)
		if bed.attending and step==1:
			bed.iv_fill=minf(1.,bed.iv_fill+dt*.5)
		return
	person.rotation=0.
	bed.attending=false
	bed.iv_fill=maxf(.08,bed.iv_fill-dt*.023)
	if person.position.distance_to(stops[step])<5:
		path.clear()
		step+=1
		if step==stops.size():
			person.hide()
			shade.hide()
			available=false
			cycle+=1
			pause=4.+bed.room%4
		else:
			pause=[3.8,5.,8.][role]
			bed.attending=role==0
		return
	retry-=dt
	if path.is_empty() and retry<=0.:plan()
	while not path.is_empty() and path[0].distance_to(person.position)<.5:path.remove_at(0)
	if path.is_empty():
		person.rest(dt,false)
		return
	var next=person.position.move_toward(path[0],dt*41.)
	if not clear(next):
		path.clear()
		person.rest(dt,false)
		return
	person.walk(next-person.position)
	person.position=next
