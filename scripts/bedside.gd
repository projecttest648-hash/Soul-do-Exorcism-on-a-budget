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

const PROFILE=[
	"..............kk.......",
	"......kkkkkkkkskk......",
	"....kkhlhhhktsstkk.....",
	"...khhlllhdtssttbtkk...",
	"..khllhhdktetttttettk..",
	".khhlhhdktettetttttstk.",
	".khhhhhhktettettbttttk.",
	"khlllhhdktettetbbttttk.",
	"khlhhhhdktttettbttttak.",
	"khhhhhdhhkttttttttaak..",
	"khhhdhhhdtttttttaakk...",
	"kdhhhdhhktaktttaak.....",
	".kdhhhdktatktaaakk.....",
	".kddhhdktatkaakk.......",
	"..kddhddktakkk.........",
	"...kdddddkddk..........",
	"....kkdddddk...........",
	"......kkkkk............"
]
const HAIR=["433242","302935","938578","573932","302c37","443949","38292a","272737"]
const SKIN=["edb581","e2a46b","e7ac7a","eeaf74","c38a65","d19c75","cf8b5e","c8906f"]
var profile:Texture2D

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
		bed.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		bed.profile=bed.resting_profile()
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

func resting_profile() -> Texture2D:
	var hair=Color(HAIR[face_id])
	var skin=Color(SKIN[face_id])
	var ink={"k":Color("211a27"),"h":hair,"d":hair.darkened(.28),"l":hair.lightened(.15),
		"t":skin,"s":skin.lightened(.25),"a":skin.darkened(.22),"e":Color("452836"),"b":skin.lerp(Color("d45f50"),.42)}
	var img=Image.create(23,18,false,Image.FORMAT_RGBA8)
	for row in PROFILE.size():
		for col in PROFILE[row].length():
			var c=PROFILE[row][col]
			if c!=".":img.set_pixel(col,row,ink[c])
	return ImageTexture.create_from_image(img)

# A fixed pillow and cheek contact. Only the chest and the tucked sheet move.
func draw_resting_patient():
	var skin=SKIN[face_id]
	var lift=roundi(sin(age*TAU/3.9))
	var chest=-42-lift
	var shade=Color(accent).darkened(.25)
	var edge=Color(accent).lightened(.30)
	# Pillow, creased under the head.
	panel(-36,-37,24,9,"c0ceca")
	r(-35,-39,22,8,"fff8e5")
	r(-36,-38,2,6,"dedfce")
	r(-34,-32,20,2,"95aaa9")
	r(-34,-33,3,1,"e8e6d4")
	# Neck and hospital gown.
	panel(-18,-39,11,7,skin)
	panel(-12,chest,15,-29-chest,"a7cec8")
	r(-11,chest,3,3,"ebf3e3")
	r(-12,-34,11,4,"649196")
	if face_id in [0,5,7]:
		panel(-36,-40,8,7,"292530")
		r(-35,-41,5,1,"292530")
		r(-35,-40,5,2,HAIR[face_id])
	draw_texture(profile,Vector2(-34,-50))
	# Shape the blanket around the chest, knees and feet.
	panel(-4,-37,38,16,shade)
	r(-4,chest-1,11,6,INK)
	r(7,chest+1,4,4,INK)
	r(10,-40,12,4,INK)
	r(21,-38,3,3,INK)
	r(23,-40,6,4,INK)
	r(-4,chest,11,-31-chest,accent)
	r(7,chest+2,4,-31-chest,accent)
	r(11,-39,10,6,accent)
	r(22,-37,2,2,shade)
	r(24,-39,4,5,accent)
	r(-4,-36,38,10,accent)
	r(11,-39,9,1,edge)
	r(24,-39,4,1,edge)
	r(0,chest,6,1,edge)
	r(7,chest+2,3,1,edge)
	r(-5,chest,4,-27-chest,"e9eee1")
	r(-2,chest,1,-27-chest,"a2c2c2")
	r(21,-35,2,6,shade)
	r(19,-31,2,3,shade)
	r(28,-35,2,9,shade)
	r(27,-34,1,5,edge)
	# A resting forearm and a white patient wristband above the rail.
	panel(-11,-35,9,6,"a7cec8")
	r(-10,-35,7,1,"e8f4e5")
	r(-11,-30,9,1,"679698")
	panel(-2,-34,12,5,skin)
	r(10,-33,2,3,skin)
	r(0,-30,10,1,"a06750")
	r(9,-32,3,1,"ac7358")
	r(6,-35,3,2,skin)
	r(3,-34,2,5,"f8f5dc")
	r(3,-33,2,1,"589da9")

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
	if patient:
		draw_resting_patient()
	else:
		panel(-35,-36,20,12,"fff9e7")
		r(-34,-26,18,2,"bebfb5")
		panel(-13,-37,48,16,accent)
		r(-12,-36,46,2,"c5e1d6")
		r(-12,-26,46,4,"25384955")
		r(-11,-35,4,12,"ddeee3")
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
