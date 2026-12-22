extends Node2D
## Secondary movement in the player's local pixel space. Does not move their feet.
var game
var height=52.
var time=0.
var left=0.
var motion=""
var rest=0.
var pant=false
var fear=false
var active=false
var breath=0.
func setup(g,h):
	game=g
	height=h
	scale=Vector2.ONE*h/50.
	z_index=5

func perform(action):
	motion=action
	left=.82
	active=true
	queue_redraw()

func _process(dt):
	if game==null or game.closing or not is_instance_valid(game.actor) or game.actor!=get_parent():return
	rest-=dt
	if rest>0:return
	var stride=.08 if game.vigil.prefs.low else .045
	dt=stride-rest
	rest=stride
	time+=dt
	var state=game.life.state
	var fight=is_instance_valid(game.modal) and game.modal.name=="EresaHunt"
	if fight and game.modal.frozen:return
	var tired=state.energy<18
	fear=state.fear>70
	var hit=game.world.wild and game.world.wild.watch and game.world.wild.watch.blink>0.
	if left>0.:left=maxf(0.,left-dt)
	var should=tired or fear or left>0 or hit
	if active or should:
		active=should
		pant=tired
		if not fight:
			breath=sin(time*8.) if tired else 0.
			game.avatar.position=Vector2(roundf(sin(time*36.)*2) if hit else 0.,roundf(1.+breath*2.) if tired else 0.)
			if left>0 and motion=="talk":game.avatar.position.y+=roundf(2*sin(left*15.))
			game.avatar.modulate=Color("ffab96") if hit else Color.WHITE
		queue_redraw()

func _draw():
	if not game or not active:return
	var side=-1 if game.facing==1 else 1
	if pant or fear:
		for j in 2:
			var u=fposmod(time*.98+j*.51,1.)
			if fear:draw_rect(Rect2(12*side,-42+14*u,2,4),Color(.64,.88,.98,1.-u))
			if pant:draw_circle(Vector2(side*(11+11*u),-32-u*10),2.+u,Color(.81,.93,.97,(1.-u)*.55))
	if left<=0:return
	var u=sin(left*PI/.82)
	draw_set_transform(Vector2(13*side,roundf(-17-11*u)),0,Vector2(side,1))
	draw_line(Vector2(-6,5),Vector2(2,0),Color("241c26"),5)
	draw_line(Vector2(-6,5),Vector2(2,0),Color("dfa56e"),3)
	if motion=="talk":return
	if motion in ["sip","eat","cell"]:
		draw_set_transform(Vector2(12*side,roundf(-18-16*u)),-.37*u*side if motion=="sip" else 0.,Vector2(side,1))
		if motion=="sip":
			draw_rect(Rect2(1,-7,9,10),Color("2c1e21"))
			draw_rect(Rect2(2,-6,7,8),Color("9fdada"))
			draw_rect(Rect2(2,-7,7,2),Color("56392b"))
			draw_rect(Rect2(9,-5,4,6),Color("9fdada"),false,1)
		elif motion=="eat":
			draw_circle(Vector2(5,-2),6,Color("74381e"))
			draw_circle(Vector2(5,-3),5,Color("eeb358"))
			for i in 3:draw_rect(Rect2(2+2*i,-6,1,3),Color("fff4a0"))
		else:
			draw_rect(Rect2(2,-10,7,13),Color("183444"))
			draw_rect(Rect2(3,-8,5,8),Color("80e9bc"))
			draw_rect(Rect2(4,-12,3,2),Color("d3b775"))
		return
	var paper=motion=="clue"
	draw_rect(Rect2(0,-7,11,13),Color("101b28"))
	draw_rect(Rect2(1,-6,9,11),Color("ffe2aa") if paper else Color("375660"))
	if paper:
		for row in 3:draw_rect(Rect2(2,-4+2*row,6,1),Color("956141"))
		draw_circle(Vector2(7,2),1.5,Color("b65135"))
	elif motion=="radio":
		draw_rect(Rect2(1,-14,2,9),Color("131723"))
		for row in 3:draw_rect(Rect2(3,-2+row*2,5,1),Color("78c8ba"))
	else:
		draw_circle(Vector2(6,0),4,Color("131723"))
		draw_circle(Vector2(6,0),2,Color("fcce73") if motion=="lamp" else Color("9ee2ef"))
		if u>.8 and game.vigil.prefs.flash:
			for j in 5:draw_circle(Vector2(6,0),5+3*j,Color(.8,.97,1.,.09))
	draw_rect(Rect2(-1,1,4,4),Color("e9b179"))
