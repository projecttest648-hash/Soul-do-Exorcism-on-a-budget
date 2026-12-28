extends Control
## Runs inside the recovery card, independent of the physical ward and its collision.
signal finished
const Bed=preload("res://scripts/bedside.gd")
const Walk=preload("res://scripts/human_walk.gd")
var age=0.
var bed
var staff
var layer
var sent=false
var c
func start(owner):
	c=owner
	clip_contents=true
	custom_minimum_size=Vector2(668,264)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	layer=Node2D.new()
	layer.scale=Vector2.ONE*2.
	add_child(layer)
	layer.draw.connect(hall)
	bed=Bed.new()
	bed.room=preload("res://scripts/operating_theatre.gd").patient_profile(c.g,c.x.treatment!="assist")
	bed.profile=bed.resting_profile()
	bed.accent="468984"
	layer.add_child(bed)
	bed.set_process(false)
	staff=Walk.new(Walk.Look.LITA,58)
	layer.add_child(staff)
	staff.draw.connect(coat)

func coat():
	staff.draw_rect(Rect2(-9,-53,17,6),Color("f3fcfa"))
	staff.draw_rect(Rect2(-2,-52,3,4),Color("358b88"))
	staff.draw_rect(Rect2(-7,-31,14,13),Color("86c9c6"))
	staff.draw_line(Vector2(3,-28),Vector2(23,-26),Color("84c9cc"),5.)
	staff.draw_rect(Rect2(21,-28,5,5),Color("e6f5f5"))

func hall():
	var n=layer
	n.draw_rect(Rect2(0,0,400,132),Color("203948"))
	for x in range(0,390,26):
		for i in 3:n.draw_rect(Rect2(x,80+i*17,25,16),Color("65868c").darkened(i*.07))
		n.draw_rect(Rect2(x,5,25,68),Color("405d6a"))
	n.draw_rect(Rect2(0,47,400,5),Color("79b7b3"))
	for x in [24,137,261]:
		n.draw_rect(Rect2(x,14,73,64),Color("1b3240"))
		for side in 2:
			var dx=x+3+34*side
			n.draw_rect(Rect2(dx,17,32,60),Color("63828d"))
			n.draw_rect(Rect2(dx+4,22,24,22),Color("243f50"))
			n.draw_rect(Rect2(dx+5,23,22,19),Color("355568"))
			n.draw_rect(Rect2(dx+5,23,2,19),Color("93c6c6"))
		n.draw_rect(Rect2(x+7,4,58,4),Color("fee7a7"))
	n.draw_rect(Rect2(278,21,37,19),Color("194752"))
	n.draw_string(ThemeDB.fallback_font,Vector2(285,35),"ICU",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("d7fff7"))
	n.draw_rect(Rect2(0,124,size.x*.5*minf(age/3.,1.),3),Color("79dfc6"))
	if age>1.8:
		n.draw_rect(Rect2(265,58,38,22),Color("122839"))
		for i in 30:
			var k=posmod(i-int(age*18),28)
			n.draw_rect(Rect2(269+i,68+(-6 if k==2 else (4 if k==3 else 0)),1,2),Color("75f0c5"))

func _process(dt):
	if not is_visible_in_tree() or not staff:return
	age+=dt
	var at=Vector2(roundf(55+150*smoothstep(0.,2.,age)),106)
	staff.position=at-Vector2(64,0)
	if age<2.:staff.walk(Vector2(75*dt,0))
	else:staff.face(Vector2.RIGHT)
	bed.position=at
	bed.age=age
	bed.queue_redraw()
	layer.queue_redraw()
	if age>=3. and not sent:
		sent=true
		c.g.mission.sounds.play("ward_beep",-10)
		finished.emit()
