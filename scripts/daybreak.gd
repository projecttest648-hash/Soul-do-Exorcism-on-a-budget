extends Control

const Elena=preload("res://scripts/elena.gd")
const Art=preload("res://scripts/case_art.gd")
const Walk=preload("res://scripts/human_walk.gd")
const Story=preload("res://scripts/story_data.gd")
const Homes=preload("res://assets/barangay-homes-v10.png")
const Stores=preload("res://assets/pinoy-buildings-v5.png")
const Trees=preload("res://assets/flora-v4.png")
const GOLD="ffda94"
const MINT="9aebd1"
const INK="081420"
const CREDITS=[
	["001–010","Ang ilaw sa court|The light at the court","Elena Reyes   ·   San Isidro"],
	["011–020","Mga biyahe sa dilim|Journeys in the dark","Salina   ·   Silong"],
	["021–030","Ang unang sobre|The first envelope","Clara   ·   Soul-do"],
	["031–040","Ang lihim ng imprenta|The secret of the press","Sinta   ·   Clara"],
	["041–050","Sa pag-ahon|Above water","Villa Rosal"],
	["051–060","Ang sumpa ng Hasyenda Eresa|The curse of Eresa Estate","Isabel   ·   Luz"],
	["061–070","Mga Tinig sa Laot|Voices at Sea","Ramon   ·   Luz"],
	["071–080","Radyo San Isidro|Radio San Isidro","Mila   ·   Ana"],
	["081–090","Mga Pangalan sa Uling|Names in Charcoal","Jun   ·   Lia"],
	["091–100","Ang Tunay na Kapalit|The Price We Pay","Clara   ·   Elena"]
]
var f
var g
var gift=""
var k=0
var time=0.0
var paused=false
var done=false
var elena
var stage=-1
var skip_hold=0.0
var holding=false
var track="himbing"
var sky=0.0
var portrait
var dawn_color=Color.WHITE

func p(s):return f.b.p(s)

func start(file,reward):
	f=file
	g=f.g
	gift=reward
	k=f.x.keeper
	size=Vector2(1376,768)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_STOP
	z_index=950
	portrait=g.avatar.texture
	elena=Elena.new()
	elena.fit_height(116)
	add_child(elena)
	update_scene()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(g) and not done:
		set_pause(true)

func set_pause(value):
	paused=value
	holding=false
	skip_hold=0
	g.mission.voice.stream_paused=value
	elena.set_process(not value)
	queue_redraw()

func _exit_tree():
	if is_instance_valid(g) and is_instance_valid(g.mission.voice):
		g.mission.voice.stream_paused=false

func handle(event):
	var key=event is InputEventKey
	var pad=event is InputEventJoypadButton
	var mouse=event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT
	if done or (not key and not pad and not mouse):return true
	if key and event.echo:return true
	var skip=(key and event.keycode==KEY_ESCAPE) or (pad and event.button_index==JOY_BUTTON_B) or (mouse and event.position.x>=1040 and event.position.y>=682)
	if skip:
		holding=event.is_pressed()
		if not holding:skip_hold=0
	elif event.is_pressed() and (mouse or (key and event.keycode in [KEY_ENTER,KEY_SPACE,f.b.tide.pause_key()]) or (pad and event.button_index in [JOY_BUTTON_START,JOY_BUTTON_A])):
		set_pause(not paused)
	return true

func finish():
	if done or g.modal!=self:return
	done=true
	set_process(false)
	g.mission.voice.stream_paused=false
	f.epilogue(gift)

func _process(delta):
	if done:return
	if holding:
		skip_hold+=delta
		queue_redraw()
		if skip_hold>=1.1:
			finish()
			return
	if paused:return
	time+=delta
	if time>=64.0:
		finish()
		return
	update_scene()

func update_scene():
	var next=0
	for cue in [3.,10.,16.4,22.,29.,49.,52.,57.]:
		if time>=cue:next+=1
	if next!=stage:
		stage=next
		match stage:
			1:g.mission.sounds.play("paper")
			2:g.mission.voice.speak("gentle2" if g.ending_choice=="gentle" else "evidence1")
			3:
				elena.change(Elena.Mood.PEACEFUL)
				g.mission.voice.speak("twist0")
			4:
				track="liwanag"
				g.mission.sounds.play("bell145")
			6:
				track="anino"
				g.mission.sounds.play("paper")
			7:g.mission.voice.speak("photo1")
			8:g.mission.sounds.play("bell145")
	sky=smoothstep(12.,28.,time)
	dawn_color=Color("8898bd").lerp(Color("ffebca"),sky)
	elena.visible=time>=10 and time<22
	elena.position=Vector2(788,492-14*smoothstep(17.,22.,time))
	elena.modulate.a=smoothstep(10.,11.,time)*(1.-smoothstep(19.,22.,time))
	queue_redraw()

func box(x,y,w,h,color):
	draw_rect(Rect2(round(x),round(y),w,h),Color(color))

func line(x,y,u,v,color,w=1):
	draw_line(Vector2(x,y).round(),Vector2(u,v).round(),Color(color),w)

func text_at(s,y,font_size=12,color="f9f4df",x=344,width=660):
	var font=ThemeDB.fallback_font
	while font_size>8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width:font_size-=1
	draw_string(font,Vector2(x-width*.5,y).round(),s,HORIZONTAL_ALIGNMENT_CENTER,width,font_size,Color(color))

func tile(sheet,id,x,y,w,h,rows):
	var cell=sheet.get_size()/Vector2(4,rows)
	draw_texture_rect_region(sheet,Rect2(round(x-w*.5),round(y-h),w,h),Rect2(Vector2(id%4,floori(id/4.))*cell,cell),dawn_color)

func actor(id,x,y,face,walk=false):
	var frame=Walk.pose(face,time,walk)
	var sheet=portrait if id<0 else Walk.SHEET
	var cell=sheet.get_size()/Vector2(4,4 if id<0 else 32)
	var offset=Vector2(frame%4,maxi(id,0)*4+floori(frame/4.))*cell
	draw_ellipse_shadow(x,y)
	draw_texture_rect_region(sheet,Rect2(round(x)-33,round(y)-61,66,66),Rect2(offset,cell),dawn_color)

func draw_ellipse_shadow(x,y):
	box(x-16,y-3,32,5,"08142177")
	box(x-11,y-5,22,2,"08142155")

func street():
	var high=Color("0a132c").lerp(Color("709fc4"),sky)
	var low=Color("464269").lerp(Color("ffd28d"),sky)
	for i in 40:box(0,i*4,688,4,high.lerp(low,i/39.))
	for i in 34:box((i*113)%688,29+i*37%88,1,1,Color(1,1,.82,(1.-sky)*.7))
	var sun_y=173-roundi(sky*91)
	for i in 6:draw_circle(Vector2(353,sun_y),80-i*10,Color(1,.68,.3,.05*sky))
	draw_circle(Vector2(353,sun_y),20,Color("fff0b4"))
	for i in 9:
		var x=fposmod(i*137+time*2,810)-100
		var y=47+(i*31)%70
		box(x,y,80,3,"ffdeb52b")
		box(x+24,y-3,36,3,"ffdfb622")
	for i in 35:
		var y=114+(i*17)%34
		box(i*20,y,21,62,high.lerp(low,.36))
		if i%3==1:box(i*20+5,y-9,2,10,high)
		box(i*20+6,y+4,4,5,Color(1,.8,.4,.65*(1.-sky)))
	box(0,157,688,157,Color("223147").lerp(Color("a78c70"),sky))
	for j in 16:
		var reach=j*10
		box(344-reach,157+j*3,reach*2,3,Color(1,.72,.35,.24*sky*(1.-j/17.)))
	for j in 7:
		box(295+j*17,162-j%2*4,16,5,"ffe1ad3f")
	for i in 100:box(i*139%688,165+i*31%128,3+i%9,1,"09182a28")
	for i in 12:
		var x=32+i*59
		var y=222+(i*19)%65
		var tone=Color(.52,.71,.81,.12+.12*sky)
		box(x,y,32,1,tone)
		box(x-4,y+2,40,1,tone)
		box(x+5,y+3,19,1,tone)
		if i in [2,7] and time<10. and k!=0:
			for j in 6:box(x+5+j%3*3,y+4+j*2,12-j,1,Color(1.,.76,.36,.32-.04*j))
	for x in [20,118,218,478,566,666]:
		tile(Homes,int(x/10.0)%8,x,173,112,112,2)
	for x in [23,226,467,681]:tile(Trees,0,x,191,107,131,4)
	tile(Stores,0,118,191,142,142,2)
	tile(Stores,5,568,191,142,142,2)
	for x in [189,498]:
		box(x-3,62,6,141,"222239")
		box(x-15,69,30,4,"131d2d")
		line(x,81,x+18,87,"162638",2)
		box(x+13,87,11,3,GOLD)
		for j in 6:draw_circle(Vector2(x+18,91),28-j*4,Color(1,.7,.24,.07*(1.-sky)))
		for j in 24:
			var a=j/24.
			var b=(j+1)/24.
			line(x-309+309*a,70+68*a*(1-a),x-309+309*b,70+68*b*(1-b),"11182c")
	for j in 2:
		var base=0 if j==0 else 433
		for x in range(base,base+255,14):
			box(x,196,13,6,"bcb59c50")
			box(x,202,13,2,"08142677")
			box(x,187,2,9,"142f31")
		box(base,188,255,2,"182f31")
		for x in range(base,base+254,6):
			box(x,181+(x%7),5,9,"244338")
			box(x+1,180+(x%7),3,2,"60734f")
	for j in 5:
		var x=fposmod(time*20+19*j,790)-40
		var y=94-23*sky+sin(j*3.1)*10
		var wing=sin(time*8+j)*3
		line(x-5,y-wing,x,y+2,INK)
		line(x,y+2,x+5,y-wing,INK)

func court():
	box(55,207,578,85,Color("274755").lerp(Color("788d79"),sky))
	for i in 110:box(56+i*61%570,209+i*17%81,2+i%6,1,"07162824")
	for side in 2:
		var x=65 if side==0 else 526
		box(x,231,97,38,"ad66489a")
		draw_rect(Rect2(x,231,97,38),Color("c1b49e"),false,1)
		draw_arc(Vector2(162+side*364,250),19,PI*(side-.5),PI*(side+.5),18,Color("c1b49e"),1)
		draw_arc(Vector2(88+side*510,250),119,PI*(side-.105),PI*(side+.105),24,Color("c1b49e"),1)
	draw_rect(Rect2(65,212,558,77),Color("a2b9ac"),false,1)
	line(344,212,344,289,"a2b9ac")
	draw_arc(Vector2(344,249),25,0,TAU,32,Color("a2b9ac"),1)
	for side in 2:
		if side==1:draw_set_transform(Vector2(1376,0),0,Vector2(-2,2))
		hoop()
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))

func hoop():
	box(78,248,15,4,"132337")
	box(83,147,5,102,"132337")
	box(77,139,54,35,"192b3e")
	box(79,141,50,31,"dac9aa")
	draw_rect(Rect2(93,151,22,16),Color("9f4839"),false,2)
	for j in 5:line(94+j*5,167,98+j*3,181,"efdebf")
	box(90,165,28,3,"c75539")

func letter(x,y):
	Art.draw_letter(self,Vector2(round(x),round(y)+.5),Art.PROP_SCALE,true)

# Anchor the grip to the sprite's lowered hand. Only the thumb overlaps the paper.
func hold_letter(x,y,receiver_x:=0,giver_x:=0):
	var skin=g.ext.skin_color(Color("d69360"))*dawn_color
	var other=Color("c18458")*dawn_color
	if receiver_x:
		box(receiver_x,y+1,x-4-receiver_x,5,INK)
		box(receiver_x+1,y+2,x-6-receiver_x,3,skin)
	if giver_x:
		box(x+4,y+1,giver_x-x-4,5,INK)
		box(x+5,y+2,giver_x-x-6,3,other)
	letter(x,y)
	if receiver_x:box(x-8,y+1,3,2,skin)
	if giver_x:box(x+5,y+1,3,2,other)

func keepsake(id,x,y):
	var floor_y=y+56
	box(x-50,y+18,100,38,"3c4753")
	match id:
		0,9:
			box(x-50,y+18,100,38,"335959")
			box(x-39,y-17,3,54,INK)
			box(x-43,y-27,27,18,"dfc6a6")
			box(x-35,y-17,17,3,"c05b38")
			if id==0:draw_texture_rect(elena.texture,Rect2(x-16,floor_y-52,34,52),false)
			else:actor(-1,x,floor_y,3)
		1:
			tile(Stores,0,x,y+32,86,86,2)
			tile(preload("res://assets/pinoy-props-v5.png"),0,x,y+63,88,88,4)
		2,3:
			tile(Stores,4,x,y+45,100,100,2)
			actor(-1,x-18,floor_y,2)
			hold_letter(x-6,y+35,x-18)
		4:
			tile(Homes,2,x,y+56,98,96,2)
			actor(-1,x,floor_y,0)
		5:
			box(x-50,y-45,100,100,"1d2935")
			for j in 8:box(x-49+j*13,y-40,11,41,"47576a")
			f.b.cast.paint(self,"Isabel",Vector2(x-16,floor_y),time,62)
			f.b.cast.paint(self,"Luz",Vector2(x+18,floor_y),time,48)
		6:
			draw_circle(Vector2(x+20,y-13),13,Color(GOLD))
			box(x-50,y,100,56,"175069")
			for j in 14:box(x-49+j*23%84,y+j*7%53,14,1,"5991a3")
			var h=y+20+roundi(sin(time*3)*2)
			for j in 8:box(x-31+j,h+j*2,62-j*2,2,"7a4031")
			box(x-17,h-20,3,22,INK)
			box(x-22,h-21,44,4,"ffc172")
		7:
			box(x-36,y-18,72,55,"192634")
			line(x+28,y-18,x+8,y-40,INK,2)
			box(x-30,y-12,60,14,"80b5a2")
			box(x-4,y-12,2,14,GOLD)
			for j in 2:draw_circle(Vector2(x-17+j*34,y+19),11,Color("617282"))
		8:
			box(x-29,y-36,58,82,"f1daaf")
			for j in 12:box(x-20,y-29+6*j,24+j*7%17,2,"635057")
			letter(x+17,y+31)

func gate():
	# The handoff takes place at the last gate, with a gap for the two actors.
	for x in [286,456]:
		box(x-13,141,26,65,"172131")
		box(x-11,142,22,62,"60585c")
		for j in 6:
			box(x-10,145+j*10,20,8,"7f7270")
			box(x-9,145+j*10,11,1,"ad9582")
		box(x-16,139,32,6,"392f38")
		box(x-15,138,30,3,"b89570")
		box(x-7,122,14,16,"251e2a")
		box(x-5,124,10,11,"ffe3a2")
		box(x-1,124,2,11,"bb764b")
		for j in 5:box(x-9+j*2,121-j,18-j*4,1,"292839")
		for j in 5:draw_circle(Vector2(x,129),30-j*5,Color(1.,.66,.23,.07))
	for x in range(303,442,7):
		box(x,156,3,42,"172136")
		box(x,155,1,42,"49617a")
		box(x-1,153,5,4,"202938")
	for y in [160,187,194]:box(298,y,147,3,"111e30")
	box(299,197,145,6,"8e7972")
	box(296,203,151,4,"60555b")
	box(264,159,35,23,"311e2b")
	box(266,161,31,18,"a94c41")
	box(270,164,23,3,"281b27")
	box(263,157,37,4,"e49361")
	for j in 3:box(277+3*j,172,2,2,GOLD)

func watchpost():
	for x in [306,428]:
		box(x,140,7,76,"191c2e")
		box(x+1,142,2,70,"71605d")
		box(x-2,209,11,9,"2b3343")
	box(294,138,153,10,"162333")
	for j in 15:box(296+j,138-j,150-2*j,1,"34606a" if j%4 else "568887")
	box(332,132,74,19,"192536")
	draw_rect(Rect2(334,134,70,15),Color("94775c"),false,1)
	text_at("TANOD",146,11,GOLD,369,66)
	box(363,151,12,6,"262432")
	box(366,157,6,8,"fff3b4")
	for j in 7:draw_circle(Vector2(369,161),50-j*7,Color(1.,.73,.36,.05))
	box(318,182,42,24,"292633")
	box(321,184,36,20,"755548")
	for j in 3:
		box(324+j*11,186+j%2*2,8,12,"d7bc8b")
		for m in 3:box(325+j*11,189+j%2*2+m*3,5,1,"896e58")
	box(332,249,74,4,"10192899")
	box(343,229,54,12,"754937")
	box(345,230,49,2,"a7794f")

func sequence():
	var u=smoothstep(1.,7.,time)
	if time<10:
		match k:
			0:
				court()
				for j in 6:
					var side=1 if j%2 else -1
					actor(j,344+side*(290-j*13-u*102),235+j%3*20,3 if u==1 else (1 if side==1 else 2),u<1)
				actor(-1,344,252,3)
				for j in 12:box(237+j*19,180-50*u+sin(time+j)*5,2,3,GOLD)
			1:
				gate()
				actor(5,417,251,1)
				actor(-1,191+189*u,251,2,u<1)
				var hand=smoothstep(7.,8.4,time)
				var hand_x=round(404-12*hand)
				var hand_y=round(232-3*sin(PI*hand))
				hold_letter(hand_x,hand_y,382 if hand>=.36 else 0,415 if hand<=.64 else 0)
				for j in 5:
					var x=74+j*132
					if u>j*.19:box(x,143,9,10,"ffe6a0")
			2:
				watchpost()
				actor(-1,86+239*u,250,2,u<1)
				actor(4,410,250,1)
				box(340,221,59,6,"bb8353")
				for x in [344,390]:box(x,227,5,24,"563945")
				box(353,211,22,10,"783927")
				box(355,212,18,6,"ffda94")
				box(381,212,8,9,"f7e7c1")
				draw_arc(Vector2(389,216),3,-PI*.5,PI*.5,8,Color("f7e7c1"),1)
				for j in 3:box(384+sin(time*3+j)*2,208-fposmod(time*7+j*5,14),2,2,"fff2db99")
		text_at(p(f.TITLES[k]),54,19,GOLD)
		var intro=["Sa unang tawag ni Elena, sabay-sabay silang sumagot.|When Elena called, everyone answered.","Sa huling bahay, may naghihintay na liham para sa iyo.|At the last house, a letter waited for you.","Isang tasa ng kape ang una mong bayad bilang tagapag-ingat.|A cup of coffee was your first payment as keeper."]
		text_at(p(intro[k]),335,13)
	elif time<29:
		court()
		actor(-1,296,249,2 if time<22 else 3)
		for i in 45:
			var drift=clampf((time-18.-(i%7)*.25)/4.,0,1)
			if drift>0 and drift<1:box(381+i%25+drift*(i%9-4)*12,237-i%41-drift*66,2,2,Color(.66,1,.84,1-drift))
		if time<22:
			if g.ending_choice!="gentle" and time<16:hold_letter(308,233,296)
			for j in 6:draw_circle(Vector2(394,220),46-j*5,Color(.55,1,.89,.044*elena.modulate.a))
			text_at("ELENA REYES",318,11,MINT)
			var words=Story.SCENES["gentle"][2][1] if g.ending_choice=="gentle" else Story.SCENES["evidence"][1][1]
			if time>=16.4:words=Story.SCENES["twist"][0][1]
			text_at(g.tr(words),340,13)
		else:
			text_at(p("Paalam, Elena.|Goodbye, Elena."),333,16,GOLD)
			text_at(p("San Isidro   ·   Bukang-liwayway|San Isidro   ·   Daybreak"),55,13,INK)
	else:
		box(0,26,688,266,"061827cd")
		var phase=int((time-29.)/4.)
		var y=0
		text_at("SOUL-DO     /     SEASON 1",61,17,GOLD)
		for side in 2:
			var px=116+side*456
			var py=147+roundi(4*sin(time+side))
			box(px-53,py-48,111,131,"071523ab")
			box(px-56,py-51,111,131,"ebdcbb")
			box(px-51,py-46,101,104,"648391")
			keepsake(phase*2+side,px,py)
			box(px-50,py-46,100,104,"52352233")
			text_at(CREDITS[phase*2+side][0],py+73,10,"503935",px,98)
		for j in 2:
			var item=CREDITS[mini(9,phase*2+j)]
			y=92+j*90-roundi(fposmod(time-29.,4.)*2)
			text_at(item[0],y,11,MINT)
			text_at(p(item[1]),y+23,16)
			text_at(item[2],y+44,12,GOLD)
		var credit=["SOUL-DO   ·   "+p("Kuwento at sining|Story and art"),"Godot Engine   ·   "+p("Makina ng laro|Game engine"),"Piper   ·   Ihor Shevchuk   ·   "+p("Boses sa Filipino|Filipino voice model"),p("Bida|Starring")+"   ·   "+g.player_name,p("Salamat sa pakikinig.|Thank you for listening.")]
		text_at(credit[mini(4,phase)],333,13,MINT)

func secret():
	# Start fully hidden behind the photograph, then separate the two keepsakes.
	var reveal=smoothstep(49.6,52.,time)
	var px=round(344-60*reveal)
	var center=Vector2(round(344+62*reveal),round(168-7*sin(PI*reveal)))
	var extent=Art.LETTER_SIZE*3.
	draw_rect(Rect2(center-extent*.5+Vector2(2,3),extent),Color("030811"))
	Art.draw_letter(self,center,3.)
	box(px-51,110,102,119,"e6d8b5")
	box(px-47,114,94,96,"304157")
	tile(Homes,2,px,210,94,88,2)
	actor(-1,px,210,0)
	box(px-47,114,94,96,"1e24375e")
	text_at("001",223,10,"503935",px,88)
	if time<57:
		text_at(p("Isang sobre ang dumulas mula sa likod ng litrato.|An envelope slips out from behind the photograph."),261,13)
		if time>=52:text_at(g.tr(Story.SCENES["photo"][1][1]),300,15,MINT)
	else:
		text_at(p("NAGPADALA|SENDER")+"    ·    "+g.player_name,76,14,GOLD)
		text_at(p("Petsa ng pagpapadala   ·   Bukas|Postmarked   ·   Tomorrow"),97,12)
		text_at(p("Lihim na kaso   ·   Ang Litrato ng Bukas|Secret case   ·   Tomorrow’s Photograph"),257,13,MINT)
		text_at("SEASON 2",303,24,GOLD)
		text_at("COMING SOON",328,12)

func _draw():
	if not f:return
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	box(0,0,688,384,INK)
	if time<49:
		street()
		box(0,0,688,26,INK)
		box(0,292,688,92,INK)
		sequence()
	else:secret()
	for cut in [0.,10.,29.,33.,37.,41.,45.,49.,57.,64.]:
		if absf(time-cut)<.48:box(0,0,688,384,Color(.02,.05,.09,1-absf(time-cut)/.48))
	text_at(p("Space / A   ·   Ituloy|Space / A   ·   Resume") if paused else p("Space / A   ·   Hinto|Space / A   ·   Pause"),373,10,MINT,92,175)
	text_at(p("Laktawan   ·   I-hold ang Esc / B|Hold to skip   ·   Esc / B"),373,10,GOLD,588,190)
	box(0,382,688*time/64.,2,"497675")
	if holding:box(514,378,160*skip_hold/1.1,2,GOLD)
