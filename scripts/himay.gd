extends Node2D
## Feet stay at the gameplay anchor. Only the luminous silhouette drifts.
const ATLAS = preload("res://assets/isidro/apparitions.png")
const CAST = preload("res://assets/isidro/study.png")
const VEIL = preload("res://scripts/himay.gdshader")
const CENTER = [47,47,47,47,47,47,48,40,51,39,38,47,37,37,37,37]
const TINT = ["ffd28d","92c7f8","81cee6","feb876","ffa188","ffd796","95f3e5","ec8886","9ceaf9","ffbc81","f6b06b","f9bd78","83ffea","d1afff","9eefff","ffb371"]
const RISE = 1.36
const FALL = 1.78
# The journal stores episode numbers in discovery order. Use this same cast
# for each reveal and its saved entry, even when cases were revisited.
const EAST = [6,1,5,12,3,0,4,2,14,11]

static func sheet(id:int)->Texture2D:
	return ATLAS if id<12 else CAST

static func region(id:int,t:float)->Rect2:
	var frame:=int(t*(10 if id==7 else 7))%16
	if id<12:return Rect2(id%6*100,(frame*2+int(id>=6))*82,100,82)
	return Rect2((id-8)*64,frame*68,64,68)

static func portrait(id:int)->AtlasTexture:
	var image:=AtlasTexture.new()
	image.atlas=sheet(id)
	var frame:=region(id,.6)
	image.region=Rect2(frame.position+Vector2(frame.size.x*.5-32,clampf(CENTER[id]-32,0,frame.size.y-64)),Vector2(64,64))
	image.filter_clip=true
	return image

# Immediate-mode scenes share the world animation without creating a Sprite
# every frame. Keep its native aspect ratio and register to the body centre.
static func draw_figure(canvas:CanvasItem,id:int,t:float,center:Vector2,height:float,color:Color):
	if color.a<=0.:return
	var source:=region(id,t)
	var unit:=height/52.
	var origin:=center-Vector2(source.size.x*.5,CENTER[id])*unit
	canvas.draw_texture_rect_region(sheet(id),Rect2(origin.round(),source.size*unit),source,color)

static var haze:GradientTexture2D
var figure := Sprite2D.new()
var veil := ShaderMaterial.new()
var index := 0
var age := 0.
var strength := 0.
var withdrawing := false
var shade := Color.WHITE
var previous := -1
var last_power := -1.

func _init():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	figure.centered=false
	figure.region_enabled=true
	veil.shader=VEIL
	figure.material=veil
	add_child(figure)
	if not haze:
		haze=GradientTexture2D.new()
		haze.fill=GradientTexture2D.FILL_RADIAL
		haze.fill_from=Vector2(.5,.5)
		haze.fill_to=Vector2(1.,.5)
		haze.gradient=Gradient.new()
		haze.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])

func configure(id:int,height:float):
	index=id
	shade=Color(TINT[id])
	figure.texture=sheet(id)
	var cell:=region(id,0.).size
	veil.set_shader_parameter("cell",cell)
	scale=Vector2.ONE*(height/52.)
	previous=-1
	pose(0.,0.,false)

func pose(t:float,power:float,leaving:bool):
	age=t
	strength=clampf(power,0.,1.)
	var level:=int(t*30.)
	if previous==level and withdrawing==leaving and is_equal_approx(last_power,strength):return
	withdrawing=leaving
	last_power=strength
	previous=level
	figure.region_rect=region(index,t)
	veil.set_shader_parameter("reveal",1. if leaving else strength)
	veil.set_shader_parameter("disperse",1.-strength if leaving else 0.)
	var drift:=Vector2.ZERO if index==10 else Vector2(sin(t*1.24)*1.7,1.5*cos(t*2.1))
	drift.y+=(1.-strength)*(-7. if leaving else 5.)
	figure.position=(drift-Vector2(figure.region_rect.size.x*.5,CENTER[index]+26)).round()
	figure.visible=strength>.001
	figure.modulate.a=.93+.035*sin(t*3)
	queue_redraw()

func glow(point:Vector2,r:float,a:float):
	draw_texture_rect(haze,Rect2(point-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(shade,a))
func _draw():
	if strength<=.001:return
	var origin:=figure.position+Vector2(figure.region_rect.size.x*.5,CENTER[index])
	glow(origin,53 if index==10 else 42,.29*strength)
	var smoke:=sin(strength*PI)
	for j in 41:
		var v:=fposmod(age*.117+j*.618,1.)
		var u:=fposmod(j*.371,1.)
		var p:=origin+Vector2((u-.5)*(29.+v*54.)+sin(j+v*6)*5.,27.-v*63.)
		glow(p,3.+v*9.,sin(v*PI)*(.024*strength+.114*smoke))
		if j<30:draw_rect(Rect2(p.round(),Vector2.ONE),Color(shade,sin(v*PI)*(.36*strength+.5*smoke)))
	if smoke>.01:
		for j in 96:
			var v:=fposmod(age*.81+j*.618,1.)
			var p:=origin+Vector2(sin(j*58.1)*(8.+v*14.)+v*6.,23.-(1.-strength if withdrawing else strength)*46.-v*17.+sin(j)*6.)
			draw_rect(Rect2(p.round(),Vector2.ONE),Color(shade,smoke*(1.-v)*.77))
