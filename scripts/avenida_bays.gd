extends Node2D
## Avenida passenger shelters, drawn on the same pixel grid as the street.
const D=preload("res://scripts/district_data.gd")
const INK:=Color("#242634")
const IRON:=Color("#444552")
const STEEL:=Color("#878986")
const LIGHT:=Color("#e9ddbc")
const GOLD:=Color("#f4b852")
const PAPER:=Color("#fff1bd")
const WOOD:=Color("#835338")
const ROUTES:=["BAYAN","TODA","CENTRAL"]
const PAINT:=[Color("#b54932"),Color("#2a729d"),Color("#248177")]
const GLYPHS:={
	"S":[15,16,16,14,1,1,30],"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[15,16,16,16,16,16,15],
	"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],"L":[16,16,16,16,16,16,31],
	"N":[17,25,25,21,19,19,17],"O":[14,17,17,17,17,17,14],"R":[30,17,17,30,20,18,17],
	"T":[31,4,4,4,4,4,4],"Y":[17,17,10,4,4,4,4],
	"0":[14,17,19,21,25,17,14],"1":[4,12,4,4,4,4,14],"2":[14,17,1,2,4,8,31]
}
var central:=false
var lane:int
var ground:bool

# Four opaque designs shared by the two districts. Keep the transparent
# pavement separate so the curb still blends with each street's surface.
static var shelters:Dictionary={}
const ORIGIN:=Vector2i(71,73)
var canvas:Image

static func build(w) -> void:
	var points:=[D.AVENIDA_JEEPS.jeep_west,D.STOPS.avenida,D.AVENIDA_JEEPS.jeep_east]
	for i in 3:
		var at:Vector2=points[i]
		var half:=54 if i==1 else 69
		# Chamfered loading aprons with a short driveway to the kerb.
		var pad:=PackedVector2Array()
		for d in [Vector2(-half+15,-72),Vector2(half-15,-72),Vector2(half-15,-65),Vector2(half-4,-65),Vector2(half+2,-59),Vector2(half+2,6),Vector2(half-4,12),Vector2(-half+4,12),Vector2(-half-2,6),Vector2(-half-2,-59),Vector2(-half+4,-65),Vector2(-half+15,-65)]:
			pad.append(at+d)
		w.field_polygon(pad,w.CONCRETE,-26,Color("#c4c9cc"))
		for back in [true,false]:
			var layer:=new()
			layer.lane=i
			layer.central=w.kind=="central"
			layer.ground=back
			layer.position=at
			layer.z_index=-17 if back else int(at.y)-30
			layer.name=("Apron" if back else "Sakayan")+str(i)
			w.add_child(layer)
		w.solids.append(Rect2(at+Vector2(-half+5,-61),Vector2(half*2-10,31)))
		if i==1:continue
		var unit:Sprite2D=w.object(w.STREET_PROPS,3,at,Vector2(114,73))
		if i==2:
			# Cool enamel on the Central jeep. Reuse the chrome, glass and wheels.
			var enamel:=ShaderMaterial.new()
			enamel.shader=preload("res://scripts/avenida_enamel.gdshader")
			unit.material=enamel
			unit.flip_h=true
			unit.get_node("RunningGear").align_wheels()
		w.solids.append(Rect2(at-Vector2(49,30),Vector2(98,30)))
		w.add_night_light(at-Vector2(0,43),72,0.91)
		var planter:=at+Vector2(79 if i==0 else -79,-10)
		w.furnishing(w.STREET_PROPS,10,planter,Vector2(42,42),Vector2(15,9))

func bar(x:int,y:int,width:int,height:int,tint:Color) -> void:
	if canvas:
		canvas.fill_rect(Rect2i(Vector2i(x,y)+ORIGIN,Vector2i(width,height)),tint)
	else:
		draw_rect(Rect2(x,y,width,height),tint)

func box(x:int,y:int,width:int,height:int,tint:Color,edge:=INK) -> void:
	bar(x,y,width,height,edge)
	bar(x+1,y+1,width-2,height-2,tint)

func lettering(x:int,y:int,s:String,tint:Color) -> void:
	for ch in s:
		var rows:Array=GLYPHS[ch]
		for v in 7:
			for u in 5:
				if (rows[v] & (16>>u))!=0:bar(x+u,y+v,1,1,tint)
		x+=6

func apron(h:int) -> void:
	var seam:=Color("#44352c5c")
	var sheen:=Color("#ffeab152")
	for i in range(-h+21,h,27):
		bar(i,-60,1,70,seam)
		bar(i+1,-60,1,70,sheen)
	for v in [-52,-30,-9]:
		bar(-h,v,h*2,1,seam)
		bar(-h,v+1,h*2,1,sheen)
	bar(-h+1,-49,h*2-2,24,Color("#231d3040"))
	bar(-h+6,-25,h*2-12,3,Color("#231d3028"))
	for side:int in [-1,1]:
		var x:=side*(h-7)
		bar(x,-26,2,29,Color("#f9eec49e"))
		bar(x-(12 if side>0 else 0),2,14,2,Color("#f9eec49e"))
		for j in 4:
			var curb:=side*(h-1)-2
			var v:=-49+j*13
			box(curb,v,6,14,Color("#998d73"),Color("#594d3f"))
			bar(curb+1,v+1,4,9,Color("#d1be93"))
			bar(curb+1,v+1,4,1,LIGHT)
		box(x-7,6,14,5,IRON)
		for n in 5:bar(x-5+n*2,7,1,3,STEEL)
	for j in range(-h+7,h-10,11):
		bar(j,10,10,2,Color("#716559"))
		bar(j,9,10,1,Color("#cebca1"))
	# Keep the pedestrian approach at the front free of obstacles.
	for i in 2:
		var x:=(-24 if lane==1 else -39)+i*(46 if lane==1 else 76)
		for n in 5:bar(x+n%2,-18+n*5,5,4,Color("#302e2c15"))

func canopy(h:int,paint:Color) -> void:
	# Riveted zinc roof and painted steel fascia.
	var ridge:=paint.lerp(STEEL,0.32)
	for j in 11:
		var width:=h-5+int(j*0.5)
		bar(-width,-71+j,width*2,1,INK)
		bar(1-width,-71+j,width*2-2,1,ridge.lightened(0.09) if j<3 else ridge)
		for rib in range(-h+9,h-6,5):
			var x:=rib+roundi(rib*j*0.006)
			bar(x,-71+j,1,1,paint.darkened(0.33))
			bar(x+1,-71+j,1,1,ridge.lightened(0.29))
	bar(-h+5,-72,h*2-10,1,INK)
	bar(-h+6,-71,h*2-12,1,ridge.lightened(.43))
	box(-h,-61,h*2,6,paint.darkened(.36))
	bar(-h+1,-60,h*2-2,1,paint.lightened(.27))
	bar(-h+2,-56,2*h-4,2,INK)
	for j in range(-h+4,h-3,11):bar(j,-58,1,1,LIGHT)
	# Enamel route plate, not a floating HUD label.
	var title:String="EAST" if central and lane==2 else ROUTES[lane]
	var w:=title.length()*6+(12 if lane==1 else 30)
	var left:=-int(w*0.5)
	box(left-1,-68,w+2,16,WOOD)
	box(left,-67,w,14,Color("#162b31"),GOLD)
	if lane!=1:
		bar(left+1,-66,17,12,paint)
		bar(left+18,-66,1,12,GOLD)
		lettering(left+4,-64,"01" if lane==0 else "02",PAPER)
	lettering(left+(6 if lane==1 else 24),-64,title,PAPER)

func structure(h:int,paint:Color) -> void:
	var inner:=h-9
	box(-inner,-53,inner*2,22,Color("#33353b"))
	for x in range(-inner+2,inner-3,6):
		bar(x,-51,4,18,Color("#5d5143"))
		bar(x,-51,1,18,Color("#8a7258"))
	for v in [-49,-41,-35]:bar(-inner,v,inner*2,2,IRON)
	for side:int in [-1,1]:
		var x:=side*inner
		var seat:=-inner+1 if side==-1 else inner-23
		box(seat,-44,23,12,WOOD)
		for j in 3:
			bar(seat+1,-43+3*j,21,2,Color("#bc8152"))
			bar(seat+1,-43+3*j,21,1,Color("#dfaa67"))
		box(seat-1,-34,25,5,Color("#ae6942"))
		bar(seat,-33,23,1,Color("#e2a369"))
		box(x-3,-56,6,29,IRON)
		bar(x-2,-55,1,25,STEEL)
		bar(x,-54,1,26,Color("#56535b"))
		box(x-5,-34,10,8,Color("#706557"))
		bar(x-4,-33,8,2,Color("#cec19d"))
		for j in 3:
			bar(x-2,-44+j*3,4,2,GOLD)
			bar(x-2,-44+j*3,1,1,INK)
		var lamp:=x-side*7
		bar(lamp-1,-56,2,5,INK)
		box(lamp-3,-53,7,4,IRON)
		bar(lamp-2,-51,5,2,PAPER)
		bar(lamp-1,-49,3,1,GOLD)
	canopy(h,paint)

func _draw() -> void:
	var half:=54 if lane==1 else 69
	if ground:
		apron(half)
		return
	var key:=3 if central and lane==2 else lane
	if not shelters.has(key):
		canvas=Image.create(142,74,false,Image.FORMAT_RGBA8)
		structure(half,PAINT[lane])
		shelters[key]=ImageTexture.create_from_image(canvas)
		canvas=null
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture(shelters[key],-Vector2(ORIGIN))
