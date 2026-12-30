extends Node2D
## Floor anchors, collision and scale stay in world coordinates.
const Art=preload("res://scripts/gamit_art.gd")
var kind=""
var detail=""
var age:=0.0
var phase:=0
var brush:=Art.new()

static func put(w,what,x,y,width=0,depth=0,style="",factor=1.,layer=-999):
	var p=new()
	p.kind=what
	p.detail=style
	p.scale=Vector2.ONE*factor
	p.position=Vector2(x,y)
	p.z_index=int(y) if layer==-999 else layer
	w.add_child(p)
	if width>0:
		w.solids.append(Rect2(x-width*.5,y-depth,width,depth+1))
		w.contact_shadow(Vector2(x,y-2),Vector2(width*.56,4*factor),.26)
	return p

func _ready():
	set_process(kind in Art.MOVING_PROPS or (kind=="desk" and detail=="game"))

func _process(delta:float):
	age=fmod(age+delta,2.0)
	var next:=floori(age*4.0)
	if phase!=next:
		phase=next
		queue_redraw()

func _draw():
	brush.paint(self,kind,detail,phase,position)
