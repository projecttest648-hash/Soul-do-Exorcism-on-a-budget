extends RefCounted
## The nine vehicles share a ground baseline at row 125.
const FLEET=preload("res://assets/isidro/rides.png")
const WIDTH=[184,120,252,96,96,150,194,194,150]
const HEIGHT=[93,90,110,80,80,75,100,100,75]
static func paint(canvas:CanvasItem,id:int,angle:float,width:float,stretch:=1.):
	var frame_id:=posmod(roundi(8.*angle/TAU),8)
	var src:=Rect2(frame_id*288+144-WIDTH[id]*.5,id*144+125-HEIGHT[id],WIDTH[id],HEIGHT[id]+2)
	var scale_px:=width/src.size.x
	canvas.draw_texture_rect_region(FLEET,Rect2(-width*.5,-(src.size.y-2)*scale_px*stretch,width,src.size.y*scale_px*stretch),src)
