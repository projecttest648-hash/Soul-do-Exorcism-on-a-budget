extends Node2D
## Shared pixel scale for the treatment bed and the portable ER trolley.
const Walk=preload("res://scripts/human_walk.gd")
const INK="20303e"
var portable=false
var room=0
var accent="438a8b"
var age=0.
var last_frame=-1
var nurse
var attending=false
var masked=false
var patient=true
var iv_fill=.65
var pose_mode=0
var unit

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
# One bedside palette per numbered chart. Skin, hair, then gown.
const PALETTE={
	201:["c48858","362932","87c6cc"], # Tomas
	202:["e9ad79","663938","e6afa3"], # Cora
	203:["d59b72","a79c99","b9aed7"], # Belen
	204:["e5a36c","573932","a3b7cc"], # Ipe
	301:["cd8d61","35293a","efca83"], # Luning
	302:["c3865f","746568","89b99a"], # Dante
	303:["efb58a","352537","dca0ba"], # Vina
	304:["ac724b","292539","b8b5d2"], # Mando
	401:["d29a67","aba49a","99b6cb"], # Berto
	402:["f1bb8a","834739","7ec2bc"], # Pia
	403:["b27b58","342933","deb68a"], # Lito
	404:["e8ad87","232235","a4bdde"]  # A. Reyes
}
var profile:Texture2D

static func install(w,at,style,number=0,isolation=false):
	var bed=new()
	bed.position=at
	bed.z_index=int(at.y)
	bed.accent=style
	bed.masked=isolation
	bed.portable=number==0
	bed.patient=not bed.portable
	bed.room=number
	bed.pose_mode=number%3
	bed.unit=w.unit if not bed.portable else null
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
		bed.nurse.position=Vector2(344,332)
		bed.nurse.hide()
		bed.unit.staff(bed)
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
		if unit.attendants.step==1:
			k.draw_line(Vector2(-7,-24),Vector2(-13,-44-reach),Color("d09c74"),5)
			k.draw_rect(Rect2(-19,-56-reach,10,16),Color(INK))
			k.draw_rect(Rect2(-18,-55-reach,8,14),Color("d2edf1"))
			k.draw_rect(Rect2(-18,-52-reach,8,10),Color("85c5da"))
		else:
			k.draw_line(Vector2(7,-24),Vector2(10,-39+reach),Color("d09c74"),5)
		k.draw_rect(Rect2(-9,-26,6,11+reach),Color("f7e4bc"))
		k.draw_rect(Rect2(3,-26,6,11+reach),Color("f7e4bc"))

func _process(dt):
	age+=dt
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
	var hair=Color(PALETTE[room][1])
	var skin=Color(PALETTE[room][0])
	var ink={"k":Color("211a27"),"h":hair,"d":hair.darkened(.28),"l":hair.lightened(.15),
		"t":skin,"s":skin.lightened(.25),"a":skin.darkened(.22),"e":Color("452836"),"b":skin.lerp(Color("d45f50"),.42)}
	var img=Image.create(23,18,false,Image.FORMAT_RGBA8)
	for row in PROFILE.size():
		for col in PROFILE[row].length():
			var c=PROFILE[row][col]
			if c!=".":img.set_pixel(col,row,ink[c])
	return ImageTexture.create_from_image(img)

# Draw loose hair behind the neck and a separate fringe above the cheek.
func pillow_hair(hair:Color):
	var shade=hair.darkened(.3)
	var light=hair.lightened(.18)
	match room:
		202,203:
			var y=-44 if room==202 else -36
			for i in 10:
				var cut=[3,2,1,0,0,0,0,1,2,3][i]
				r(-39+cut,y-5+i,11-2*cut,1,INK)
				if i>0 and i<9:r(-38+cut,y-5+i,9-2*cut,1,hair if i<6 else shade)
			r(-36,y-3,3,1,light)
			r(-37,y-2,1,2,light)
			r(-34,y+1,1,3,"c65b61" if room==202 else "574666")
		301,404,402:
			# Locks fan over the pillow without obscuring the ear.
			var length=18 if room==301 else (22 if room==404 else 14)
			for i in length:
				var x=-35+i
				var tip=roundi(1.5*sin(i*.71))
				var y=-31+tip-maxi(0,5-i)-maxi(0,i-length+4)
				r(x,-39,1,41+y,INK)
				r(x,-39,1,40+y,shade)
				r(x,y-3,1,3,hair)
				if i%6<4:r(x,y-3,1,1,light)
			if room==301:
				for i in 4:
					var y=-31+i%2
					r(-20+i*3,y-1,4,4,INK)
					r(-19+i*3,y,3,2,hair)
					r(-19+i*3,y,1,1,light)
				r(-9,-31,2,4,"d48661")
		303:
			for i in 16:
				var x=-37+floori(pow(float(i)/5.,2))
				r(x,-46+i,6,2,INK)
				r(x+1,-46+i,4,1,shade)
				if i%7<4:r(x+1,-46+i,1,1,light)
			r(-36,-45,4,3,"aa5284")
			r(-37,-46,2,2,"eda1bc")
			r(-30,-31,8,2,shade)

func features(hair:Color):
	var light=hair.lightened(.23)
	var dark=hair.darkened(.28)
	if room in [202,203,301,303,402,404]:
		r(-22,-42,2,1,"432833")
		r(-17,-47,1,2,"ae5958")
		r(-16,-46,1,1,"bd6a66")
	match room:
		201: # Short cut and moustache
			r(-18,-46,1,4,dark)
			r(-17,-43,1,1,hair)
			r(-25,-41,2,3,hair)
		202: # Swept fringe and gold stud
			r(-32,-47,4,5,hair)
			r(-29,-48,5,2,hair)
			r(-26,-46,4,1,dark)
			r(-31,-46,4,1,light)
			r(-24,-37,2,2,"ffd777")
		203:
			r(-30,-45,2,5,light)
			r(-28,-47,4,2,light)
			r(-22,-41,3,1,"a46b54")
			r(-24,-37,2,2,"fff2c6")
		204: # Forehead dressing
			r(-28,-48,3,9,"efe5cf")
			r(-27,-47,1,6,"fff9ed")
			r(-29,-39,3,2,"c7baab")
		301:
			r(-26,-47,2,8,hair)
			r(-25,-46,1,5,light)
			r(-31,-43,6,1,"cfad6d")
			r(-29,-44,2,3,"f9dc8d")
		302:
			r(-26,-43,2,4,"b7aaa2")
			r(-15,-45,2,7,dark)
			r(-17,-40,3,3,hair)
			r(-20,-39,4,2,hair)
			r(-19,-38,3,1,light)
		303:
			r(-28,-48,3,4,hair)
			r(-25,-47,3,1,dark)
			r(-24,-37,1,3,"ffd486")
			r(-25,-35,3,1,"cc5c87")
			r(-22,-42,2,2,"e79782")
		304:
			for i in 5:
				var x=-34+i%2
				var y=-46+i*3
				r(x-1,y,4,4,INK)
				r(x,y,4,3,hair)
				r(x,y,2,1,light)
			r(-27,-42,4,3,hair)
			r(-25,-39,2,1,dark)
		401: # Receding silver hair, heavy brow
			r(-28,-48,4,3,PALETTE[room][0])
			r(-26,-45,2,2,PALETTE[room][0])
			r(-27,-46,2,1,"cf895a")
			r(-26,-42,2,3,dark)
			r(-24,-46,2,5,hair)
			r(-19,-46,2,4,hair)
			r(-18,-45,1,2,light)
		402:
			for i in 3:
				r(-27,-47+i*3,5-i,2,hair)
				r(-27,-47+i*3,2,1,light)
			r(-31,-42,4,2,"58b9aa")
			r(-30,-42,2,1,"f8e8b5")
		403:
			r(-29,-46,3,6,dark)
			r(-17,-39,2,1,"7f4a3c")
			r(-15,-41,1,1,"7f4a3c")
			r(-16,-43,1,1,"7f4a3c")
		404:
			r(-27,-48,4,2,hair)
			r(-25,-46,2,6,hair)
			r(-24,-42,2,2,dark)
			r(-29,-46,3,1,"78678b")
			r(-24,-37,2,2,"9cdedc")

# A fixed pillow and cheek contact. Only the chest and the tucked sheet move.
func draw_resting_patient():
	var skin=PALETTE[room][0]
	var hair=Color(PALETTE[room][1])
	var gown=Color(PALETTE[room][2])
	var lift=roundi(sin(age*TAU/(3.6+.15*(room%5))))
	var chest=-42-lift-int(pose_mode==1)*2
	var shade=Color(accent).darkened(.25)
	var edge=Color(accent).lightened(.30)
	# Pillow, creased under the head.
	panel(-36,-37,24,9,"c0ceca")
	r(-35,-39,22,8,"fff8e5")
	r(-36,-38,2,6,"dedfce")
	r(-34,-32,20,2,"95aaa9")
	r(-34,-33,3,1,"e8e6d4")
	pillow_hair(hair)
	# Neck and hospital gown.
	panel(-18,-39,11,7,skin)
	panel(-12,chest,15,-29-chest,gown)
	r(-11,chest,3,3,"ebf3e3")
	r(-12,-34,11,4,gown.darkened(.28))
	draw_texture(profile,Vector2(-34,-50))
	features(hair)
	if pose_mode==2:
		r(-24,-43,4,1,"513941")
		if fposmod(age,7.)<5.8:r(-23,-42,2,2,"392d32")
	elif pose_mode==1:
		r(-19,-38,8,4,skin)
		r(-14,-38,5,2,"f0e7d3")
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
	panel(-11,-35,9,6,gown)
	r(-10,-35,7,1,"e8f4e5")
	r(-11,-30,9,1,gown.darkened(.26))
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
	for side in [-1,1]:
		var x=side*28
		panel(x-4,-10,8,4,"719299")
		r(x,-9,3,2,"d9634a")
		r(x-3,-4,3,1,"fbf3c6")
	for x in [-32,3]:
		panel(x,-27,29,8,"739297")
		r(x+1,-26,27,1,"f7f4dc")
		for dx in [3,11,19]:r(x+dx,-24,6,3,"354758")
		r(x+23,-20,4,2,"d6a052")
	if portable:return
	r(39,-67,2,44,"405469")
	r(29,-67,13,2,INK)
	panel(28,-63,8,13,"d8f2e4")
	var fill=clampi(roundi(iv_fill*10),1,10)
	r(29,-51-fill,6,fill,"70bac5")
	r(29,-51-fill,6,1,"a6ece0")
	r(30,-62,1,9,"ebfbea")
	r(31,-50,1,14,"e7edcc")
	panel(29,-50,5,9,"c3e2e2")
	r(31,-49+int(age*11)%6,1,2,"388cb0")
	draw_polyline(PackedVector2Array([Vector2(31,-41),Vector2(27,-38),Vector2(12,-37),Vector2(5,-34)]),Color("c7e3cf"),1)
