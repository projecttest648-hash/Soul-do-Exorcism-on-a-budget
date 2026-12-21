extends Node2D
## Rain poses use the walk sheet's 64-pixel grid, with the feet at (0, 0).
## The shaft, bent arm and canopy are drawn from a single grip point.
const SHEET:=preload("res://assets/barangay-walk-v19.png")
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

static func equip(actor:Sprite2D, wet:bool, tint:int) -> void:
	var pose=actor.get_node_or_null("Payong")
	if not wet:
		if pose!=null:
			actor.self_modulate=pose.dry_color
			actor.frame_changed.disconnect(pose.refresh)
			actor.remove_child(pose)
			pose.queue_free()
		return
	if pose!=null:
		if pose.palette!=tint or pose.torso.material!=actor.material:
			pose.palette=tint
			pose.refresh()
		return
	pose=new()
	pose.name="Payong"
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
	pose.refresh()

func refresh() -> void:
	torso.material=wearer.material
	shirt=CLOTH[int(wearer.frame/16.0)]
	if torso.material is ShaderMaterial:
		shirt=torso.material.get_shader_parameter("shirt")
	torso.queue_redraw()
	queue_redraw()

func paint_body() -> void:
	body(torso,wearer.frame)

func _draw() -> void:
	held(self,wearer.frame,palette,shirt)

static func part(c:CanvasItem,cell:Vector2,x:int,y:int,width:int,height:int,dy:int=0) -> void:
	var piece:=Rect2(x,y,width,height)
	c.draw_texture_rect_region(SHEET,Rect2(piece.position+Vector2(-32,-59+dy),piece.size),Rect2(piece.position+cell,piece.size))

static func stride(frame:int) -> int:
	return [-1,0,1,0][frame%4]

static func body(c:CanvasItem,frame:int) -> void:
	var side:=int(frame/4.0)%4
	var cell:=Vector2((frame%4)*64,floorf(frame/4.0)*64)
	var lift:=-absi(stride(frame))
	if side==1 or side==2:
		# A steady upper body replaces the swinging side arm, while the original
		# leg frames keep the same stride and speed as the uncovered walk.
		var hip:=48 if frame<16 else 45
		part(c,Vector2(64,cell.y),0,0,64,hip-lift,lift)
		part(c,cell,0,hip,64,64-hip)
	else:
		# Leave the free arm moving. Remove only the hand on the carrying side.
		part(c,cell,0,0,64,31)
		part(c,cell,0 if side==0 else 24,31,40,13)
		part(c,cell,0,44,64,20)

static func block(c:CanvasItem,x:int,y:int,w:int,h:int,col:Color) -> void:
	c.draw_rect(Rect2(x,y,w,h),col)

static func stroke(c:CanvasItem,a:Vector2,b:Vector2,tint:Color,width:float) -> void:
	c.draw_line(a,b,tint,width,false)

static func grip(frame:int) -> Vector2:
	var side:=int(frame/4.0)%4
	var step:=stride(frame)
	var sign_x:=-1 if side==1 or side==3 else 1
	var reach:=16 if side in [1,2] else 13
	return Vector2(sign_x*(reach+step),-24-absi(step))

static func held(c:CanvasItem,frame:int,tint:int,shirt_color:Color,shared:=false) -> void:
	var facing:=int(frame/4.0)%4
	var model:=int(frame/16.0)
	var skin:Color=SKIN[model]
	var hand:=grip(frame)
	var d:=signi(int(hand.x))
	var step:=stride(frame)
	var up:=-absi(step)
	var profile:=facing in [1,2]
	var shoulder:=Vector2(-d if profile else d*8,-30+up)
	var elbow:=Vector2(2*d if profile else 10*d,-19+up)
	# The shaft leans inward from the fist, never from a fixed screen offset.
	var peak:=Vector2(d*((-4 if shared else 8)+step),-74+up)
	var joint:=Vector2(hand.x-3*d,-58+up)
	var metal:=Color("#e7dec3")
	var sleeve:=shirt_color
	if profile:
		# Cover the old lowered wrist with the side seam of the shirt.
		var seam_x:=-6 if d>0 else 0
		block(c,seam_x,-24+up,6,10,sleeve.darkened(.30))
		block(c,seam_x,-16+up,6,2,sleeve.darkened(.48))
		block(c,seam_x,-14+up,6,2,EDGE)
		block(c,-7 if d>0 else 5,-23+up,2,10,EDGE)
	# Sleeve, elbow, wrist. The front grip sits in front of the metal shaft.
	stroke(c,shoulder,elbow,EDGE,9)
	stroke(c,elbow,hand,EDGE,8)
	c.draw_circle(elbow,4.6,EDGE)
	stroke(c,shoulder,elbow,skin.darkened(.26),6)
	stroke(c,elbow,hand,skin,6)
	c.draw_circle(elbow,3.0,skin.darkened(.16))
	stroke(c,elbow+Vector2(0,-2),hand+Vector2(0,-2),skin.lightened(.24),1.5)
	var cuff:=shoulder.lerp(elbow,.58)
	c.draw_circle(shoulder,5.2,EDGE)
	stroke(c,shoulder,cuff,EDGE,10)
	c.draw_circle(shoulder,3.9,sleeve)
	stroke(c,shoulder,cuff,sleeve,7)
	block(c,int(shoulder.x)-2,int(shoulder.y)-3,4,2,sleeve.lightened(.19))
	stroke(c,shoulder+Vector2(-d*3,0),cuff+Vector2(-d*3,0),sleeve.darkened(.28),2)
	stroke(c,cuff+Vector2(-3,0),cuff+Vector2(3,0),sleeve.lightened(.22),2)
	stroke(c,hand,joint,EDGE,4)
	stroke(c,hand,joint,metal,1.8)
	var x:=int(hand.x)
	var y:=int(hand.y)
	# Curved wooden handle, with knuckles wrapping over the grip.
	block(c,x-2,y-4,4,12,EDGE)
	block(c,x-1,y-3,2,10,Color("#ae6336"))
	block(c,x-1 if d>0 else x-5,y+6,7,4,EDGE)
	block(c,x+3 if d>0 else x-6,y+4,3,4,EDGE)
	block(c,x if d>0 else x-4,y+7,5,1,Color("#e69547"))
	c.draw_circle(hand,4.9,EDGE)
	c.draw_circle(hand,3.55,skin.darkened(.28))
	c.draw_circle(hand+Vector2(0,-1),2.9,skin)
	block(c,x-2,y-3,4,1,skin.lightened(.44))
	block(c,x-2 if d>0 else x,y,3,1,skin.darkened(.26))
	block(c,x-3 if d>0 else x+1,y-2,3,2,skin.lightened(.23))
	canopy(c,peak,tint,shared)

static func canopy(c:CanvasItem,peak:Vector2,tint:int,shared:bool=false) -> void:
	var x:=int(peak.x)
	var y:=int(peak.y)
	var shell:Color=SHADE[tint]
	var light:Color=SUN[tint]
	var w:=42 if shared else 33
	# Shadow under the scalloped rim and the ribs meeting at the ferrule.
	var span:=roundi(w*.64)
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
		if j in [4,5,6,7,8]:block(c,x-r+5,y+j,5,1,shell.lightened(.33))
	block(c,x-2,y-4,5,6,EDGE)
	block(c,x-1,y-3,2,3,Color("#c4cac7"))
	block(c,x-4,y+4,4,2,light.lightened(.35))
	block(c,x-9,y+12,3,1,light.lightened(.28))
	block(c,x+15,y+10,2,1,light.lightened(.16))
