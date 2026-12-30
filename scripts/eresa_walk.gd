extends Control
## Memories and the cellar use a separate walking surface. The saved world
## stays at the evidence until the player returns with the contract.
# The memories have their own 688 x 768 art, with transparent foreground
# pieces in the lower half. Never use the present-day floor plan here.
const MEMORY_FURNITURE={
	1:[Rect2(79,195,80,34),Rect2(526,191,62,29),Rect2(547,225,21,25)],
	7:[Rect2(119,168,137,40),Rect2(431,168,137,40),
		Rect2(119,230,137,40),Rect2(431,230,137,40)]
}
var book
var g
var case_id
var replay
var stage=0
var step=0
var feet=Vector2(344,291)
var heading=3
var moving=false
var clock=0.
var anim=0.
var scenery
var title
var guide
var keys
var transition=.45
var blocks=[]
var done=false
var paused=false
var side_room=false
var trail=[]
const DECISIONS={
	1:["Itali sa duyan|Tie it to the cradle","Ibulsa ang laso|Keep the ribbon","Nasa bulsa ni Luz ang laso. Humina ang mga yabag.|Luz keeps her ribbon. The footsteps fade."],
	4:["Bilangin ang sakay|Count heads","Itala ang mga pangalan|Write their names","Naiwan ang mga pangalan sa pantalan. Kilala na ng mga pamilya ang mga sakay.|The list on the pier gives the families their names back."],
	7:["Ikandado|Lock the door","Iwan ang susi kay Luz|Leave Luz the key","Isinuksok ni Isabel ang susi sa ilalim ng pinto. May daan palabas si Luz.|Isabel slides the key under the door. Luz has a way out."]
}
var page=""
var who=""
const NIGHT=Color("0a1120")
const INK=Color("13192a")
const ASH=Color("475064")
const AMBER=Color("ffbc65")
const WHITE=Color("ffe5ae")
const MINT=Color("96dfce")
const OAK=Color("6e4840")
const SEAL=Color("a94f41")

func enter(owner,i,recall):
	book=owner
	g=book.g
	case_id=i
	replay=recall
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=TEXTURE_FILTER_NEAREST
	title=caption(14,24,g.GOLD)
	guide=caption(660,21,g.PAPER)
	keys=caption(706,16,g.MINT)
	keys.text="%s%s%s%s   /   D-pad      ·      %s   /   A     "%[book.v.key(0),book.v.key(1),book.v.key(2),book.v.key(3),book.v.hint(5)]+book.t("Gamitin        Esc / B   Bumalik","Interact        Esc / B   Return")
	match i:
		1:
			who="Luz"
			scenery=load("res://assets/eresa-nursery.png")
			trail=[[Vector2(490,159),"Kunin ang laso sa kabayong kahoy.|Take the ribbon from the rocking horse."],[Vector2(181,170),"Itali ang laso sa duyan para makita ni Inay.|Tie it on the cradle where Mama will find it."]]
		4:
			who="Isabel"
			trail=[[Vector2(165,187),"Sindihan ang ilawan sa pantalan.|Light the lantern on the pier."],[Vector2(505,187),"Bilangin ang mga sakay bago lumubog ang araw.|Count the passengers before sundown."]]
		7:
			who="Isabel"
			scenery=load("res://assets/eresa-chapel.png")
			trail=[[Vector2(164,225),"Kunin ang susi sa kaliwang upuan.|Take the key from the left pew."],[Vector2(344,167),"Pakinggan ang pakiusap ni Luz sa altar.|Listen to Luz at the altar."],[Vector2(344,312),"Isara ang pinto. Hindi mo na mababawi ang gabing ito.|Lock the door. You cannot undo that night."]]
		5:
			trail=[[Vector2(182,187),"Kunin ang kasunduan sa mesa ni Tomas.|Take the contract from Tomas’s desk."],[Vector2(530,174),"Buksan ang rehas pababa sa silong.|Open the gate down to the cellar."],[Vector2(144,191),"Siyasatin ang mga gamit ng pitong pasahero.|Examine the seven passengers’ belongings."],[Vector2(540,191),"Sundan ang liwanag sa lagusan.|Follow the light into the passage."],[Vector2(567,219),"Iangat ang takip. Bumalik sa mansiyon.|Lift the hatch. Return to the manor."]]
	if not recall:step=maxi(0,book.x.trail)
	change_room()

func caption(y,px,c):
	var a=g.text(self,"",px,c)
	a.position=Vector2(48,y)
	a.size=Vector2(1280,42)
	a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	a.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return a

func change_room():
	transition=.45
	blocks=[]
	page=book.t("Alaala ni ","Memory of ")+who
	if scenery:
		blocks=MEMORY_FURNITURE[case_id].duplicate()
		if case_id==1:blocks.append(Rect2(455,117,72,18))
		else:blocks.append_array([Rect2(41,156,39,77),Rect2(609,156,39,77)])
	if case_id==4:blocks=[Rect2(67,202,37,27),Rect2(564,230,37,27)]
	if case_id==5:
		stage=0 if step<2 else (1 if step<4 else 2)
		page=book.p(["Silid ng katiwala|Caretaker’s room","Silong ng Hasyenda|Estate cellar","Lagusan sa ilalim ng kapilya|Passage under the chapel"][stage])
		feet=Vector2(83,226) if stage==2 else Vector2(344,293)
		if stage==0:blocks=[Rect2(123,143,120,33),Rect2(387,224,57,26)]
		if stage==1:blocks=[Rect2(105,141,92,31),Rect2(384,154,61,40),Rect2(169,261,60,37)]
		if stage==2:blocks=[Rect2(200,174,54,40),Rect2(392,248,64,40)]
	title.text="%03d    ·    "%(51+case_id)+page
	prompt()
	queue_redraw()

func alternate_key():
	for code in [KEY_F,KEY_F2,KEY_F3,KEY_F6,KEY_F7,KEY_F8,KEY_F9]:
		if code not in g.ext.input.bindings.slice(0,6) and code!=book.tide.pause_key():return code
	return KEY_F

func prompt():
	if paused:
		guide.text=book.t("Nakahinto    ·    Enter / A  Ituloy      Esc / B  Lumabas","Paused    ·    Enter / A  Resume      Esc / B  Leave")
		keys.text=""
		return
	var pad=book.v.hint(5)+" / A"
	guide.text=book.p(trail[step][1])
	keys.text=pad+book.t("  Gamitin","  Use")+"   ·   "+book.tide.pause_hint()+book.t("  Hinto   ·   Esc / B  Bumalik","  Pause   ·   Esc / B  Back")
	if case_id in DECISIONS and step==trail.size()-1:
		var options=DECISIONS[case_id]
		keys.text=pad+"   "+book.p(options[0])+ "        /        "+OS.get_keycode_string(alternate_key())+" / X   "+book.p(options[1])
	if case_id==5 and stage==1:
		keys.text=pad+book.t("  Suriin     ·    Asul na arko sa kanan  /  Bodega","  Examine     ·    Blue arch at right  /  Storeroom")
		if side_room:
			title.text=book.t("056    ·    Bodega ng bangkero","056    ·    Boatman's storeroom")
			guide.text=book.t("Suriin ang dalawang tala. Bumalik sa arko sa kaliwa.","Examine both records. Return to the arch at left.")
			keys.text=pad+"     ·     "+str(int(book.x.relics&1)+int((book.x.relics>>1)&1))+" / 2"
			blocks=[Rect2(115,144,58,39),Rect2(475,245,58,33),Rect2(342,221,56,31),Rect2(202,276,61,30)]
		else:title.text="056    ·    "+page


func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_instance_valid(g) and g.modal==self and is_instance_valid(guide):
		paused=true
		prompt()
		queue_redraw()

func handle(e):
	if e is InputEventJoypadMotion or e is InputEventJoypadButton:g.ext.input.device=e.device
	var use=false
	var back=false
	var alt=false
	var pause_press=false
	if e is InputEventKey and e.pressed and not e.echo:
		use=e.keycode in [g.ext.input.bindings[5],KEY_ENTER]
		back=e.keycode==KEY_ESCAPE
		alt=e.keycode==alternate_key()
		pause_press=e.keycode==book.tide.pause_key()
	elif e is InputEventJoypadButton and e.pressed:
		use=e.button_index==JOY_BUTTON_A
		back=e.button_index==JOY_BUTTON_B
		pause_press=e.button_index==JOY_BUTTON_START
		alt=e.button_index==JOY_BUTTON_X
	if pause_press or (paused and use):
		paused=not paused
		prompt()
		queue_redraw()
	elif back:leave(false)
	elif paused:return true
	elif alt and case_id in DECISIONS and step==trail.size()-1:interact(true)
	elif use:interact()
	return true

func leave(won):
	if done:return
	done=true
	g.close_modal()
	g.update_world()
	if won and not replay:book.complete(case_id)

func interact(alternate=false):
	if done or paused or transition>0.0:return
	if case_id==5 and stage==1:
		if feet.distance_to(Vector2(78 if side_room else 607,225))<38:
			side_room=not side_room
			change_room()
			feet=Vector2(110 if side_room else 570,225)
			return
		if side_room:
			for j in 2:
				if feet.distance_to([Vector2(143,202),Vector2(500,295)][j])>35:continue
				if not replay and not (book.x.relics & (1<<j)):
					book.x.relics|=1<<j
					g.life.save()
				prompt()
				guide.text=book.t("Pasahero 8. Walang bayad. Kasama ng katiwala.","Passenger 8. Fare waived. With the caretaker.") if j==0 else book.t("Sa radyo, paulit-ulit ang tawag sa parola.","A voice keeps calling the lighthouse on the radio.")
				g.mission.sounds.play("paper")
			return
	if feet.distance_to(trail[step][0])>38:
		guide.text=book.t("Lumapit sa gintong ilaw.  ","Walk to the gold light.  ")+book.p(trail[step][1])
		return
	step+=1
	g.mission.sounds.play("knock" if case_id==7 else "paper",-4)
	if step==trail.size():
		if alternate and not replay:book.x.memories|=1<<[1,4,7].find(case_id)
		leave(true)
		return
	if not replay:
		book.x.trail=step
		g.life.save()
	if case_id==5 and step in [2,4]:
		change_room()
		g.mission.sounds.play("wind",-6,.73)
	else:prompt()

func free_at(at):
	var lower=182 if case_id==5 and stage==2 else 145
	if case_id==4:lower=176
	var upper=281 if case_id==5 and stage==2 else 319
	if at.x<62 or at.x>628 or at.y<lower or at.y>upper:return false
	for r in blocks:
		if r.grow(3).has_point(at):return false
	return true

func _process(dt):
	if done or paused:return
	clock+=dt
	transition=maxf(0.,transition-dt)
	var dir=g.ext.input.direction()
	var stride=dir*minf(.05,dt)*(165 if g.ext.input.sprint() else 112)
	moving=dir.length()>.1
	if moving:
		heading=g.HumanWalk.direction_row(dir)
		anim+=dt
		for delta in [Vector2(stride.x,0),Vector2(0,stride.y)]:
			if free_at(feet+delta):feet+=delta
	queue_redraw()

func box(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func glow(at,r,c):
	for j in range(10,0,-1):draw_circle(at,r*j*.1,Color(c,.053))
func candle(x,y):
	box(x-5,y+1,10,2,INK)
	box(x-2,y-9,4,10,WHITE)
	box(x-2,y-1,4,2,OAK)
	box(x-2,y-14,4,5,AMBER)
	box(x-1,y-16+sin(clock*8),2,6,WHITE)
	glow(Vector2(x,y-11),49+sin(clock*4+x)*3,AMBER)

func crate(x,y):
	box(x-6,y+1,48,5,NIGHT)
	box(x,y-33,37,36,INK)
	box(x+1,y-32,35,7,OAK.lightened(.18))
	for i in 5:box(x+2+i*7,y-24,6,25,OAK.darkened(.13*i))
	for h in [-22,-3]:box(x,y+h,37,3,OAK.lightened(.08))
	for dx in [2,32]:
		for h in [-21,-2]:box(x+dx,y+h,2,1,AMBER)
	draw_line(Vector2(x+3,y),Vector2(x+33,y-20),OAK.lightened(.12),3)

func cellar():
	box(0,0,688,384,NIGHT)
	var horizon=173 if stage==2 else 135
	for i in 11:
		for j in 23:
			var x=j*32-14*(i%2)
			var y=horizon-14*(i+1)
			var value=.03*((j*5+i*11)%8)
			box(x,y,31,13,ASH.darkened(.29+value))
			box(x,y,30,1,ASH.darkened(value))
			box(x+((j+3)*i)%23,y+4,4,2,INK)
	for j in 16:
		var y=horizon+j*13
		box(22,y,644,12,Color("353241") if stage==0 else ASH.darkened(.44))
		for k in 10:
			var x=23+k*70+(j%3)*18
			box(x,y,1,12,INK)
			box(x+3,y,65,1,ASH.darkened(.33))
			box(x+5+(k*j*7)%36,y+6,8,1,Color("17162780"))
	if stage==2:
		box(0,287,688,64,NIGHT)
		for x in range(65,657,122):
			draw_circle(Vector2(x,123),46,ASH)
			draw_circle(Vector2(x,123),39,INK)
			draw_circle(Vector2(x,123),36,NIGHT)
			box(x-36,124,72,50,NIGHT)
			for j in 7:box(x-31+j*10,110,3,64,INK)
			box(x-36,140,72,4,OAK)
			candle(x+41,166)
		# An iron ladder ends at the last hatch over the drain.
		for x in [548,583]:
			box(x,74,5,131,NIGHT)
			box(x+1,75,3,128,ASH)
			box(x+1,77,1,124,Color("a3947a"))
		for i in 12:
			box(551,80+i*11,33,4,INK)
			box(551,80+i*11,33,2,OAK.lightened(.29))
		box(536,60,64,17,NIGHT)
		box(535,72,66,5,OAK)
		for j in 4:box(545+j*13,61,4,10,AMBER)
		glow(Vector2(565,75),53,AMBER)
		for j in 55:box(fposmod(j*71+clock*11,688),288+(j*7)%36,4+j%22,1,Color("385260"))
	else:
		box(490,54,80,82,NIGHT)
		for j in 9:box(492+j*9,54,3,82,ASH.darkened(.24))
		for y in [56,88,123]:box(490,y,80,5,INK)
		for x in [62,273,453,611]:
			box(x-4,30,25,116,INK)
			box(x,32,17,112,OAK.darkened(.38))
			box(x+2,33,2,107,OAK)
			box(x-6,127,28,18,INK)
			box(x-4,127,24,3,OAK)
			candle(x+9,115)
		if stage==0:
			box(106,46,142,65,INK)
			for i in 18:box(110+i*7,51+i%4,5,54,ASH.lerp(OAK,(i%5)*.2))
			for y in [48,78,104]:box(106,y,142,5,OAK)
			for dx in [130,228]:box(dx,152,7,22,OAK.darkened(.25))
			box(121,129,120,37,INK)
			box(122,130,118,22,OAK)
			box(123,131,116,2,OAK.lightened(.35))
			box(124,154,114,10,OAK.darkened(.3))
			for j in 3:box(133+j*36,157,6,2,AMBER)
			if step==0:
				box(162,135,34,14,WHITE)
				for j in 4:box(166,137+j*3,21,1,OAK)
				draw_circle(Vector2(190,145),3,SEAL)
			candle(213,143)
		else:
			for i in 7:
				var x=92+i*15
				box(x,143,13,26,OAK)
				box(x,143,13,4,ASH)
				box(x+4,147,6,9,WHITE)
				box(x+7,150,1,4,SEAL)
		for j in 14:
			var x=59+41*j
			for k in 3:
				var h=9+19*absf(sin(k*3.7+j*18))
				box(x+3*k,31,1,h,Color("263033"))
				box(x+3*k-2,h+26,4,3,Color("3c4c40"))
		var ladder=344
		for side in [-1,1]:box(ladder+side*37,48,5,93,OAK)
		for i in 9:box(ladder-35,55+9*i,70,4,OAK.darkened(.4))
	for r in blocks:
		if r.position.x!=123 and r.position.x!=105:
			crate(r.position.x,r.end.y-5)
			crate(r.position.x+23,r.end.y-1)
	for side in [0,1]:
		for i in 13:box(i*5 if side==0 else 688-i*5,0,5,384,Color(.03,.05,.11,1.-i*.06))
	for i in 30:box((i*173)%648+20,50+fposmod(i*54-clock*4,240),1,1,Color("c0beb874"))

func pier():
	box(0,0,688,384,NIGHT)
	for j in 24:box(0,26+j*6,688,6,NIGHT.lerp(Color("854e54"),j/24.))
	draw_circle(Vector2(448,94),28,WHITE)
	glow(Vector2(448,94),69,AMBER)
	for j in 80:
		var x=j*9
		draw_circle(Vector2(x,121),13+11*sin(j*.48),INK)
	box(0,124,688,220,Color("264154"))
	for j in 155:
		var x=fposmod(j*97+clock*9,688)
		box(x,124+j%71,7+j%20,1,AMBER if absf(x-450)<36 else ASH)
	var by=147+2*sin(clock*1.8)
	for i in 7:
		var x=303+i*33
		draw_circle(Vector2(x,by-27),8,NIGHT)
		box(x-10,by-20,20,24,NIGHT)
		if step>0:candle(x+6,by-4)
	for j in 16:box(268+j*2,by+j,268-4*j,1,OAK if j==2 else NIGHT)
	for x in [283,511]:
		draw_line(Vector2(x,by-2),Vector2(x+9,by+18),OAK,3)
		draw_line(Vector2(x-17,by+19),Vector2(x+28,by+19),INK,3)
	for x in range(294,518,12):box(x,by+5,2,1,AMBER)
	for j in 11:box(330+j*15+sin(clock+j)*4,by+19+j%4*2,13,1,Color("964e38"))

	for i in 19:
		box(38,172+i*9,612,8,OAK.darkened(.32+i%4*.06))
		for j in 6:box(43+i%3*34+96*j,172+i*9,2,8,NIGHT)
	for x in [61,165,530,627]:
		box(x-6,139,12,44,INK)
		box(x-7,136,14,5,OAK)
	for x in [61,165,530,627]:
		for j in 3:box(x-7,147+j*3,14,2,Color("997556"))
		if x!=165:draw_line(Vector2(x,148),Vector2(x-36,163),OAK,2)
	box(161,115,9,21,NIGHT)
	box(162,118,7,14,AMBER if step else ASH)
	box(159,113,13,4,INK)
	if step>0:candle(165,136)
	crate(67,227)
	crate(564,255)

func _draw():
	if not book or done:return
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	if scenery:
		draw_texture_rect_region(scenery,Rect2(0,0,688,384),Rect2(0,0,688,384),Color("e7c9ac"))
		if case_id==7 and step==0:
			draw_arc(Vector2(161,198),4,0,TAU,12,WHITE,2)
			box(165,197,14,3,AMBER)
			box(175,199,3,5,AMBER)
		if case_id==7 and step==2:
			glow(Vector2(296,143),52,MINT)
			box(293,116,2,5,WHITE)
		if case_id==7:book.cast.paint(self,"Luz",Vector2(296,166),clock,43,0.,"idle",true)
		else:
			for i in 13:box((486 if step==0 else feet.x-17)+i*2,(109 if step==0 else feet.y-18)+sin(clock*4+i*.4)*2,2,4,Color("5dbdec"))
	elif case_id==4:pier()
	else:cellar()
	var p=trail[step][0]
	if case_id==5 and stage==1:
		var arch=Vector2(78 if side_room else 607,225)
		box(arch.x-14,153,28,72,INK)
		for d in [-1,1]:box(arch.x+d*14,154,3,70,ASH)
		box(arch.x-17,150,35,4,MINT)
		for j in 5:box(arch.x-15,211+j*3,30,1,ASH)
		glow(arch,37,MINT)
		if side_room:
			p=arch
			for j in 2:
				var point=[Vector2(143,202),Vector2(500,295)][j]
				box(point.x-9,point.y-31,18,12,WHITE)
				for k in 3:box(point.x-6,point.y-29+k*3,12,1,OAK)
				if not (book.x.relics & (1<<j)):glow(point,24,AMBER)
	glow(p,34,AMBER)
	draw_arc(p,16+sin(clock*3)*2,0,TAU,36,WHITE,1.5)
	box(p.x-1,p.y-6,3,12,WHITE)
	box(p.x-5,p.y-2,11,3,WHITE)
	draw_set_transform(feet*2,0,Vector2(2,.62))
	draw_circle(Vector2.ZERO,16,Color("080b16a1"))
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	if who!="":book.cast.paint(self,who,feet,clock,44 if who=="Luz" else 55,0.,"walk" if moving else "idle",true)
	else:
		glow(feet+Vector2(0,-23),64,AMBER)
		var f=g.HumanWalk.player_pose(g.avatar.texture,heading,anim,moving)
		var k=55./g.player_sprite_height()
		var at=feet-Vector2(32,g.frame_baseline(f))*k
		draw_texture_rect_region(g.avatar.texture,Rect2(at.round(),Vector2(64,64)*k),Rect2(f%4*64,floori(f/4.)*64,64,64))

	if scenery:
		for r in MEMORY_FURNITURE[case_id]:
			var cut:Rect2=r.grow_individual(2,21 if case_id==1 and r.position.y<220 else 1,2,3)
			draw_texture_rect_region(scenery,cut,Rect2(cut.position+Vector2(0,384),cut.size),Color("e7c9ac"))
	box(0,0,688,31,NIGHT)
	box(0,323,688,61,NIGHT)
	for y in [30,323]:box(125,y,438,1,OAK)
	if paused:box(0,31,688,292,Color("060e1977"))
	if transition>0:box(0,0,688,384,Color(.02,.04,.08,transition*1.9))
