extends Node2D
var shade_power=1.:
	set(value):
		if not is_equal_approx(value,shade_power):queue_redraw()
		shade_power=value
func b(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),Color(c))
func _draw():
	for j in 3:b(-35+j,-4-j,70-j*2,6,Color(.04,.07,.10,.27*shade_power))
	preload("res://scripts/pasada_art.gd").paint(self,5,0.,71.)
