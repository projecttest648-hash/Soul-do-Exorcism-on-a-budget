extends Sprite2D
## Sixteen hand-keyed pixel poses shared by the apparition and dialogue crop.
## Hair, hem, expression and the trails under her eyes have independent timing.
const INK:=Color("#07111e")
const HAIR:=Color("#0f232e")
const LOCK:=Color("#1a3942")
const EDGE:=Color("#32616a")
const SHADE:=Color("#437979")
const MOSS:=Color("#759d98")
const CLOUD:=Color("#a4cac0")
const BONE:=Color("#cce3cf")
const LIT:=Color("#e7ffdc")
const GLOW:=Color("#9affed")
const TEAR:=Color("#5cccbf")
const HOLLOW:=Color("#25343f")
const LID:=Color("#52646a")
enum Mood { GRIEVING, PEACEFUL, LISTENING }
const GOLD:=Color("#ffcf77")
const CREAM:=Color("#fff2cc")
const WARM:=Color("#e9ad7e")
const SKIN:=Color("#ffdbac")
const CHIN:=Color("#bb745b")
const CHESTNUT:=Color("#492934")
const COPPER:=Color("#975a49")
const SILK:=Color("#c4dbd1")
var mood:=Mood.GRIEVING
static var poses:Dictionary={}
var canvas:Image
var elapsed:=0.0
var frame_id:=-1
var portrait:bool

func _init(closeup:=false) -> void:
 portrait=closeup
 name="Elena"
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 if portrait:
  region_enabled=true
  region_rect=Rect2(7,0,50,50)
  scale=Vector2.ONE*2.16
 else:
  offset.y=-47
 update_pose(0)

func fit_height(height:float) -> void:
 # The painted silhouette occupies 94 rows, excluding the transparent gutters.
 scale=Vector2.ONE*height/94.0

func change(next:Mood) -> void:
 if mood==next: return
 mood=next
 frame_id=-1
 elapsed=0
 update_pose(0)

func _process(delta:float) -> void:
 elapsed+=delta
 update_pose(int(elapsed*6.5)%16)

func update_pose(k:int) -> void:
 if frame_id==k: return
 frame_id=k
 var index:=int(mood)*16+k
 if not poses.has(index):
  canvas=Image.create(64,96,false,Image.FORMAT_RGBA8)
  var sweep:int=[0,1,2,3,3,3,2,1,0,-1,-2,-3,-3,-3,-2,-1][k]
  if mood==Mood.GRIEVING:
   hair(sweep)
   dress(sweep)
   face(k,sweep)
  else:
   restored(k,sweep)
  poses[index]=ImageTexture.create_from_image(canvas)
  canvas=null
 texture=poses[index]

# Scan at native resolution so diagonal edges stay crisp at both sizes.
func fill(col:Color,xy:Array) -> void:
 var low:=96
 var high:=0
 for n in range(1,xy.size(),2):
  low=mini(low,xy[n])
  high=maxi(high,xy[n])
 var cuts:Array[int]=[]
 for y in range(low,high):
  cuts.clear()
  for n in range(0,xy.size(),2):
   var y0:int=xy[n-1]
   var y1:int=xy[n+1]
   if (y0>y)==(y1>y): continue
   var x0:int=xy[n-2]
   var x1:int=xy[n]
   cuts.append(roundi(x0+(x1-x0)*(y+0.5-y0)/(y1-y0)))
  cuts.sort()
  for i in range(1,cuts.size(),2):
   for x in range(cuts[i-1],cuts[i]): canvas.set_pixel(x,y,col)

func stroke(col:Color,xy:Array) -> void:
 for n in range(2,xy.size(),2):
  var p:=Vector2(xy[n-2],xy[n-1])
  var q:=Vector2(xy[n],xy[n+1])
  var steps:=maxi(1,ceili(p.distance_to(q)))
  for i in range(steps+1):
   var dot:=p.lerp(q,float(i)/steps).round()
   canvas.set_pixel(int(dot.x),int(dot.y),col)

func hair(s:int) -> void:
 # The two locks lag behind the rise of her shoulders.
 fill(INK,[12,24,14,15,19,7,26,3,37,2,45,6,50,14,51,32,54,39,57+s,45,54+s,51,54+s,47,48,45,50+s,56,44,50,42,60,21,56,14,62,16,52,7+s,59,12+s,50,6+s,55,9+s,42,13,35])
 fill(HAIR,[14,27,17,13,22,8,29,4,39,4,47,11,49,27,51,39,56+s,46,49,42,48,54,39,45,15,50,9+s,54,12+s,43])
 fill(LOCK,[17,15,22,9,28,6,35,6,23,12,18,25,17,40,11+s,50,14,39])
 fill(LOCK,[43,9,48,17,48,33,52+s,43,46,39,43,23])
 stroke(EDGE,[6+s,47,10+s,39,11,22,15,11,21,5,29,2,38,1,44,4,48,9])
 stroke(LOCK,[9+s,60,14+s,54,16,45,18,38])
 stroke(SHADE,[12,28,14,16,19,8,25,5])
 stroke(EDGE,[47,8,51,16,52,33,57+s,41,59+s,47])
 stroke(INK,[49,20,54,34,58+s,37,60+s,44])
 stroke(EDGE,[9+s,52,12+s,44,16,34])

func dress(s:int) -> void:
 # Long folded skirt with a ragged, translucent train.
 fill(Color("#69dcc678"),[25,52,40,52,45,70,50+s,80,42+s,77,45+s,88,36+s,83,33+s,95,29+s,88,21+s,95,24+s,83,11+s,90,15+s,82,4+s,86,13+s,72,21,65])
 fill(SHADE,[23,55,40,54,43,69,48+s,78,42+s,75,43+s,85,35+s,81,31+s,91,29+s,85,23+s,91,26+s,79,13+s,87,19+s,77,7+s,84,15+s,72,21,67])
 fill(CLOUD,[25,55,39,56,42,71,46+s,76,39+s,72,41+s,82,37+s,78,35+s,72,31+s,88,30,77,24+s,86,27,73,15+s,84,21,74,9+s,82,18+s,71])
 fill(LIT,[26,58,31,60,29,70,17+s,81,23,72,12+s,80,24,67])
 fill(BONE,[33,59,36,59,34,72,31+s,85,31,72,26+s,82,30,68])
 fill(LIT,[38,62,40,72,40+s,79,37,72])
 stroke(GLOW,[6+s,84,15+s,72,20,67])
 stroke(GLOW,[33+s,89,36,80,40+s,83])
 stroke(TEAR,[11+s,90,16+s,87,18+s,83])
 # Sloped sleeves, high waist and one hand held at the collar.
 fill(EDGE,[27,35,36,35,38,39,45,42,49,51,45,54,42,53,39,58,24,59,22,54,16,53,15,46,19,41,26,39])
 fill(MOSS,[25,39,30,43,35,44,39,39,44,42,47,49,42,51,38,47,38,54,25,55,24,47,21,51,17,50,18,44])
 fill(BONE,[25,39,29,43,31,45,39,40,37,47,33,52,26,52,24,45,20,49,16,48,19,42])
 fill(LIT,[20,42,24,40,20,46,17,47])
 fill(CLOUD,[41,41,45,43,48,49,44,49])
 fill(SHADE,[24,54,39,52,39,58,24,59])
 stroke(TEAR,[25,54,38,53])
 fill(HAIR,[29,44,33,44,35,46,32,49,29,47])
 stroke(GLOW,[31,45,32,46,31,47])
 fill(SHADE,[17,51,22,51,25,55,29,48,34,46,33,51,24,62,21,60])
 fill(BONE,[17,52,21,52,24,57,29,49,32,48,31,51,25,59,22,60])
 stroke(LIT,[26,53,28,49,32,46])
 stroke(MOSS,[29,50,33,48])
 fill(SHADE,[43,52,47,52,45+s,64,48+s,69,44+s,67,42+s,70,42+s,63])
 fill(CLOUD,[44,52,46,52,44+s,64,46+s,67,43+s,66])
 stroke(BONE,[43+s,64,43+s,68])
 stroke(GLOW,[18,54,21,60,24,61])

func face(k:int,s:int) -> void:
 fill(SHADE,[27,33,37,34,36,41,32,44,27,40])
 fill(CLOUD,[29,37,36,36,34,41,32,43])
 fill(MOSS,[16,15,31,7,45,14,45,27,41,34,34,39,30,39,21,34,17,28])
 fill(CLOUD,[19,18,30,9,42,15,43,26,40,33,33,38,29,37,22,33,19,27])
 fill(BONE,[21,21,31,11,41,18,42,27,38,33,33,37,29,36,24,33])
 fill(LIT,[31,19,35,26,33,31,30,28])
 stroke(MOSS,[31,26,30,29,32,30])
 # Arched inner eyebrows, worn sockets, downturned lips.
 fill(LID,[19,21,25,17,29,16,29,18,24,19])
 fill(HOLLOW,[19,20,24,17,28,16,28,17,23,19])
 fill(HOLLOW,[34,16,37,17,43,21,36,19,34,18])
 fill(MOSS,[18,24,28,21,30,26,27,30,21,29])
 fill(MOSS,[33,22,37,21,44,24,42,30,37,29,34,27])
 fill(LID,[19,23,27,20,29,23,28,27,25,29,20,27])
 fill(LID,[34,23,36,20,43,23,42,28,39,29,34,26])
 fill(INK,[18,23,22,23,27,20,29,23,28,26,24,27,20,26])
 fill(INK,[34,23,36,20,41,23,44,23,42,26,38,27,34,26])
 stroke(INK,[18,22,21,22,27,20])
 stroke(INK,[36,20,41,22,44,22])
 if k!=11:
  var gaze:=1 if k>=6 and k<12 else 0
  for x in [25,37]:
   canvas.set_pixel(x,24+gaze,GLOW)
   canvas.set_pixel(x-1,24+gaze,LIT)
   if k not in [10,12]: canvas.set_pixel(x,23+gaze,TEAR)
 stroke(LID,[22,26,23,29,23,31])
 stroke(LID,[40,26,39,29,39,33])
 stroke(TEAR,[23,27,24,29,24,31])
 stroke(TEAR,[39,27,38,30,38,32])
 canvas.set_pixel(24,29,LIT)
 canvas.set_pixel(38,31,GLOW)
 var drop:=k%8
 if drop<7:
  canvas.set_pixel(24,30+drop,TEAR)
  canvas.set_pixel(24,31+drop,LIT)
 fill(HOLLOW,[27,35,29,32,33,32,35,34,33,34,31,33,29,34])
 stroke(MOSS,[30,35,32,35])
 # Loose strands cross the cheeks, without hiding the eyes.
 fill(HAIR,[14,22,17,13,25,6,37,5,45,11,48,24,47,35,50+s,49,45,43,42,29,42,19,35,13,32,9,28,14,22,20,20,30,18,40,12+s,49,16,36])
 fill(INK,[15,25,23,10,32,6,26,15,21,20,18,28,17,39,15+s,44,16,34])
 fill(INK,[34,8,41,12,46,21,47,37,43,30,42,18])
 stroke(LOCK,[19,19,24,12,30,8,35,7,41,10,45,16])
 stroke(EDGE,[18,16,23,10,26,9])
 stroke(EDGE,[37,6,42,8,46,14])
 stroke(HAIR,[30,11,28,16,22,21,22,27,20,32,19+s,43,15+s,46])
 stroke(LOCK,[33,11,34,15,39,19,41,25,41,34,44+s,42])
 stroke(HAIR,[31,10,30,16,28,20])
 stroke(INK,[19,32,19,40,17+s,50,13+s,55])
 stroke(LOCK,[45,27,47,40,52+s,46,51+s,54])

# Elena remembers herself as a volunteer. The long hair, pin and white dress
# identify her in both forms, with the ID and sampaguita visible again.
func restored(k:int,s:int) -> void:
 var w:=roundi(s*0.6)
 var listening:=mood==Mood.LISTENING
 fill(Color("#ffde91ac"),[11,22,14,12,20,5,29,1,38,1,47,6,52,16,52,34,55+w,46,51+w,55,13+w,55,9+w,48])
 fill(INK,[12,22,15,12,22,5,30,2,38,2,46,7,51,15,50,32,54+w,46,51+w,53,36,57,16,52,10+w,48])
 fill(CHESTNUT,[13,23,16,12,23,6,31,3,39,4,47,10,49,23,48,35,53+w,46,45,51,16,49,12+w,46])
 stroke(COPPER,[16,15,20,9,28,5,36,4,43,7])
 stroke(COPPER,[14,24,16,34,14+w,44])
 stroke(COPPER,[46,19,46,30,50+w,43])
 # Skirt and hem
 fill(EDGE,[24,53,40,53,45,68,53+w,87,47+w,91,35+w,95,19+w,93,9+w,87,17,74])
 fill(CREAM,[25,56,39,56,45,73,51+w,86,39+w,93,20+w,91,11+w,86,20,72])
 fill(SILK,[24,58,29,57,22+w,86,15+w,84,20,76])
 fill(SILK,[37,57,40,57,43,72,50+w,86,43+w,88])
 fill(Color("#91bdb8"),[30,61,31+w,88,26+w,89])
 fill(Color("#fffbe3"),[34,59,41+w,89,32+w,90])
 stroke(GOLD,[12+w,85,22+w,89,35+w,90,47+w,87,50+w,85])
 stroke(CREAM,[14+w,90,22+w,93,34+w,94,44+w,91,51+w,87])
 # Embroidered sleeves and a teal volunteer lanyard
 fill(EDGE,[25,38,39,38,47,42,51,51,43,55,40,52,40,60,23,60,23,53,19,56,12,51,16,42])
 fill(SILK,[26,38,37,39,47,44,49,50,44,53,40,48,38,57,25,57,24,48,19,54,14,50,18,43])
 fill(CREAM,[18,43,26,39,32,43,38,39,45,42,49,48,42,47,38,53,26,55,22,46,15,50])
 fill(SHADE,[23,55,40,55,40,60,23,60])
 stroke(GOLD,[24,55,39,55])
 fill(CHIN,[27,33,37,34,37,40,32,44,27,40])
 fill(SKIN,[29,37,36,37,36,40,32,43])
 stroke(EDGE,[25,40,31,52,38,40])
 stroke(SHADE,[26,40,32,52,39,40])
 fill(INK,[28,51,35,51,35,60,28,60])
 fill(CREAM,[29,52,34,52,34,59,29,59])
 stroke(SHADE,[30,54,32,54])
 stroke(COPPER,[30,57,32,57])
 fill(CHIN,[16,53,20,54,27,62,32,61,36,64,29,68,24,67])
 fill(SKIN,[16,53,20,53,26,62,32,61,34,64,29,66,25,66])
 fill(CHIN,[43,53,48,52,40,66,35,68,29,65,31,62,37,62])
 fill(SKIN,[44,53,48,52,39,65,35,66,30,64,32,62,37,63])
 # Softer light at the cheeks, natural eyes, then concern at the last clue.
 fill(CHIN,[16,19,24,10,36,7,46,18,45,28,40,35,34,39,29,39,21,34,18,29])
 fill(WARM,[17,20,31,8,44,16,44,27,40,34,34,38,29,38,21,32])
 fill(SKIN,[21,21,33,10,42,18,43,26,40,32,34,37,30,37,23,32])
 fill(CREAM,[31,22,33,26,33,29,30,28])
 stroke(CHIN,[31,28,31,29,32,29])
 stroke(CHESTNUT,[20,20,23,18,27,17 if listening else 18])
 stroke(CHESTNUT,[36,17 if listening else 18,40,18,43,20])
 for x in [25,38]:
  if k==12 or (not listening and k in [0,1,13]):
   stroke(CHESTNUT,[x-3,24,x-2,25,x+1,25,x+3,23])
  else:
   fill(CREAM,[x-3,23,x+3,22,x+3,26,x-3,26])
   fill(CHESTNUT,[x-2,22,x+2,22,x+2,26,x-2,26])
   stroke(INK,[x-4,23,x-2,22,x+2,22,x+3,23])
   canvas.set_pixel(x-1,23,Color.WHITE)
   canvas.set_pixel(x,25,COPPER)
  stroke(Color("#e99979"),[x-2,28,x+1,28])
 if listening:
  stroke(CHESTNUT,[29,33,31,32,34,33])
 else:
  stroke(COPPER,[27,31,29,33,33,33,36,31])
  stroke(CREAM,[30,32,33,32])
 fill(CHESTNUT,[15,23,18,12,28,6,38,5,46,13,47,31,43,27,42,19,38,16,35,10,30,15,21,20,18,31])
 stroke(COPPER,[17,19,21,13,32,8])
 stroke(COPPER,[35,8,39,10,43,16])
 stroke(INK,[34,10,30,15,21,20,19,29,16+w,39])
 stroke(CHESTNUT,[40,14,44,21,43,33,46+w,39])
 # Sampaguita
 fill(SHADE,[44,18,49,11,50,18,47,22,52,26,46,25])
 for petal in [Vector2i(44,14),Vector2i(47,17),Vector2i(46,20),Vector2i(42,20),Vector2i(41,17)]:
  canvas.fill_rect(Rect2i(petal,Vector2i(3,3)),Color("#fffce0"))
 canvas.fill_rect(Rect2i(44,17,3,3),GOLD)
