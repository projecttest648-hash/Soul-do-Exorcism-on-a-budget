extends Control
## One continuous scene. The room under the journal is the player's playable home.
var g
var pages
var shot=0
var answer=-1
var age=0.
var clock=0.
var release=-1.
var paper
var primary
var secondary
var ink=Color("382b26")
var shade
var art
var refresh=0.
var coin=-1.
var book
var hand
var glow
var start_scale=1.
var aim
var original_camera
func t(a,b):return g.life.t(a,b)
func begin(game,i,story):
	g=game
	pages=story
	g.open_interior(g.origin().room,Vector2(50,58))
	g.facing=0
	g.update_sprite(false)
	g.actor.get_node("PlayerTag").hide()
	g.ui.hide()
	g.modal=self
	g.add_child(self)
	name="Prologue"
	size=Vector2(1376,768)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	aim=g.actor.position-Vector2(0,56)
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.34),Color(1,1,1,0)])
	grad.offsets=PackedFloat32Array([0.,.36,1.])
	glow=GradientTexture2D.new()
	glow.gradient=grad
	glow.width=128
	glow.height=128
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1.,.5)
	book=Node2D.new()
	g.actor.add_child(book)
	book.z_index=8
	book.scale=g.gesture.scale
	hand=g.ext.skin_color(Color("e9b179"))
	book.draw.connect(hold_book)
	shade=Control.new()
	shade.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.draw.connect(atmosphere)
	page(i)
func label(value,x,y,w,h,px,color,center=false):
	var item=g.kit.caption(paper,value,Rect2(x,y,w,h),px,color)
	item.add_theme_font_size_override("font_size",px)
	item.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	item.clip_text=false
	if center:item.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return item
func action(value,box,fn,on=false):
	return g.kit.button(paper,value,box,fn,on,16)
func page(i):
	if release>=0:return
	if is_instance_valid(paper):
		remove_child(paper)
		paper.queue_free()
	shot=i
	coin=-1.
	book.visible=shot<3
	set_meta("holding_book",book.visible)
	set_meta("reading_phone",shot==3 or shot>=4+g.origin().intro.size())
	g.gesture.left=0.
	if i==0:
		g.ext.x.reply=-1
		answer=-1
	if i<=3:g.life.opening=i
	age=0.
	refresh=0.
	secondary=null
	paper=Control.new()
	add_child(paper)
	paper.size=size
	art=Node2D.new()
	paper.add_child(art)
	art.draw.connect(illustrate)
	g.mission.voice.silence()
	if i<3:
		g.mission.voice.speak("v60_pro"+str(i))
		g.mission.sounds.play(["wind","horn","paper"][i],-6)
		label("SAN ISIDRO     /     "+t("MGA ALAALA","MEMORIES"),742,99,350,25,14,Color("875230"))
		label("0%d   /   03"%(i+1),1160,99,96,25,15,Color("875230"),true)
		label(pages[i][0],742,384,508,50,30,ink)
		label(pages[i][1],744,441,504,157,19,ink)
		var next=[t("Tingnan ang kahon","Inspect the fare box"),t("Ihulog ang piso","Drop a peso"),t("Basahin ang mensahe","Read the message")]
		primary=action(next[i],Rect2(744,614,503,49),advance,true)
		var hit=Button.new()
		hit.flat=true
		hit.focus_mode=FOCUS_NONE
		hit.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		hit.pressed.connect(advance)
		for state in ["normal","hover","pressed"]:hit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		paper.add_child(hit)
		g.place(hit,Rect2(740,136,512,239))
	elif i==3:
		if answer<0:g.mission.sounds.play("sms")
		label("SAN ISIDRO",868,100,148,26,13,g.MINT)
		label(t("Di-kilalang numero","Unknown number"),868,146,342,40,24,g.PAPER)
		label(g.player_name+", "+t("may ilaw pa sa court. Kapag narinig mo ang bola, bilangin mo ang mga talbog. Gising ka pa ba?","the court lights are still on. If you hear a ball, count the bounces. Are you still awake?"),874,216,291,154,18,g.PAPER)
		var responses=[t("Sino ito?","Who is this?"),t("Ilang talbog?","How many bounces?")]
		if answer<0:
			label(t("SUMAGOT","REPLY"),867,474,267,27,14,g.MINT)
			primary=action(responses[0],Rect2(866,515,324,48),reply.bind(0),true)
			secondary=action(responses[1],Rect2(866,575,324,48),reply.bind(1))
		else:
			label(responses[answer],955,393,230,49,17,ink,true)
			label([t("Hindi mo ako kilala. Pero nakasulat ang pangalan mo sa ikalawang pahina.","You don’t know me. But your name is on the second page."),t("Tatlo. Kung may pang-apat, huwag kang lilingon. May kasama ka na.","Three. If you hear a fourth, don’t look back. You’re not alone.")][answer],874,459,298,114,17,g.PAPER)
			primary=action(t("Buksan ang sobre","Open the envelope"),Rect2(866,600,324,48),advance,true)
	else:
		var home=g.origin()
		var index=i-4
		var origin_count=home.intro.size()
		var last=index==origin_count+home.opening.size()-1
		var line=home.intro[index] if index<origin_count else home.opening[index-origin_count]
		label(line[0],223,542,865,31,16,g.GOLD)
		label(line[1],223,581,788,113,21,g.PAPER)
		if index<origin_count:
			g.audio.prologue(g.player_role,index)
			g.gesture.perform("talk")
		else:
			if index==origin_count:g.mission.voice.after_phone("sms",g.mission.sounds.play("sms"))
			else:g.mission.voice.speak("opening_"+g.player_role)
		primary=action(t("Maglakad","Take control") if last else t("Ituloy","Continue"),Rect2(1030,607,137,50),advance,true)
	action(t("Ulitin","Replay"),Rect2(42,34,111,39),page.bind(0))
	action(t("Laktawan","Skip"),Rect2(163,34,138,39),finish)
	primary.grab_focus()
	if not g.vigil.prefs.low:
		paper.position.y=14
		paper.modulate.a=.15
		var tween=paper.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(paper,"position:y",0.,.24)
		tween.tween_property(paper,"modulate:a",1.,.18)
func reply(id):
	if shot!=3 or answer>=0 or release>=0:return
	answer=id
	g.ext.x.reply=id
	g.gesture.typing=.64
	g.mission.sounds.play("knock",-4)
	page(3)
func advance():
	if release>=0:return
	if shot==1:
		if coin<0.:
			coin=0.
			primary.text=t("Buklatin ang talaan","Open the ledger")
			return
		if coin<.68:return
	if shot==3 and answer<0:reply(1 if secondary.has_focus() else 0)
	elif shot>=3+g.origin().intro.size()+g.origin().opening.size():finish()
	else:page(shot+1)
func finish():
	if release>=0:return
	release=0.
	set_meta("reading_phone",false)
	book.queue_free()
	g.gesture.left=0.
	original_camera=g.art.position
	start_scale=g.art.scale.x
	g.mission.voice.silence()
	g.mission.sounds.play("paper",-5)
	g.ui.show()
	g.ui.modulate.a=0.
	paper.hide()
func _process(dt):
	age+=dt
	clock+=dt
	if release>=0:
		release+=dt
		var fraction=smoothstep(0.,.18 if g.vigil.prefs.low else .87,release)
		g.art.scale=Vector2.ONE*lerpf(start_scale,1.,fraction)
		g.art.position=original_camera*(1.-fraction)
		shade.modulate.a=1.-fraction
		g.ui.modulate.a=fraction
		if fraction>=1.:
			g.art.scale=Vector2.ONE
			g.art.position=Vector2.ZERO
			g.modal=null
			g.update_sprite(false)
			g.update_world()
			queue_free()
		return
	var reduce=g.vigil.prefs.low
	var angle=smoothstep(0.,.78,age) if shot==4 and not reduce else (1. if shot>=4 else 0.)
	var zoom=lerpf(1.66,1.25,angle)
	var direct=Vector2(392,385).lerp(Vector2(688,330),angle)
	if not reduce:zoom+=.054*smoothstep(0.,3.,clock)
	g.art.scale=Vector2.ONE*zoom
	g.art.position=(direct-aim*zoom).round()
	if coin>=0.:
		if coin<.6 and coin+dt>=.6:g.mission.sounds.play("tap",-4)
		coin+=dt
	if book.visible:
		book.position.y=round(sin(clock*2.)*1.5)
		book.queue_redraw()
	refresh-=dt
	if refresh<=0:
		refresh=.1 if reduce else .05
		art.queue_redraw()
		shade.queue_redraw()
func hold_book():
	# Local coordinates follow the same height and skin as the player's hands.
	var edge=Color("291d26")
	for s in [-1,1]:
		book.draw_set_transform(Vector2.ZERO,0,Vector2(s,1))
		book.draw_rect(Rect2(6,-19,6,5),edge)
		book.draw_rect(Rect2(7,-18,4,3),hand)
		book.draw_rect(Rect2(0,-24,10,11),edge)
		book.draw_rect(Rect2(0,-23,9,9),Color("94432e"))
		book.draw_rect(Rect2(1,-24,7,3),Color("ffde9b"))
		book.draw_rect(Rect2(1,-22,7,1),Color("d38b3f"))
		book.draw_rect(Rect2(7,-19,4,5),edge)
		book.draw_rect(Rect2(8,-18,3,3),hand)
	book.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	book.draw_rect(Rect2(-1,-23,2,10),Color("5d3426"))
	if age<.42:
		var turn=round(8.*cos(PI*age/.42))
		book.draw_rect(Rect2(minf(0,turn),-26,absf(turn),4),Color("fff4ce"))
func wash(node,p,r,c):
	node.draw_texture_rect(glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false,c)
func atmosphere():
	var p=g.art.position+aim*g.art.scale
	shade.draw_rect(Rect2(0,0,1376,768),Color("1013264a"))
	wash(shade,p+Vector2(-45,-98),370,Color(1,.64,.22,.18+.018*sin(clock*3)))
	if shot==3:wash(shade,p,125,Color(.5,.95,1,.23))
	if not g.vigil.prefs.low:
		for j in 44:
			var loc=Vector2(fposmod(j*143.7+sin(clock*.6+j)*22,1376),fposmod(j*91.-clock*(7+j%7),768))
			shade.draw_rect(Rect2(loc,Vector2(3,3)),Color(1,.86,.54,.19+.16*sin(clock+j)))
	for j in 28:
		shade.draw_rect(Rect2(0,j*5,1376,5),Color(.02,.04,.09,.72*pow(1.-j/28.,2)))
		shade.draw_rect(Rect2(0,763-j*5,1376,5),Color(.02,.04,.09,.84*pow(1.-j/28.,2)))
func box(x,y,w,h,c):
	art.draw_rect(Rect2(x,y,w,h),Color(c))
func line(a,b,c,w=1):
	art.draw_line(a,b,Color(c),w)
func panel(x,y,w,h,c,border,r=12):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.border_color=Color(border)
	s.set_border_width_all(2)
	s.set_corner_radius_all(r)
	art.draw_style_box(s,Rect2(x,y,w,h))
func illustrate():
	if shot>=4:
		panel(188,520,1004,194,"101e28f7","977954")
		box(222,578,938,1,"8f8463")
		return
	if shot==3:
		panel(826,77,412,634,"100e16aa","100e1600",39)
		panel(817,64,422,636,"0a1019","a69878",38)
		panel(828,76,400,612,"142a36","314755",31)
		panel(992,84,68,11,"09151c","09151c",5)
		for j in 4:box(1159+j*6,117-j*3,4,4+j*3,"afe5cb")
		box(857,191,342,2,"35525a")
		panel(854,210,329,166,"234854","355b62")
		box(974,669,108,4,"809597")
		if answer>=0:
			panel(955,393,230,49,"efc684","ffdb90")
			panel(854,453,339,126,"234854","355b62")
		else:
			for j in 3:art.draw_circle(Vector2(879+j*11,404),3,Color(.6,1,.88,.5+.38*sin(age*5-j)))
		return
	# Stitched leather journal, folded page edges, photographic corners.
	panel(686,65,632,662,"100e16aa","100e1600")
	panel(674,51,624,654,"573229","251a22")
	panel(681,59,610,638,"79432d","bb8351",7)
	for j in 66:
		box(691+j*9,65,5,2,"e0ac72")
		box(691+j*9,689,5,2,"e0ac72")
	for j in 3:panel(697-j*2,82-j*4,582,601,"e4cc97","aa8151",4)
	panel(691,69,582,601,"f8e9c5","e3c58e",3)
	box(695,72,27,594,"bd89483b")
	for j in 7:
		var y=108+86*j
		art.draw_circle(Vector2(713,y),7,Color("6d4934"))
		panel(676,y-4,40,8,"dcad65","7c512d",3)
		box(680,y-3,30,2,"fff1ba")
	for j in 260:box(726+(j*47)%537,79+(j*j*7)%582,2,2,"99572c23")
	box(742,141,512,241,"b9905b")
	box(738,136,512,241,"fff8de")
	art.draw_set_transform(Vector2(746,144),0,Vector2(2,2))
	match shot:
		0:flood()
		1:fare()
		2:ledger()
	art.draw_set_transform(Vector2.ZERO)
	for side in [0,1]:
		for j in 29:
			box(737 if side==0 else 1252-j,135+j,j+1,1,"86603e")
			box(737 if side==0 else 1252-j,378-j,j+1,1,"86603e")
	box(743,435,503,2,"bd8d5e")
func flood():
	for j in 34:box(0,j*2,248,2,Color("192b49").lerp(Color("d68a64"),pow(j/34.,2)))
	art.draw_circle(Vector2(171,28),13,Color("ffe5ab"))
	wash(art,Vector2(171,28),36,Color("ffd88956"))
	for j in 12:box(3+(j*43+int(clock*2))%203,5+j*3,24+j,1+j%3,"75809b6a")
	for j in 23:
		var h=8+(j*51)%21
		box(11*j,65-h,11,h,"36435b")
		for k in 3:box(2+11*j,68-h+4*k,2,2,"f6cb89" if (j+k)%4==0 else "525c72")
	for x in [4,42,189,222]:
		var y=40+(x%11)
		box(x,y,26,24,"182536")
		for a in 7:box(x-3+a,y-1-a,32-a*2,1,"201e32")
		box(x+4,y+6,11,12,"e78f53")
		box(x+5,y+6,9,8,"ffe19b")
		box(x+9,y+6,1,13,"67413a")
		box(x+4,y+10,11,1,"67413a")
		for k in 3:box(x+18+2*k,y+8,1,12,"485263")
		wash(art,Vector2(x+9,y+10),18,Color("ffad5864"))
	for x in [27,212]:
		box(x,14,3,52,"181d2e")
		box(x-8,19,19,2,"201e31")
		box(x-7,16,2,4,"181d2e")
		box(x+7,16,2,4,"181d2e")
		line(Vector2(x,27),Vector2(x-11,24),"11172b")
		box(x-13,25,6,2,"ffdd88")
		wash(art,Vector2(x-10,26),14,Color("ffc46499"))
	for k in [0,4]:
		for i in 185:box(27+i,18+k+int(sin(i*PI/185)*(13+k)),1,1,"1f1b2c")
	for y in 48:box(0,65+y,248,1,Color("425a6c").lerp(Color("101f36"),y/48.))
	for j in 156:
		var x=(j*67+int(clock*4))%234
		box(x,65+(j*43)%47,3+j%12,1,"9bd7d84a")
	for x in [14,51,170,201,232]:
		for j in 17:box(x+round(sin(clock*2+j)*4)-j%6,66+j*2,3+j%6,1,"ffbd6698" if j%3 else "ffebadcc")
	var bx=round(70+sin(clock*.33)*14)
	var by=round(78+sin(clock*2)*2)
	for j in 9:box(bx+8+j,by+10+j*2,86-j*6,1,"121c2d9a")
	for j in 4:
		var x=bx+18+j*17
		var y=by-13+j%2*3
		box(x-4,y+2,10,13,["91553a","394959","724454","323142"][j])
		box(x-5,y+4,3,9,"ffac50")
		box(x+3,y+5,3,8,"ba6d3a")
		art.draw_circle(Vector2(x,y),5,Color("182133"))
		box(x+1,y-1,4,4,"f4b376")
		box(x+4,y-1,1,1,"261a33")
	for j in 12:box(bx+j,by+j,99-j*2,1,["ffe0a3","a86b49","473443","803b32","ad5337","d08245","412531","372331","342031","281f30","162436","162436"][j])
	line(Vector2(bx+20,by-7),Vector2(bx+13+sin(clock*3)*11,by+18),"d0a775",2)
	box(bx+84,by-17,1,17,"101627")
	box(bx+81,by-14,7,9,"522d24")
	box(bx+82,by-13,5,6,"fffbb9")
	wash(art,Vector2(bx+84,by-10),23,Color("ffb24cde"))
	for j in 83:
		var p=Vector2(3+(j*47)%242,2+int(j*39+clock*75)%104)
		line(p,p+Vector2(-1,4),"bddbea69")
func timber():
	box(0,0,248,113,"492c2b")
	for j in 8:
		box(0,j*14,248,13,["6a4135","7c4b38","613932"][j%3])
		box(0,j*14,248,1,"996043")
		for k in 9:box((k*153+j*13)%214,j*14+2+(k*5)%10,10+k*3,1,"3e2a293b")
	wash(art,Vector2(52,52),131,Color("ffc3634d"))
func fare():
	timber()
	for k in 3:
		art.draw_set_transform(Vector2(775+k*10,214+k*18),-.18,Vector2(2,2))
		box(0,0,60,27,"f3d6a2")
		box(3,3,54,21,"994e39")
		box(4,4,52,19,"efd59f")
		for j in 11:box(7+j*4,7,1,10+j%4,"713933")
	art.draw_set_transform(Vector2(746,144),0,Vector2(2,2))
	box(78,34,141,73,"342020")
	for j in 19:box(78+j,35-j,141-j*2,1,"bf7848" if j%4 else "a9613e")
	box(80,36,137,3,"efb973")
	box(85,42,128,59,"472527")
	for j in 4:
		box(87,44+j*14,124,13,"975133")
		box(87,44+j*14,124,1,"c48047")
		for k in 7:box(88+(k*41+j*19)%94,46+j*14+k,21,1,"6e362b")
	for x in [87,199]:
		box(x,36,11,67,"694328")
		box(x+1,36,8,65,"d3994d")
		box(x+1,36,2,64,"ffe299")
		for y in [40,68,95]:art.draw_circle(Vector2(x+5,y),2,Color("664530"))
	box(107,56,83,30,"402332")
	box(107,56,83,2,"f4bc66")
	box(107,84,83,2,"c5814e")
	art.draw_string(g.Silay.bold(),Vector2(110,76),"PASAHE" if coin<.6 else "SOUL-DO",HORIZONTAL_ALIGNMENT_CENTER,77,14,Color("ffd78f"))
	box(121,23,55,5,"4a2821")
	box(121,27,55,1,"ffd391")
	var u=smoothstep(0.,.64,coin)
	if u<1.:
		var p=Vector2(round(43+105*u),round(40.-16.*u-21.*sin(u*PI)+2*sin(clock*3)*(1-u)))
		wash(art,p,27,Color("ffc94da6"))
		art.draw_circle(p,12-u*5,Color("884521"))
		art.draw_circle(p,11-u*5,Color("ffe99e"))
		art.draw_circle(p,9-u*5,Color("d99128"))
		box(p.x-1,p.y-5,3,10,"fff5b9")
		box(p.x-3,p.y-4,2,2,"fff5b9")
		box(p.x-3,p.y+4,7,1,"fff5b9")
	for k in 4:
		var p=Vector2(33+k*10,85+k%2*9)
		art.draw_circle(p,9,Color("633729"))
		art.draw_circle(p-Vector2(0,2),8,Color("ffdb79"))
		art.draw_circle(p-Vector2(0,2),6,Color("cb8331"))
		box(p.x-1,p.y-6,2,8,"fff3b0")
func ledger():
	timber()
	box(23,13,194,96,"34232a")
	for x in [26,121]:
		box(x,11,93,93,"c29a67")
		box(x,8,92,92,"edd4a2")
		for j in 9:box(x+5,23+j*9,83,1,"c8aa7a")
		box(x+9,9,1,90,"c36c52")
		for j in 6:
			box(x+15,28+j*11,12+j%4*3,1,"675447")
			box(x+40,28+j*11,16-j%3*2,2,"927052")
			art.draw_arc(Vector2(x+73,28+j*11),3,0,TAU*clampf((age*3.-j),0.,1.),14,Color("a84231"),1)
	art.draw_string(g.Silay.bold(),Vector2(41,20),"SAN ISIDRO",HORIZONTAL_ALIGNMENT_LEFT,73,9,Color("634332"))
	art.draw_set_transform(Vector2(980,224+round((1.-smoothstep(0.,.7,age))*45)),-.10,Vector2(2,2))
	box(0,0,107,66,"121421")
	box(2,2,103,61,"253043")
	for j in 2:line(Vector2(2,2+j*60),Vector2(54,34),"b59560")
	for j in 2:line(Vector2(105,2+j*60),Vector2(54,34),"b59560")
	for rad in [12,10,8]:art.draw_circle(Vector2(54,34),rad,Color({12:"651d23",10:"db673c",8:"a63227"}[rad]))
	box(53,29,2,10,"f3b862")
	box(49,33,10,2,"f3b862")
