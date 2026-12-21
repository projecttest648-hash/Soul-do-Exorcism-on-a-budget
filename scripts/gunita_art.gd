extends Control
signal film_ended
const Walk=preload("res://scripts/human_walk.gd")
var g
var mode=""
var index=0
var saved={}
var age=0.
var beat=0.
var backdrop=[]
var face
var finished=false
func setup(game,id):
	g=game
	mode=id
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents=true
	if mode=="portrait":
		size=Vector2(54,54)
		face=g.player_sheet(saved.get("role","Raketero"))
		set_process(false)
	elif mode=="story":
		custom_minimum_size=Vector2(560,132)
		face=g.avatar.texture
		for i in 4:backdrop.append(g.world.atlas(g.world.HOMES,(index*3+i)%8))
	elif mode=="film":custom_minimum_size=Vector2(620,253)
	else:
		size=Vector2(788,253)
		z_index=8
		hide()
func _process(dt):
	if finished:return
	age+=dt
	beat+=dt
	if mode=="train":
		size=get_parent().size
		age=get_parent().age
		visible=age>=2.61 and age<4.21
		if not visible:return
	if mode=="film" and age>=22:
		finished=true
		film_ended.emit()
	if beat>.05:
		beat=0.
		queue_redraw()
func box(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func person(tex,x,y,look,k,tone):
	draw_texture_rect_region(tex,Rect2(roundf(x-32*k),roundf(y-60*k),64*k,64*k),Rect2(64,look*256,64,64),tone)
func _draw():
	var mid=size.x*.5
	if mode=="portrait":
		var a=saved.get("salina",{})
		var ghost=saved.get("life",{}).get("fear",0)>=60 or a.get("act",0)==1
		box(0,0,54,54,"1d3340" if not ghost else "442c41")
		if ghost:person(Walk.SHEET,39,56,5,.9,Color("72f9dfbc"))
		person(face,20 if ghost else 27,74,0,1.22,Color.WHITE)
		if ghost:box(34,21,10,2,"9fffd4")
		if a.get("book",0)==10:box(0,51,54,3,"edc581")
		return
	var story=mode=="story"
	var movie=mode=="film"
	var bottom=132 if story else 245
	box(0,0,size.x,bottom,"102234")
	for i in 10:box(0,i*12,size.x,12,Color("236376",.038*i))
	for j in 29:
		box(fposmod(j*157-age*4,1100),fposmod(j*11,63),2,2,Color("bdeacb8e"))
	for j in 17:
		var x=fposmod(j*84-age*(5 if story else 63),1428)-93
		var y=17+posmod(j*71,52)
		box(x,y,79,113,"1c384a")
		box(x+12,y-9,16,9,"1c384a")
		box(x+15,y-18,2,14,"1c384a")
		for i in 8:box(x+i*8+8,y+6,3,4,"bd9059" if i%4==2 else "405767")
	var speed=16 if story else 151
	for j in 16:
		var x=fposmod(j*75-age*speed,1200)-90
		var y=12+abs(57*sin(j*1.5))
		box(x,y,74,144,"234650" if j%2 else "1a3745")
		box(x,y,74,3,"0d2536")
		box(x+61,y+3,13,115,"0b1a3148")
		for k in 3:
			for m in 3:box(x+10+k*16,y+30+m*16,6,8,"aa825a" if (j+k+3*m)%6==1 else "385262")
		for i in 3:box(x+10+i*16,y+11,6,9,"ffcb76" if (j+i)%3==0 else "47717a")
	for j in 47:
		var p=Vector2(fposmod(j*139-age*speed,960),fposmod(42*j+age*249,143))
		draw_line(p,p+Vector2(-4,10),Color("a3dbed52"),2)
	if story:
		for j in 7:
			draw_texture_rect(backdrop[j%4],Rect2(j*150-59-7*sin(age*.38),17,148,114),false,Color("536678"))
		box(0,114,size.x,18,"0b1c2a")
		box(0,115,size.x,1,"54747d")
		var k=2.+minf(.32,age*.05)
		var dy=sin(age*2)*1.5
		person(face,mid-135,164+dy,0,k,Color("f6dab8"))
		var color=Color("8df8db") if g.expansion.x.act!=2 else Color("ffdea1")
		person(Walk.SHEET,mid+135,165-dy,[0,1,4,5,0,5,5,2,4,5][index],k,Color(color,.82+.15*sin(age*3)))
		for i in 5:
			var x=mid-70+i*32
			for j in 4:draw_circle(Vector2(x+4,84),33-j*7,Color(color,.044))
			box(x-2,115,12,4,"080e19")
			box(x,84,7,32,"ce9865")
			box(x,84,2,32,"ffe2ad")
			box(x+3,79,2,6,"43303b")
			draw_circle(Vector2(x+4,77+sin(age*6+i)),4,color)
		var happy=g.expansion.x.act==2 or g.expansion.finished()
		var center=Vector2(mid-135,164+dy-34*k)
		if fposmod(age,3.7)<.18:
			for side in [-1,1]:box(center.x+side*k*5-4,center.y-5*k,8,3,"2a2330")
		for side in [-1,1]:
			draw_line(center+Vector2(side*1.5,0),center+Vector2(side*5,2 if not happy else -2),Color("713c38"),2)
		return
	for i in 8:
		var dx=fposmod(i*174-age*312,1392)-120
		box(dx,0,9,135,"0f2131")
		box(dx+2,26,4,19,"ffc272")
		for j in 4:draw_circle(Vector2(dx+4,36),26-j*5,Color("ffce7f0d"))
	box(0,0,size.x,19,"557075")
	box(0,19,size.x,5,"0b2235")
	box(0,115,size.x,7,"122335")
	box(0,120,size.x,136,"536969")
	box(0,200,size.x,58,"1c2c37")
	box(0,157,size.x,27,"2c7176")
	box(0,122,size.x,3,"cfccae")
	box(0,189,size.x,10,"192d36")
	box(0,205,size.x,2,"57747b")
	for j in 15:
		var x=j*79+5
		box(x,133,74,42,"182f3f")
		box(x+2,135,70,37,"296673")
		box(x+3,136,68,2,"4b8891")
		box(x+3,145,68,18,"2f737c")
		box(x,172,74,13,"204453")
		box(x+1,173,72,7,"3c8282")
		box(x+1,174,72,2,"679c93")
		box(x,184,74,2,"d0ab70")
	for j in 6:
		var x=j*158+15
		box(x-3,16,21,106,"172e3a")
		for k in 2:
			var start=x+31+38*k
			for i in range(0,75,3):
				box(start+i,114-i,7 if k==0 else 15,3,"a2ecf314")
		box(x,12,14,111,"729293")
		box(x,19,4,101,"b9d0c4")
		var sway=5*sin(age*4+j*.05)
		draw_line(Vector2(x+58,18),Vector2(x+58+sway,43),Color("d0c5a6"),3)
		draw_arc(Vector2(x+58+sway,47),9,0,TAU,6,Color("e7ab55"),4)
		if j!=2 and (not movie or (age<10 or j%2==0) and age<16):
			person(Walk.SHEET,x+49,199+sin(age*7),j,1.67,Color("b4ced0"))
	if not movie:person(g.avatar.texture,mid,215+sin(age*6),0,2.,Color.WHITE)
	elif age>6:person(Walk.SHEET,mid,212+sin(age*3)*5,5,1.97,Color("96fadcb7"))
	box(0,13,size.x,4,"f6da94")
	for j in 6:
		box(j*158+30,5,112,5,"193440")
		box(j*158+33,6,106,2,"bfcdb2")
	for j in 5:box(0,17+j*4,size.x,4,Color("fcdeb4",.09-j*.016))
	box(0,215,size.x,36,"0b1926bf")
	var i=mini(4,int(age/5))
	var tl=["Ako lang ang bumaba sa dulo ng linya.","Pero may tumawag mula sa loob.","‘Anak, naiwan mo ang payong mo.’","Sampung taon nang wala si Nanay.","Wakas   ·   Huling Tren"]
	var en=["Only I got off at the last stop.","Then someone called from the carriage.","‘You forgot your umbrella, love.’","Mum had been gone for ten years.","The End   ·   Last Train"]
	var label=g.life.t(tl[i],en[i]) if movie else "LRT    ·    "+g.life.t("Susunod na istasyon","Next station")+"    /    "+str(get_meta("destination",""))
	draw_string(ThemeDB.fallback_font,Vector2(0,237),label,HORIZONTAL_ALIGNMENT_CENTER,size.x,18,Color("ffda97"))
