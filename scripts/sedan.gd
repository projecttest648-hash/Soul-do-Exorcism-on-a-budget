extends Node2D
var shade_power=1.:
	set(value):
		if not is_equal_approx(value,shade_power):queue_redraw()
		shade_power=value
func b(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),Color(c))
func _draw():
	for j in 3:b(-35+j,-4-j,70-j*2,6,Color(.04,.07,.10,.27*shade_power))
	b(-34,-17,67,12,"122132")
	b(-32,-20,62,14,"8d3b32")
	b(-23,-24,41,8,"762c2a")
	b(-18,-29,29,3,"c76443")
	b(-21,-27,36,8,"192737")
	b(-18,-26,11,6,"446782")
	b(-5,-26,14,6,"517d92")
	for i in 7:b(10+i,-26+i,6,1,"81a4b5")
	b(-30,-19,60,2,"ed9954")
	b(-30,-16,60,4,"bf5035")
	b(-29,-12,59,2,"8b392d")
	b(-33,-9,66,2,"b2bbc0")
	b(-32,-16,5,3,"ff7256")
	b(27,-16,6,4,"ffe6a1")
	b(-6,-17,1,9,"632d29")
	for x in [-20,19]:
		draw_circle(Vector2(x,-6),7,Color("151e2c"))
		draw_circle(Vector2(x,-6),4,Color("909fa5"))
		draw_circle(Vector2(x,-6),2,Color("3c5059"))
