extends Sprite2D

# Each resident has the same four rows of four poses as a playable character.
const CAST=[4,25,9,5,1,15,7,2]
const STUDY_ID=[0,1,2,-1,-1,3,-1,-1]
# Passengers, seats and narrative inserts share the same faces as walkers.
static var SHEET:Texture2D:
 get:
  if not SHEET:
   var joined:=Image.create(256,2048,false,Image.FORMAT_RGBA8)
   for row in CAST.size():
    joined.blit_rect(poses(CAST[row],STUDY_ID[row]),Rect2i(0,0,256,256),Vector2i(0,row*256))
   SHEET=ImageTexture.create_from_image(joined)
  return SHEET
const FRAME_SECONDS := 0.18
const SPEED := 34.56
const HEIGHT := 56.0
enum Look { NENA, DADO, EDDIE, BOY, BEN, LITA, PEDESTRIAN, COMMUTER }

# Rows stay compatible with the four direction / four pose controller.
# Rebuild only the selected resident's 16 cells, then share that atlas.
const RESIDENTS=preload("res://assets/isidro/people.png")
const STUDY=preload("res://assets/isidro/study.png")
const PROFILES=[15,1,2,3,4,5,6,7,0,9,10,11,12,13,14,17,16,20,18,19,22,21,26,23]
static var looks:Dictionary={}
static var locals:Image
static var portraits:Image
var new_face:=-1
static func resident_cell(id:int,k:int)->AtlasTexture:
 var pic=AtlasTexture.new()
 pic.atlas=RESIDENTS
 pic.region=Rect2(k*96,id*92,96,92)
 return pic

# Keep the head outline, hat, sleeves and shoes of this particular resident.
static func rear(front:Image)->Image:
 var back:=front.duplicate() as Image
 var hair:=Color("312734")
 var top:=front.get_used_rect().position.y
 var crown:=front.get_pixel(32,top+5)
 if crown.a>.9 and crown.v<.6:hair=crown
 for y in range(top+10,30):
  var radius:=11 if y<26 else 10-(y-26)
  for x in range(32-radius,32+radius):
   if front.get_pixel(x,y).a<.5:continue
   var dark:=y>26 or x==32-radius or x==31+radius
   back.set_pixel(x,y,hair.darkened(.34 if dark else (.13 if (x+int(y*.3))%7<2 else 0.)))
 var shirt:=front.get_pixel(35,37)
 if shirt.a>.9:
  for y in range(33,44):
   for x in range(26,38):
    if front.get_pixel(x,y).a>.9:back.set_pixel(x,y,shirt.darkened(.22 if y>41 else .06))
 return back

static func poses(id:int,portrait_id:int)->Image:
 if not locals:
  locals=RESIDENTS.get_image()
  portraits=STUDY.get_image()
 var atlas:=Image.create(256,256,false,Image.FORMAT_RGBA8)
 for j in 4:
  var front:=locals.get_region(Rect2i(16,id*92+26,64,64))
  if portrait_id>=0:front=portraits.get_region(Rect2i(portrait_id*64,4+68*j,64,64))
  var gait:=int(j==0 or j==2)
  var right:=locals.get_region(Rect2i(16+96*(1+2*j),id*92+26,64,64))
  atlas.blit_rect(right,Rect2i(0,0,64,64),Vector2i(j*64,128))
  right.flip_x()
  atlas.blit_rect(right,Rect2i(0,0,64,64),Vector2i(j*64,64))
  var back:=rear(front)
  for offset in [0,192]:
   var pose:Image=front if offset==0 else back
   atlas.blit_rect(pose,Rect2i(0,0,64,47),Vector2i(j*64,offset-gait))
   for side in 2:
    var step:=2 if gait and j==side*2 else 0
    atlas.blit_rect(pose,Rect2i(side*32,47,32,17),Vector2i(j*64+side*32,offset+47-step))
 return atlas

func style_for(profile:int,portrait_id:=-1):
 var id:=posmod(profile,30)
 var row:=floori(first_frame/16.)
 var key:=Vector3i(id,row,portrait_id)
 new_face=portrait_id
 if not looks.has(key):
  var atlas:=poses(id,portrait_id)
  var sheet:=AtlasTexture.new()
  sheet.atlas=ImageTexture.create_from_image(atlas)
  sheet.region=Rect2(0,0,256,256)
  sheet.margin=Rect2(0,row*256,0,1792)
  looks[key]=sheet
 texture=looks[key]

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
 if not blink or new_face>=0:return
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
 style_for(CAST[look],STUDY_ID[look])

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
