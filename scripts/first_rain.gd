extends Control
## Staged opening. Each page stays on screen until the player advances.
const Scene=preload("res://scripts/skyline.gd")
var g
var shot=0
var age=0.
var delay=0.
var layers=[]
var art
var words
var sheet
var spoken_at=-1.
var answer=-1
var buttons=[]
var face_color
func t(a,b):return g.life.t(a,b)
func begin(game,i,story):
	g=game
	shot=i
	name="Prologue"
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	g.ui.add_child(self)
	g.modal=self
	face_color=g.ext.skin_color(Color(g.DailyOutfit.COLORS[g.player_role][5]))
	sheet=g.ext.dress(g.player_sheet(g.player_role))
	var background=ColorRect.new()
	background.color=Color("071222")
	background.size=size
	add_child(background)
	var stage=Control.new()
	stage.size=Vector2(1376,510)
	stage.clip_contents=true
	add_child(stage)
	for k in 3:
		var layer=Scene.new()
		layer.chapter=[6,0,9,4][shot]
		layer.case_no=shot+1
		layer.depth=k
		layer.position=Vector2(-760,0)
		layer.scale=Vector2.ONE*6.7
		stage.add_child(layer)
		layers.append(layer)
	art=Node2D.new()
	art.scale=Vector2.ONE*4.
	stage.add_child(art)
	art.draw.connect(paint)
	g.menu_rule(self,Rect2(0,510,1376,2),Color("465866"))
	g.menu_rule(self,Rect2(0,510,(i+1)*344,2),g.GOLD)
	var head=t("Di-kilalang numero","Unknown number") if i==3 else story[i][0]
	g.kit.caption(self,"SAN ISIDRO     /     0%d    •    04"%(i+1),Rect2(60,532,580,32),15,g.MINT)
	g.kit.caption(self,head,Rect2(58,566,815,43),30,g.GOLD)
	words=g.kit.caption(self,"",Rect2(60,626,910,120),19,g.PAPER)
	if i<3:
		words.text=story[i][1]
		g.mission.voice.speak("v60_pro"+str(i))
		g.mission.sounds.play(["wind","horn","paper"][i],-5)
		action(t("Ituloy","Continue"),553,g.life.next_page,true)
	else:
		g.mission.voice.silence()
		g.mission.sounds.play("sms")
		words.text=g.player_name+", "+t("may ilaw pa sa court. Kapag narinig mo ang bola, bilangin mo ang mga talbog. Gising ka pa ba?","the court lights are still on. If you hear a ball, count the bounces. Are you still awake?")
		action(t("Sino ito?","Who is this?"),536,reply.bind(0),true)
		action(t("Ilang talbog?","How many bounces?"),590,reply.bind(1))
	action(t("Ulitin ang intro","Replay intro"),647,g.life.prologue.bind(0))
	action(t("Laktawan","Skip"),701,g.show_origin_intro)
	g.vigil.fade(self)
func action(title,y,fn,main=false):
	var b=g.kit.button(self,title,Rect2(1018,y,294,45),fn,main,17)
	buttons.append(b)
	if main:b.grab_focus()
func advance():
	if shot<3:g.life.prologue(shot+1)
	elif answer>=0:g.show_origin_intro()
	else:reply(1 if buttons[1].has_focus() else 0)
func reply(id):
	if answer>=0:return
	answer=id
	spoken_at=age
	g.ext.x.reply=id
	g.mission.sounds.play("knock",-4)
	words.text=[t("Hindi mo ako kilala. Pero nakasulat ang pangalan mo sa ikalawang pahina.","You don’t know me. But your name is on the second page."),t("Tatlo. Kung may pang-apat, huwag kang lilingon. May kasama ka na.","Three. If you hear a fourth, don’t look back. You’re no longer alone.")][id]
	for j in 2:buttons[j].hide()
	action(t("Buksan ang sobre","Open the envelope"),565,g.show_origin_intro,true)
	art.queue_redraw()
func _process(dt):
	age+=dt
	delay-=dt
	if delay>0:return
	delay=.125 if g.vigil.prefs.low else .0625
	var u=0. if g.vigil.prefs.low else smoothstep(0.,12.,age)
	for j in 3:
		layers[j].position.x=roundf(-760.-(j+1)*48*u)
		layers[j].scale=Vector2.ONE*(6.7+.14*u)
	if shot<3:
		var span=g.mission.voice.stream.get_length() if g.mission.voice.playing else 0.
		words.visible_ratio=clampf(age*1.3/maxf(span,2.8),0.,1.) if span>0. and not g.vigil.prefs.low else 1.
	art.queue_redraw()
func r(x,y,w,h,c):
	art.draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func l(x,y,a,b,c,width=1):
	art.draw_line(Vector2(x,y),Vector2(a,b),Color(c),width)
func paint():
	var time=0. if g.vigil.prefs.low else age
	var pan=roundf(10.*smoothstep(0.,11.,time))
	for j in 3:
		var x=fposmod(22.*j+time*2.5,380.)-38
		for k in 7:r(x-k*4,90+k*2,230,3,"a5d5d912")
	for i in 136:
		var x=fposmod(i*139.-time*19.,350.)
		var y=fposmod(i*19.+time*(83+i%11),137.)-7.
		l(x,y,x-1,y+5,"b7d7ff43")
	for i in 7:
		r(0,i,344,1,"020d18")
		r(0,127-i,344,1,"020d18")
	match shot:
		0:
			art.draw_set_transform(Vector2(-pan,0))
			r(31,0,9,128,"0a1120")
			r(27,14,29,3,"0b1220")
			for j in 12:l(37+j*16,14+13*sin(.26*j),53+j*16,14+13*sin(.26*(j+1)),"0d1421")
			r(48,17,3,10,"0b1220")
			for i in 9:art.draw_circle(Vector2(50,29),4+i*2,Color("ffc36b0b"))
			r(45,25,10,5,"fff5b2")
			r(0,108,365,21,"0d2837")
			for j in 69:r(fposmod(j*19+time*4,369),109+j*17%20,5+j%12,1,"e6b96785" if j%16 in [2,3] else "7fbbcc48")
			for i in 4:
				var x=122+i*26
				var y=59+roundi(1.5*sin(time*2.+i))
				art.draw_texture_rect_region(g.HumanWalk.SHEET,Rect2(x,y,60,60),Rect2(64,(i+1)*256,64,64),Color("8998aa"))
			for j in 6:r(116+j*3,102+j*2,145-j*6,2,"07121e")
			r(116,101,145,2,"89533e")
			r(123,105,130,1,"3c3841")
			for j in 8:r(120+j*17,108,2,1,"99684d")
		1:
			art.draw_set_transform(Vector2(35+pan,2))
			r(0,93,266,35,"301e23")
			for j in 7:r(0,94+j*5,265,1,"6e4130")
			r(39,57,120,58,"181725")
			r(42,61,114,51,"6a3e2c")
			r(45,63,108,43,"a36139")
			for j in 6:r(45,64+j*7,108,1,"814a2c")
			r(34,53,129,11,"271d24")
			r(37,55,123,6,"cd8b46")
			r(78,55,41,4,"241727")
			for x in [45,146]:
				r(x,62,6,47,"473136")
				for y in [65,101]:r(x+2,y,2,2,"edbe67")
			r(74,75,49,19,"362323")
			art.draw_string(g.Silay.bold(),Vector2(79,88),"PISO",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("ffda86"))
			var u=fposmod(time*.52,1.)
			var cy=5+49*u*u
			art.draw_circle(Vector2(99,cy),6,Color("a85326"))
			art.draw_circle(Vector2(99,cy-1),5,Color("ffc45a"))
			r(98,cy-4,2,6,"fff1a6")
			art.draw_texture_rect_region(g.HumanWalk.SHEET,Rect2(160,15,119,119),Rect2(64,5*256+64,64,64))
		2:
			art.draw_set_transform(Vector2(49-pan,2))
			r(6,17,218,111,"201f2d")
			r(10,20,210,107,"845034")
			for i in 12:r(12,21+i*9,207,1,"512f2a")
			r(30,30,92,86,"c29869")
			r(33,27,89,86,"f4d89c")
			for i in 8:
				r(42,39+9*i,32+i*13%26,2,"6e5547")
				art.draw_circle(Vector2(109,40+9*i),3,Color("784c39"),false,1.)
			var sheet_x=125+smoothstep(1.,5.,time)*120
			r(sheet_x,27,81,86,"c8b382")
			for i in 6:r(sheet_x+8,39+9*i,25+i*13%26,2,"6e5547")
			r(113,68,99,56,"100f1c")
			r(115,70,95,52,"212439")
			l(115,70,163,100,"80643e")
			l(210,70,163,100,"80643e")
			art.draw_circle(Vector2(163,100),8,Color("933838"))
			r(162,95,2,10,"edb56b")
			r(158,99,10,2,"edb56b")
		3:
			r(0,0,344,128,"0312246f")
			var y=roundf(4+sin(time*1.9))
			art.draw_set_transform(Vector2(10+pan,y))
			var lift=roundf(sin(time*2.3))
			var hair=roundf(sin(time*2.)+sin(time*3.7))
			art.draw_texture_rect_region(sheet,Rect2(0,89+lift,207,118),Rect2(64,28,64,36))
			art.draw_texture_rect_region(sheet,Rect2(0,25,207,66),Rect2(64,8,64,20))
			art.draw_texture_rect_region(sheet,Rect2(hair,0,207,26),Rect2(64,0,64,8))
			var role=g.ROLES.find(g.player_role)
			if fposmod(time+.23,3.25)<.16 and not g.vigil.prefs.low:
				var eyelid=[64,61,57,66,61][role]
				for x in [[84,110],[84,110],[81,110],[87,113],[84,110]][role]:
					art.draw_rect(Rect2(x,eyelid,13,12),face_color)
					r(x,eyelid+6,13,3,"372229")
			if spoken_at>=0 and age-spoken_at<1.5 and not g.vigil.prefs.low:
				var mouth=[80,80,80,83,80][role]
				r(100,mouth,8,2+int(age*8)%3,"66312a")
				r(102,mouth+1,4,1,"d18e6c")
			for j in 7:r(121+j*2,74-j*6,20,12,"62cabb08")
			art.draw_set_transform(Vector2(224,14))
			r(-4,-4,72,116,"080d17")
			r(0,0,64,106,"18263a")
			r(23,3,19,2,"7599a1")
			r(5,14,54,24,"21445a")
			for j in 3:r(9,19+5*j,36-j*7,1,"94d0cd")
			if answer>=0:
				r(16,44,42,13,"388373")
				r(24,50,28,1,"c8fff8")
				r(5,63,52,19,"21445a")
				for j in 2:r(10,68+j*6,37-j*8,2,"94d0cd")
			else:
				for j in 3:r(9+j*5,46,2,2,"e5bc71" if int(time*4)%3==j else "365164")
			r(20,96,24,2,"9ed3d4")
