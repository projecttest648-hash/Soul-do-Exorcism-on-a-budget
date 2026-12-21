extends Control
const Walk=preload("res://scripts/human_walk.gd")
const Data=preload("res://scripts/gunita_data.gd")
const COVERS=[Vector2(88,129),Vector2(313,285),Vector2(525,126),Vector2(736,286)]
const PATROL=[Vector2(692,127),Vector2(437,300),Vector2(129,193),Vector2(485,134)]
var g
var dream=false
var frozen=0.
var age=0.
var stage=0
var stages=1
var file=0
var ritual=0
var hero=Vector2(77,228)
var ghost=PATROL[0]
var target=PATROL[1]
var patrol=1
var alert=0.
var still=0.
var concealed=false
var blessed=false
var lamp=false
var ward=0.
var used=false
var grace=2.7
var done=false
var moving=false
var facing=2
var sites=[]
var props=[]
var spirit
var shelf
var jeep
var pet
var pet_pos=Vector2(46,225)
var warning=0.
var frame_time=0.
func t(a,b):return g.life.t(a,b)
var slots
func setup(game,is_dream):
	g=game
	dream=is_dream
	if dream:frozen=4.5
	file=mini(g.expansion.x.book,9)
	stages=1 if dream else (3 if file==9 else (2 if file==4 else 1))
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size=Vector2(805,378)
	clip_contents=true
	jeep=g.world.atlas(g.world.STREET_PROPS,3)
	spirit=g.tex("barangay-spirits-v11.png")
	shelf=g.world.atlas(g.world.INTERIOR,[8,15,1,5,6,7,4,3,5,6][file])
	props=[g.world.atlas(g.world.INTERIOR,2),g.world.atlas(g.world.PROPS,0),g.world.atlas(g.world.PROPS,6),g.world.atlas(g.world.PROPS,14),g.world.atlas(g.world.PROPS,15)]
	if g.expansion.x.training>0:pet=g.world.atlas("barangay-walkers-v10.png",8 if g.expansion.x.pet=="dog" else 12)
	reset_room()
func reset_room():
	ritual=(g.life.state.day%3 if dream else (Data.CASES[file][10]+stage)%3)
	hero=Vector2(77,228)
	pet_pos=hero-Vector2(27,0)
	ghost=PATROL[0]
	patrol=1
	alert=0.
	grace=2.7
	lamp=false
	concealed=false
	blessed=false
	used=false
	ward=0.
	var dy=(stage+file)%3*24
	sites=[Vector2(205,274-dy),Vector2(384,119+dy),Vector2(648,204+dy)]
	if stage==1:sites=[Vector2(181,149),Vector2(466,283),Vector2(684,127)]
	if stage==2:sites=[Vector2(194,287),Vector2(308,137),Vector2(639,280)]
	queue_redraw()
func switch_light():
	if not concealed:lamp=not lamp
func pet_hint():
	if not pet or used:return
	used=true
	ward=3.+g.expansion.x.training*1.5
	alert=0.
	g.mission.sounds.play("charm")
func cover():
	for i in 4:
		if hero.distance_to(COVERS[i])<=45:return i
	return -1
func finish(won):
	if done:return
	done=true
	g.expansion.iv.trial_end(dream,won)
func interact():
	if done:return
	if frozen>0:
		frozen=maxf(0.,frozen-1.6)
		g.mission.sounds.play("knock",-10,.77)
		queue_redraw()
		return
	if concealed:
		concealed=false
		grace=1.3
		return
	if hero.distance_to(sites.front())<34:
		if not [lamp,not lamp and still>=.45,blessed][ritual]:
			warning=1.
			g.mission.sounds.play("knock",-7)
			return
		sites.pop_front()
		blessed=false
		g.mission.sounds.play("key")
		if sites.is_empty():
			stage+=1
			if stage==stages:finish(true)
			else:reset_room()
		return
	if cover()>=0:
		var memory=g.vigil.data.hide
		memory[cover()]=mini(99999,int(memory[cover()])+1)
		concealed=true
		blessed=true
		lamp=false
		alert=0.
		g.mission.sounds.play("tap",-4)
func sense(dt,running):
	var dist=hero.distance_to(ghost)
	var radius=(240 if running else 98)-g.expansion.iv.rank(3)*12+file*2
	var heard=moving and dist<radius
	var seen=lamp and (dist<153 or (dist<365 and [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][facing].dot(hero.direction_to(ghost))>.55))
	if not concealed and grace<=0 and ward<=0 and (heard or seen or dist<43):
		if alert<=0:g.mission.sounds.play("wind",-7)
		alert=2.1
		target=hero
	else:alert=maxf(0,alert-dt)
	if alert<=0:
		if ghost.distance_to(PATROL[patrol])<3:patrol=(patrol+1)%4
		var memory=g.vigil.data.hide
		var favorite=memory.find(memory.max())
		if memory[favorite]>=3 and patrol==1:
			target=COVERS[favorite]
			if ghost.distance_to(target)<5:patrol=2
		else:target=PATROL[patrol]
	if ward<=0:ghost=ghost.move_toward(target,dt*slots.pace(ghost)*[.75,1.,1.25][g.vigil.prefs.danger]*((78+stage*10+file*2) if alert>0 else (35+file*2+stage*5)))
	if not concealed and grace<=0 and ward<=0 and not slots.blocked() and hero.distance_to(ghost)<21:finish(false)
func _process(delta):
	if done or not is_inside_tree() or not is_instance_valid(g.modal) or not g.modal.is_ancestor_of(self):return
	var dt=minf(delta,.05)
	age+=dt
	if frozen>0:
		frozen=maxf(0.,frozen-dt)
		queue_redraw()
		return
	grace-=dt
	ward-=dt
	warning-=dt
	var d=g.ext.input.direction()
	moving=not concealed and d.length_squared()>0
	slots.step_time(dt)
	var fast=slots.sprint()
	if slots.dodge>0 and not concealed:
		d=slots.vector
		moving=true
	var before=hero
	if moving:
		facing=Walk.direction_row(d)
		hero=(hero+d.normalized()*dt*(290 if slots.dodge>0 else (178 if fast else 111))).clamp(Vector2(28,105),Vector2(772,321))
		still=0.
	else:still+=dt
	if pet_pos.distance_to(hero)>29:pet_pos=pet_pos.move_toward(hero,dt*162)
	slots.move_cost(dt,fast and slots.dodge<=0,before!=hero)
	if slots.dodge>0:slots.stride=before!=hero
	sense(dt,fast)
	frame_time+=dt
	if frame_time>.026:
		queue_redraw()
		frame_time=0.
func box(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func caption(s,y,c):draw_string(ThemeDB.fallback_font,Vector2(0,y),s,HORIZONTAL_ALIGNMENT_CENTER,800,17,Color(c))
func _draw():
	draw_set_transform(Vector2((size.x-800)*.5,0))
	box(0,0,800,378,"081623")
	var accent=Color(["77dac2","95bdfa","f4b078"][ritual])
	var timber=Color(["193738","1e2b44","402c36"][ritual])
	for i in 14:
		box(0,62+20*i,800,19,timber if i%2 else timber.lightened(.024))
		box(0,62+20*i,800,1,Color(accent,.095))
		for j in 4:box(posmod(file*83+71*i+163*j,784),65+20*i+j*3,14+i%12,1,Color("10152254"))
		for j in 6:box(153*j+(i%3)*45,62+20*i,2,19,"112331")
	for i in 11:
		box(7+i*73,39,68,38,"23434a")
		box(9+i*73,42,63,30,"122b39")
	for i in 24:
		var dx=posmod(51*i+file*83,798)
		var dy=103+posmod(i*37+file*23,214)
		box(dx,dy,16+i%21,1,"2e4b5080")
		box(dx+7,dy-3,6,1,"2c475180")
	for y in [79,326]:
		box(0,y,800,5,"081522")
		box(0,y+1,800,1,Color(accent,.51))
	for i in 7:
		box(0,84+6*i,800,6,Color("03091c",.31-.04*i))
		box(0,322-i*5,800,5,Color("03091c",.22-.03*i))
	for x in [31,169,352,619,758]:
		var beam=Color(accent,.042)
		for j in 4:
			var a=Vector2(x+j*11,83)
			draw_colored_polygon(PackedVector2Array([a,a+Vector2(9,0),a+Vector2(42,76),a+Vector2(30,76)]),beam)
	var heart=Vector2(443,200)
	draw_set_transform(Vector2((size.x-800)*.5,0)+heart,0,Vector2(1,.61))
	for r in [84,77,56,17]:draw_arc(Vector2.ZERO,r,0,TAU,60,Color(accent,.19),2)
	for i in 12:
		var arm=Vector2.RIGHT.rotated(i*TAU/12)
		draw_line(arm*61,arm*72,Color(accent,.22),3)
	for i in 6:
		var arm=Vector2.RIGHT.rotated(i*TAU/6)
		draw_line(arm*56,arm.rotated(TAU/3)*56,Color(accent,.15),1)
	draw_set_transform(Vector2((size.x-800)*.5,0))
	for i in 11:
		var a=8+73*i
		for j in 3:box(a+12+j*18,47,2,21,"324f52")
		if (file+i)%3==1:box(a+4,47,53,19,Color(accent,.35))
	for p in COVERS:
		for j in range(3):box(p.x-44+j*5,p.y-10+j,88-j*10,10,Color("05091576"))
	for a in [19,775]:
		draw_texture_rect(props[4],Rect2(a-28,43,57,79),false,Color("c5daeb"))
		for j in 4:draw_circle(Vector2(a,58),35-j*8,Color(1,.72,.36,.055))
	draw_texture_rect(props[0],Rect2(34,33,108,100),false,Color("b2c8e1"))
	draw_texture_rect(props[1],Rect2(253,178,114,110),false,Color("bacce4"))
	draw_texture_rect(props[3],Rect2(552,58,61,71),false,Color("9fbed5"))
	draw_texture_rect(shelf,Rect2(655,42,73,81),false,Color("b3cfdb"))
	draw_texture_rect(shelf,Rect2(247,42,69,76),false,Color("88adb9"))
	box(490,41,70,85,"141824")
	box(493,44,64,79,"745448")
	box(499,48,52,78,"0a151e")
	box(499,48,8+42*(.5+.5*sin(age*1.8)),78,"447975")
	box(513,57,24,18,"efe0c6")
	draw_string(ThemeDB.fallback_font,Vector2(516,71),"CR",0,28,13,Color("203446"))
	draw_texture_rect(jeep,Rect2(673,215,119,69),false,Color("b7caca"))
	var chair=173+24*sin(age*1.8)
	draw_texture_rect(props[2],Rect2(chair-26,65,56,67),false,Color("9fb2c9"))
	var fall=62+98*pow(minf(fposmod(age,5)*1.8,1),2)
	box(602,fall,10,13,"658b90")
	box(604,fall,3,11,"bcdfdc")
	box(600,fall-2,14,3,"cbdfce")
	for j in 16:
		var dx=posmod(47*j+file*67,795)+4*sin(j+age)
		var dy=338-fposmod(j*83+age*13,275)
		box(dx,dy,2,2,Color(accent,.19+.14*sin(j+age)))
	for i in 4:
		var p=COVERS[i]
		var near=hero.distance_to(p)<=45
		draw_circle(p,16,Color("9ef4cf") if near else Color("0b1f2bed"))
		draw_arc(p,16,0,TAU,24,Color("9ce4d0" if near else "69b8ad"),2)
		if near:draw_arc(p,21,0,TAU,32,Color("8cf3c791"),2)
		draw_string(ThemeDB.fallback_font,p+Vector2(-14,6),g.vigil.key(5),HORIZONTAL_ALIGNMENT_CENTER,28,16,Color("082330" if near else "c3f2df"))
	for i in sites.size():
		var p=sites[i]
		var color=Color("ffdb83" if i==0 else "7691a1")
		if i==0:
			for j in 5:draw_circle(p,39-j*5,Color(color,.05))
			for j in 4:
				var a=age*.88+j*PI*.5
				draw_arc(p,24,a,a+.92,10,Color(color,.67),2)
		draw_circle(p,17,Color("0b1728d5"))
		draw_arc(p,19+sin(age*4),0,TAU,18,color,2)
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-13),p+Vector2(8,0),p+Vector2(0,13),p+Vector2(-8,0)]),color)
		if i==0:
			draw_circle(p,3,Color("fff9ce"))
	if not concealed:
		draw_arc(hero,12,0,TAU,24,Color("0a141f93"),9)
		if lamp:
			var v=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][facing]
			var p=hero-Vector2(0,19)
			for j in 6:
				var cone=PackedVector2Array([p])
				for i in range(-6,7):cone.append(p+v.rotated(i*(.088-j*.005))*(122-j*12))
				draw_colored_polygon(cone,Color(1,.9,.54,.077))
		if pet:draw_texture_rect(pet,Rect2(pet_pos-Vector2(16,24),Vector2(32,24)),false)
		var pose=Walk.pose(facing,age,moving)
		draw_texture_rect_region(g.avatar.texture,Rect2(hero-Vector2(32,58),Vector2(64,64)),Rect2(pose%4*64,floori(pose/4.)*64,64,64))
	else:draw_circle(hero,9,Color("b9f1d3"))
	var shade=ghost+Vector2(0,sin(age*3)*4)
	var tint=Color("ff7965" if alert>0 else "96ffde")
	var cell=Rect2(g.Haunting.SOURCE_CELLS[[1,2,0][ritual]])
	for j in 4:draw_circle(shade-Vector2(0,31),44-7*j,Color(tint,.04))
	draw_texture_rect_region(spirit,Rect2(shade-Vector2(27,64),Vector2(54,60)),cell,Color(tint,.88+.1*sin(age*5)))
	if alert>0:draw_arc(shade-Vector2(0,33),38,0,TAU,32,Color(tint,.72),2)
	box(0,338,800,40,"0a1923")
	var strip=tint if alert>0 else accent
	box(0,36,800,2,Color(strip,.65))
	box(0,338,800,1,Color(strip,.75))
	for i in 3:
		box(16+32*i,14,27,8,Color(strip,.25))
		if i<3-sites.size():box(16+32*i,14,27,8,strip)
	for j in 15:
		var h=2+int(abs(sin(.67*j+age*7))*((17 if alert>0 else 6) if not concealed else 2))
		box(699+j*5,20-h/2.,3,h,strip)
	var status=t("Nakatago · ","Hidden · ")+g.vigil.key(5)+t(" lumabas"," to leave") if concealed else (t("Hinahabol ka","Pursuit") if alert>0 else t("Tahimik","Quiet"))
	if ward>0:status=t("Bantay","Guard")+" %d s"%ceili(ward)
	caption("%d/%d    ·    %d/3    ·    "%[mini(stage+1,stages),stages,3-sites.size()]+status+"    ·    "+g.vigil.key(12)+" "+("ON" if lamp else "OFF"),26,tint)
	var guide=[t("Buksan ang ilaw. Pindutin ang E sa gintong marka.","Turn on the light. Press E at the gold mark."),t("Patayin ang ilaw. Huminto sa ginto nang kalahating segundo. E.","Lamp off. Stay on gold for half a second. Press E."),t("Kunin ang larawan sa ginto [E].","Collect the photo at gold [E].") if blessed else t("Magtago sa bilog [E] bago ang bawat larawan.","Hide at a circle [E] before each photo.")][ritual]
	caption(guide.replace(" E"," "+g.vigil.key(5)).replace("[E]",g.vigil.hint(5)),364,"ff907c" if warning>0 else "ffdf9d")
	if frozen>0:
		var wake=frozen/4.5
		box(0,0,800,378,Color("04091a",.32+.32*wake))
		var echo=hero-Vector2(44,97+18*wake)
		draw_texture_rect_region(spirit,Rect2(echo,Vector2(88,94)),cell,Color("8bcfc2",wake*.8))
		box(0,295,800,83,"09131ff5")
		caption(t("Bangungot    ·    Hindi ka makagalaw","Sleep paralysis    ·    You cannot move"),324,"f6c579")
		caption(g.vigil.hint(5)+t("   Huminga para makawala","   Breathe to break free"),351,"dbffed")
		box(246,363,308,4,"213e46")
		box(246,363,308*(1.-wake),4,"83d8b7")
	if slots:slots.paint(self,hero,age)
