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
var scene_strip:Texture2D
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
		scene_strip=load("res://assets/isidro/rain%d.png"%i)
		g.mission.voice.speak("v60_pro"+str(i))
		g.mission.sounds.play(["wind","horn","paper"][i],-6)
		label("SAN ISIDRO    /    "+t("MGA ALAALA","MEMORIES")+"    ·    0%d / 03"%(i+1),82,532,624,26,15,g.MINT)
		label(pages[i][0],82,565,874,48,29,g.GOLD)
		label(pages[i][1],82,610,878,103,20,g.PAPER)
		var next=[t("Tingnan ang kahon","Inspect the fare box"),t("Ihulog ang piso","Drop a peso"),t("Basahin ang mensahe","Read the message")]
		primary=action(next[i],Rect2(1004,604,299,55),advance,true)
		var hit=Button.new()
		hit.flat=true
		hit.focus_mode=FOCUS_NONE
		hit.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		hit.pressed.connect(advance)
		for state in ["normal","hover","pressed"]:hit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		paper.add_child(hit)
		g.place(hit,Rect2(0,84,1376,409))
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
			scene_strip=load("res://assets/isidro/coin.png")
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
	var frame_id:=int(age*3.7)%12
	var columns:=4
	if shot==1 and coin>=0.:
		columns=5
		frame_id=mini(9,int(coin*12.))
	elif shot!=0:frame_id=mini(11,int(age*3.7))
	if g.vigil.prefs.low and shot==0:frame_id=4
	var crop:=Rect2((frame_id%columns)*688,floori(float(frame_id)/columns)*384,688,384)
	art.draw_texture_rect_region(scene_strip,Rect2(0,-28,1376,768),crop)
	panel(56,506,1264,224,"091827fa","967949",9)
	box(82,514,118,3,"e8bf77")
