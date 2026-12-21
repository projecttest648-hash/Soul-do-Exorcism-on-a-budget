extends Sprite2D

# Each resident has the same four rows of four poses as a playable character.
const SHEET := preload("res://assets/barangay-walk-v19.png")
const FRAME_SECONDS := 0.18
const SPEED := 34.56
const HEIGHT := 56.0
enum Look { NENA, DADO, EDDIE, BOY, BEN, LITA, PEDESTRIAN, COMMUTER }

var first_frame: int
var travel_time := 0.0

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
 scale = Vector2.ONE*height/HEIGHT
 offset.y = -27
 face(Vector2.DOWN)

func walk(displacement: Vector2) -> void:
 if displacement.is_zero_approx(): return
 travel_time += displacement.length()/SPEED
 frame = first_frame+pose(direction_row(displacement),travel_time,true)

func face(direction: Vector2) -> void:
 frame = first_frame+pose(direction_row(direction),travel_time,false)
