extends Control
## The six sockets are reserved for a later loadout. Never steal gameplay focus.
const COUNT=6
static func mount(parent,compact=false):
	var bar=new()
	bar.name="CombatSlots"
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	bar.focus_mode=Control.FOCUS_NONE
	bar.size=Vector2(360,66)
	bar.pivot_offset=Vector2(180,66)
	bar.position=Vector2(508,690)
	if compact:bar.scale=Vector2(.76,.76)
	bar.z_index=4
	parent.add_child(bar)
	return bar

func cut(x,y,w,h,c,corner=3):
	draw_rect(Rect2(x+corner,y,w-2*corner,h),c)
	draw_rect(Rect2(x,y+corner,w,h-2*corner),c)
	draw_rect(Rect2(x+2,y+2,w-4,h-4),c)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	cut(0,3,180,30,Color("07101bad"),6)
	cut(0,0,180,31,Color("08101a"),6)
	cut(1,1,178,29,Color("806448"),5)
	cut(2,2,176,27,Color("182d34"),4)
	for x in [2,176]:
		draw_rect(Rect2(x,8,2,15),Color("af8459"))
		draw_rect(Rect2(x,13,2,5),Color("ffe2a0"))
	for j in COUNT:
		var x=7+28*j
		cut(x,3,26,26,Color("050d19"),4)
		cut(x,3,26,25,Color("ae8757"),4)
		cut(x+1,4,24,23,Color("394852"))
		cut(x+2,5,22,21,Color("080f1d"))
		cut(x+3,7,20,18,Color("0f1d29"))
		draw_rect(Rect2(x+4,22,18,2),Color("162b37"))
		draw_rect(Rect2(x+4,3,18,1),Color("ffd991"))
		draw_rect(Rect2(x+4,26,18,1),Color("62757a"))
		for dx in [2,22]:
			for y in [5,24]:
				draw_rect(Rect2(x+dx,y,2,2),Color("a67a50"))
				draw_rect(Rect2(x+dx,y,1,1),Color("ffe8ad"))
