extends RefCounted
## Side profiles for the letter scenes. Coordinates are on the walk sheet's 64 px grid.
const Art=preload("res://scripts/case_art.gd")
const Walk=preload("res://scripts/human_walk.gd")
const Frames=preload("res://scripts/walk_frames.gd")
const EDGE=Color("151424")
# Original sleeve and hand footprint, shoulder and waist, cloth sample.
const CUT={
	"Raketero":[Rect2i(29,30,7,15),Vector2i(32,31),40,Vector2i(32,33)],
	"Albularyo":[Rect2i(28,32,7,14),Vector2i(31,32),39,Vector2i(31,32)],
	"Drayber":[Rect2i(27,32,8,15),Vector2i(31,32),41,Vector2i(31,33)],
	"Maya":[Rect2i(29,30,6,14),Vector2i(32,30),39,Vector2i(32,33)],
	"Nico":[Rect2i(27,32,8,14),Vector2i(31,32),41,Vector2i(31,35)],
	"Lita":[Rect2i(28,32,5,15),Vector2i(30,33),41,Vector2i(31,35)]
}
const HEM={"Raketero":"785638","Albularyo":"436459","Drayber":"393750","Maya":"493c40","Nico":"384062","Lita":"454366"}
const PLAYER=Vector2(323,221)
const HOST=Vector2(367,221)
var hero:Dictionary
var host:Dictionary
var walk_frames:Array[Texture2D]
var soles:Array[int]

func _init(game,portrait:Texture2D):
	var role:String=game.player_role
	var sheet:=portrait.get_image()
	var woman:=Walk.SHEET.get_image()
	if sheet.is_compressed():sheet.decompress()
	if woman.is_compressed():woman.decompress()
	var expanded=Frames.has_stride(portrait)
	for j in (9 if expanded else 4):
		var pose=Frames.player_pose(portrait,2,(j+.5)*Frames.FRAME_SECONDS*.5,j<8) if expanded else 8+j
		var frame=sheet.get_region(Rect2i(pose%4*64,(pose >> 2)*64,64,64))
		walk_frames.append(ImageTexture.create_from_image(frame))
		soles.append(sole_y(frame))
	hero=prepare(sheet.get_region(Rect2i(64,128,64,64)),role,game.ext.skin_color(Color("e8aa70")))
	host=prepare(woman.get_region(Rect2i(64,Walk.Look.LITA*256+64,64,64)),"Lita",Color("ecaa73"))

# Ignore transparent padding and very faint edge pixels at the bottom of the sheet.
static func sole_y(cell:Image)->int:
	for y in range(63,0,-1):
		var solid=0
		for x in range(9,54):
			if cell.get_pixel(x,y).a>.6:solid+=1
			if solid>=3:return y+1
	return 59

func prepare(cell:Image,role:String,skin:Color)->Dictionary:
	# Rebuild only the fabric under the moving arm on a private copy.
	var data:Array=CUT[role]
	var area:Rect2i=data[0]
	var cloth:=cell.get_pixelv(data[3])
	if cloth.a<.8 or cloth.v<.23:cloth=Color("497378") if role=="Lita" else Color("496047")
	cloth.a=1.
	var hem=Color(HEM[role])
	if role=="Lita":
		cell.fill_rect(Rect2i(33,42,5,2),hem)
		cell.fill_rect(Rect2i(27,44,11,1),hem.darkened(.1))
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var color=cloth.darkened(.25) if y<data[2] else hem
			if y==data[2]:color=EDGE
			if x==area.position.x:color=color.darkened(.45)
			if x==area.end.x-1:color=color.lightened(.06)
			cell.set_pixel(x,y,color)
	return {"body":ImageTexture.create_from_image(cell),"joint":Vector2(data[1]),"cloth":cloth,
		"skin":skin,"side":-1 if role=="Lita" else 1,"bottom":sole_y(cell)}

func origin(person:Dictionary,feet:Vector2)->Vector2:
	return feet.round()-Vector2(32,person.bottom)

func shoulder(person:Dictionary,feet:Vector2)->Vector2:
	return origin(person,feet)+person.joint

func body(c,person:Dictionary,feet:Vector2,tint:Color,nod:float):
	var at=origin(person,feet)
	c.draw_ellipse_shadow(feet.x,feet.y)
	var dip=roundf(nod*2.)
	c.draw_texture_rect_region(person.body,Rect2(at+Vector2(0,27),Vector2(64,37)),Rect2(0,27,64,37),tint)
	c.draw_texture_rect_region(person.body,Rect2(at+Vector2(roundf(nod)*person.side,dip),Vector2(64,27)),Rect2(0,0,64,27),tint)

# Two linked bones, bent downward between the shoulder and the grip. The
# thumb is drawn after the paper, and the fingers stay behind its edge.
static func elbow(root:Vector2,grip:Vector2,side:int)->Vector2:
	var delta=grip-root
	var bend=sqrt(maxf(0.,81.-delta.length_squared()*.25))
	return (root+delta*.5+Vector2(-delta.y,delta.x).normalized()*side*bend).round()

func stroke(c,a:Vector2,b:Vector2,r:int,color:Color):
	var steps=maxi(1,ceili(a.distance_to(b)))
	var last=Vector2.INF
	for j in steps+1:
		var at=a.lerp(b,float(j)/steps).round()
		if at==last:continue
		last=at
		c.draw_rect(Rect2(at.x-r,at.y-r+1,r*2+1,r*2-1),color)
		c.draw_rect(Rect2(at.x-r+1,at.y-r,r*2-1,r*2+1),color)

func arm(c,person:Dictionary,feet:Vector2,grip:Vector2,tint:Color):
	var root=shoulder(person,feet)
	var joint=elbow(root,grip,person.side)
	var cuff=root.lerp(joint,.78).round()
	var fabric:Color=person.cloth*tint
	var skin:Color=person.skin*tint
	stroke(c,root,root.lerp(cuff,.66),4,EDGE)
	stroke(c,cuff,joint,3,EDGE)
	stroke(c,joint,grip,3,EDGE)
	stroke(c,cuff,joint,2,skin.darkened(.28))
	stroke(c,joint,grip,2,skin.darkened(.26))
	stroke(c,joint+Vector2.UP,grip+Vector2.UP,1,skin)
	stroke(c,root,cuff,3,fabric.darkened(.33))
	stroke(c,root+Vector2.UP,root.lerp(cuff,.72)+Vector2.UP,2,fabric)
	stroke(c,root+Vector2(-1,-2),root+Vector2(1,-2),1,fabric.lightened(.14))
	stroke(c,grip,grip,2,skin)
	c.draw_rect(Rect2(grip.x-1,grip.y+1,3,1),skin.darkened(.23))

func thumb(c,person:Dictionary,grip:Vector2,tint:Color):
	var a=grip+Vector2(person.side,-2)
	stroke(c,a,a+Vector2(person.side,0),1,EDGE)
	c.draw_rect(Rect2(a.x-1,a.y,3,2),person.skin*tint)
	c.draw_rect(Rect2(a,Vector2(1,1)),person.skin.lightened(.2)*tint)

func letter(c,p:Vector2):
	Art.draw_letter(c,p+Vector2(0,.5),Art.PROP_SCALE,true)

func reading(c,feet:Vector2,tint:Color,lift:float):
	var grip=shoulder(hero,feet)+Vector2(12,roundf(8.-lift*8.))
	body(c,hero,feet,tint,lift)
	arm(c,hero,feet,grip,tint)
	letter(c,grip+Vector2(6,-1))
	thumb(c,hero,grip,tint)

func pose(t:float)->Dictionary:
	var offer=smoothstep(4.5,6.9,t)
	var take=smoothstep(7.55,8.95,t)
	var middle=(shoulder(hero,PLAYER)+shoulder(host,HOST))*.5
	var start=shoulder(host,HOST)+Vector2(-16,9)
	var finish=shoulder(hero,PLAYER)+Vector2(17,1)
	var paper=start.lerp(middle+Vector2(0,3),offer).lerp(finish,take).round()
	var reach=smoothstep(5.95,7.05,t)
	var retract=smoothstep(7.55,8.65,t)
	var a=shoulder(hero,PLAYER)+Vector2(1,14)
	var b=shoulder(host,HOST)+Vector2(-2,13)
	var left=a.lerp(paper+Vector2(-6,1),reach).round()
	var right=(paper+Vector2(6,1)).lerp(b,retract).round()
	return {"paper":paper,"left":left,"right":right,"take":reach,"release":retract}

func exchange(c,t:float):
	var p=pose(t)
	var light=Color("eee0d5")
	var still=t>=5.9
	if still:
		body(c,hero,PLAYER,light,smoothstep(7.6,8.8,t))
		arm(c,hero,PLAYER,p.left,light)
	else:
		var u=clampf((t-.4)/5.5,0.,1.)
		# Ease only the last stride, so the feet do not walk in place.
		var walk=1.-pow(1.-u,2)/.2604 if u>.86 else u/.93
		var x=roundf(131.+(PLAYER.x-131.)*walk)
		var walking=u>0. and u<.94
		var frame=Frames.pose(2,t,walking)%4
		if walk_frames.size()==9:frame=Frames.walk_step(t) if walking else 8
		c.draw_ellipse_shadow(x,PLAYER.y)
		c.draw_texture(walk_frames[frame],Vector2(x-32,PLAYER.y-soles[frame]),light)
	body(c,host,HOST,light,sin(PI*smoothstep(6.,8.,t)))
	arm(c,host,HOST,p.right,light)
	letter(c,p.paper)
	if still and p.take>=.9:thumb(c,hero,p.left,light)
	if p.release<.1:thumb(c,host,p.right,light)
