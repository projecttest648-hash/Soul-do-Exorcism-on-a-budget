extends Node
const D=preload("res://scripts/district_data.gd")
const CONFIG="user://larawan145.cfg"
var g
var data={}
var prefs={"flash":true,"low":false,"gain":1,"type":1,"danger":1,"fatigue":1,"window":0}
var estate=preload("res://scripts/eresa.gd").new()
var book=preload("res://scripts/hatinggabi.gd").new()
var atmosphere=preload("res://scripts/lamat.gd").new()
var settings_page=0
var time_frac=0.
var last_step=0.
var first_present=true
func t(a,b):return g.life.t(a,b)
# A puzzle step rebuilds the card. Carry the same spoken sentence across
# redraws, and start the next one only when the evidence is revealed.
func case_card(title,w,case_no,part):
	var voice=g.mission.voice
	var cue="log%d%s"%[case_no,part]
	var path=voice.path_for(cue)
	var same=part!="" and is_instance_valid(g.modal) and g.modal.get_meta("recording","")==path
	var resume=voice.get_playback_position() if same and voice.playing else -1.
	var card=panel(title,w)
	if part!="" and voice.enabled:
		g.modal.set_meta("recording",path)
		if not same or resume>=0.:
			voice.speak(cue)
			if resume>0. and voice.playing:voice.seek(resume)
	return card

func panel(title,w=854):
	var v=g.expansion.card(title,"",w)
	g.modal.name="Gabi"
	return v
func note(v,msg,size=18):g.expansion.note(v,msg,size+2*(prefs.type-1))
func btn(v,msg,action,main=false,off=false):return g.expansion.btn(v,msg,action,main,off)
func row(v):return g.expansion.row(v)
func col(r,msg,action,main=false,off=false):return g.expansion.col(r,msg,action,main,off)
func setup(game):
	g=game
	estate.setup(self)
	book.setup(self)
	atmosphere.setup(self)
	reset()
	var cfg=ConfigFile.new()
	if cfg.load(CONFIG)==OK:
		for k in prefs:
			var value=cfg.get_value("screen",k,prefs[k])
			if typeof(value)==typeof(prefs[k]):
				prefs[k]=value if value is bool else clampi(value,0,3 if k=="window" else 2)
		apply_screen()
		if prefs.low:Engine.max_fps=45
func reset():
	data={"seconds":0,"episode":0,"stage":0,"choices":[],"relics":[],"clues":[],"visits":[],"seen":[],"haunt":0,"hide":[0,0,0,0],"pin":"","final":-1,"unlocked":[],"floor":1,"memos":[],"drift":0,"last":"hub","angle":0,"room":-1,"spot":[344,298],"radio":0}
	time_frac=0.
	thumbnail=""
	captured=0
	estate.tide.board_case=-1
	data.eresa=estate.fresh()
	book.reset()
	atmosphere.reset()
func valid(d):
	if not d is Dictionary:return false
	for k in data:
		if k=="eresa":
			# Saves through v152 have no estate record.
			if d.has(k) and not estate.valid(d[k],d.episode):return false
			continue
		if not d.has(k):return false
		if data[k] is int:
			if not g.saves.whole(d[k],-1,2147483647):return false
		elif typeof(data[k])!=typeof(d[k]):return false
	for k in ["choices","relics","clues","visits","seen","unlocked","memos"]:
		if d[k].size()>240:return false
		for x in d[k]:
			if k in ["choices","relics","clues","seen"]:
				if not g.saves.whole(x,0,2 if k=="choices" else 9):return false
			elif not x is String:return false
	if d.hide.size()!=4 or d.spot.size()!=2:return false
	for i in d.hide+d.spot:
		if not g.saves.whole(i,0,100000):return false
	if d.room>=0 and d.room>d.episode:return false
	if d.radio<0 or d.radio>3 or d.seconds<0 or d.haunt<0:return false
	for k in ["seen","relics","clues"]:
		var unique={}
		for x in d[k]:
			if unique.has(int(x)):return false
			unique[int(x)]=true
	if d.episode==10 and (d.choices.is_empty() or d.choices.back()!=d.final or d.stage!=0):return false
	if d.final==2 and d.relics.size()<7:return false
	return d.episode>=0 and d.episode<=10 and d.choices.size()==d.episode and int(d.stage) in [0,1,2] and d.floor>=1 and d.floor<=13 and d.room<10 and d.final<=2 and ((d.episode==10)==(d.final>=0))
func restore(d):
	reset()
	if not valid(d):return
	for k in data:
		if d.has(k):data[k]=int(d[k]) if data[k] is int else d[k]
	data.eresa=data.eresa.duplicate(true)
	estate.restore(data.eresa)
	for k in ["hide","relics","clues","choices","seen","spot"]:
		for j in data[k].size():data[k][j]=int(data[k][j])
func key(i):return OS.get_keycode_string(g.ext.input.bindings[i])
func hint(i):return "["+key(i)+"]"
func map_key(e):
	if e.get_meta("mapped",false):return e.keycode
	var pad=g.ext.input
	var i=pad.bindings.find(e.keycode)
	return pad.KEYS[i] if i>=0 else (KEY_NONE if e.keycode in pad.KEYS else e.keycode)
func ritual_keys():
	return "%s%s%s%s   ·   %s %s   ·   %s %s   ·   %s %s   ·   %s %s"%[key(0),key(1),key(2),key(3),key(4),t("takbo","run"),key(12),t("ilaw","light"),key(5),t("ritwal","ritual"),key(16),t("alaga","pet")]
func handle(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F11:
		prefs.window=0 if prefs.window==3 else 3
		apply_screen()
		store()
		return true
	if not is_instance_valid(g.modal):return false
	if g.modal.name=="Daybreak":return g.modal.handle(e)
	var slots=g.modal.get_node_or_null("CombatSlots")
	if slots and (g.modal.name!="LaotRun" or g.modal.playing()) and slots.handle(e):return true
	if g.modal.name=="Haunt112" and e is InputEventJoypadButton:
		g.ext.input.device=e.device
		var codes={JOY_BUTTON_A:KEY_E,JOY_BUTTON_X:KEY_F,JOY_BUTTON_Y:KEY_P,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE}
		if e.pressed and codes.has(e.button_index):g.ext.input.inject(codes[e.button_index],true)
		return true
	if g.modal.name in ["EresaHunt","EresaWalk","TideLens","TideRite","CoastPhoto","LaotRun","Practice"]:return g.modal.handle(e)
	if g.kit.page=="map" and estate.open() and e is InputEventKey and e.pressed and not e.echo and map_key(e)==KEY_H:
		estate.desk()
		return true
	if book.input(e):return true
	if g.modal.name=="Gabi" and (e is InputEventKey or e is InputEventJoypadButton):
		var exhibit=g.modal.find_child("Evidence",true,false)
		if exhibit and exhibit.has_method("keyboard") and exhibit.keyboard(e):return true
	if g.modal.name=="Gabi" and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:g.close_modal();return true
		if e.keycode in [KEY_TAB,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_SPACE]:return false
		return true
	return false
func fade(card):
	if prefs.low or not prefs.flash:return
	card.modulate.a=.44
	card.create_tween().tween_property(card,"modulate:a",1.,.18)
var thumbnail=""
var captured=0
func capture(node):
	if DisplayServer.get_name()=="headless" or not is_instance_valid(node) or not node.is_inside_tree():return
	var tag=node.get_instance_id()
	if tag==captured:return
	captured=tag
	await RenderingServer.frame_post_draw
	if not is_instance_valid(node) or not node.is_inside_tree() or (is_instance_valid(g.modal) and node==g.world):return
	var pic=g.get_viewport().get_texture().get_image()
	if not pic or pic.is_empty():return
	var w=pic.get_width()
	var h=pic.get_height()
	pic=pic.get_region(Rect2i(0,roundi(.12*h),w,roundi(.74*h)))
	pic.resize(160,82,Image.INTERPOLATE_LANCZOS)
	thumbnail=Marshalls.raw_to_base64(pic.save_webp_to_buffer(true,.72))
func slot_card(b,i,title,d):
	var info=title
	var second=""
	var left=77 if not d.is_empty() else 25
	if not d.is_empty():
		g.expansion.iv.portrait(b,d)
		var minutes=int(d.get("minutes",0))
		var run=d.get("gabi",{})
		var seconds=int(run.get("seconds",0))
		var zone=d.get("where","hub")
		var place=g.district.label(zone)
		if int(run.get("room",-1))>=0:place=book.place(int(run.room))
		second="%s    ·    %02d:%02d    ·    %s %dh %02dm"%[place,floori(minutes/60.),minutes%60,t("Oras","Played"),floori(seconds/3600.),floori(seconds/60.)%60]
		info=info.replace("    ·    ","   ·   ")
	var pic=d.get("preview","")
	var right=10
	if pic is String and not pic.is_empty() and pic.length()<48000:
		var bytes=Marshalls.base64_to_raw(pic)
		var frame=Image.new()
		if bytes.size()>24 and bytes.slice(8,12).get_string_from_ascii()=="WEBP" and frame.load_webp_from_buffer(bytes)==OK:
			var scene=TextureRect.new()
			scene.texture=ImageTexture.create_from_image(frame)
			scene.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			scene.mouse_filter=Control.MOUSE_FILTER_IGNORE
			scene.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
			scene.offset_top=-31;scene.offset_bottom=31;scene.offset_left=-128;scene.offset_right=-9
			b.add_child(scene)
			right=138
	var label=g.text(b,"%02d   "%i+info,16,g.PAPER)
	label.autowrap_mode=TextServer.AUTOWRAP_OFF
	label.clip_text=true
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_left=left
	label.offset_right=-right
	label.offset_bottom=-28 if second!="" else 0
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	b.tooltip_text=label.text+"\n"+second
	var detail=g.text(b,second,14,g.MINT)
	detail.autowrap_mode=TextServer.AUTOWRAP_OFF
	detail.clip_text=true
	detail.mouse_filter=Control.MOUSE_FILTER_IGNORE
	detail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detail.offset_left=left
	detail.offset_right=-right
	detail.offset_top=45
	var paint=func():
		var dark=(i==g.saves.slot and not b.disabled)
		label.add_theme_color_override("font_color",g.Silay.INK if dark else (g.MUTED if b.disabled else g.PAPER))
		detail.add_theme_color_override("font_color",Color("244549") if dark else g.MINT)
	paint.call()
	b.ready.connect(paint)
func confirm_plus(i):
	if not estate.plus_ready() or i==g.saves.slot:return
	var prev=g.saves.read_slot(i)
	if i==g.saves.slot:return
	if prev.is_empty() and not FileAccess.file_exists(g.saves.path(i)):g.ext.start_plus(i);return
	var v=panel("New Game +    /    %02d"%i)
	note(v,t("May laman ang slot. Itatabi muna ang lumang laro sa hiwalay na .soul file bago palitan. Hindi gagalawin ang kasalukuyang slot.","This slot is occupied. A separate .soul backup will be made before replacement. Your current slot will stay intact."))
	note(v,str(prev.get("name","?"))+"    ·    "+t("Araw ","Day ")+str(int(prev.get("life",{}).get("day",1))))
	btn(v,t("Kanselahin","Cancel"),g.ext.plus,true)
	btn(v,t("I-backup at palitan","Back up and replace"),replace_plus.bind(i),false,prev.is_empty())
func replace_plus(i):
	if i==g.saves.slot or not estate.plus_ready():return
	var file="user://bago_ngplus_%d_%d.soul"%[i,int(Time.get_unix_time_from_system()*1000000)]
	if not g.ext.input.archive.store(file,g.saves.read_slot(i)):
		g.info("New Game +",t("Hindi makagawa ng ligtas na kopya. Walang pinalitan.","Could not make a backup. Nothing was replaced."),g.ext.plus)
		return
	g.ext.start_plus(i,true)
func role_card(portrait,pick,i):
	var role=g.ROLES[i]
	var ability=g.life.ROLES[role]
	pick.tooltip_text=g.life.pair(ability,0)+"\n"+g.life.pair(ability,2)
	portrait.tooltip_text=pick.tooltip_text
	portrait.mouse_filter=Control.MOUSE_FILTER_PASS
	if not prefs.low:
		var bob=portrait.create_tween().set_loops()
		bob.tween_interval(.13*i+.05)
		bob.tween_property(portrait,"position:y",-3.,1.1).as_relative().set_trans(Tween.TRANS_SINE)
		bob.tween_property(portrait,"position:y",3.,1.1).as_relative().set_trans(Tween.TRANS_SINE)
func compare_roles():
	var v=panel(t("Mga kakayahan","Abilities"),910)
	for role in g.ROLES:
		var ability=g.life.ROLES[role]
		g.text(v,g.tr(role)+"    /    "+g.life.pair(ability,0),18,g.GOLD)
		note(v,g.life.pair(ability,2),17)
	btn(v,t("Bumalik","Back"),g.close_modal,true)
func pause_row(v):
	var r=row(v)
	col(r,t("Mga opsyon","Options"),options)
	col(r,t("Laban","Combat"),estate.loadout)
	col(r,t("Talaarawan","Diary"),journal)
	col(r,t("Mga Tinig sa Laot","Voices at Sea") if estate.resolved() else "Hasyenda Eresa" if estate.open() else t("Silangan","East district"),book.index_page)
func store():
	var cfg=ConfigFile.new()
	for k in prefs:cfg.set_value("screen",k,prefs[k])
	cfg.save(CONFIG)
func apply_screen():
	var w=g.get_window()
	if prefs.window==3:w.mode=Window.MODE_FULLSCREEN
	else:
		w.mode=Window.MODE_WINDOWED
		w.size=[Vector2i(1376,768),Vector2i(1152,648),Vector2i(1600,900)][prefs.window]
		w.move_to_center()
func options():
	var v=panel(t("Mga opsyon","Options"))
	for k in ["window","gain","type","flash","low","danger","fatigue"]:
		var names={"window":t("Screen","Display"),"gain":t("Liwanag","Brightness"),"type":t("Laki ng teksto","Reading size"),"flash":t("Pagkislap","Flashes"),"low":t("Magaan na graphics","Low graphics"),"danger":t("Lakas ng multo","Ghost speed"),"fatigue":t("Pagod","Stamina drain")}
		var levels={"window":["1376 × 768","1152 × 648","1600 × 900","Fullscreen   [F11]"],"gain":["−15%","100%","+15%"],"type":["90%","100%","110%"],"danger":["75%","100%","125%"],"fatigue":["50%","100%","125%"]}
		var value=(t("Oo","On") if prefs[k] else t("Hindi","Off")) if prefs[k] is bool else levels[k][prefs[k]]
		var change=btn(v,names[k],cycle.bind(k))
		change.alignment=HORIZONTAL_ALIGNMENT_LEFT
		change.tooltip_text=names[k]+"   ·   "+value
		var reading=g.text(change,value,16,g.MINT)
		reading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		reading.offset_right=-16
		reading.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		reading.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		reading.mouse_filter=Control.MOUSE_FILTER_IGNORE
		if prefs[k] is bool and not prefs[k]:reading.add_theme_color_override("font_color",g.MUTED)
	btn(v,t("Pindutan at controller","Keys and controller"),g.ext.menu.bind(8))
	btn(v,t("Tapos","Done"),g.close_modal,true)
func cycle(k):
	if prefs[k] is bool:prefs[k]=not prefs[k]
	else:prefs[k]=(prefs[k]+1)%(4 if k=="window" else 3)
	if k=="window":apply_screen()
	if k=="low":Engine.max_fps=45 if prefs.low else 0
	store()
	atmosphere.update_light()
	options()
func advance(dt):
	time_frac+=dt
	if time_frac>=1:
		data.seconds+=int(time_frac)
		time_frac=fmod(time_frac,1.)
	if captured!=g.world.get_instance_id():capture(g.world)
	if data.pin==g.world.kind and data.last==g.world.kind:data.pin=""
	if data.last!=g.world.kind:
		var town=g.expansion.iv.town
		if is_instance_valid(town) and town.w==g.world and data.last!="":town.stage.arrive()
		data.last=g.world.kind
		if data.pin==data.last:data.pin="";g.life.toast(t("Narito ka na","Destination reached"))
		if data.last not in data.visits:data.visits.append(data.last)
		if data.haunt>0:data.haunt-=1
	atmosphere.advance(dt)
func equipment():
	var v=panel(t("Kagamitan","Loadout"))
	var portrait=TextureRect.new()
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.y=130
	var a=AtlasTexture.new()
	a.atlas=g.ext.dress(g.player_sheet(g.player_role))
	a.region=Rect2(64,0,64,64)
	portrait.texture=a
	v.add_child(portrait)
	note(v,g.player_name+"    ·    "+t("Kasuotan","Outfit")+" %02d    ·    "%(g.ext.x.shirt+1)+t("Sapatos","Shoes")+" %02d"%(g.expansion.x.shoes+1))
	for i in 3:
		btn(v,g.life.pair(g.life.TOOLS[i],0)+"     ·     Lv %d     ·     %d%%"%[g.life.state.gear[i],g.expansion.x.wear[i]],equip.bind(i),g.life.state.tool==i)
	var r=row(v)
	col(r,t("Ayusin","Repair"),g.expansion.iv.pack)
	col(r,t("Damit","Outfit"),estate.town.wardrobe)
	col(r,t("Baon","Supplies"),estate.town.belt)
	col(r,t("Bag","Bag"),g.kit.show_bag)
	col(r,t("Isara","Close"),g.close_modal)
func equip(i):
	g.life.state.tool=i
	g.gesture.perform(["radio","camera","lamp"][i])
	g.life.save()
	equipment()
func controls():
	var v=panel(t("Mga kontrol","Controls"))
	note(v,ritual_keys())
	note(v,t("Laban    1–6 o click   ·   RB pumili   ·   R3 gamitin","Combat    1–6 or click   ·   RB select   ·   R3 use"),16)
	for i in [[6,7,8],[9,10,11],[14,15,17],[18,19,21],[22,23,24]]:
		var labels=[]
		for j in i:labels.append(hint(j)+"  "+g.ext.input.TAGS[j])
		g.text(v,"      ·      ".join(labels),19)
	note(v,t("Esc    Pahinga at mga opsyon     ·     F11    Buong screen","Esc    Pause and settings     ·     F11    Fullscreen"))
	note(v,t("Controller     A kilos   /   LB takbo   /   Start pahinga","Gamepad     A interact   /   LB run   /   Start pause"))
	btn(v,t("Bumalik","Back"),g.close_modal,true)
func pin_point():
	var id=g.world.kind
	if not data.pin in D.ROUTE or id==data.pin:return Vector2.INF
	if id in D.ROUTE:return g.city.edge(data.pin)
	return g.world.exits.get("exit",Vector2.INF)
func pins():
	var v=panel(t("Sundan ang daan","Pin a route"),1030)
	note(v,t("Nasa ","You are in ")+g.district.label(g.world.kind))
	for j in 4:
		var r=row(v)
		for i in 4:
			var id=D.ROUTE[4*j+i]
			col(r,g.district.label(id),pin.bind(id),data.pin==id,id==g.world.kind)
	btn(v,t("Alisin ang marka","Clear waypoint"),pin.bind(""))
	btn(v,t("Bumalik","Back"),g.close_modal)
func pin(id):
	data.pin="" if id==g.world.kind else id
	g.close_modal()
	g.life.save()
func tracker():book.tracker()
func journal(page=0,part=0):
	book.journal(page,part)
