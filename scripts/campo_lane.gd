extends Node2D
## The courtyard and the passage share the same native 2D scale.
## Keep the old save, quest and minimap coordinates, even on the longer walk.
const Decor=preload("res://scripts/pasilyo_art.gd")
const Niche=preload("res://scripts/nitso.gd")
const Glow=preload("res://scripts/pasilyo.gdshader")
const HEIGHT=712
const NORTH=62.
const SOUTH=348.
const STEP=Vector2(1.,2.)
const OFFSET=Vector2(0,-24)
const ROWS=[205,405,605]
const CENTERS=[178,510]
const LAMP_X=[284,404]
const GATE_X=[298,390]
const AISLE=43.0
const INSCRIPTIONS=[
	"ALONZO","BAUTAN","MALVAR","LACSA","VILLAR","PUNO","REYES","CUEVAS",
	"BASILIO","BONDOC","MORALES","GALANG","YAP","LACSON","AQUINO","RIZAL",
	"BAYAN","MENDOZA","AVILA","QUEZON","EVASCO","CALMA","LAPID","MANALO",
	"BANTUG","CARIAS","ONG","TEJADA","ARCEO","BANAL","AGUILA","MORATO",
	"PADUA","ARAGON","ROQUE","ABUEVA","LIMJAP","DANTES","SEVILLA","DULAY",
	"PANGAN","IGNACIO","TIU","ABELLA","DAYAO","LAUREL","SILANG","RAMIREZ",
	"TANCO","NAVARRO","LUMANOG","PASCUAL","ANDAYA","LAGMAN","TAN","ROSARIO",
	"CASTRO","LEGASPI","GATDULA","ILAGAN","OCAMPO","MABINI","ZAMORA","TOMAS",
	"DE GUIA","AMORES","MINA","MACEDA","RIVAS","SALAZAR","RIVILLA","FLORES",
	"MERCADO","ALCALA","NGO","NAZARIO","VILLA","ORTIZ","ROBLES","MADRID",
	"LAGUNA","SALONGA","DIZON","ROSALES","AUSTRIA","NARVAEZ","MALAYA","SERRANO",
	"MIRANDA","GARCIA","ADARNA","ROMAN","MATEO","MARQUEZ","LEE","DORIA"
]
const GIFTS=[
	{0:0,2:4,5:7,8:5,11:3,14:1},
	{1:2,3:3,6:0,9:7,12:4,15:5},
	{1:1,3:2,4:5,7:7,10:0,13:6,15:3},
	{2:7,4:2,6:1,9:4,12:5,14:7},
	{0:4,3:5,6:2,8:6,11:3,14:7},
	{1:0,4:5,7:6,10:2,12:1,14:3}
]
static var stonework:Array=[]
var lamps=PackedVector4Array()
var camera_y=-1
var lamp_glow:ShaderMaterial

static func floor_pos(point:Vector2)->Vector2:
	return point*STEP+OFFSET

static func map_rect(footprint:Rect2)->Rect2:
	return Rect2((footprint.position-OFFSET)/STEP,footprint.size/STEP)

static func at_gate(x:float)->bool:
	return absf(x-344.)<AISLE

func furnish(w):
	name="CampoLane"
	w.room_bounds=Rect2(94,NORTH-1,500,SOUTH-NORTH+2)
	w.exits.exit=Vector2(344,SOUTH)
	w.exits.cemetery=Vector2(344,NORTH)
	w.place_names.exit="Rosario"
	w.place_names.cemetery="Campo Santo"
	w.field_polygon(w.rect_points(Rect2(0,0,688,HEIGHT)),w.GRASS,-31)
	w.box(Rect2(0,0,688,HEIGHT),Color("12342e37"),-30)
	Decor.add_part(self,"Paths",-9)
	Decor.add_part(self,"North",48)
	Decor.add_part(self,"South",352,Vector2(0,HEIGHT-384))
	Decor.add_part(self,"Hedges",420)
	# Solid end railings leave only the opening between the stone posts.
	for x in [92,387]:
		w.solids.append(map_rect(Rect2(x,656,209,20)))
		w.solids.append(map_rect(Rect2(x,96,209,9)))
	lamp_glow=ShaderMaterial.new()
	lamp_glow.shader=Glow
	for x in GATE_X:
		lamp(w,Vector2(x,106))
		lamp(w,Vector2(x,691))
	for i in ROWS.size():
		var y=ROWS[i]
		for side in 2:
			wall(w,Vector2(CENTERS[side],y),2*i+side)
			lamp(w,Vector2(LAMP_X[side],y-32))
	# A caretaker's folding ladder at the last block, out of the main walk.
	Decor.add_part(self,"Ladder",318,Vector2(132,614))
	w.solids.append(map_rect(Rect2(113,599,38,19)))
	grove(w)
	lamps.resize(w.MAX_LIGHTS)

func wall(w,base:Vector2,slot:int):
	if stonework.size()<=slot:
		var maker=Niche.new()
		maker.inscriptions=INSCRIPTIONS
		var surface=maker.paint(4,4,slot+1,false,GIFTS[slot])
		stonework.append([surface,maker.flames])
	var stone=Sprite2D.new()
	stone.name="Nitso"+str(slot)
	stone.texture=stonework[slot][0]
	stone.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	stone.centered=false
	var size=stone.texture.get_size()
	stone.position=base-Vector2(size.x*.5,size.y)
	stone.z_index=int((base.y-OFFSET.y)/STEP.y)
	add_child(stone)
	w.solids.append(map_rect(Rect2(stone.position,size)))
	w.contact_shadow(base+Vector2(1,2),Vector2(size.x*.53,7),.42)
	var flames=Decor.add_part(self,"Votive",stone.z_index+1)
	for wick in stonework[slot][1]:
		var point=stone.position+wick
		flames.wicks.append(point)
		w.add_night_light(point,32,.82)
		w.add_night_light(point,5,1.1)

func lamp(w,p:Vector2):
	Decor.add_part(self,"Lamp",roundi((p.y-OFFSET.y)/STEP.y),p)
	w.solids.append(map_rect(Rect2(p-Vector2(8,12),Vector2(16,14))))
	w.contact_shadow(p,Vector2(12,4),.35)
	var light=p-Vector2(0,37)
	w.add_night_light(light,80,.74)
	w.add_night_light(light,9,1.2)
	var aura=ColorRect.new()
	aura.size=Vector2(40,40)
	aura.position=light-aura.size*.5
	aura.material=lamp_glow
	aura.mouse_filter=Control.MOUSE_FILTER_IGNORE
	aura.z_index=411
	add_child(aura)

func grove(w):
	for i in 18:
		var top=w.object(w.FLORA,3 if i%5==1 else 0,Vector2(6+i*41,51+(i*13)%25),Vector2(104,121))
		top.z_index=5+i%3
	for side in [-1,1]:
		for i in 21:
			var at=Vector2(344+side*(282+(i*23)%53),100+i*34)
			var tree=w.object(w.FLORA,3 if i%6==1 else 0,at,Vector2(88,110))
			tree.flip_h=side<0
			tree.z_index=355+i
			if i%3==1:w.swaying_trees.append(tree)
			w.contact_shadow(at,Vector2(26,11),.3)
		for i in 30:
			var at=Vector2(344+side*(261+(i*11)%19),74+i*22)
			var edge=w.object(w.FLORA,4,at,Vector2(39,38))
			edge.z_index=379
			if i%4==2:
				var flower=w.object(w.FLORA,11,at+Vector2(3,4),Vector2(21,18))
				flower.z_index=380
		for offset in [0,25,46,132,156,180]:
			var at=Vector2(344+side*(244-offset),HEIGHT-7+offset%6)
			w.object(w.FLORA,4,at,Vector2(44,43)).z_index=381

func set_daylight(light:float):
	lamp_glow.set_shader_parameter("darkness",1.-light)

func project_exit(at:Vector2)->Vector2:
	return Vector2(at.x,clampf(floor_pos(at).y-camera_y,64,365))

func follow(actor,at:Vector2,night):
	var w=get_parent()
	var feet=floor_pos(at).round()
	var scroll=clampi(roundi(feet.y-218.),0,HEIGHT-384)
	actor.position=(feet-Vector2(0,scroll))*w.scale
	if scroll==camera_y:return
	camera_y=scroll
	w.position.y=-scroll*w.scale.y
	# The night overlay is a screen-space sibling of the moving map.
	if night:
		var count=0
		for bulb in w.night_lights:
			bulb.y-=scroll
			if bulb.y < -bulb.z or bulb.y>384+bulb.z:continue
			lamps[count]=bulb
			count+=1
		night.set_shader_parameter("lamps",lamps)
		night.set_shader_parameter("lamp_count",count)
