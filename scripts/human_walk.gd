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
 if shut!=blink:
  blink=shut
  queue_redraw()

func _draw() -> void:
 if not blink or frame!=first_frame+1 or has_node("Payong"):return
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
