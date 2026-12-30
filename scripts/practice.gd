extends Control
# A sparring round borrows the avatar and restores the exact pre-round stats.
var book
var g
var slots
var paused=false
var hero=Vector2(273,228)
var ghost=Vector2(464,217)
var age=0.
var grace=1.
var hearts=4
var dummy=false
var variant=0
var score=0
var peak=0
var facing=2
var moving=false
var sprite
var stats=[]
func start(estate):
	book=estate
	g=book.g
	stats=[g.life.state.energy,g.life.state.fear,g.life.tired]
	g.life.tiredness(g.life.cap())
	sprite=g.avatar.texture
	size=Vector2(1376,768)
	mouse_filter=Control.MOUSE_FILTER_STOP
	slots=preload("res://scripts/combat_slots.gd").mount(self,false,g,self,"dojo")
	restore_on_exit()
func restore_on_exit():
	tree_exiting.connect(reset)
func reset():
	if stats.is_empty() or not is_instance_valid(g):return
	g.life.state.energy=stats[0]
	g.life.state.fear=stats[1]
	g.life.tired=stats[2]
	stats=[]
	g.life.update_badge()
func handle(e):
	var pad=e is InputEventJoypadButton and e.pressed
	var key=e is InputEventKey and e.pressed and not e.echo
	if not paused and ((key and e.keycode==KEY_T) or (pad and e.button_index==JOY_BUTTON_LEFT_SHOULDER)):
		variant=(variant+1)%4
		dummy=variant==1
		ghost=Vector2(421,223)
		grace=1.
		slots.vitality=slots.maximum
		slots.vulnerable=0.
		slots.stun=0.
		queue_redraw()
		return true
	if (key and e.keycode==KEY_ESCAPE) or (pad and e.button_index==JOY_BUTTON_B):
		reset()
		if slots.dealt>0:
			var ledger=book.town.d
			ledger.duels+=1
			ledger.best=maxi(ledger.best,maxi(peak,score))
			g.life.save()
		book.loadout()
	elif (key and e.keycode in [KEY_P,KEY_ENTER]) or (pad and e.button_index==JOY_BUTTON_START):
		paused=not paused
		slots.charging=false
		queue_redraw()
	return key or pad
func _process(delta):
	if paused or g.modal!=self:return
	var dt=minf(.05,delta)
	age+=dt
	slots.step_time(dt)
	var move=g.ext.input.direction()
	if slots.dodge>0:move=slots.vector
	var prev=hero
	hero=(hero+move.normalized()*dt*(260 if slots.dodge>0 else 157 if slots.sprint() else 103)).clamp(Vector2(118,146),Vector2(570,290))
	moving=hero!=prev
	if moving:facing=g.HumanWalk.direction_row(move)
	slots.move_cost(dt,slots.sprint(),moving)
	if slots.dodge>0:slots.stride=moving
	var target=hero
	var pace=54.
	if variant==2:
		target+=Vector2(17*sin(age*4),14*cos(age*4))
		pace=91.
	if variant==3:
		var phase=fposmod(age,2.5)
		pace=0. if phase<1.4 else 183. if phase<1.92 else 40.
	if not dummy:ghost=ghost.move_toward(target,dt*pace*slots.pace(ghost)*(.25 if slots.perfect>0 else 1.))
	grace-=dt
	if not dummy and ghost.distance_to(hero)<22 and grace<=0. and not slots.blocked():
		hearts-=1
		slots.hurt=.55
		ghost=Vector2(520 if hero.x<344 else 165,209)
		grace=1.
		if hearts==0:
			peak=maxi(peak,score)
			score=0
			hearts=4
	queue_redraw()
func _draw():
	var font=ThemeDB.fallback_font
	draw_rect(Rect2(0,0,1376,768),Color("071421ec"))
	draw_string(font,Vector2(0,87),book.t("PAGSASANAY","SPARRING")+"    ·    "+str(score)+"    /    "+book.t("Buhay","Life")+"   "+str(hearts)+" / 4",HORIZONTAL_ALIGNMENT_CENTER,1376,25,Color("ffd183"))
	draw_string(font,Vector2(0,657),book.t("Z / X   Hampas      1–6   Kakayahan      P / Start   Hinto      Esc / B   Bumalik","Z / X   Strike      1–6   Skills      P / Start   Pause      Esc / B   Back"),HORIZONTAL_ALIGNMENT_CENTER,1376,18,Color.WHITE)
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	draw_rect(Rect2(90,64,508,244),Color("473542"))
	for j in 18:
		draw_rect(Rect2(94,68+13*j,500,12),Color("583e39") if j%2==0 else Color("60423c"))
		for k in 5:draw_rect(Rect2(106+104*k+posmod(j*43,88),68+13*j,1,12),Color("382c32"))
	draw_rect(Rect2(112,86,464,200),Color("c6935d"),false,2)
	for r in [56,60,86]:draw_arc(Vector2(344,186),r,0,TAU,64,Color("c0814f"),1)
	for x in [104,584]:
		draw_rect(Rect2(x-9,65,18,238),Color("281e28"))
		draw_rect(Rect2(x-6,66,12,236),Color("754737"))
		draw_rect(Rect2(x-4,66,2,236),Color("aa6741"))
		for y in [78,278]:
			draw_rect(Rect2(x-10,y,20,6),Color("32232d"))
			draw_rect(Rect2(x-9,y+2,18,2),Color("be854e"))
	for x in [206,482]:
		draw_rect(Rect2(x-25,65,50,46),Color("2a1d29"))
		draw_rect(Rect2(x-23,66,46,43),Color("8c5742"))
		draw_rect(Rect2(x-21,68,42,39),Color("456079"))
		for i in 6:draw_rect(Rect2(x-21,68+i*6,42,3),Color("243647"))
		for i in 5:draw_rect(Rect2(x-21+i*9,68,3,39),Color("312532"))
		draw_rect(Rect2(x-27,108,54,3),Color("ba7e50"))
		for i in 5:draw_rect(Rect2(x-21+i*9,114,5,36-i*3),Color("84b7db0d"))
	for side in [-1,1]:
		var p=Vector2(344+side*231,87)
		draw_rect(Rect2(p.x-6,p.y-16,12,19),Color("fba559"))
		for j in 5:draw_circle(p,13+6*j,Color("ffce6b11"))
		for i in 3:draw_rect(Rect2(p.x-5,p.y-12+i*7,10,1),Color("9a562e"))
		draw_rect(Rect2(p.x-6,p.y-16,12,2),Color("30202b"))
		draw_rect(Rect2(p.x-6,p.y+2,12,2),Color("30202b"))
		draw_rect(Rect2(p.x-1,p.y+4,2,6),Color("bd4933"))
	for actor in [hero,ghost]:
		draw_rect(Rect2(actor.x-12,actor.y-2,24,5),Color("26182490"))
	if dummy:
		draw_rect(Rect2(ghost.x-3,ghost.y-59,6,59),Color("875035"))
		draw_rect(Rect2(ghost.x-22,ghost.y-35,44,6),Color("a26a3f"))
		for j in 6:draw_circle(ghost-Vector2(0,39),18-3*j,Color("e3b37a") if j%2==0 else Color("963c39"))
	else:
		if variant==3 and fposmod(age,2.5)<1.4:draw_dashed_line(ghost,hero,Color("f19b7b"),1,5)
		book.cast.paint(self,["Maniningil","","Luz","Isabel"][variant],ghost,age,64,0.,"idle")
	var stats_line="T / LB    "+["Maniningil",book.t("Puntirya","Dummy"),"Luz","Isabel"][variant]+"     ·     "+book.t("Tama","Hits")+" %d     ·     Crit %d     ·     Combo ×%d     ·     DPS %.1f"%[slots.blows,slots.crits,slots.best_chain,float(slots.dealt)/maxf(1.,slots.attack_clock-maxf(0.,slots.started))]
	draw_string(font,Vector2(0,58),stats_line,HORIZONTAL_ALIGNMENT_CENTER,688,10,Color("9ce0c4"))
	var pose=g.HumanWalk.player_pose(sprite,facing,age,moving)
	draw_texture_rect_region(sprite,Rect2(hero.x-32,hero.y-60,64,64),Rect2((pose%4)*64,floori(pose/4.)*64,64,64))
	slots.paint(self,hero,age)
	if paused:
		draw_rect(Rect2(90,64,508,244),Color("121021bc"))
		draw_string(font,Vector2(0,190),book.t("HINTO   ·   P / Start","PAUSED   ·   P / Start"),HORIZONTAL_ALIGNMENT_CENTER,688,16,Color.WHITE)
