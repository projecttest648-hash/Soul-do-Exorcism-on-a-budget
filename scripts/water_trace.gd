extends Node2D
## This face exists only as broken scanlines within a puddle.
var life=0.0
var span=5.0
func show_at(at):
	position=at
	z_index=6
	life=span
func tick(dt):
	if life<=0:return
	life=maxf(0,life-dt)
	queue_redraw()
func _draw():
	if life<=0:return
	var a=smoothstep(0,.9,life)*smoothstep(0,.7,span-life)
	for y in range(-12,13):
		var width=roundi(33*sqrt(1-y*y/169.0))
		var x=roundi(1.7*sin(y*1.3+life*7)+.8*sin(y*2.6))
		draw_rect(Rect2(-width,y,width*2,1),Color(.025,.14,.21,a*.46))
		if y%4==0:draw_rect(Rect2(-width+x,y,width*.48,1),Color(.62,.84,.87,a*.5))
		if absi(y)>10:continue
		var r=11-absi(y)/2.0
		draw_rect(Rect2(x-r,y,r*2,1),Color(.04,.15,.19,a*.94))
		if y<-5:
			draw_rect(Rect2(x-r+1,y,2*r-2,1),Color(.45,.88,.81,.57*a))
		elif y<7:
			var f=mini(6,y+6)
			draw_rect(Rect2(x-f,y,2*f,1),Color(.7,.97,.82,a*.76))
			if y in [1,2,3]:
				for sx in [-4,1]:draw_rect(Rect2(x+sx,y,3,1),Color(.02,.1,.18,a))
			if y==-2:draw_rect(Rect2(x-1,y,2,2),Color(.04,.11,.13,a))
	for j in 3:
		var u=fposmod(life*.9+j*.33,1)
		draw_set_transform(Vector2(-9+j*7,1),0,Vector2(1,.27))
		draw_arc(Vector2.ZERO,u*24,0,TAU,24,Color(.81,.97,1,.47*u*a),1.6)
	draw_set_transform(Vector2.ZERO)
