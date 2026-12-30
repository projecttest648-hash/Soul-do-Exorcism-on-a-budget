extends Node2D
## Rain poses use the walk sheet's 64-pixel grid, with the feet at (0, 0).
## The shaft, bent arm and canopy are drawn from a single grip point.
const Walk=preload("res://scripts/human_walk.gd")
const Palette=preload("res://scripts/resident_palette.gd")
const EDGE:=Color("#211e2a")
const SHADE:=[Color("#bd5040"),Color("#38748a"),Color("#bc7434"),Color("#377360"),Color("#815985")]
const SUN:=[Color("#f79957"),Color("#7bcbd4"),Color("#f6c251"),Color("#83bd87"),Color("#cd8eaf")]
const CLOTH:=[Color("#e39935"),Color("#2f548e"),Color("#bd6539"),Color("#c1a46b"),Color("#c6ad90"),Color("#3f6977"),Color("#b06546"),Color("#a9c2c5")]
const SKIN:=[Color("#edab66"),Color("#e9af78"),Color("#e1a468"),Color("#e7b384"),Color("#d4a781"),Color("#d99c69"),Color("#cb8654"),Color("#daa07a")]
var wearer:Sprite2D
var torso:Node2D
var palette:=0
var shirt:Color
var dry_color:Color
var gust:=0

static func equip(actor:Sprite2D, wet:bool, tint:int, breeze:=0) -> void:
	var pose=actor.get_node_or_null("Payong")
	if not wet:
		if pose!=null:
			actor.self_modulate=pose.dry_color
			actor.frame_changed.disconnect(pose.refresh)
			actor.texture_changed.disconnect(pose.refresh)
			actor.remove_child(pose)
			pose.queue_free()
		return
	if pose!=null:
		if pose.gust!=breeze:
			pose.gust=breeze
			pose.queue_redraw()
		if pose.palette!=tint or pose.torso.material!=actor.material:
			pose.palette=tint
			pose.refresh()
		return
	pose=new()
	pose.name="Payong"
	pose.gust=breeze
	pose.palette=tint
	pose.wearer=actor
	pose.dry_color=actor.self_modulate
	# Keep the original frame clock and inherited fade; only replace its drawing.
	actor.self_modulate.a=0.0
	pose.torso=Node2D.new()
	pose.torso.show_behind_parent=true
	pose.add_child(pose.torso)
	pose.torso.draw.connect(pose.paint_body)
	actor.add_child(pose)
	actor.frame_changed.connect(pose.refresh)
	actor.texture_changed.connect(pose.refresh)
	pose.refresh()

func refresh() -> void:
	torso.material=wearer.material
	shirt=Color(Palette.SHIRTS[wearer.identity]) if wearer is Walk else CLOTH[int(wearer.frame/16.0)]
	if torso.material is ShaderMaterial:
		shirt=torso.material.get_shader_parameter("shirt")
	torso.queue_redraw()
	queue_redraw()

func paint_body() -> void:
	body(torso,wearer.frame,wearer.texture)

func _draw() -> void:
	var tone:=Color(Palette.SKIN[wearer.identity]) if wearer is Walk else Color.TRANSPARENT
	held(self,wearer.frame,palette,shirt,false,tone,1.,gust)

static func part(c:CanvasItem,skin:Texture2D,cell:Vector2,x:int,y:int,width:int,height:int,dy:int=0) -> void:
	var piece:=Rect2(x,y,width,height)
	c.draw_texture_rect_region(skin,Rect2(piece.position+Vector2(-32,-59+dy),piece.size),Rect2(piece.position+cell,piece.size))

static func stride(frame:int) -> int:
	return [-1,0,1,0][frame%4]

static func body(c:CanvasItem,frame:int,skin:Texture2D=null) -> void:
	if not skin:skin=Walk.SHEET
	var side:=int(frame/4.0)%4
	var cell:=Vector2((frame%4)*64,floorf(frame/4.0)*64)
	var lift:=-absi(stride(frame))
	if side==1 or side==2:
		# A steady upper body replaces the swinging side arm, while the original
		# leg frames keep the same stride and speed as the uncovered walk.
		var hip:=48 if frame<16 else 45
		if skin is AtlasTexture and skin.atlas==Walk.ART:
			part(c,skin.atlas,Vector2((32+side)*64,skin.region.position.y),0,0,64,hip-lift,lift)
		else:part(c,skin,Vector2(64,cell.y),0,0,64,hip-lift,lift)
		part(c,skin,cell,0,hip,64,64-hip)
	else:
		# Leave the free arm moving. Remove only the hand on the carrying side.
		part(c,skin,cell,0,0,64,31)
		part(c,skin,cell,24 if side==0 else 0,31,40,13)
		part(c,skin,cell,0,44,64,20)

static func block(c:CanvasItem,x:int,y:int,w:int,h:int,col:Color) -> void:
	c.draw_rect(Rect2(x,y,w,h),col)

static func stroke(c:CanvasItem,a:Vector2,b:Vector2,tint:Color,width:float) -> void:
	c.draw_line(a,b,tint,width,false)

static func grip(frame:int) -> Vector2:
	var facing:=int(frame/4.0)%4
	var step:=stride(frame)
	# Anatomical right. The far wrist peeks out in front of the left profile.
	return Vector2([-14,-17,17,14][facing]+step,-23-absi(step))

static func held(c:CanvasItem,frame:int,tint:int,shirt_color:Color,shared:=false,complexion:=Color.TRANSPARENT,spread:=1.,gust:=0) -> void:
	var facing:=int(frame/4.0)%4
	var skin:Color=SKIN[int(frame/16.0)] if complexion.a==0 else complexion
	var hand:=grip(frame)
	var d:=signi(int(hand.x))
	var rise:=-absi(stride(frame))
	var profile:=facing in [1,2]
	var w:=int(hand.x)
	var y:=int(hand.y)
	var peak:=Vector2((0 if not shared else -5*d)+gust,-80+rise)
	var joint:=Vector2(w-d+gust,-64+rise)
	# Handle runs through the palm. Keep the metal outside the face.
	stroke(c,hand,joint,EDGE,3)
	stroke(c,hand,joint,Color("d9cdb2"),1)
	stroke(c,joint,peak,EDGE,2)
	if facing==2:
		block(c,-6,-25+rise,8,11,shirt_color.darkened(.25))
		block(c,-5,-15+rise,7,2,EDGE)
	var shoulder:=Vector2(0 if profile else d*7,-28+rise)
	var elbow:=Vector2(d*(4 if profile else 10),-17+rise)
	if facing==1:
		# The near arm is free. Only show the part beyond the silhouette.
		elbow=Vector2(-7,-19+rise)
	else:
		var cuff:=shoulder.lerp(elbow,.55).round()
		stroke(c,shoulder,elbow,EDGE,7)
		stroke(c,shoulder,elbow,skin.darkened(.24),5)
		stroke(c,shoulder,cuff,EDGE,8)
		stroke(c,shoulder,cuff,shirt_color,6)
		block(c,int(cuff.x)-3,int(cuff.y),6,2,shirt_color.darkened(.28))
		block(c,int(shoulder.x)-2,int(shoulder.y)-1,4,2,shirt_color.lightened(.18))
	stroke(c,elbow,hand,EDGE,6)
	stroke(c,elbow,hand,skin.darkened(.24),4)
	stroke(c,elbow+Vector2.UP,hand+Vector2.UP,skin,3)
	block(c,w-1,y-3,3,11,EDGE)
	block(c,w,y-2,1,9,Color("ba6f39"))
	block(c,w-1 if d>0 else w-5,y+6,7,3,EDGE)
	block(c,w if d>0 else w-4,y+7,5,1,Color("dda15a"))
	# Square stepped knuckles, thumb and a one-pixel cuff shadow.
	block(c,w-3,y-2,7,5,EDGE)
	block(c,w-2,y-3,5,7,EDGE)
	block(c,w-2,y-2,5,5,skin.darkened(.28))
	block(c,w-2,y-2,5,3,skin)
	block(c,w-1,y-2,3,1,skin.lightened(.31))
	block(c,w-2 if d>0 else w+1,y,2,2,skin)
	canopy(c,peak,tint,shared,spread)

static func canopy(c:CanvasItem,peak:Vector2,tint:int,shared:bool=false,spread:=1.) -> void:
	var x:=int(peak.x)
	var y:=int(peak.y)
	var shell:Color=SHADE[tint]
	var light:Color=SUN[tint]
	var w:=roundi(lerpf(7.,42. if shared else 33.,spread))
	# Shadow under the scalloped rim and the ribs meeting at the ferrule.
	var span:=maxi(8,roundi(w*.64))
	for j in 3:
		var mid:=x+(j-1)*span
		var half:=roundi(span*.5)
		block(c,mid-half,y+15,span+1,3,EDGE)
		block(c,mid-half+2,y+18,span-3,2,EDGE)
		block(c,mid-half+4,y+18,span-7,1,shell.darkened(.43))
		block(c,mid-1,y+19,3,2,EDGE)
	var radii:=[5,9,13,16,19,21,23,25,26,27,28,29,30,31,32,33,33]
	for j in radii.size():
		var r:=roundi(radii[j]*w/33.0)
		var seam:=roundi((j+2)*w/52.0)
		r=maxi(3,r)
		block(c,x-r,y+j,2*r+1,1,EDGE)
		if j==0:continue
		block(c,x-r+2,y+j,2*r-3,1,shell.lightened(.09) if j<8 else shell)
		block(c,x+seam,y+j,r-seam-1,1,shell.darkened(.22))
		block(c,x-seam,y+j,2*seam,1,light)
		block(c,x-seam-1,y+j,1,1,shell.darkened(.32))
		block(c,x+seam,y+j,1,1,shell.darkened(.42))
		if j>3:
			var rib:=roundi((r+seam)*.62)
			block(c,x-rib,y+j,1,1,shell.darkened(.28))
			block(c,x+rib,y+j,1,1,shell.darkened(.38))
		if w>20 and j in [4,5,6,7,8]:block(c,x-r+5,y+j,5,1,shell.lightened(.33))
	block(c,x-2,y-4,5,6,EDGE)
	block(c,x-1,y-3,2,3,Color("#c4cac7"))
	block(c,x-4,y+4,4,2,light.lightened(.35))
	block(c,x-9,y+12,3,1,light.lightened(.28))
	block(c,x+mini(15,w-4),y+10,2,1,light.lightened(.16))
