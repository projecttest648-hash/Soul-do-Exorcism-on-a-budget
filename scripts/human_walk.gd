extends Sprite2D

# Each resident has the same four rows of four poses as a playable character.
const SHEET := preload("res://assets/barangay-walk-v19.png")
const FRAME_SECONDS := 0.18
const SPEED := 34.56
const HEIGHT := 56.0
enum Look { NENA, DADO, EDDIE, BOY, BEN, LITA, PEDESTRIAN, COMMUTER }

var first_frame: int
var travel_time := 0.0
var rhythm := 0.0
var base_y := 1.0
var tilt := 0.0
var responding := false
var blink := false
const EYES := [Vector3i(-5,2,-39), Vector3i(-5,2,-39), Vector3i(-5,2,-39), Vector3i(-5,2,-39),
 Vector3i(-4,2,-43), Vector3i(-4,3,-44), Vector3i(-4,2,-41), Vector3i(-5,2,-44)]
# Keep motion local to the sprite. Routes and the parent's ground contact stay fixed.
func rest(delta: float, talking: bool) -> void:
 rhythm += delta
 if talking and not responding:tilt=.42
 responding=talking
 tilt=maxf(0.,tilt-delta)
 scale.y=scale.x*(1.+.012*sin(rhythm*2.9)-.035*sin(tilt*PI/.42))
 var shut := fposmod(rhythm,4.65)>4.49 and frame==first_frame+1
 if responding or speaking or was_talking:
  was_talking=responding or speaking
  queue_redraw()
 if shut!=blink:
  blink=shut
  queue_redraw()

var speaking=false
var worried=false
var was_talking=false
func _draw() -> void:
 if frame!=first_frame+1 or has_node("Payong"):return
 if first_frame<0 or first_frame>=EYES.size()*16:return
 if speaking or responding:
  var eyes:Vector3i=EYES[floori(first_frame/16.)]
  for side in [-1,1]:
   var brow=Vector2(eyes.x if side<0 else eyes.y+2,eyes.z-2)
   draw_line(brow,brow+Vector2(-side*3,-1 if worried else 1),Color("432b31"),1)
  var mouth=Vector2(0,eyes.z+7)
  draw_rect(Rect2(mouth-Vector2(2,0),Vector2(4,2 if sin(rhythm*18.)>.15 else 1)),Color("693f39"))
 if not blink:return
 var slot := floori(first_frame/16.)
 var at:Vector3i=EYES[slot]
 for x in [at.x,at.y]:
  draw_rect(Rect2(x-1,at.z,5,4),Color("eab586") if slot<4 else Color("cd9d7c"))
  draw_rect(Rect2(x-1,at.z+2,4,1),Color("482e2b"))

static func direction_row(direction: Vector2) -> int:
 if absf(direction.x) > absf(direction.y):
  return 1 if direction.x < 0 else 2
 return 3 if direction.y < 0 else 0

static func pose(row: int, seconds: float, moving: bool) -> int:
 return row*4+(int(seconds/FRAME_SECONDS)%4 if moving else 1)

func _init(look: int, height: float) -> void:
 texture = SHEET
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 hframes = 4
 vframes = 32
 first_frame = look*16
 base_y=height/HEIGHT
 rhythm=fposmod(get_instance_id()*.317,4.65)
 scale = Vector2.ONE*base_y
 offset.y = -27
 face(Vector2.DOWN)

# Keep the resident's own head, shirt and sleeve. Fold the legs at the stool.
var sitting:=0.
var seat_art:Node2D
func sit(delta:float,side:int,down:bool):
 sitting=move_toward(sitting,1. if down else 0.,delta*4.)
 if sitting<=0.:
  self_modulate.a=1.
  if is_instance_valid(seat_art):seat_art.hide()
  return
 if not is_instance_valid(seat_art):
  seat_art=Node2D.new()
  add_child(seat_art)
  seat_art.draw.connect(draw_seated)
 face(Vector2(side,0))
 rhythm+=delta
 self_modulate.a=0.
 seat_art.visible=true
 seat_art.queue_redraw()

func draw_seated():
 var R=seat_art
 var side=1 if frame-first_frame==9 else -1
 var hip=roundf(9*sitting)
 var row=floori(frame/4.)
 var src=Rect2((frame%4)*64,row*64,64,45)
 var ink=Color("211b26")
 var trouser=Color("554552") if row<16 else Color("3e3a4d")
 for i in 2:
  var knee=Vector2((10+i*3)*sitting*side,-11-i).round()
  var thigh=Vector2((i*4-2)*side,-17+hip*.6)
  var ankle=knee+Vector2(-3*side,9)
  var leg=PackedVector2Array([thigh,knee,ankle])
  R.draw_polyline(leg,ink,7)
  R.draw_polyline(leg,trouser,5)
  R.draw_rect(Rect2(ankle-Vector2(4,1),Vector2(9,4)),ink)
  R.draw_rect(Rect2(ankle-Vector2(3,0),Vector2(7,2)),Color("81543f"))
 R.draw_texture_rect_region(texture,Rect2(-32,-59+hip,64,45),src)
 var hand=Vector2(11*side,-13-roundf(8*maxf(0.,sin(3.*rhythm))))
 var elbow=Vector2(-2*side,-11)
 R.draw_line(elbow,hand,ink,6)
 R.draw_line(elbow,hand,Color("d49a70"),4)
 R.draw_rect(Rect2(hand-Vector2(5,5),Vector2(10,5)),ink)
 R.draw_rect(Rect2(hand-Vector2(4,4),Vector2(8,3)),Color("86c3c1"))
 R.draw_rect(Rect2(hand-Vector2(4,5),Vector2(8,2)),Color("fff0c4"))

func walk(displacement: Vector2) -> void:
 if displacement.is_zero_approx(): return
 if responding or blink:
  responding=false
  blink=false
  queue_redraw()
 scale.y=scale.x
 travel_time += displacement.length()/SPEED
 frame = first_frame+pose(direction_row(displacement),travel_time,true)

func face(direction: Vector2) -> void:
 frame = first_frame+pose(direction_row(direction),travel_time,false)
