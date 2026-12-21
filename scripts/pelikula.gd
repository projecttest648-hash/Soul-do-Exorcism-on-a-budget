extends Control
signal film_ended
const Walk=preload("res://scripts/human_walk.gd")
var g
var mode=""
var age=0.
var player=1.
var goal=1
var step=0
var labels=[]
var clues=[]
var failed=0.
var houses=[]
var paused=false
var score=0
var challenge=-1
var last_window=-1
var last_hit=-1.
var attempts=0
var end=false
var refresh=0.
var held=false
var backdrop
var jeep
func setup(game,id):
	g=game
	mode=id
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	if mode=="photo":return
	custom_minimum_size=Vector2(600,244)
	if mode=="past":
		backdrop=g.expansion.x.chapter
		jeep=g.world.atlas(g.world.STREET_PROPS,3)
	for i in [4,6,2,5,0]:houses.append(g.world.atlas(g.world.HOMES,i))
func t(a,b):return a if g.life.t("tl","en")=="tl" else b
func _process(dt):
	if paused or end:return
	age+=dt
	failed=maxf(0,failed-dt)
	if mode=="past":
		var d=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
		if d!=0 and not held:seek(d)
		held=d!=0
		player=move_toward(player,goal,dt*1.65)
	if mode=="movie" and age>18:
		end=true
		film_ended.emit()
	refresh+=dt
	if refresh>=.04:
		refresh=0
		queue_redraw()
func seek(d):
	last_hit=age
	goal=clampi(roundi(player)+d,0,2)
func in_time():
	if challenge in [0,4,7]:return fposmod(age,1.65)<.90
	if challenge in [2,6,8]:return not moving() and age-last_hit>.55
	return true
func moving():return absf(player-goal)>.01
func inspect():
	if end or absf(player-roundf(player))>.12:return
	if not in_time():return
	last_hit=age
	var i=roundi(player)
	if clues[step]!=i:
		step=0
		failed=1.2
		g.mission.sounds.play("knock")
		return
	step+=1
	g.mission.sounds.play("key",-2,1+step*.1)
	if step>=clues.size():
		end=true
		g.expansion.community.recovered()
func flip():
	paused=not paused
func hit(i):
	if end:return
	var window=roundi(age*3.6/PI) if mode=="timing" else floori(age*1.6)
	if window==last_window or age-last_hit<.23:return
	last_window=window
	last_hit=age
	var lit=window%3
	var good=absf(sin(age*3.6))<.24 if mode=="timing" else i==(2-lit if mode=="reverse" else lit)
	if good:score+=1
	else:failed=.3
	attempts+=1
	g.mission.sounds.play("key" if good else "knock")
	if attempts>=8:
		end=true
		if score>=5:
			g.life.fright(-10)
			if g.expansion.x.arcade_day!=g.life.state.day:
				g.expansion.x.arcade_day=g.life.state.day
				g.life.earn(10,1)
			g.life.save()
	queue_redraw()
func box(x,y,w,height,col):
	draw_rect(Rect2(roundf(x),roundf(y),w,height),Color(col))
func caption(s,x,y,width,c="ffdb92"):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,width,17,Color(c))
func person(i,x,y,pose,scale_factor,tint):
	draw_texture_rect_region(Walk.SHEET,Rect2(x-scale_factor*32,y-59*scale_factor,scale_factor*64,scale_factor*64),Rect2(64*(pose%4),i*256+64*floori(pose/4.),64,64),Color(tint))
func _draw():
	var mid=size.x*.5
	if mode=="photo":
		var a=smoothstep(.65,3,age)*(.68+.12*sin(age*4))
		person(5,mid+47,143,1,1.52,Color(.52,1,.85,a))
		if a>.52:
			for j in [-5,5]:box(mid+47+j,76,3,2,"0f1922")
		return
	box(0,0,size.x,size.y,"081822")
	if mode in ["timing","lights","reverse"]:
		for i in 18:box(0,42+i*9,size.x,1,"15333a")
		caption("%d / 8     ·     %d"%[attempts,score],0,28,size.x)
		if mode=="timing":
			box(mid-232,114,464,18,"2d6068")
			box(mid-51,110,102,26,"4dcb99")
			box(mid-4+211*sin(age*3.6),95,8,56,"ffcc63")
		else:
			for i in 3:
				draw_circle(Vector2(mid+(i-1)*162,119),45,Color("6cffe1" if i==int(floorf(age*1.6))%3 else "21424d"))
				caption(str(i+1),mid+(i-1)*162-30,125,60,"071b26")
		if end:caption(t("Panalo!","You win!") if score>=5 else t("Subukan ulit","Try again"),0,221,size.x)
		elif failed>0:box(0,0,size.x,4,"e77a59")
		return
	var movie=mode=="movie"
	var shot=mini(2,int(age/6.0)) if movie else g.expansion.x.chapter%3
	var light=not (not movie and g.expansion.x.chapter==5 and step>0)
	box(0,0,size.x,174,["213850","392c4a","275658"][shot] if light else "091220")
	draw_circle(Vector2(mid+190,48),29,Color("ffddb1" if light else "314249"))
	for j in 5:
		draw_texture_rect(houses[(j+shot)%5],Rect2(j*180-50-22*sin(age*.45),7,187,180),false,Color("8c95a7" if light else "2b3542"))
	box(0,160,size.x,52,"234859" if light else "131f2e")
	for j in 70:
		box(fposmod(j*113+age*18,size.x),164+(j*19)%44,8+(j*3)%21,2,"568694" if j%3 else "b59365")
		box(fposmod(j*47-age*43,size.x),fposmod(47*j+age*158,196),1,6,"aee6f882")
	if movie:
		var x=fposmod(age,6)/6*size.x
		if shot!=1:person(5,x,180,8+int(age*7)%4,1.1,"e9eef0")
		if shot==2:person(0,size.x-x*.5,182,5,1.34,"ffffff")
		if shot<2:
			box(x+12,100,3,54,"b9a68a")
			for j in 10:box(x-5-j*4,92+2*j,11+8*j,3,"dc4941")
		var tl=["Pulang payong sa huling biyahe.","Tumigil ang ulan sa salamin.","Sa kabilang pampang, naghintay si Nanay.","Wakas   ·   Sa kabilang pampang"]
		var en=["A red umbrella on the last ride.","In the mirror the rain stopped.","On the far bank, Mother waited.","The End   ·   The Far Bank"]
		caption(t(tl,en)[3 if end else shot],0,234,size.x)
	else:
		var gap=size.x*.30
		set_piece(mid,gap,light)
		for j in 3:
			var x=mid+(j-1)*gap
			var chosen=absf(player-j)<.13
			draw_circle(Vector2(x,151),12,Color("132430"))
			draw_arc(Vector2(x,151),11,0,TAU,24,Color("fdbf65" if chosen else "68a899"),2)
			box(x-4,148,8,6,"fdbf65" if chosen else "477079")
			draw_line(Vector2(x-4,149),Vector2(x,152),Color("182331"),1)
			draw_line(Vector2(x+4,149),Vector2(x,152),Color("182331"),1)
			caption(labels[j],x-gap*.5,234,gap,"ffcf78" if chosen else "bbdbd8")
		person(5,mid+(player-1)*gap,197,1 if player==goal else (4 if goal<player else 8)+int(age*8)%4,1.25,"97ffea")
		box(0,0,size.x,31,"071821e3")
		caption(t("Maling bakas. Magsimula ulit.","Wrong clue. Start again.") if failed>0 else "%d / %d"%[step,clues.size()]+("    ·    "+(t("Siyasatin sa berde","Inspect on green") if challenge in [0,4,7] else t("Huminto muna","Stand still")) if challenge in [0,2,4,6,7,8] else ""),0,22,size.x)
		if challenge in [0,2,4,6,7,8]:box(17,9,36,13,"7cfdc2" if in_time() else "d47047")

func set_piece(mid,gap,light):
	var gold="ffce80"
	var sea="8adcc8"
	if backdrop in [0,1,5,6,7,8]:
		box(0,31,size.x,129,"172931" if light else "090d16")
		for j in 21:box(j*43,31,2,129,"0e1b26")
		box(0,126,size.x,34,"503d39" if light else "281f28")
		box(0,123,size.x,4,"bf8660" if light else "483444")
		for j in 3:
			var a=mid+gap*(j-1)
			box(a-66,39,132,75,"101821")
			box(a-62,42,124,69,"233c44" if light else "141d28")
			for k in 3:box(a-61,43+22*k,122,1,"38565b")
			match backdrop:
				0:
					box(a-33,58,66,43,"112230")
					box(a-29,62,58,33,"27616a")
					box(a-5,99,10,13,"829197")
					box(a-18,112,36,3,"9da49e")
					var duration=[11,0,36][j]
					if duration:box(a-duration*.5,78,duration,4,gold)
					if j==1:box(a-3,75,6,6,"f1716a")
				1:
					if j==1:
						box(a-5,53,10,43,"f2a69c")
						box(a-21,69,42,10,"f2a69c")
					box(a-60,97,120,21,"bfd6cf")
					box(a-58,92,28,10,"e4ece4")
					box(a-29,96,88,18,"529494")
					box(a-45,116,80,3,"293446")
				5:
					if j==0:
						box(a-52,74,104,9,"bf8660")
						for dx in [-48,41]:box(a+dx,83,7,38,"805045")
						box(a-8,110,18,11,"fff0ba")
					if j==1:
						box(a,31,2,39,"34212c")
						draw_circle(Vector2(a,74),9,Color(gold if light else "354354"))
						if light:draw_circle(Vector2(a,73),32,Color("ffdf8525"))
					if j==2:
						box(a-22,47,44,76,"9a6550" if light else "332633")
						box(a+13,87,5,5,gold)
				6,7:
					for k in 3:
						box(a-39,51+k*24,78,21,"647687")
						box(a-14,56+k*24,28,8,gold if k==step else "bcc5b3")
						box(a-7,66+k*24,14,2,"26353d")
					if backdrop==7 and j==2:
						box(a-30,94,60,28,"263342")
						box(a-19,77,38,20,"ead5a3")
						box(a+16,100,6,4,sea)
				8:
					box(a-30,47,60,62,"f8dfab")
					box(a-26,51,52,48,"446572")
					person([2,4,5][j],a,97,1,.71,"e6d8c0")
	elif backdrop==2:
		box(0,31,size.x,120,"22192b")
		for side in [-1,1]:
			for i in 12:box(mid+side*(232+i*18),31,14,120,"7e303b" if i%2 else "56253a")
		box(mid-224,39,448,105,"e3d6ac")
		var x=mid-138+step*116
		for i in 8:box(x-i*5,68+3*i,i*10+1,4,"b33530")
		box(x,90,3,41,"664837")
	elif backdrop==3:
		for i in [-1,1]:
			var x=mid+i*gap
			if i==-1:box(x-32,130,37,5,"0d1922")
			person(0,x,134,1,1.45,"ffffff")
		for i in 7:box(mid-45+i*13,84+(i%3)*5,11,48-(i%3)*5,[gold,"a45141",sea][i%3])
	elif backdrop==4:
		draw_texture_rect(jeep,Rect2(mid-176,3,352,194),false)
	else:
		person(5,mid-gap,141,1,1.36,"aefbe7")
		person(0,mid+gap,141,1,1.65,"ffddb8")
		box(mid-30,85,60,37,"0b1420")
		for i in [-1,1]:draw_line(Vector2(mid+29*i,85),Vector2(mid,106),Color(gold),2)
		draw_circle(Vector2(mid,105),5,Color("bf4843"))
