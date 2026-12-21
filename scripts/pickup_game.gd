
extends RefCounted
# Replace the red guard with the actual player for three alternating possessions.
var g
var life
var active:=false
var team:=0
var cpu:=0
var plays:=0
var clock:=0.0
var charging:=false
var charge:=0.0
var action:=""
var flight:=0.0
var start:Vector2
var target:Vector2
var scored:=false
var board:Label
var game
var hidden:Array
var elapsed:=0.0
var assist:=false
var rounds:=6
var league_game=false
var jump=0.0
var guarded=false
var rebound=false
var rival:=0.0

func t(a,b) -> String:return life.t(a,b)
func offer():
	if active or g.world.kind!="court":return
	if not g.street_game.visible:
		life.toast(t("Bumalik mula 6 AM hanggang bago mag-12 PM.","Come back between 6 AM and noon."))
		return
	var v=g.mission.card(t("Laro sa umaga","Morning pickup")+"    /    5 v 5",780)
	g.text(v,t("Pula ang koponan mo. Lima hanggang pitong tira bawat koponan. Lumapit sa ring sa kanan gamit ang WASD. I-hold ang Space at bitawan sa 65–85%. Pindutin ang E para sa pasa at balik. Kapag depensa, sundan ang may bola.","You play for red. Five to seven shots per team. Move toward the right hoop with WASD. Hold Space and release at 65–85%. E for a give-and-go. Guard the ball on defense."),18)
	g.text(v,t("Unang panalo bawat araw","First win each day")+"    ₱180   ·   25 XP",17,g.MINT)
	g.button(v,t("Sumali","Play"),begin,true)
	g.button(v,t("Liga","League"),league)
	g.button(v,t("Bumalik","Back"),g.close_modal)

func begin(tournament=false):
	if active or g.world.kind!="court" or not g.street_game.visible:return
	g.close_modal()
	league_game=tournament
	rounds=(8+g.city.s.round if league_game else 5)+g.ext.x.hard
	var colors=[Color("#ffb6a1"),Color("#94dcff"),Color("#ffee9c")]
	g.avatar.modulate=colors[g.city.s.jersey] if tournament else Color.WHITE
	game=g.street_game
	active=true
	hidden=[]
	for node in g.ui.get_children():
		if node is Control and node.visible:
			hidden.append(node)
			node.hide()
	board=g.text(g.ui,"",18,g.GOLD)
	board.add_theme_stylebox_override("normal",g.style(Color("#10232afa"),g.MINT,10))
	board.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	board.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	g.place(board,Rect2(126,28,1124,70))
	team=0
	cpu=0
	plays=0
	elapsed=0
	game.players[0].hide()
	game.players[0].shade.hide()
	possession(true)

func possession(red:bool):
	action="red" if red else "blue"
	clock=10.0 if red else 4.4
	charge=0
	charging=false
	assist=false
	jump=0.0
	guarded=false
	rebound=false
	if not red:rival=randf()
	if red:
		g.pos=game.center/SCALE
		g.facing=2
		g.update_sprite(false)
const SCALE=Vector2(6.88,3.84)

func handle(e):
	if e.keycode==KEY_ESCAPE and e.pressed:finish(false)
	elif action=="blue" and e.pressed and e.keycode in [KEY_SPACE,KEY_E] and not guarded:
		guarded=true
		var dist=(g.pos*SCALE).distance_to(game.players[game.ball_handler].position)
		if dist<38 and e.keycode==KEY_E and clock>.7:
			g.city.s.steals+=1
			rival=2
			clock=0
		elif dist<59 and e.keycode==KEY_SPACE and clock<1.35:
			g.city.s.blocks+=1
			jump=.46
			rival=2
	elif action=="red":
		if e.keycode==KEY_SPACE:
			if e.pressed:charging=true
			elif charging:shoot()
		elif e.keycode==KEY_E and e.pressed and not charging:
			start=game.ball.position
			target=game.players[2].position-Vector2(0,13)
			flight=0
			action="pass"
			g.mission.sounds.play("ball")

func hoop(sign_x:int)->Vector2:
	return game.center+Vector2(sign_x*game.rim.x,game.rim.y)
func shoot():
	var dist:float=(g.pos*SCALE).distance_to(game.center+Vector2(game.rim.x,0))
	var tolerance:=.1+(.06 if assist else 0.0)-(.05 if dist>156 else 0.0)
	scored=absf(charge-.75)<=tolerance and dist<218
	if scored and dist<40:
		jump=.55
		g.city.s.dunks+=1
	start=g.pos*SCALE+Vector2(6,-21)
	target=hoop(1)
	flight=0
	charging=false
	action="throw"
	g.mission.sounds.play("ball")
func tick(dt:float):
	elapsed+=dt
	var input:Vector2=g.ext.input.direction()
	var hero:Vector2=(g.pos*SCALE+input*dt*99).clamp(game.center-Vector2(195,81),game.center+Vector2(195,81))
	g.pos=hero/SCALE
	if input!=Vector2.ZERO:
		g.facing=g.HumanWalk.direction_row(input)
		g.anim+=dt*1.4
	g.update_sprite(input!=Vector2.ZERO)
	jump=maxf(0,jump-dt)
	g.avatar.position.y=-sin(PI*jump/.55)*26
	var blue:=action=="blue" or action=="opp"
	game.update_game((13.0+7.0*(1.0-clock/4.4)) if action=="blue" else (21.0 if blue else 7.7+sin(elapsed)*1.22),dt,hero)
	var ball=game.ball
	if action=="red":
		clock-=dt
		if charging:charge=fmod(charge+dt*.83,1.12)
		ball.position=hero+Vector2(9,-4-absf(sin(elapsed*8))*10)
		if int(elapsed*2.55)!=int((elapsed-dt)*2.55):g.mission.sounds.play("ball",-9)
		if clock<=0:
			charge=0
			shoot()
	elif action=="blue":
		clock-=dt
		var carrier=game.players[game.ball_handler]
		if clock<=0:
			var room=clampf(hero.distance_to(carrier.position)/100.0,.0,1.0)
			scored=rival<.1+room*.48+.105*g.ext.x.hard
			start=carrier.position-Vector2(0,16)
			target=hoop(-1)
			flight=0
			action="opp"
	else:
		var passing:=action in ["pass","return"]
		flight=minf(1,flight+dt/(.38 if passing else .87))
		if action=="return":target=hero-Vector2(0,11)
		ball.position=start.lerp(target,flight)-Vector2(0,4*flight*(1-flight)*(20 if passing else 52))
		if not passing and not scored:ball.position+=Vector2(21 if blue else -21,12)*flight
		if flight>=1:
			g.mission.sounds.play("ball")
			if action=="pass":
				action="return"
				start=ball.position
				flight=0
			elif action=="return":
				assist=true
				action="red"
			elif blue:
				if scored:cpu+=2
				plays+=1
				if plays>=rounds:
					finish(true)
					return
				possession(true)
			else:
				if scored:
					team+=2
					g.city.s.points+=2
				elif not rebound and hero.distance_to(game.center+Vector2(game.rim.x,0))<45:
					g.city.s.boards+=1
					rebound=true
					action="red"
					clock=3.5
					charge=0
					return
				possession(false)
	if not blue or action=="opp":
		game.ball_shadow.position=Vector2(ball.position.x,hero.y)
		ball.z_index=398
		ball.spin(elapsed*7.1)
	var guide:String=t("E agaw    Space supalpal","E steal    Space block") if blue else t("Kanan   /   E pasa   /   Space 65–85%","Right hoop   /   E pass   /   Space 65–85%")
	board.text="%s   %d  ·  %d   %s      /      %d / %d      /      %ds       %s       %d%%     Esc"%[t("Pula","Red"),team,cpu,t("Asul","Blue"),plays+1,rounds,ceili(clock),guide,int(charge*100)]
	board.add_theme_color_override("font_color",g.MINT if charging and absf(charge-.75)<=.1 else g.GOLD)
func finish(complete:bool):
	active=false
	g.avatar.modulate=Color.WHITE
	g.avatar.position=Vector2.ZERO
	for node in hidden:
		if is_instance_valid(node):node.show()
	hidden=[]
	board.queue_free()
	game.players[0].show()
	game.players[0].shade.show()
	g.update_world()
	if not complete:return
	var won:=team>cpu
	if league_game:
		if won:
			g.city.s.wins+=1
			g.city.s.round+=1
			if g.city.s.round>=3:
				g.city.s.round=0
				g.city.s.cups+=1
				g.coins+=1200
				life.earn(100,5,"Coach Ed")
		elif team<cpu:
			g.city.s.losses+=1
			g.city.s.round=0
	var prize:=won and int(life.state.hoops)==0
	if won:
		life.state.wins+=1
		g.ext.award("win")
	if prize:
		life.state.hoops=1
		g.coins+=180
		life.earn(25,2,"Coach Ed")
	life.tiredness(-22)
	life.hours(1)
	life.save()
	g.info("%d   /   %d"%[team,cpu],(t("Panalo!","You win!") if won else (t("Tabla.","Draw.") if team==cpu else t("Bawi sa susunod.","Better luck next time.")))+("    ₱180   ·   25 XP" if prize else ""),g.close_modal)

func league():
	var s=g.city.s
	var v=g.mission.card(t("Liga ng San Isidro","San Isidro League"),762)
	g.text(v,t("Yugto %d/3    Panalo %d    Talo %d    Kampeon %d","Round %d/3    Wins %d    Losses %d    Cups %d")%[1+s.round,s.wins,s.losses,s.cups],19,g.GOLD)
	g.text(v,"PTS %d    STL %d    BLK %d    REB %d    DUNK %d"%[s.points,s.steals,s.blocks,s.boards,s.dunks],18,g.MINT)
	g.text(v,t("Umaga sa court. E para umagaw. Space para sumupalpal sa huling segundo. Lumapit sa ring pagkatapos sumablay. Tatlong panalo para sa ₱1,200.","Mornings at the court. E steals, Space blocks in the last second. Stay under the rim for a rebound. Win three rounds for ₱1,200."),17)
	for i in 3:g.button(v,["Tondo Alab","Pasig Agos","Maynila Ginto"][i],choose_team.bind(i),s.team==i).disabled=s.round!=0
	g.button(v,t("Maglaro","Play"),begin.bind(true),true).disabled=g.world.kind!="court" or not is_instance_valid(g.street_game) or not g.street_game.visible
	g.button(v,t("Isara","Close"),g.close_modal)
func choose_team(i):
	g.city.s.team=i
	g.city.s.jersey=i
	life.save()
	league()
