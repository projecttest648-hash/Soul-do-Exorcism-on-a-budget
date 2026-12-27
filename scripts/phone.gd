extends RefCounted
var g
var timer=0.0
var alert
var clock
var ringing
var incoming=""
var cooldown=0.0
var tag
func t(a,b):return g.life.t(a,b)
func s():return g.city.s
func n():return g.life.neighbors
func detach():
	stop_ring()
	alert=null
	tag=null
func mount():
	alert=g.kit.button(g.ui,"",Rect2(988,24,73,43),open,false,14)
	alert.name="PhoneButton"
	alert.focus_mode=Control.FOCUS_NONE
	alert.tooltip_text=t("Telepono   ","Phone   ")+g.vigil.hint(21)
	var background=ColorRect.new()
	background.color=Color("#86dabd")
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	alert.add_child(background)
	g.place(background,Rect2(10,10,13,22))
	for line in [Rect2(12,13,9,13),Rect2(15,28,3,2)]:
		var a=ColorRect.new()
		a.color=Color("#183535")
		a.mouse_filter=Control.MOUSE_FILTER_IGNORE
		alert.add_child(a)
		g.place(a,line)
	alert.alignment=HORIZONTAL_ALIGNMENT_RIGHT
	refresh()
func refresh():
	if not is_instance_valid(alert):return
	alert.text=g.vigil.key(21) if s().unread==0 else str(s().unread)
	alert.add_theme_color_override("font_color",g.GOLD if s().unread>0 else g.PAPER)
func log_event(person,kind):
	s().mail.push_front([person,kind,g.life.state.day,int(g.game_minutes)])
	if s().mail.size()>36:s().mail.pop_back()
	s().unread=mini(36,s().unread+1)
	refresh()
	g.mission.sounds.play("sms",-9)
func stop_ring():
	if is_instance_valid(ringing):
		ringing.stop()
		ringing.queue_free()
	ringing=null
	if is_instance_valid(tag):tag.queue_free()
	tag=null
	incoming=""
func ring_neighbor(person):
	if g.mission.locked or is_instance_valid(g.modal) or person not in n().LIST:return
	stop_ring()
	incoming=person
	s().missed=person
	timer=9.0
	ringing=g.mission.sounds.play("incoming",-5)
	tag=g.kit.button(g.ui,t("Tawag ni ","Incoming   ·   ")+person+"    [Y]",Rect2(994,87,353,51),open,true,17)
	g.quest_drawer.hide()
func tick(dt):
	if incoming!="":
		timer-=dt
		if timer<=0:
			log_event(incoming,"missed")
			stop_ring()
		return
	cooldown-=dt
	if cooldown>0 or g.city.road.driving or g.quest_drawer.visible:return
	cooldown=8.0
	if s().arc==-1 and g.ext.x.q3>=10 and not s().answered.has("film"):
		s().answered.film=true
		log_event("Luz","film")
	if g.time_button.is_night or g.life.state.day==s().last_call:return
	for who in n().NAMES:
		if who=="Bea" and g.expansion.x.fate==1:continue
		if n().mark(who)==2 and not s().answered.has(who):
			s().answered[who]=true
			s().last_call=g.life.state.day
			ring_neighbor(who)
			return
func phone_card(title,width,clip=""):
	# Keep the reader in view even at the center of the street or room.
	var panel=g.mission.card(title,width,clip)
	g.modal.name="Phone"
	g.modal.set_meta("reading_phone",true)
	if is_instance_valid(g.gesture) and g.actor.visible:
		var relative=g.modal.get_global_transform_with_canvas().affine_inverse()*g.actor.get_global_transform_with_canvas()
		var reader=relative*Vector2(0,-g.gesture.height*.5)
		var extent=g.modal.size.x
		var right=reader.x<=extent*.5
		var room=extent-reader.x if right else reader.x
		var holder=panel.get_parent().get_parent()
		var card_width=minf(width,room-90.)
		panel.get_parent().custom_minimum_size.x=card_width
		holder.size.x=card_width+48.
		holder.position.x=extent-holder.size.x if right else 0.
		var dim=g.modal.get_child(0)
		dim.material.set_shader_parameter("phone_reader",reader/g.modal.size)
	return panel
func open():
	if g.mission.locked or g.life.match_game.active:return
	g.quest_drawer.hide()
	if incoming!="":
		var who=incoming
		stop_ring()
		var c=phone_card(who,535)
		g.text(c,t("Papasok na tawag","Incoming call"),20,g.MINT)
		g.button(c,t("Sagutin","Answer"),conversation.bind(who),true)
		g.button(c,t("Mamaya","Call later"),miss.bind(who))
		return
	var v=phone_card(t("Telepono","Phone"),568)
	v.add_theme_constant_override("separation",11)
	var mobile=g.text(v,g.time_button.text+"    /    "+g.player_name,16,g.MINT)
	g.Silay.attach(mobile,"network")
	if s().missed!="":g.button(v,t("Tawagan   ·   ","Call back   ·   ")+s().missed,conversation.bind(s().missed),true)
	g.Silay.glyph(g.button(v,t("Mga mensahe","Messages")+"   ·   "+str(s().unread),inbox,true),"mail",true)
	g.Silay.glyph(g.button(v,t("Mga kakilala","Contacts"),g.life.contacts),"person")
	g.Silay.glyph(g.button(v,t("Mga pakiusap   [J]","Favors   [J]"),g.city.favors),"heart")
	if g.ext.x.q3>=10:g.Silay.glyph(g.button(v,g.city.cases.heading(),g.city.cases.page),"case")
	g.button(v,t("Kamera","Camera"),camera)
	g.Silay.glyph(g.button(v,t("Garahe   [K]","Garage   [K]"),g.city.road.garage),"car")
	g.Silay.glyph(g.button(v,t("Buhay sa barangay   [N]","Daily life   [N]"),g.city.daily.open),"time")
	g.Silay.glyph(g.button(v,t("Isara","Close"),g.close_modal),"x")
func camera():
	var prior=g.modal
	if not is_instance_valid(prior):return
	var hud=g.ui
	hud.hide()
	await RenderingServer.frame_post_draw
	if is_instance_valid(hud):hud.show()
	if not is_instance_valid(g) or g.closing or not is_instance_valid(prior) or g.modal!=prior:return
	var shot=g.get_viewport().get_texture().get_image()
	if shot==null or shot.is_empty():return
	shot.resize(516,288,Image.INTERPOLATE_NEAREST)
	var panel=phone_card(t("Kamera","Camera"),568)
	var frame=TextureRect.new()
	frame.texture=ImageTexture.create_from_image(shot)
	frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	frame.custom_minimum_size.y=288
	frame.clip_contents=true
	panel.add_child(frame)
	var midnight=g.game_minutes<180
	var active=is_instance_valid(g.ext.view) and g.ext.view.haunted>0.
	var seen=g.quest_step>=g.Step.STORE and (active or (g.time_button.is_night and (midnight or g.quiet_night() or g.world.wild!=null)))
	if g.world.unit:
		seen=g.world.unit.night.camera_available()
		if seen:g.world.unit.night.on_camera(frame)
	elif seen:
		var figure=preload("res://scripts/apparition.gd").new()
		figure.variant=2 if midnight else 1
		figure.position=Vector2(139 if g.pos.x>50 else 362,167)
		figure.modulate.a=0.
		frame.add_child(figure)
		var fade=figure.create_tween()
		fade.tween_property(figure,"modulate:a",.8,.55)
		fade.tween_interval(1.65)
		fade.tween_property(figure,"modulate:a",.18,1.2)
	g.text(panel,t("May tao ba sa likod ko?","Is someone behind me?") if seen else t("Tahimik ang paligid.","All quiet."),17,g.MINT)
	g.button(panel,t("Bumalik","Back"),open,true)
	g.button(panel,t("Isara","Close"),g.close_modal)

func miss(person):
	log_event(person,"missed")
	g.close_modal()
func inbox(page=0):
	s().unread=0
	refresh()
	var v=phone_card(t("Mga mensahe","Messages"),765)
	v.add_theme_constant_override("separation",10)
	if s().mail.is_empty():g.text(v,t("Wala pang mensahe. Magbigay ng pandesal at makipagkaibigan.","No messages yet. Give bread to meet the neighbors."),19)
	for i in range(page*5,mini(page*5+5,s().mail.size())):
		var rec=s().mail[i]
		var who=rec[0]
		var title={"film":t("May isa pang palabas","One more screening"),"ask":t("Pakiusap","A favor"),"done":t("Salamat","Thank you"),"ready":t("Nakuha na","Picked up"),"missed":t("Hindi nasagot","Missed call"),"call":t("Tumawag","Call")}.get(rec[1],"")
		var cmd=g.city.cases.page if who=="Luz" else conversation.bind(who)
		var b=g.button(v,"%s %d   %02d:%02d     /     %s     ·     %s"%[t("Araw","Day"),int(rec[2]),floori(float(rec[3])/60.0),int(rec[3])%60,who,title],cmd)
		g.Silay.glyph(b,"mail" if rec[1]!="missed" else "time")
		b.add_theme_font_size_override("font_size",16)
	var bar=HBoxContainer.new()
	v.add_child(bar)
	if page>0:g.button(bar,t("Nakaraan","Previous"),inbox.bind(page-1))
	if (page+1)*5<s().mail.size():g.button(bar,t("Susunod","Next"),inbox.bind(page+1))
	g.button(bar,t("Telepono","Phone"),open)
func conversation(who):
	if who=="Bea" and g.expansion.x.fate==1:
		g.info("Bea",t("Wala na ang numerong ito. Maghain ng ulat sa presinto.","This number is disconnected. File a report at the station."),open)
		return
	if who not in n().LIST:return
	if s().missed==who:s().missed=""
	var status=n().mark(who)
	var greeting=""
	var clip=""
	if status>0:
		greeting=g.life.pair(n().LIST[who],8 if status==3 else 6)
		clip=n().cue(who,status==3)
	else:
		greeting=g.tr(g.Townsfolk.NEIGHBORS[n().NAMES.find(who)][3])
		clip="guest_"+who.to_lower().replace(" ","_")
	var v=phone_card(who,648,clip)
	g.modal.set_meta("on_call",true)
	g.text(v,greeting,20)
	g.text(v,n().whereabouts(who)+"    /    "+n().next_stop(who),16,g.MINT)
	if status in [1,2]:g.button(v,t("Sundan sa mapa","Show route"),track.bind(who),true)
	g.button(v,t("Magpadala ng kumusta","Send a greeting"),reply.bind(who)).disabled=s().answered.get("sms_"+who,0)==g.life.state.day
	g.button(v,t("Ibaba","Hang up"),g.close_modal)
func track(who):
	s().active=""
	g.city.pin(who)
func reply(who):
	if s().answered.get("sms_"+who,0)==g.life.state.day:return
	s().answered["sms_"+who]=g.life.state.day
	log_event(who,"call")
	g.close_modal()
	g.life.fright(-4)
	g.life.save()
	g.life.toast(t("Kumusta ka rin? Ingat ka riyan.","Doing well. Take care out there!"))
