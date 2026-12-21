extends Node2D
## Shared chrome for the menu, field kit, status strip and dialogue.
const GOLD=Color("f3cb82")
const MINT=Color("80e2c3")
const INK=Color("0b1724")
const WHITE=Color("f7f0da")
const SLATE=Color("a7bfcd")
const FRAME=Color("42616a")
const GLYPHS={
	"mail":["...........","...........","xxxxxxxxxxx","xx.......xx","x.xx...xx.x","x...xxx...x","x.........x","x.........x","xxxxxxxxxxx","...........","..........."],
	"car":["...........","..xxxxxxx..","..x.....x..",".x.......x.","xxxxxxxxxxx","x.........x","xxx.....xxx","x.........x","xxxxxxxxxxx",".xx.....xx.","..........."],
	"lamp":["....xx.....","...xxxx....","..x....x...","..xxxxxx...","xxxxxxxxxx.",".x..xx..x..",".x.xxxx.x..",".x.xxxx.x..",".x..xx..x..","..xxxxxx...","...xxxx...."],
	"save":["xxxxxxxxxx.","x.xxxxxx.xx","x.x...xx.xx","x.x...xx.xx","x.xxxxxx.xx","x........xx","x.xxxxxxx.x","x.x.....x.x","x.x.....x.x","x.xxxxxxx.x","xxxxxxxxxxx"],
	"book":[".xxx...xxx.","x...x.x...x","x....x....x","x.xx.x.xx.x","x....x....x","x.xx.x.xx.x","x....x....x","x.xx.x.xx.x","x....x....x","xxxxx.xxxxx",".....x....."],
	"home":[".....x.....","....xxx..x.","...xx.xx.x.","..xx...xxx.",".xx.....xx.","xx.......xx",".x.......x.",".x..xxx..x.",".x..x.x..x.",".x..x.x..x.",".xxxx.xxxx."],
	"pause":["...........","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..xx...xx..","..........."],
	"quest":["..xxxxxxx..",".xx.....xx.",".x.x....xx.",".x..xxxxx..",".x......x..",".x.xxxx.x..",".x......x..",".x.xxx..x..","xxxxxxxxx..","xx......x..",".xxxxxxx..."],
	"heart":["...........",".xxx...xxx.","xxxxx.xxxxx","xxxxxxxxxxx","xxxxxxxxxxx",".xxxxxxxxx.","..xxxxxxx..","...xxxxx...","....xxx....",".....x.....","..........."],
	"light":[".....xxxx..","....xxxx...","...xxxx....","..xxxx.....",".xxxxxxxxx.","...xxxxxx..","....xxxx...","...xxxx....","...xxx.....","..xx.......",".x........."],
	"drop":[".....x.....","....xxx....","....xxx....","...xxxxx...","..xxxxxxx..",".xx.xxxxxx.",".xx.xxxxxx.",".xxx.xxxxx.","..xxxxxxx..","...xxxxx...","..........."],
	"food":[".....xx....","...xxxxxx..",".xxxxxxxxx.","xxxxxxxxxxx","xx..xx..xxx","xxxx..xxxxx","xxxxxxxxxxx",".xxxxxxxxx.","..xxxxxxx..","...........","..........."],
	"spirit":["...xxxxx...","..xxxxxxx..",".xxxxxxxxx.",".xx..x..xx.",".xx..x..xx.",".xxxxxxxxx.",".xxxx.xxxx.",".xxxxxxxxx.",".xxx.x.xxx.",".xx.....xx.","..........."],
	"star":[".....x.....",".....x.....","....xxx....","....xxx....","..xxxxxxx..","xxxxxxxxxxx","..xxxxxxx..","....xxx....","....xxx....",".....x.....",".....x....."],
	"case":["...xxxxx...","...x...x...","xxxxxxxxxxx","x.........x","x.........x","xxxx...xxxx","x...xxx...x","x.........x","x.........x","xxxxxxxxxxx","..........."],
	"person":["....xxx....","...xxxxx...","...xxxxx...","...xxxxx...","....xxx....","...........","..xxxxxxx..",".xxxxxxxxx.",".xxxxxxxxx.",".xxxxxxxxx.","..........."],
	"coin":["...xxxxx...","..xxxxxxx..",".xxxxxxxxx.","xxxx...xxxx","xxx.xxxx.xx","xxx.xxxx.xx","xxxx...xxxx",".xxxxxxxxx.","..xxxxxxx..","...xxxxx...","..........."],
	"map":["...x...x...",".xxxx.xx.xx","x..x..xx..x","x..x...x..x","x..x...x..x","x..x...x..x","x..x...x..x","x..x...x..x","x.xx...x.xx","xx..xx.xx..",".....xx...."],
	"time":["...xxxxx...","..x.....x..",".x...x...x.","x....x....x","x....x....x","x....xxx..x","x.........x","x.........x",".x.......x.","..x.....x..","...xxxxx..."],
	"gear":["...xxxxx...","..xx...xx..",".xx..x..xx.","xx..xxx..xx","x..xxxxx..x","x.xxx.xxx.x","x..xxxxx..x","xx..xxx..xx",".xx..x..xx.","..xx...xx..","...xxxxx..."],
	"x":["...........",".xx.....xx.",".xxx...xxx.","..xxx.xxx..","...xxxxx...","....xxx....","...xxxxx...","..xxx.xxx..",".xxx...xxx.",".xx.....xx.","..........."]
}
static var stamps={}
static var weight_font
static func bold():
	if weight_font==null:
		weight_font=FontVariation.new()
		weight_font.base_font=ThemeDB.fallback_font
		weight_font.variation_embolden=.53
	return weight_font
static func stamp(key):
	if stamps.has(key):return stamps[key]
	var img=Image.create(11,11,false,Image.FORMAT_RGBA8)
	var data=GLYPHS[key]
	for y in 11:
		for x in 11:
			if data[y][x]=="x":img.set_pixel(x,y,Color.WHITE)
	stamps[key]=ImageTexture.create_from_image(img)
	return stamps[key]
static func glyph(btn,key,on=false):
	btn.icon=stamp(key)
	btn.expand_icon=true
	btn.add_theme_constant_override("icon_max_width",18)
	btn.add_theme_constant_override("h_separation",11)
	btn.add_theme_color_override("icon_normal_color",INK if on else MINT)
	btn.add_theme_color_override("icon_hover_color",INK if on else GOLD)
	btn.add_theme_color_override("icon_pressed_color",INK if on else MINT)
	btn.add_theme_color_override("icon_focus_color",INK if on else GOLD)
static func skin(fill,line,pad):
	var s=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=line
	s.set_border_width_all(1)
	s.set_corner_radius_all(5)
	s.corner_detail=3
	s.set_content_margin_all(pad)
	return s
static func button_face(on,pad,state):
	var index=["normal","hover","pressed","focus","disabled"].find(state)
	var fills=["1a3340","234853","122a36","00000000","122331"]
	var edges=["365764","78c7b5","538883","95ecd4","293f4b"]
	if on:
		fills=["f0c57d","ffdf9a","d6a255","00000000","162733"]
		edges=["ffdc95","fff1c0","f7d48d","fff3bc","324651"]
	var s=skin(Color(fills[index]),Color(edges[index]),pad)
	if state=="focus":s.set_border_width_all(2)
	elif state!="disabled":
		s.shadow_color=Color("020c177a")
		s.shadow_size=2
		s.shadow_offset=Vector2(0,2)
	return s
static func dress(b,on,pad):
	for state in ["normal","hover","pressed","focus","disabled"]:
		b.add_theme_stylebox_override(state,button_face(on,pad,state))
	b.add_theme_color_override("font_color",INK if on else WHITE)
	b.add_theme_color_override("font_hover_color",INK if on else GOLD)
	b.add_theme_color_override("font_focus_color",INK if on else MINT)
	b.add_theme_color_override("font_pressed_color",INK if on else MINT)
	b.add_theme_color_override("font_disabled_color",Color("8299a8"))
	b.add_theme_stylebox_override("hover_pressed",button_face(on,pad,"pressed"))
	b.add_theme_color_override("font_hover_pressed_color",INK if on else MINT)
	if on:b.add_theme_font_override("font",bold())
static func slate(amt=18):
	var s=skin(Color("0c1d2afa"),Color("406371"),amt)
	s.shadow_size=14
	s.shadow_offset=Vector2(0,6)
	s.shadow_color=Color("02061199")
	s.set_corner_radius_all(8)
	return s
static func veil(dim):
	dim.color=Color.WHITE
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scripts/veil113.gdshader")
	dim.material=mat
	dim.mouse_filter=Control.MOUSE_FILTER_STOP
static func attach(parent,mode,owner_game=null,id=0):
	var a=new()
	a.mode=mode
	a.game=owner_game
	a.number=id
	a.host=parent
	a.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(a)
	if mode not in ["status","corner","tag","highlight"]:parent.move_child(a,0)
	parent.resized.connect(a.queue_redraw)
	a.set_process(mode in ["menu","role","entry","stage"])
	return a
var mode=""
var game
var host
var number=0
var elapsed=0.
var stamp_time=0.
func _process(dt):
	elapsed+=dt
	if elapsed<stamp_time:return
	stamp_time=elapsed+.055
	queue_redraw()
func pixel(x,y,w,h,tone):draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(tone))
func icon(key,x,y,tone,width=16):
	draw_texture_rect(stamp(key),Rect2(roundf(x),roundf(y),width,width),false,Color(tone))
func label(s,x,y,w,px,tone,align=HORIZONTAL_ALIGNMENT_LEFT,fat=false):
	draw_string(bold() if fat else ThemeDB.fallback_font,Vector2(x,y),str(s),align,w,px,tone)
func fade(x,y,w,h,tint,alpha,n=15):
	for k in n:
		var a=roundf(k*h/n)
		var b=roundf((k+1)*h/n)
		pixel(x,y+a,w,b-a,Color(tint,alpha*pow(1.-float(k)/n,2)))
func pin(x,y,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x-5,y),Vector2(x,y-5),Vector2(x+5,y),Vector2(x,y+5)]),c)
	pixel(x-1,y-1,2,2,INK)
func frame(w,h,c,m=8):
	for i in [-1,1]:
		for j in [-1,1]:
			var x=w-m if i==1 else m
			var y=h-m if j==1 else m
			pixel(x-(13 if i==1 else 0),y,14,1,c)
			pixel(x,y-(13 if j==1 else 0),1,14,c)
			pixel(x-i*3,y-j*3,2,2,c)
func panel_face(w,h):
	if w<310 or h<105:return
	fade(4,2,w-8,minf(h*.57,188),Color("4ea89e"),.12)
	pixel(15,1,w-30,1,"85d7b361")
	pixel(23,0,minf(70,w*.22),2,GOLD)
	pixel(w*.5-15,h-3,30,1,"7aa4a253")
	if h>250:
		for y in range(64,int(h)-50,8):
			pixel(5,y,1,3,"6aa1922e")
			pixel(w-6,y,1,3,"6aa1922e")
		frame(w,h,Color("a4dcc04a"),7)
func bar(x,y,w,value,tint):
	pixel(x,y,w,5,"05151f")
	pixel(x,y+5,w,1,"4b657046")
	var k=roundf(clampf(value,0.,1.)*w)
	if k>0:
		pixel(x,y,k,4,tint)
		pixel(x,y,k,1,Color("ffffff40"))
	for j in range(1,4):pixel(roundf(x+w*j*.25),y,1,4,"0a1e2666")
func status(w,_h):
	var life=game.life
	var data=life.state
	var today=life.t("Araw ","Day ")+str(data.day)
	label(today,13,18,87,13,WHITE,0,true)
	label("Lv "+str(life.level())+"   [R]",13,34,85,12,SLATE)
	var gap=(w-96.)/4.
	var amounts=[data.energy,data.fear,game.city.s.hunger,game.city.s.thirst]
	var tints=[MINT,Color("cfadf5"),GOLD,Color("83cafa")]
	for i in 4:
		var x=89+gap*i
		var score=amounts[i]
		var risk=score>=75 if i==1 else score<18
		var c=Color("ff896c") if risk else tints[i]
		icon(["light","spirit","food","drop"][i],x,9,c,15)
		label(str(int(score))+("%" if i>1 else ""),x+22,22,gap-21,14,WHITE)
		bar(x,30,gap-15,score/(float(life.cap()) if i==0 else 100.),c)
func skyline(w,y,cut):
	for i in range(12):
		var a=i*39+6
		var rh=12+(17*i%31)
		if a+34>w-4:continue
		pixel(a,y-rh,34,rh,"091a27")
		pixel(a-1,y-rh,36,2,"203a45")
		if i%3==2:pixel(a+25,y-rh-7,3,7,"091a27")
		for j in 4:
			if (i+j)%3==1:pixel(a+6+j*6,y-rh+6,3,4,Color(GOLD,.29+.08*sin(i+j+elapsed)))
	for side in [-1,1]:
		var x=36 if side==-1 else w-36
		pixel(x,y-72,4,72,"07151e")
		pixel(x-12,y-70,29,3,"07151e")
		for m in [-9,0,9]:pixel(x+m,y-74,3,6,"07151e")
		for j in 34:
			var k=roundf(x-side*float(j)*3.)
			if abs(k-w*.5)<cut:break
			pixel(k,y-69+j*.55+9*sin(j*.097),4,2,"081825")
func menu(w,h):
	fade(4,3,w-8,246,Color("1f8975"),.28,40)
	for i in 36:
		var x=13+posmod(i*97,int(w)-28)
		var y=14+posmod(i*51,134)
		pixel(x,y,2,2,Color(MINT,.35+.3*sin(i+elapsed*1.7)))
	skyline(w,168,100)
	pixel(20,169,w-40,1,"557a744f")
func role(w,h):
	var lit=game.player_role==game.ROLES[number]
	var tone=Color(["57c6ab","c297ea","e49c58","e98588","71ace6"][number])
	var inset=1 if lit else 2
	fade(3,2,w-6,213,tone,.24 if lit else .12,28)
	var center=Vector2(w*.5,111)
	var r=73 if lit else 65
	for j in 5:draw_circle(center,r-9*j,Color(tone,.045))
	draw_arc(center,r,0,TAU,48,Color(tone,.54 if lit else .19),1.6)
	for i in 16:
		var p=center+Vector2.from_angle(i*PI/8)*r
		pixel(p.x-1,p.y-1,3,3,Color(tone,.9 if lit else .45))
	draw_set_transform(Vector2(center.x,186),0,Vector2(1,.21))
	draw_circle(Vector2.ZERO,47,Color("04141eaf"))
	draw_set_transform(Vector2.ZERO)
	for j in 10:
		pixel(26+posmod(j*79,184),185-fposmod(j*34+elapsed*8,158),2,2,Color(tone,.5+.3*sin(j+elapsed)))
	label("0"+str(number+1),16,26,36,14,tone)
	if lit:
		icon("star",w-36,13,GOLD,20)
		draw_rect(Rect2(inset+2,inset+2,w-6,h-6),GOLD,false,2)
		pixel(w*.5-27,h-5,54,4,GOLD)
	else:pixel(w*.5-22,h-3,44,2,tone)
func slots():
	for i in 16:
		var x=6+(i%4)*168
		var y=109+floori(i/4.)*98
		draw_style_box(skin(Color("0b1924"),Color("263e4b"),0),Rect2(x,y,158,91))
		pixel(x+71,y+45,16,1,"25404a")
		pixel(x+79,y+37,1,16,"25404a")
	var bag=game.expansion.iv
	if game.kit.inventory.items.size()<=16:bar(6,534,660,bag.load_weight()/float(bag.capacity()),MINT)

func _draw():
	if not is_instance_valid(host):return
	var w=host.size.x
	var h=host.size.y
	if w<1 or h<1:return
	match mode:
		"panel":panel_face(w,h)
		"menu":menu(w,h)
		"role":role(w,h)
		"entry":
			var glow=.4+.3*sin(elapsed*2.)
			for x in [24,w-44]:icon("star",x,h*.5-9,Color(GOLD,glow),19)
		"status":status(w,h)
		"hours":
			pixel(0,0,w,h,"071825")
			var sun=clampf(game.time_button.daylight,.0,1.)
			for i in 14:
				var shade=Color("142840").lerp(Color("367d8b"),sun).lerp(Color("eaa766"),float(i)/20.)
				pixel(1,1+i*5,w-2,5,shade)
			var x=w*.77
			for k in 5:draw_circle(Vector2(x,27),35-k*5,Color(GOLD,.055))
			draw_circle(Vector2(x,27),14,Color("ffe6b4"))
			if game.time_button.is_night:draw_circle(Vector2(x+6,22),12,Color("21354a"))
			for i in 16:
				var bx=w-17*i-18
				if bx<w*.58:break
				var bh=15+posmod(i*29,23)
				pixel(bx,72-bh,17,bh,"122633")
				for j in 3:
					if (i+j)%2==0:pixel(bx+3+4*j,78-bh,2,4,GOLD)
			for i in 16:pixel(0+i*w*.035,0,w*.042+1,72,Color("071321",1.-.015*i))
			label(game.time_button.text,18,45,w*.51,23,WHITE,0,true)
			for i in 24:
				var dx=i*w/24.
				pixel(dx,72,w/24.-2,5,"749fc7" if i<6 or i>=18 else "f5c879")
			pin(clampf(w*game.game_minutes/1440.,4.,w-4),74,WHITE)
		"network":
			for i in 4:pixel(w-67+5*i,19-i*3,3,5+i*3,MINT)
			draw_rect(Rect2(w-38,11,27,13),MINT,false,1)
			pixel(w-36,13,23,9,MINT)
			pixel(w-10,15,2,5,MINT)
		"portrait":
			for j in 5:draw_circle(Vector2(w*.5,h*.5),54-7*j,Color(MINT,.044))
			frame(w,h,Color("7db3aa"),5)
		"folder":
			pixel(0,90,215,1,"375764")
			pixel(1,89,55,2,GOLD)
			pixel(0,0,3,57,MINT)
		"bag":
			slots()
		"cell":
			for i in 4:draw_circle(Vector2(79,31),29-i*5,Color(MINT,.038))
			pixel(46,52,66,1,"8cc0ac40")
		"detail":
			for i in 8:draw_circle(Vector2(w*.5,113),88-i*8,Color(MINT,.022))
			for r in [75,86]:draw_arc(Vector2(w*.5,113),r,0,TAU,64,Color(MINT,.22),1)
		"corner":
			frame(w,h,Color("a5d7bf"),3)
		"tag":
			pixel(13,1,w-26,1,"ffffff2b")
			pixel(w*.5-16,h-2,32,1,"101b2760")
		"highlight":
			pixel(4,5,3,h-10,GOLD)
		"head":
			pixel(0,h-1,w,1,"62868970")
			pixel(0,h-2,47,2,GOLD)
		"chapter":
			for i in 3:
				pixel(0+205*i,h-2,195,2,GOLD if i==number else Color("395061"))
		"slot":
			frame(w,h,Color("ffffff2b"),6)
		"stage":
			var glow=.18+.07*sin(elapsed)
			fade(0,0,w,232,Color("08101c"),.64)
			for j in 44:
				var x=posmod(j*179,int(w))
				var y=h-fposmod(j*101+elapsed*17,h)
				pixel(x,y,3,3,Color(GOLD,glow+.15*sin(j+elapsed*1.7)))
