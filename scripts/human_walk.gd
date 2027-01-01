extends Sprite2D

# Identity rows in galaw.png. Each has 32 steps, four rests and six expressions
# with idle, blink and two speech poses each. Column 60 holds pets, 61 and 62 are side speech.
const ART=preload("res://assets/isidro/galaw.png")
const CAST=[1,0,2,3,5,4,7,6]
# The same nine relatives can be seen at home, on the sidewalk and boarding.
const FAMILY=[18,5,13,7,16,21,11,12,27]
const MOODS=[3,2,1,4,1,3,5,4,2,0,5,1,4,1,3,1,3,2,0,2,4,1,5,0,4,3,1,2,5,2,3,2,4,0,1,5]
const Frames=preload("res://scripts/walk_frames.gd")
const Grip=preload("res://scripts/kumpas.gd")
const Palette=preload("res://scripts/resident_palette.gd")
const SHIRTS=Palette.SHIRTS
const SKIN=Palette.SKIN
const RESIDENTS=preload("res://assets/isidro/people.png")
const FRAME_SECONDS := Frames.FRAME_SECONDS
const SPEED := Frames.SPEED
const HEIGHT := 56.0
enum Look { NENA, DADO, EDDIE, BOY, BEN, LITA, PEDESTRIAN, COMMUTER }


# Older cutscenes and passengers address a single sheet by look and direction.
static var SHEET:Texture2D:
 get:
  if not SHEET:
   var source:=ART.get_image()
   var joined:=Image.create(256,2048,false,Image.FORMAT_RGBA8)
   for row in CAST.size():
    for d in 4:
     for j in 4:
      var col:=32+d if j==1 else d*8+j*2
      joined.blit_rect(source,Rect2i(col*64,CAST[row]*64,64,64),Vector2i(j*64,row*256+d*64))
   SHEET=ImageTexture.create_from_image(joined)
  return SHEET

static var cells:Dictionary={}
static func cell(sheet:Texture2D,rect:Rect2i,slot:=-1)->AtlasTexture:
 var key:=Vector3i(rect.position.x,rect.position.y,slot)
 if not cells.has(key):
  var pic:=AtlasTexture.new()
  pic.atlas=sheet
  pic.region=rect
  # Preserve the existing 4 x 32 frame address used by seats and uniforms.
  if slot>=0:pic.margin=Rect2(slot%4*64,floori(slot/4.)*64,192,1984)
  cells[key]=pic
 return cells[key]

static func tile(id:int,col:int,slot:=-1)->AtlasTexture:
 return cell(ART,Rect2i(col*64,id*64,64,64),slot)

static func resident_cell(id:int,k:int)->AtlasTexture:
 return cell(RESIDENTS,Rect2i(k*96,id*92,96,92),-2)

static func pet_pose(animal:Sprite2D,dog:bool,direction:Vector2,step:int,size:=1.):
 if absf(direction.y)>absf(direction.x):
  var row:=(18 if dog else 0)+(9 if direction.y<0 else 0)+step
  animal.texture=cell(ART,Rect2i(60*64,row*64,52,37))
  animal.offset.y=-17.5
  animal.flip_h=false
  animal.scale=Vector2.ONE*size
 else:
  animal.texture=resident_cell(36 if dog else 37,1+(step%8))
  animal.flip_h=direction.x<0
  animal.offset.y=-39
  animal.scale=Vector2.ONE*(.6 if dog else .48)*size

var identity:=0
var first_frame: int
var travel_time := 0.0
var rhythm := 0.0
var base_y := 1.0
var tilt := 0.0
var responding := false
var blink := false
var speaking=false
var worried=false
var startled:=false
var greeting:=0.

func set_identity(id:int):
 identity=id
 face(Vector2.DOWN)

func display(col:int):
 # The shuttle may temporarily borrow the player sprite with a 4 x 4 sheet.
 if vframes==32:texture=tile(identity,col,frame)

func expression():
 var mood:int=MOODS[identity]
 var state:=0
 if startled:mood=5
 elif worried:mood=4
 elif greeting>.85:mood=1 if mood in [0,3,4] else 2
 if blink:state=1
 elif talking_frame():
  # Short gestures on a phrase, hands down while listening.
  state=3 if (greeting>.6 and greeting<.95) or (speaking and fposmod(rhythm,2.6)<.38) else 2
 display(36+mood*4+state)

func talking_frame()->bool:
 return (speaking or greeting>0.) and not startled and fposmod(rhythm*(4.2+.13*(identity%6)),1.)<.48

func rest(delta:float,talking:bool):
 rhythm+=delta
 if talking and not responding:
  tilt=.42
  greeting=1.65
 greeting=maxf(0.,greeting-delta) if talking else 0.
 responding=talking
 tilt=maxf(0.,tilt-delta)
 scale.y=scale.x*(1.+.012*sin(rhythm*2.9)-.035*sin(tilt*PI/.42))
 blink=fposmod(rhythm,3.3+.26*(identity%7))<.12
 if frame==first_frame+1:expression()
 elif frame-first_frame in [5,9]:
  var row:=1 if frame-first_frame==5 else 2
  display((60 if talking_frame() else 32)+row)

# Keep the original entry points for scenes already open during a live reload.
const TILE := Frames.TILE
const COLUMNS := Frames.COLUMNS
const BANK := Frames.BANK
const RAIN_OFFSET := Frames.RAIN_OFFSET

static func direction_row(direction: Vector2) -> int:
 return Frames.direction_row(direction)

static func pose(row: int, seconds: float, moving: bool) -> int:
 return Frames.pose(row,seconds,moving)

static func rows(sheet:Texture2D) -> int:
 return Frames.rows(sheet)

static func has_stride(sheet:Texture2D) -> bool:
 return Frames.has_stride(sheet)

static func walk_step(seconds:float) -> int:
 return Frames.walk_step(seconds)

static func player_pose(sheet:Texture2D,row:int,seconds:float,moving:bool) -> int:
 return Frames.player_pose(sheet,row,seconds,moving)

func _init(look: int, height: float) -> void:
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 hframes = 4
 vframes = 32
 first_frame = look*16
 base_y=height/HEIGHT
 rhythm=fposmod(get_instance_id()*.317,4.65)
 scale = Vector2.ONE*base_y
 offset.y = -27
 set_identity(CAST[look])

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
 var src=Rect2((frame%4)*64,row*64,64,37)
 var ink=Color("211b26")
 var trouser=Color("554552") if row<16 else Color("3e3a4d")
 for i in 2:
  var knee=Vector2((10+i*3)*sitting*side,-11-i).round()
  var thigh=Vector2((i*4-2)*side,-17+hip*.6)
  var ankle=knee+Vector2(-3*side,9)
  var leg=PackedVector2Array([thigh,knee,ankle])
  joint(R,leg,ink,7)
  joint(R,leg,trouser,5)
  R.draw_rect(Rect2(ankle-Vector2(4,1),Vector2(9,4)),ink)
  R.draw_rect(Rect2(ankle-Vector2(3,0),Vector2(7,2)),Color("81543f"))
 R.draw_texture_rect_region(texture,Rect2(-32,-59+hip,64,37),src)
 var skin=Color(SKIN[identity])
 var shirt=Color(SHIRTS[identity])
 var bite=smoothstep(.08,.38,fposmod(rhythm*.39,.999))*(1.-smoothstep(.54,.9,fposmod(rhythm*.39,.999)))
 var seat=Vector2(0,-29+hip)
 var reach=seat+Vector2(side*8.8,7.5-10.*bite)
 var hand=Grip.arm(R,seat,reach,side,skin,shirt,Vector2(-side*.2,1.))
 # Foreshortened spoon, the bowl remains on the table.
 var tip=hand+Vector2(side*(6.-4.5*bite),-2.)
 R.draw_line(hand,tip,ink,2.)
 R.draw_line(hand,tip,Color("bfd5d5"),1.)
 R.draw_rect(Rect2(tip-Vector2(2,1),Vector2(4,2)),Color("779aa6"))
 if bite<.95:R.draw_rect(Rect2(tip-Vector2(1.5,2),Vector2(3,1.5)),Color("fff1c9"))
 Grip.palm(R,hand,side,skin,"pen")

func walk(displacement: Vector2) -> void:
 if displacement.is_zero_approx():return
 responding=false
 blink=false
 scale.y=scale.x
 travel_time+=displacement.length()/SPEED
 var row:=direction_row(displacement)
 if vframes==32:
  frame=first_frame+pose(row,travel_time,true)
  display(row*8+walk_step(travel_time))
 else:
  frame=player_pose(texture,row,travel_time,true)

func face(direction: Vector2) -> void:
 var row:=direction_row(direction)
 frame=first_frame+pose(row,travel_time,false)
 if row==0:expression()
 else:display(32+row)

static func joint(canvas,pts,ink,w):
 for i in range(1,pts.size()):
  canvas.draw_line(pts[i-1],pts[i],ink,w)
  canvas.draw_circle(pts[i-1],w*.5,ink)
