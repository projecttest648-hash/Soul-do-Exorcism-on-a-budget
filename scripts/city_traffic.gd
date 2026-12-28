extends Node2D
## Street traffic, drawn at the map's pixel scale. The body faces right locally.
const BUS = 16
const BIKE = 15
const GLOW = "fff0b6"
var spring=preload("res://scripts/rolling_stock.gd").Suspension.new()
var shade_power=1.
var pulse=0.0
var special=0
var trips=0
var kind: int
var flip_h: bool
var variant: int
var lit := false
var braking := false
var angle := 0.0
var rolling := 0.0
var rider_id := 0
var seat_ids: Array[int] = []

func _init(model: int, left: bool, number: int):
	kind = model
	variant = number
	flip_h = left
	scale.x = -1 if left else 1
	name = ("Bus" if kind == BUS else "Motor") + str(number)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	new_trip()

func new_trip():
	if kind==BUS and variant==1:
		special=[0,1,0,2,0,3][trips%6]
		trips+=1
	rider_id = randi_range(0, 7)
	seat_ids.clear()
	for j in 5:
		seat_ids.append(-1 if randf() < .25 else (rider_id + 3*j) % 8)

func roll(distance: float, dt: float, night: bool, brake: bool):
	pulse+=dt
	spring.step(distance,dt,brake)
	angle = fposmod(angle + absf(distance) / (7.0 if kind == BUS else 6.0), TAU)
	rolling = move_toward(rolling, clampf(absf(distance)/maxf(.01, dt*42), 0, 1), dt*5)
	lit = night
	braking = brake
	queue_redraw()

func box(x, y, width, height, tint):
	draw_rect(Rect2(round(x), round(y), width, height), Color(tint))

var sun_offset=0.
func shadow(x, y, width):
	x+=sun_offset
	width+=absf(sun_offset)*.65
	for j in 3:
		box(x+j*3, y-j, width-j*6, 2+j*2, Color(.074,.082,.13,.22*shade_power))

func lamp(x, y, reach):
	if lit:
		for j in 4:
			var tip = Vector2(x+reach, y+10)
			var half = Vector2(0,6+j*3)
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),tip-half,tip+half]),Color(1,.85,.47,.036))
			draw_circle(Vector2(x,y),4+j*2,Color(1,.81,.43,.076))
	box(x-2,y-1,4,2,GLOW if lit else "dcd8bb")
	if lit:box(x-1,y-1,2,1,"ffffff")

const Paint=preload("res://scripts/pasada_art.gd")
func _draw():
	var model:=2 if kind==BUS else (4 if variant%2==1 else 3)
	if special>0:model=5+special
	var width:=120. if model==2 else (90. if special>0 else 43.)
	shadow(-width*.49,0,width*.98)
	draw_set_transform(Vector2(0,spring.displacement))
	Paint.paint(self,model,angle,width)
	lamp(width*.46,-10,42)
	if braking:box(-width*.48,-10,4,3,"ff5341")
	if special>0:
		for j in 2:
			var c:=Color("f05642") if j==0 else Color("5fc7ff")
			if (floori(pulse*5.)+j)%2==0:
				var p:=Vector2(width*.26+j*4.,-width*.45)
				draw_rect(Rect2(p,Vector2(4,2)),c)
				draw_circle(p,9,Color(c,.2))
