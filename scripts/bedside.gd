extends Node2D
## Shared pixel scale for the treatment bed and the portable ER trolley.
const Walk=preload("res://scripts/human_walk.gd")
const INK="20303e"
var portable=false
var face_id=0
var accent="438a8b"
var age=0.
var last_frame=-1
var nurse
var attending=false
var masked=false
var patient=true

static func install(w,at,style,look=-1,isolation=false):
	var bed=new()
	bed.position=at
	bed.z_index=int(at.y)
	bed.accent=style
	bed.masked=isolation
	bed.portable=look<0
	bed.patient=not bed.portable
	bed.face_id=maxi(0,look)
	bed.name="Stretcher" if bed.portable else "Bedside"
	w.add_child(bed)
	w.contact_shadow(at+Vector2(0,-3),Vector2(40,7),.32)
	w.solids.append(Rect2(at-Vector2(42,32),Vector2(84,33)))
	bed.set_process(not bed.portable)
	if not bed.portable:
		bed.nurse=Walk.new(5,w.adult_height())
		bed.nurse.name="DutyNurse"
		w.add_child(bed.nurse)
		bed.nurse.position=Vector2(293,339)
		var cloth=ShaderMaterial.new()
		cloth.shader=preload("res://scripts/resident_clothes.gdshader")
		cloth.set_shader_parameter("shirt",Color("e1f3ee"))
		bed.nurse.material=cloth
		bed.nurse.draw.connect(bed.draw_uniform)
	return bed

func draw_uniform():
	var k=nurse
	k.draw_rect(Rect2(-10,-56,20,7),Color(INK))
	k.draw_rect(Rect2(-9,-55,18,6),Color("fffae8"))
	k.draw_rect(Rect2(-1,-55,2,6),Color("ba5554"))
	k.draw_rect(Rect2(-3,-53,6,2),Color("ba5554"))
	if masked and k.frame-k.first_frame==1:k.draw_rect(Rect2(-7,-36,14,6),Color("a9d8d4"))
	if attending:
		var reach=roundf(2*sin(age*4.))
		k.draw_rect(Rect2(-9,-26,6,11+reach),Color("f7e4bc"))
		k.draw_rect(Rect2(3,-26,6,11+reach),Color("f7e4bc"))

func _process(dt):
	age+=dt
	var t=fposmod(age,22.)
	var u=clampf(minf(t,16.-t)/5.,0.,1.)
	var p=Vector2(293,339).lerp(Vector2(293,230),minf(1.,u*2.))
	p.x=lerpf(293.,position.x+8.,maxf(0.,2.*u-1.))
	nurse.visible=t<16.
	nurse.modulate.a=smoothstep(0.,.7,minf(t,16.-t))
	var delta=p-nurse.position
	nurse.position=p
	nurse.z_index=roundi(p.y)
	attending=t>=5. and t<=11.
	if attending:
		nurse.face(Vector2.UP)
		nurse.rest(dt,true)
		nurse.rotation=.045*sin(age*4.)
	else:
		nurse.rotation=0
		nurse.walk(delta)
	var frame_id=int(age*12)
	if last_frame!=frame_id:
		last_frame=frame_id
		queue_redraw()
		nurse.queue_redraw()

func r(x,y,b,h,c):
	draw_rect(Rect2(x,y,b,h),Color(c))
func panel(x,y,b,h,c):
	r(x-1,y-1,b+2,h+2,INK)
	r(x,y,b,h,c)

func _draw():
	for x in [-30,29]:
		r(x-2,-14,5,11,"58677a")
		draw_circle(Vector2(x,-4),4,Color(INK))
		draw_circle(Vector2(x,-4),2,Color("b7d2ce"))
	for side in [-1,1]:
		draw_line(Vector2(side*29,-7),Vector2(-side*29,-17),Color(INK),3)
		draw_line(Vector2(side*29,-7),Vector2(-side*29,-17),Color("b2c5c7"),1)
	panel(-38,-21,76,5,"92a8a9")
	panel(-38,-32,76,12,"d4dfd6")
	r(-37,-31,74,3,"fffae6")
	panel(-35,-36,20,12,"fff9e7")
	r(-34,-26,18,2,"bebfb5")
	if patient:
		# Head settles onto the pillow, then lifts periodically as the patient wakes.
		var sit=1.-smoothstep(0.,2.3,minf(fposmod(age,22.),22.-fposmod(age,22.)))
		var rise=roundf(sit*12.)
		var x=-26+roundf(sit*8.)
		var y=-33-rise
		draw_line(Vector2(x,y),Vector2(0,-29),Color(INK),12)
		draw_line(Vector2(x,y),Vector2(0,-29),Color("a2cfc2"),9)
		var src=Rect2(64,face_id*256+3,64,29)
		draw_texture_rect_region(Walk.SHEET,Rect2(x-28,y-17,56,25),src)
		if sit<.2:
			for eye in [-4,3]:
				r(x+eye-1,y,4,2,"d49974")
				r(x+eye-1,y+1,4,1,"402e33")
	var breath=roundf(sin(age*2.5)) if patient else 0.
	panel(-13,-37+breath,48,16-breath,accent)
	r(-12,-36+breath,46,2,"c5e1d6")
	r(-12,-26,46,4,"25384955")
	r(-11,-35+breath,4,12,"ddeee3")
	r(24,-34,2,10,"fcf5dc66")
	for x in [-40,37]:panel(x,-36,3,20,"b9d2cf")
	for x in [-23,22]:r(x,-24,2,8,INK)
	panel(-25,-25,50,2,"d1deda")
	if portable:return
	r(39,-67,2,44,"405469")
	r(29,-67,13,2,INK)
	panel(28,-63,8,13,"d8f2e4")
	r(29,-57,6,6,"70bac5")
	r(31,-50,1,14,"e7edcc")
	r(31,-49+int(age*12)%11,1,2,"70bac5")
