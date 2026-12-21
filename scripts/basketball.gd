extends Node2D
## Radius in local drawing units. Only the leather rotates, keeping light and
## the floor contact independent of the orientation of the seams.
const LEATHER=preload("res://scripts/basketball.gdshader")
var skin:=ColorRect.new()
var leather:=ShaderMaterial.new()
var radius:float
var altitude:=0.0
var landing:=1.0
var court:=false

func _init(r:=7.0,cells:=28.0,on_court:=false) -> void:
 name="Basketball"
 radius=r
 court=on_court
 leather.shader=LEATHER
 leather.set_shader_parameter("cells",cells)
 leather.set_shader_parameter("accent",0.87 if court else 0.32)
 skin.material=leather
 skin.mouse_filter=Control.MOUSE_FILTER_IGNORE
 skin.size=Vector2.ONE*r*2
 skin.pivot_offset=Vector2(r,2*r)
 skin.position=Vector2(-r,-2*r if court else -r)
 add_child(skin)
 spin(-0.58)

func spin(angle:float) -> void:
 leather.set_shader_parameter("turn",angle)

func pose(height:float,angle:float,impact:=1.0) -> void:
 altitude=height
 landing=impact
 spin(angle)
 skin.position.y=-radius*2.0-height
 var squash:=maxf(0.0,1.0-5.0*impact)*0.16
 skin.scale=Vector2(1+squash*0.68,1-squash)
 queue_redraw()

func _draw() -> void:
 if not court: return
 var u:=clampf(altitude/41.0,0.0,1.0)
 draw_set_transform(Vector2(1+u*6,0),0,Vector2(1,0.31))
 draw_circle(Vector2.ZERO,radius*(1.35+0.4*u),Color(0.026,0.03,0.06,0.38-0.23*u))
 draw_circle(Vector2.ZERO,radius*(0.94+0.4*u),Color(0.02,0.025,0.04,0.61-0.54*u))
 draw_set_transform(Vector2.ZERO)
 if landing>=1.0: return
 var ink:=Color(0.96,0.78,0.49,0.50*(1-landing))
 draw_set_transform(Vector2.ZERO,0,Vector2(1,0.28))
 draw_arc(Vector2.ZERO,6+15*landing,0,TAU,24,ink,1.0)
 draw_set_transform(Vector2.ZERO)
 for i in 6:
  var p:=Vector2((1 if i%2 else -1)*(6+landing*(6+i*1.3)),(i%3-1)*1.2-(3+i%3*1.4)*sin(PI*landing))
  draw_rect(Rect2(p.round(),Vector2(1,1)),ink)
