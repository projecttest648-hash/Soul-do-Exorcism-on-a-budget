extends Control
## Common skill bar for the estate, tower and ritual encounters.
const PRICE=[10,14,16,20,0,24]
const DELAY=[2.4,5.,6.,8.,10.,12.]
const NAMES=["Ilag|Dodge","Tanglaw|Beacon","Asin|Salt","Kalasag|Ward","Hininga|Breathe"]
const UNIQUE={"Raketero":"Diskarte|Scrap kit","Albularyo":"Orasyon|Prayer","Drayber":"Busina|Horn","Maya":"Lunas|First aid","Nico":"Habol|Rush"}
var g
var field
var mode
var cool=[0.,0.,0.,0.,0.,0.]
var focus=0
var notice=""
var linger=0.
var label
var rush=0.
var slow=0.
var ward=0.
var dodge=0.
var vector=Vector2.ZERO
var point=Vector2.ZERO
var salt=0.
var flash=0.
var hurt=0.
var order=[0,1,2,3,4,5]
var ranks=[1,1,1,1,1,1]
var charging=false
var charge=0.
var swing=0.
var heavy=false
var chain=0
var chain_time=0.
var vitality=100
var maximum=100
var vulnerable=0.
var counter=0.
var casts=[0.,0.,0.,0.,0.,0.]
var hits=[]
var blows=0
var crits=0
var dealt=0
var best_chain=0
var started=-1.
var attack_clock=0.
var stun=0.
var resist=0.
var perfect=0.
var connected=false
var parried=false
var hit_dir=Vector2.RIGHT
var readout=-1
var redraw_in=0.
var stride=false
var slot_pad=false
var drain_lock=0.
const ICONS=[
	["   ##    ","  ##  ## "," ##  ##  ","##  ##   "," ##  ##  ","  ##  ## ","   ##    "],
	["   ###   ","  #   #  "," ####### ","  # * #  ","  #***#  ","  # * #  "," ####### "],
	["    *    ","   ***   ","  **#**  "," *#***** ","*********"," ####### ","  #####  "],
	["    #    "," ####### "," #  *  # "," # *** # ","  # * #  ","   # #   ","    #    "],
	["     ##  ","       # "," ######  ","         ","######## ","     #  #","      ## "],
	["    *    ","    #    ","  # # #  ","*##*#*##*","  # # #  ","    #    ","    *    "]]

# Five different silhouettes for the last slot, even after slot reordering.
const SPECIAL={
	"Raketero":["  ##  ## ","  ##  ## ","  ###### ","    **   ","   **    ","  ##     "," ##      "],
	"Albularyo":["    *    ","   # #   ","  # * #  "," # *** # ","  # * #  ","   # #   ","    *    "],
	"Drayber":["     #  *","    ##   "," ####*  *"," ###**   "," ####*  *","    ##   ","     #  *"],
	"Maya":["   ###   ","   #*#   ","####*####","#*******#","####*####","   #*#   ","   ###   "],
	"Nico":["  ***    ","    ##   ","     ##  "," ####### ","     ##  ","    ##   ","  ***    "]}
const COUNT=6
static func mount(parent,compact=false,game=null,arena=null,kind="estate"):
	var bar=new()
	bar.name="CombatSlots"
	bar.mouse_filter=Control.MOUSE_FILTER_STOP
	bar.focus_mode=Control.FOCUS_NONE
	bar.size=Vector2(360,66)
	bar.pivot_offset=Vector2(180,66)
	bar.position=Vector2(508,690)
	if compact:bar.scale=Vector2(.76,.76)
	bar.z_index=4
	parent.add_child(bar)
	if game:bar.setup(game,arena,kind)
	return bar

func cut(x,y,w,h,c,corner=3):
	draw_rect(Rect2(x+corner,y,w-2*corner,h),c)
	draw_rect(Rect2(x,y+corner,w,h-2*corner),c)
	draw_rect(Rect2(x+2,y+2,w-4,h-4),c)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	cut(0,3,180,30,Color("07101bad"),6)
	cut(0,0,180,31,Color("08101a"),6)
	cut(1,1,178,29,Color("4a667e"),5)
	cut(2,2,176,27,Color("112037"),4)
	for x in [2,176]:
		draw_rect(Rect2(x,8,2,15),Color("af8459"))
		draw_rect(Rect2(x,13,2,5),Color("ffe2a0"))
	for j in COUNT:
		var x=7+28*j
		cut(x,3,26,26,Color("050d19"),4)
		cut(x,3,26,25,Color("e7bc78" if j==focus else "365472"),4)
		cut(x+1,4,24,23,Color("394852"))
		cut(x+2,5,22,21,Color("080f1d"))
		cut(x+3,7,20,18,Color("0f1d29"))
		draw_rect(Rect2(x+4,22,18,2),Color("162b37"))
		draw_rect(Rect2(x+4,3,18,1),Color("ffd991" if j==focus else "607a99"))
		draw_rect(Rect2(x+4,26,18,1),Color("62757a"))


		if not g:continue
		var id=order[j]
		var ink=[Color("89e9cf"),Color("ffd371"),Color("d5e6fa"),Color("93bdff"),Color("9be99e"),Color("f0a3ad")][id]
		if cool[id]>0 or PRICE[id]>g.life.state.energy:ink=ink.darkened(.6)
		var pattern=ICONS[id] if id!=5 else SPECIAL[g.player_role]
		for r in 7:
			for k in 9:
				var cell=pattern[r][k]
				if cell==" ":continue
				var px=x+6+k*2
				var py=8+r*2
				draw_rect(Rect2(px,py+1,2,2),ink.darkened(.6))
				draw_rect(Rect2(px,py,2,2),ink.lightened(.36) if cell=="*" else ink)
		if cool[id]>0:draw_rect(Rect2(x+3,24,20.*clampf(1.-cool[id]/delay(id),0.,1.),2),Color("76dbbf"))
		else:
			for pip in ranks[id]:draw_rect(Rect2(x+4+pip*4,24,3,1),ink)
		if j==focus:draw_rect(Rect2(x,3,26,26),Color("f9d994"),false,1)
	if not g:return
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for j in COUNT:
		var caption=str(ceili(cool[order[j]])) if cool[order[j]]>0 else str(j+1)
		if cool[order[j]]>0:draw_rect(Rect2(21+56*j,16,38,30),Color("071326e8"))
		draw_string(ThemeDB.fallback_font,Vector2(14+56*j if cool[order[j]]>0 else 20+56*j,38 if cool[order[j]]>0 else 24),caption,HORIZONTAL_ALIGNMENT_CENTER if cool[order[j]]>0 else HORIZONTAL_ALIGNMENT_LEFT,52,18 if cool[order[j]]>0 else 12,Color.WHITE)
	var fill=clampf(g.life.state.energy/maxf(1.,g.life.cap()),0.,1.)
	draw_rect(Rect2(21,59,318,4),Color("301f32"))
	draw_rect(Rect2(21,59,roundf(318*fill),4),Color("f7bb78" if fill<.25 else "81ddc1"))

func setup(game,arena,kind):
	g=game
	mode=kind
	field=arena
	maximum=(150 if kind=="estate" and arena.boss else 100) if kind!="tower" else 125
	vitality=maximum
	order=g.vigil.estate.x.slots
	ranks=g.vigil.estate.x.ranks
	label=g.text(self,"",15,g.PAPER)
	label.position=Vector2(366,1)
	label.size=Vector2(294,62)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_stylebox_override("normal",g.style(Color("091822ed"),Color("526469"),0))
	refresh()

func name_for(i):
	var pair=UNIQUE[g.player_role] if i==5 else NAMES[i]
	return pair.split("|")[int(g.language=="en")]

func refresh():
	if readout!=int(g.life.state.energy):
		readout=int(g.life.state.energy)
		g.life.update_badge()
	var msg=name_for(order[focus])+"  Lv "+str(ranks[order[focus]])+"    ·    "+str(PRICE[order[focus]])+"  ⚡"
	if linger>0:msg=notice
	var caption=msg+"\n"+str(int(g.life.state.energy))+"  /  "+str(g.life.cap())+"    ·    "+("RB  /  R3" if slot_pad else "1 – 6")
	if label.text!=caption:label.text=caption
	redraw_in=.08
	queue_redraw()

func ready_now():
	if not is_instance_valid(field) or not is_instance_valid(g.modal) or get_parent()!=g.modal:return false
	if mode=="coast":return field.playing()
	if mode=="dojo":return not field.paused
	if mode=="estate":return not field.frozen and not field.done and field.banish<=0 and field.transform_time<=0
	return field.running if mode=="tower" else not field.done and field.frozen<=0

func _gui_input(e):
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
		focus=clampi(floori((e.position.x-12.)/56.),0,5)
		slot_pad=false
		if e is InputEventMouseButton:use(focus)
		else:refresh()

func delay(id):
	return DELAY[id]*(1.-.085*(ranks[id]-1))

func handle(e):
	var keyboard=e is InputEventKey and not e.echo
	var pad=e is InputEventJoypadButton
	if (keyboard and e.keycode==KEY_Z) or (pad and e.button_index==JOY_BUTTON_X) or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT):
		if e.pressed and ready_now() and not charging and swing<=0.:
			charging=true
			charge=0.
		elif not e.pressed and charging:
			charging=false
			if ready_now():strike()
		return true
	if (keyboard and e.pressed and e.keycode==KEY_C) or (pad and e.pressed and e.button_index==JOY_BUTTON_Y):
		if ready_now() and mode=="estate":
			if field.hearts<[4,3,2][g.vigil.prefs.danger] and g.life.remove_one("meal"):
				field.hearts+=1
				field.caption()
				g.mission.sounds.play("coffee")
				notice=g.life.t("Pagkain   +1 buhay","Meal   +1 life")
			else:notice=g.life.t("Kailangan ng pagkain o sugat","Need a meal and missing life")
			linger=1.
			refresh()
			return true
	if e is InputEventKey and e.pressed and not e.echo and e.keycode>=KEY_1 and e.keycode<=KEY_6:
		slot_pad=false
		use(e.keycode-KEY_1)
		return true
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK]:
		slot_pad=true
		g.ext.input.device=e.device
		if e.button_index==JOY_BUTTON_RIGHT_SHOULDER:
			focus=(focus+1)%COUNT
			linger=0
			refresh()
		else:use(focus)
		return true
	return false

func use(i):
	if not ready_now() or i<0 or i>=COUNT:return false
	focus=i
	i=order[i]
	linger=1.
	if cool[i]>0 or g.life.state.energy<PRICE[i]:
		notice=g.life.t("Nagpapalamig","Cooling down") if cool[i]>0 else g.life.t("Kulang ang lakas","Low energy")
		refresh()
		return false
	vector=g.ext.input.direction().normalized()
	if vector==Vector2.ZERO:vector=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][field.facing if mode=="coast" else g.facing]
	cool[i]=delay(i)
	casts[i]=.62
	g.life.state.energy-=PRICE[i]
	g.life.tiredness(0)
	notice=name_for(i)
	g.mission.sounds.play(["wind","bell145","paper","key","wind","eresa_piano"][i],-4,1.+i*.07)
	match i:
		0:
			parried=false
			dodge=.21+(.045 if g.player_role=="Drayber" else 0.)
		1:
			flash=.5
			slow=2.4
		2:
			point=position_in_room()
			salt=4.5
		3:ward=1.95+(.55 if g.player_role=="Albularyo" else 0.)
		4:g.life.tiredness(36.+3*(ranks[i]-1))
		5:
			match g.player_role:
				"Raketero":
					for k in 5:cool[k]=0.
					g.life.tiredness(12.)
				"Albularyo":
					ward=3.6
					g.life.fright(-15.)
				"Drayber":
					slow=5.
					flash=.48
				"Maya":
					if mode in ["dojo","coast"]:field.hearts=mini(4,field.hearts+1)
					elif mode=="estate":field.hearts=mini([4,3,2][g.vigil.prefs.danger],field.hearts+1)
					elif mode=="tower":field.possession=maxf(0.,field.possession-65.)
					else:field.grace=4.
					g.life.fright(-9.)
				"Nico":rush=5.
	if mode=="estate":field.caption()
	refresh()
	return true

func enemy_position():
	if mode=="estate":return field.stalker
	return field.ghost

func strike():
	var distance=position_in_room().distance_to(enemy_position())
	heavy=charge>=.58 and g.life.state.energy>=9
	if heavy:
		g.life.state.energy-=9
		g.life.tiredness(0.)
	swing=.42 if heavy else .25
	hit_dir=position_in_room().direction_to(enemy_position())
	if hit_dir==Vector2.ZERO:hit_dir=Vector2.RIGHT
	connected=distance<=(99 if heavy else 72)
	g.mission.sounds.play("arc189",-4,1.28 if not heavy else .75)
	if not connected:
		chain=0
		return
	chain=1 if chain_time<=0 else chain%3+1
	chain_time=1.3
	var weak=(salt>0. and point.distance_to(enemy_position())<50.) or slow>0.
	var multiplier=1.
	if mode=="estate" and field.boss:
		weak=[slow>0.,salt>0. and point.distance_to(enemy_position())<50.,heavy or chain==3][field.rank-1]
		multiplier=1.45 if weak else .48
	# Let the Collector finish a telegraphed attack between stagger windows.
	if resist<=0.:
		stun=(.88 if heavy else .32)*multiplier+(.55 if chain==3 else 0.)
		resist=stun+(.9 if mode=="estate" and field.boss else .35)
	var critical=chain==3 or counter>0 or (heavy and weak)
	var damage=int((18 if heavy else 8)*multiplier)
	if chain==3:damage+=12
	if critical:damage+=10 if g.player_role=="Nico" else 6
	if counter>0:damage+=15
	if g.player_role=="Raketero" and chain==3:g.life.tiredness(5)
	if g.player_role=="Maya" and critical:g.life.fright(-3.)
	if started<0.:started=attack_clock
	blows+=1
	crits+=int(critical)
	best_chain=maxi(best_chain,chain)
	dealt+=damage
	vitality=maxi(0,vitality-damage)
	var tag=("RIPOSTE " if counter>0 else "CRIT " if critical else "")+str(damage)
	hits.append([enemy_position()-Vector2(0,54),tag,.75,critical])
	counter=0.
	g.mission.sounds.play("counter189" if critical else "crack189",-3,1.22 if weak else .95)
	if vitality==0 and vulnerable<=0.:
		vulnerable=3.
		stun=3.
		resist=3.8
		g.mission.sounds.play("bell145",-5,1.32)
		if mode=="estate":
			field.pulse=0.
			field.wave=-1.
			field.phase="follow"
			field.timer=1.1
		if mode=="dojo" and not field.dummy:field.ghost=Vector2(501,207)
	if mode=="dojo":
		field.score+=damage
		if not field.dummy:field.ghost=(field.ghost+hit_dir*(40 if heavy else 14)).clamp(Vector2(118,146),Vector2(570,290))
	if mode=="tower":field.possession=maxf(0.,field.possession-(18 if heavy else 6))
	if chain==3:g.life.tiredness(4)
	notice=("×%d   "%chain)+(g.life.t("Mahinang bahagi","Weak spot") if weak else g.life.t("Malakas","Charged") if heavy else g.life.t("Tama","Hit"))
	linger=.75
	g.mission.sounds.play("knock",-3,1.+.1*chain)
	refresh()

func perfect_evade():
	if parried or dodge<=.085 or not stride:return
	parried=true
	perfect=.58
	counter=1.35
	g.life.tiredness(6.)
	notice=g.life.t("Eksaktong ilag!","Perfect dodge!")
	linger=.8
	g.mission.sounds.play("charm")
	refresh()

func position_in_room():
	if mode=="estate":return g.pos*field.S
	return field.hand if mode=="tower" else field.hero

func step_time(dt):
	attack_clock+=dt
	if vulnerable>0.:
		vulnerable=maxf(0.,vulnerable-dt)
		if vulnerable<=0.:vitality=maximum
	counter=maxf(0.,counter-dt)
	for i in 6:casts[i]=maxf(0.,casts[i]-dt)
	for h in hits:h[2]-=dt
	while not hits.is_empty() and hits[0][2]<=0:hits.pop_front()
	if charging:charge=minf(1.,charge+dt)
	for i in COUNT:cool[i]=maxf(0.,cool[i]-dt)
	for k in ["linger","rush","dodge","slow","ward","flash","hurt","salt","drain_lock","swing","stun","resist","chain_time","perfect"]:
		set(k,maxf(0.,get(k)-dt))
	redraw_in-=dt
	if redraw_in<=0 or readout!=int(g.life.state.energy):refresh()

func sprint():
	return rush>0 or (g.ext.input.sprint() and g.life.can_run())

func move_cost(dt,running,moved):
	stride=running and moved
	if stride and rush<=0:
		g.life.tiredness(-dt*(6.5 if 0 in g.life.state.skills else 10.))
		drain_lock=.6
	elif drain_lock<=0:g.life.tiredness(dt*4.)

func blocked():
	perfect_evade()
	return vulnerable>0 or ward>0 or (dodge>0 and stride)

func pace(enemy):
	if stun>0.:return 0.
	if salt>0 and enemy.distance_to(point)<50:return .18
	return .43 if slow>0 else 1.

func paint(canvas,p,elapsed):
	var center=p-Vector2(0,20)
	var accent={"Raketero":"ffce73","Maya":"fa8ca8","Nico":"af98ff","Drayber":"7dc7fc","Albularyo":"79ead6"}[g.player_role]
	show_hits(canvas,center,elapsed,Color(accent))
	if charging:
		canvas.draw_rect(Rect2(center-Vector2(20,42),Vector2(40,5)),Color("112131"))
		canvas.draw_rect(Rect2(center-Vector2(19,41),Vector2(minf(1.,charge/.58)*38,3)),Color(accent))
	if swing>0:
		var a=hit_dir.angle()
		var arc=(1.-swing/(.42 if heavy else .25))
		for j in 3:
			var radius=(66 if heavy else 45)+arc*17-j*4
			canvas.draw_arc(center,radius,a-1.+arc-.08*j,a+.15+arc,12,Color(Color(accent),1.-j*.28),2)
		if connected:
			var spot=enemy_position()-Vector2(0,22)
			for j in 8:canvas.draw_rect(Rect2(spot+Vector2.RIGHT.rotated(j*TAU/8)*(5+arc*22),Vector2(3,3)),Color(accent))
	if perfect>0.:
		canvas.draw_arc(center,25+46*(.58-perfect),0.,TAU,28,Color(.68,1.,1.,perfect),2)
	if stun>0.:
		for j in 3:
			var b=elapsed*5+TAU*j/3
			canvas.draw_rect(Rect2(enemy_position()+Vector2(13*cos(b),4*sin(b)-59),Vector2(3,3)),Color("ffdc89"))
	if salt>0:
		for i in 32:
			var dot=point+Vector2.from_angle(i*TAU/32.)*(47+i%4)
			canvas.draw_rect(Rect2(dot.round(),Vector2(2,2)),Color("f0e1bf"))
	if ward>0 or flash>0:
		canvas.draw_arc(p-Vector2(0,20),32+sin(elapsed*7)*2,0,TAU,30,Color("79fce9b0"),2.)
	if dodge>0 and stride:
		for i in 5:
			var a=p-vector*14+Vector2(-vector.y,vector.x)*(i-2)*6-Vector2(0,17)
			canvas.draw_line(a,a-vector*(24-i*3),Color("abf6ddab"),2)
	if hurt>0:
		canvas.draw_string(ThemeDB.fallback_font,p-Vector2(9,82-hurt*29),"−1",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ff8574"))

func show_hits(c,at,time,ink):
	var foe=enemy_position()
	var top=Vector2(foe.x-24,maxf(77.,foe.y-(89 if mode=="estate" else 68))).round()
	if mode=="coast":
		top.y=maxf(54.,foe.y-(70+10*field.stage))
	if mode!="coast" or not field.boss():
		c.draw_rect(Rect2(top,Vector2(48,6)),Color("120f1e"))
		c.draw_rect(Rect2(top+Vector2.ONE,Vector2(46,4)),Color("472638"))
		var width=roundf(46.*vitality/maximum)
		if width>0:
			c.draw_rect(Rect2(top+Vector2.ONE,Vector2(width,4)),Color("d45751"))
			c.draw_rect(Rect2(top+Vector2.ONE,Vector2(width,1)),Color("ffc477"))
		if vulnerable>0.:c.draw_rect(Rect2(top+Vector2.ONE,Vector2(46.*vulnerable/3.,4)),Color("84ebcf"))
	for h in hits:
		var pos=(h[0]+Vector2(11,-39*(.75-h[2]))).round()
		pos.x=clampf(pos.x,6.,649.)
		pos.y=clampf(pos.y,44.,324.)
		var tint=Color("ffd178") if h[3] else Color.WHITE
		tint.a=clampf(h[2]*5.,0,1)
		c.draw_string(ThemeDB.fallback_font,pos+Vector2(1,1),h[1],0,-1,11,Color(0,0,0,tint.a))
		c.draw_string(ThemeDB.fallback_font,pos,h[1],0,-1,11,tint)
	if counter>0.:c.draw_arc(at,25,-PI*.5,TAU*counter/1.35-PI*.5,24,Color("ffe574"),2.)
	if swing>0.:
		var p=1.-swing/(.42 if heavy else .25)
		var dir=hit_dir.rotated((p-.5)*1.6)
		var hand=at+dir*(12+12*sin(p*PI))
		c.draw_line(at+dir*6,hand,Color("2a1721"),6)
		c.draw_line(at+dir*6,hand,Color("eda775"),3)
		var side=dir.orthogonal()
		match g.player_role:
			"Raketero":
				c.draw_line(hand,hand+dir*19,Color("f4d48d"),3)
				c.draw_line(hand+dir*15-side*6,hand+dir*15+side*6,ink,3)
			"Drayber":
				var end=hand+hit_dir*24
				c.draw_line(hand,end,Color("9bb9cf"),4)
				c.draw_arc(end,6,dir.angle()+.8,dir.angle()+5.5,8,ink,3)
			"Maya":
				for j in 6:c.draw_line(hand,hand+dir.rotated((j-2.5)*.25)*21,ink,3)
			"Albularyo":
				for j in 10:c.draw_circle(hand+Vector2.from_angle(time*8+j*.628)*12,2,ink)
			"Nico":
				for j in [-1,1]:c.draw_line(at+side*j*12,hand+dir*27-side*j*8,ink,2)
	for i in 6:
		if casts[i]<=0:continue
		var u=1.-casts[i]/.62
		var col=Color(ink,1.-u)
		for j in (4 if g.vigil.prefs.low else 9):
			var dir=Vector2.from_angle(j*.698+u*.85)
			match i:
				0:c.draw_rect(Rect2((at-vector*(u*24+j*2)+dir*9).round(),Vector2(3,2)),col)
				1:c.draw_line(at+dir*16,at+dir*(32+u*54),Color(1,.89,.51,1.-u),2)
				2:c.draw_circle(point+dir*47*u-Vector2(0,19*sin(PI*u)),2,Color(1,1,1,1.-u))
				3:c.draw_line(at+dir*29,at+dir.rotated(.698)*29,Color(.62,.85,1.,1.-u),3)
				4:c.draw_rect(Rect2(at+Vector2(16*dir.x,16*dir.y-33*u),Vector2(2,4)),Color(.5,1.,.79,1.-u))
				5:c.draw_arc(at+dir*27*u,12+8*u,dir.angle(),dir.angle()+1.4,7,col,2)
