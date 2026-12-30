extends Node2D
const Rain=preload("res://scripts/rain_pose.gd")
var g
var tag
var tag_y
var gear=0
var spread=0.
var prev_time=-1.
var dry_sheet
var wet_sheet
var dry_tint:Color
var gust=0
var breath=0.0
var panic=false
var spent=false
var eyelids=false
var folding=false
var lid_phase=0.
# Uneven spacing, including the occasional double blink.
static func closure(age:float) -> float:
	var t=fposmod(age,13.9)
	var dist=minf(minf(absf(t-2.25),absf(t-6.83)),minf(absf(t-7.16),absf(t-11.77)))
	return 1.-smoothstep(.035,.112,dist)
# Upper left pixel of each eye pair, relative to the grounded pose.
const LIDS={
	"Raketero":[Vector3i(-4,2,-40),Vector3i(-4,2,-40)],
	"Albularyo":[Vector3i(-4,2,-40),Vector3i(-4,2,-38)],
	"Drayber":[Vector3i(-5,2,-42),Vector3i(-5,2,-38)],
	"Maya":[Vector3i(-3,3,-39),Vector3i(-3,3,-38)],
	"Nico":[Vector3i(-4,3,-40),Vector3i(-4,3,-38)]}
func blink():
	var anchor=LIDS[g.player_role][int(g.quest_step>=g.Step.STORE)]
	var skin=g.ext.skin_color(Color(g.DailyOutfit.COLORS[g.player_role][5]))
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE/scale)
	for x in [anchor.x,anchor.y]:
		var h=4 if g.player_role in ["Drayber","Maya"] else 3
		draw_rect(Rect2(x-1,anchor.z,4,ceili(h*lid_phase)),skin)
		if lid_phase>.72:draw_rect(Rect2(x-1,anchor.z+h-2,4,1),Color("4d2d27"))
	draw_set_transform(Vector2.ZERO)


func setup(game):
	g=game
	name="RainGear"
	g.avatar.add_child(self)
	tag=g.actor.get_node('PlayerTag')
	tag_y=tag.position.y
	scale=Vector2.ONE*g.world.adult_height()*2.0/(g.avatar.scale.x*52)
	tick(0.0)
func tick(age):
	var indoors=g.ext.view.roof if is_instance_valid(g.ext.view) else g.world.is_indoor()
	gear=g.expansion.x.gear if not (indoors or g.city.road.driving) else 0
	var dt=clampf(age-prev_time,0.,.1)
	prev_time=age
	umbrella(dt,age)
	expression(age)
	queue_redraw()

func umbrella(dt,age):
	spread=move_toward(spread,float(gear==1 and not folding),dt*4.6)
	var storm=is_instance_valid(g.ext.view) and g.ext.view.level>=2
	gust=roundi(3.+2.*sin(age*4.)) if storm and not g.vigil.prefs.low else 0
	tag.position.y=tag_y-roundf(26*spread)
	if spread>0. and dry_sheet!=g.avatar.texture:
		if dry_sheet==null:dry_tint=g.avatar.self_modulate
		dry_sheet=g.avatar.texture
		if g.HumanWalk.has_stride(dry_sheet):
			wet_sheet=dry_sheet
		elif g.quest_step<g.Step.STORE:
			var base=g.DailyOutfit.new().build(g.player_role,g.tex(g.sheet_file(g.player_role)),true)
			wet_sheet=g.ext.dress(base)
		else:
			var pixels=dry_sheet.get_image()
			for i in 16:
				var row=floori(i/4.)
				var origin=Vector2i(i%4*64,row*64)
				var start=0 if row<2 else 40
				pixels.fill_rect(Rect2i(origin+Vector2i(start,31),Vector2i(24,14)),Color.TRANSPARENT)
			wet_sheet=ImageTexture.create_from_image(pixels)
		g.avatar.self_modulate.a=0.
	elif spread==0. and dry_sheet!=null:
		g.avatar.self_modulate=dry_tint
		dry_sheet=null
		wet_sheet=null
	queue_redraw()

func expression(age):
	breath=age
	panic=g.life.state.fear>=65 or g.city.cases.hunting or g.expansion.scene.omen>0
	spent=g.life.state.energy<18
	g.avatar.position.x=roundf(1.6*sin(age*37)) if panic else 0.0
	var idle=g.avatar.frame%4==1 and g.gesture.momentum.length_squared()<.002
	lid_phase=closure(age)
	eyelids=idle and g.avatar.frame==1 and lid_phase>0. and not panic
	var rise=.014*sin(age*2.6) if idle and not g.vigil.prefs.low else 0.
	g.avatar.scale.y=g.avatar.scale.x*(1.0+(.028*sin(age*8)-.025 if spent else rise))
	queue_redraw()
func bar(x,y,w,h,col):
	draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(col))
func _draw():
	var frame=g.avatar.frame
	var stride_sheet:bool=g.HumanWalk.has_stride(g.avatar.texture)
	var lift=-abs(Rain.stride(frame))
	if spread>0. and wet_sheet:
		var baseline=g.frame_baseline(frame)
		var wet_frame=frame+g.HumanWalk.RAIN_OFFSET if stride_sheet else frame
		var dims=Vector2(64,64)/scale
		draw_texture_rect_region(wet_sheet,Rect2(Vector2(-32,-baseline)/scale,dims),Rect2(wet_frame%4*64,floori(wet_frame/4.)*64,64,64))
	if eyelids:blink()
	if not stride_sheet and (gear!=2 or spread>0.) and g.facing!=0:
		var dx=[0,9,-10,0][g.facing]
		var width=17 if g.facing==3 else 9
		var left=dx-floori(width*.5)
		bar(left-1,-30+lift,width+2,18,"201d2b")
		var leather=g.ext.bag_color()
		bar(left,-29+lift,width,16,leather)
		bar(left,-28+lift,width,6,leather.lightened(.25))
		bar(left+2,-20+lift,width-4,5,leather.lightened(.12))
		bar(left,-23+lift,width,1,leather.darkened(.42))
		bar(left,-16+lift,width,2,leather.darkened(.23))
		for edge in [left+1,left+width-3]:
			bar(edge,-29+lift,2,14,leather.darkened(.28))
			bar(edge,-27+lift,1,3,leather.lightened(.33))
		bar(dx-2,-25+lift,5,6,"41292d")
		bar(dx-1,-24+lift,3,4,"efc778")
		bar(dx-1,-24+lift,3,1,"fff4bf")
	if spread>0.:
		var shades=g.DailyOutfit.COLORS[g.player_role]
		var tint=Color("455738") if stride_sheet and g.quest_step>=g.Step.STORE else Color(shades[0])
		if g.ext.x.shirt:tint=Color(["ffffff","baddec","da633f","6bc5aa","ffc75d","bb9be5","e287aa","778e47","32829a"][g.ext.x.shirt])
		Rain.held(self,frame,1,tint,false,g.ext.skin_color(Color(shades[5])),spread,gust)
	elif gear==2:
		var edge=Color("#302233")
		for i in 18:
			var width=9+floori(i*.25)
			var y=-30+i+lift
			bar(-width-1,y,width*2+2,1,edge)
			bar(-width,y,width*2,1,"bb5c27")
			bar(-width+2,y,width+4,1,"f4ad34")
			bar(5,y,width-7,1,"d1852d")
			if i in [12,13]:bar(-width,y,width*2,1,"ffe99a")
			if g.facing!=3:bar([0,-7,7,0][g.facing],y,2,1,"784026")
		for j in 6:
			bar(-10+j,-31+j+lift,20-2*j,2,"874520")
			bar(-9+j,-31+j+lift,18-2*j,1,"ffcf47")
		bar(-13,-13+lift,26,2,edge)
	if panic:
		for side in [-1,1]:
			var rise=int(breath*13+side*3)%7
			bar(side*17,-44-rise,2,5,"fff1ba")
			bar(side*19,-47-rise,2,3,"fff1ba")
	if spent:
		for i in 3:
			var u=fposmod(breath*1.3+i*.32,1)
			draw_circle(Vector2((-14-11*u) if g.facing==1 else (14+11*u),-33-9*u),2+u*3,Color(.87,.97,1,.6*(1-u)))
