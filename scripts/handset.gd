extends Control
# The same phone frame hosts the launcher, message threads, calls and camera.
var g
var home=false
var unread=0
var night=false
var rainy=false
var clock_value=""
var header=""
const ICONS=[
["00000000000","01111111110","11111111111","11111111111","11000000011","11111111111","11000011111","11111111111","01111111110","00111000000","00100000000"],
["00001110000","00011111000","00011111000","00011111000","00001110000","00000000000","00111111100","01111111110","11111111111","11111111111","01111111110"],
["00001110000","00011111000","01111111110","11010001011","11100100111","11001110011","11001110011","11100100111","11110001111","01111111110","00000000000"],
["00000000000","00110001100","01111011110","11111111111","11111111111","01111111110","00111111100","00011111000","00001110000","00000100000","00000000000"],
["00000000000","00000000000","00111111100","00100000100","01000000010","11111111111","10011111001","11111111111","01100000110","01100000110","00000000000"],
["00000100000","00001110000","00011111000","00111111100","01111111110","11111111111","01111111110","01110001110","01110001110","01110001110","01110001110"]]
func box(r,c,roundness,edge="",stroke=1):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(c)
	style.set_corner_radius_all(roundness)
	if edge!="":
		style.set_border_width_all(stroke)
		style.border_color=Color(edge)
	draw_style_box(style,r)
func px(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func words(s,x,y,w,h,pt,c,center=false):
	var lab=g.text(self,s,pt,Color(c))
	lab.autowrap_mode=TextServer.AUTOWRAP_OFF
	lab.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	lab.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	lab.add_theme_constant_override("shadow_offset_x",1)
	lab.add_theme_constant_override("shadow_offset_y",2)
	lab.add_theme_color_override("font_shadow_color",Color("0811248a"))
	g.place(lab,Rect2(x,y,w,h))
	return lab
func plain(parent,area,label,fn):
	var b=g.button(parent,label,fn)
	b.custom_minimum_size=Vector2.ZERO
	for key in ["normal","focus","pressed","hover","disabled"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("d4f6ff32" if key=="hover" else "0b0c2344" if key=="pressed" else "00000000")
		style.set_corner_radius_all(15)
		if key=="focus":
			style.set_border_width_all(1)
			style.border_color=Color("a0f9df")
		b.add_theme_stylebox_override(key,style)
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",Color("fcf7f2"))
	g.place(b,area)
	return b
func build(phone,title,launcher):
	g=phone.g
	home=launcher
	header=title
	night=g.time_button.is_night
	rainy=is_instance_valid(g.ext.view) and g.ext.view.level>0 and not g.ext.view.roof
	unread=phone.s().unread
	size=Vector2(382,712)
	var tm=int(g.game_minutes)
	var hh=floori(tm/60.)
	clock_value="%d:%02d"%[(hh+11)%12+1,tm%60]
	var reader=g.modal.get_global_transform_with_canvas().affine_inverse()*g.actor.get_global_transform_with_canvas()*Vector2(0,-g.gesture.height*.5)
	g.modal.get_child(0).material.set_shader_parameter("phone_reader",reader/g.modal.size)
	position=Vector2(855 if reader.x<688 else 139,28)
	pivot_offset=Vector2(191,712)
	if not g.vigil.prefs.low:
		var tw=create_tween().set_parallel()
		tw.tween_property(self,"position:y",28.,.3).from(62.).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(self,"modulate:a",1.,.16).from(.12)
	words("ISIDRO" if home else clock_value,39,21,98,27,13,"fff4df")
	if home:
		words(clock_value,36,77,212,69,55,"fff8ed")
		words("AM" if hh<12 else "PM",49+int(clock_value.length()*32),114,50,26,15,"ffeac2")
		words(phone.t("Araw %d","Day %d")%g.life.state.day+"    ·    San Isidro",41,145,292,26,16,"fff1da")
		words(g.player_name,42,338,144,31,20,"fbe1a9")
		words(phone.t("May %d bago","%d new")%unread if unread>0 else phone.t("Walang bago","All caught up"),192,340,160,27,14,"a1e5dc").horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	else:
		words(title,38,67,309,48,24,"f8ddad")
	var exit_action=g.close_modal if home else phone.open
	var ex=plain(self,Rect2(90,648,202,36),phone.t("Isara","Close") if home else phone.t("Home","Home"),exit_action)
	ex.name="HomeKey"
	if home:return null
	var scroll=ScrollContainer.new()
	add_child(scroll)
	scroll.follow_focus=true
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	g.place(scroll,Rect2(32,133,318,501))
	var v=VBoxContainer.new()
	scroll.add_child(v)
	v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",10)
	return v
func launch(icon,caption,fn):
	var pt=Vector2(82+109*(icon%3),418+floori(icon/3.)*106)
	words(caption,pt.x-52,pt.y+33,104,23,14,"faf3e6",true)
	var b=plain(self,Rect2(pt-Vector2(50,38),Vector2(100,98)),"",fn)
	b.name=["Messages","Contacts","Camera","Favors","Garage","Daily"][icon]
	b.tooltip_text=caption
func skyline():
	var shades=["213155","353966","794869","ce6760","ffab64","ffce86"] if not night else ["101832","182746","2a3c63","4b5481","756493","9495ab"]
	for i in 75:
		var v=i/15.
		var index=mini(4,floori(v))
		draw_rect(Rect2(14,53+i*4,354,4),Color(shades[index]).lerp(Color(shades[index+1]),v-index))
	for i in 11:
		var y=153+i*8
		var x=16+(97*i)%226
		px(x,y,54+(47*i)%64,3,"ffbf9950" if not night else "7184ae60")
		px(x+19,y-3,34,3,"ffcb9933")
	for j in 8:draw_circle(Vector2(290,142),33+j*6,Color(1,.77,.5,.027))
	for i in range(-10,11):
		var w=roundi(sqrt(106.-i*i))*3
		px(290-w,141+i*3,2*w,3,"fff0bc" if not night else "dae8ee")
	if night:draw_circle(Vector2(279,131),26,Color("384167"))
	if rainy:
		for i in 31:px(24+(49*i)%320,111+(97*i)%94,2,7,"c2e8ec86")
	for i in 19:
		var x=14+19*i
		var ht=23+(i*87)%56
		px(x,280-ht,mini(19,368-x),ht,"503654" if not night else "202e48")
		for j in 3:
			if (j+i)%2:px(x+3+j*4,285-ht,3,4,"f7aa6d")
	for i in 8:
		var x=18+44*i
		var ht=34+(i*71)%39
		px(x,315-ht,42,ht,"1b2135")
		px(x-3,314-ht,46,4,"141f30")
		for j in 4:px(x+6+j*7,324-ht,4,7,"ffcf89" if (i+2*j)%3==1 else "3a4053")
	for p in [Vector2(81,224),Vector2(316,201)]:
		px(p.x,p.y,6,105,"131d2f")
		px(p.x-13,p.y+6,32,4,"131d2f")
		for x in [-9,1,13]:px(p.x+x,p.y,3,8,"131d2f")
	for i in range(0,234,3):
		var u=i/234.
		for j in [0,10]:
			px(83+i,roundi(224-23*u+(20+j)*sin(PI*u))+j,4,2,"181f35")
	px(14,306,354,45,"101d2e")
func _draw():
	for s in range(6,0,-1):box(Rect2(-2*s,5-s,382+4*s,712+3*s),"04061023",47+s)
	for y in [107,165,245]:box(Rect2(-4,y,9,39),"667487",4,"0f1a2e",2)
	box(Rect2(377,184,9,77),"7e909e",3,"081124",2)
	box(Rect2(0,0,382,712),"1d2e3e",48,"8194a0",2)
	box(Rect2(4,4,374,704),"080e19",44,"020715",3)
	box(Rect2(14,14,354,684),"213155" if home and not night else "101832",36,"253449",1)
	if home:
		skyline()
		box(Rect2(14,304,354,394),"101d2e",34)
		px(14,306,354,36,"101d2e")
		px(40,375,302,1,"344455")
		for i in 6:
			var pt=Vector2(82+109*(i%3),418+floori(i/3.)*106)
			var tint=Color(["219c87","557ed0","5a6479","cc6867","c38845","6574a4"][i])
			box(Rect2(pt-Vector2(28,26),Vector2(56,57)),"060d19",16)
			box(Rect2(pt-Vector2(28,28),Vector2(56,56)),tint.to_html(),16,tint.lightened(.35).to_html(),1)
			for n in 11:
				for j in 11:
					if ICONS[i][n][j]=="1":px(pt.x-16+3*j,pt.y-16+3*n,3,3,"fff8df")
			if i==0 and unread>0:
				draw_circle(pt+Vector2(24,-23),9,Color("fc795e"))
				draw_circle(pt+Vector2(24,-23),4,Color("fff6dc"))
		box(Rect2(30,587,322,50),"192f42",15,"345166")
	else:
		box(Rect2(14,119,354,579),"101e30",32)
		px(32,119,318,1,"516071")
	box(Rect2(146,22,90,23),"060b14",12)
	box(Rect2(166,30,36,5),"1d2732",2)
	draw_circle(Vector2(218,33),6,Color("121f2d"))
	draw_circle(Vector2(219,32),3,Color("294867"))
	px(219,30,2,2,"8dbcd5")
	for i in 4:px(277+5*i,39-3*i,3,4+3*i,"e8f2ec")
	box(Rect2(305,29,29,14),"1a2f3e",4,"f0f2ea",1)
	px(308,32,19,8,"93efca");px(335,33,2,5,"d9f5dd")
	box(Rect2(141,686,100,4),"d5e7ed",2)
