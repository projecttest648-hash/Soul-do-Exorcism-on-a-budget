extends RefCounted
const Data=preload("res://scripts/salina_data.gd")
const D=preload("res://scripts/district_data.gd")
const S=Vector2(6.88,3.84)
const Art=preload("res://scripts/shore.gd")
const DAYS=preload("res://scripts/neighborhood90.gd")
const Trip=preload("res://scripts/pasada90.gd")
const Point=[Vector2(233,169),Vector2(403,154),Vector2(344,174),Vector2(208,188),Vector2(310,171),Vector2(215,229),Vector2(351,175),Vector2(405,264),Vector2(274,223),Vector2(342,173)]
const PATTERNS={1:[0,2,1],3:[0,0,1],7:[0,2,1]}
var g
var x={}
var fieldwork=preload("res://scripts/fieldwork.gd").new(self)
var market=preload('res://scripts/palengke.gd').new(self)
var iv=preload("res://scripts/gunita.gd").new()
var community=preload("res://scripts/buhay.gd").new()
var scene
var index=0
var pattern=[]
var inspecting=false
var token=0
var selected=""
var clue_pos=Vector2.ZERO
var arc_old=-1
var delayed=0.0
func setup(owner_game):
	g=owner_game
	community.g=g
	iv.g=g
	reset()
func reset():
	x={"case":0,"stage":0,"ending":-1,"shoes":0,"perks":[0,0,0],"known":{},"business":false,"stock":0,"income":0,"work":0,"errand":"","motif":0,"safe_day":0,"fines":0,"links":[],"hunt":-1,"shift":0,"gear":0,"market":{},"stock_day":0,"purchases":{},"memories":{}}
	x.merge(community.defaults())
	x.merge(iv.defaults())
	pattern.clear()
func valid(data,save_day=null):
	if not data is Dictionary or not community.valid(data,save_day) or not iv.valid(data):return false
	for key in {"case":10,"stage":2,"shoes":4,"stock":99,"income":99999999,"work":99999999,"motif":3,"safe_day":99999999,"fines":999999,"shift":999999}:
		if not g.saves.whole(data.get(key,0),0,{"case":10,"stage":2,"shoes":4,"stock":99,"income":99999999,"work":99999999,"motif":3,"safe_day":99999999,"fines":999999,"shift":999999}[key]):return false
	if not g.saves.whole(data.get("gear",0),0,2) or not g.saves.whole(data.get("stock_day",0),0,99999999):return false
	for key in ["market","purchases","memories"]:
		if not data.get(key,{}) is Dictionary:return false
		for val in data.get(key,{}).values():
			if not g.saves.whole(val,0,99999999):return false
	if not data.get("links",[]) is Array or not data.get("known",{}) is Dictionary:return false
	if not g.saves.whole(data.get("ending",-1),-1,2) or not g.saves.whole(data.get("hunt",-1),-1,17):return false
	if not data.has("perks") or not data.perks is Array or data.perks.size()!=3:return false
	for n in data.perks:
		if not g.saves.whole(n,0,4):return false
	if not data.get("errand","") in ["","campus","hub","salina","bayan"]:return false
	if not data.get("business",false) is bool:return false
	for val in data.get("known",{}).values():
		if not g.saves.whole(val,0,99999999):return false
	if data.get("case",0)==10 and data.get("ending",-1)<0:return false
	return true
func restore(data):
	reset()
	if not valid(data):return
	for key in x:
		if not data.has(key):continue
		if x[key] is int:x[key]=int(data[key])
		elif typeof(x[key])==typeof(data[key]):x[key]=data[key]
	for j in 3:x.perks[j]=int(x.perks[j])
func t(a,b):return g.life.t(a,b)
func pair(data_row,i):return g.life.pair(data_row,i)
func card(heading,clip="",width=810):
	var v=g.mission.card(heading,width,clip)
	v.add_theme_constant_override("separation",10)
	return v
func note(v,content,sz=18):g.text(v,content,sz,g.MINT)
func btn(v,content,action,main=false,locked=false):
	var a=g.button(v,content,action,main)
	a.disabled=locked
	a.custom_minimum_size.y=43
	a.add_theme_font_size_override("font_size",17)
	return a
func row(v):
	var a=HBoxContainer.new()
	a.add_theme_constant_override("separation",10)
	v.add_child(a)
	return a
func col(r,content,action,main=false,locked=false):
	var b=btn(r,content,action,main,locked)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x=20
	return b
func leave():
	token+=1
	scene=null
	inspecting=false
func gear_caption():
	return t("Panangga","Protection")+"    ·    "+[t("Wala","None"),t("Payong","Umbrella"),t("Kapote","Raincoat")][x.gear]
func cycle_gear(clock=false):
	x.auto_gear=false
	x.gear=(x.gear+1)%3
	g.close_modal()
	g.life.save()
	if clock:g.choose_time()
	else:g.life.toast(gear_caption())
func mount():
	if not is_instance_valid(g.actor):return
	community.mount()
	iv.mount()
	scene=DAYS.new()
	scene.setup(self)
func tick(dt):
	if is_instance_valid(scene):
		scene.advance(dt)
		community.tick(dt)
		iv.tick(dt)
func unlocked():return g.city.s.arc==18 and g.ext.x.q3>=10
func complete():return unlocked() and x.case==10
func past_clara():return complete() and x.chapter==10
func finished():return past_clara() and x.book==10
func at_case():
	return unlocked() and x.case<10 and g.world.kind==file()[0] and not (g.world.design and g.world.design.in_annex())
func file():return Data.FILES[mini(x.case,9)]
func location(id):
	var n=D.PORTS.keys().find(id)
	return pair(Data.FILES[n],1)
func title():
	if past_clara():return iv.title()
	if complete():return community.title()
	return "%03d   ·   "%(mini(x.case,9)+11)+pair(file(),3)
func has_route():return unlocked() and not finished() and g.city.focus()=="" and g.district.tracked==""
func objective():
	if past_clara():return iv.objective()
	if complete():return community.objective()
	var dest=g.district.label(D.parent(file()[0]))
	var a=[t("Kausapin si ","Talk to ")+file()[5]+" [H]",pair(file(),12)+" [Z]",t("Pagdugtungin ang ebidensiya [H]","Connect the evidence [H]")][x.stage]
	if x.case==3 and x.stage==1:
		a=t("Patyo • Kampana sa kaliwa ng pinto [Z]","Courtyard • Bell left of the door [Z]")
	return dest+"   ·   "+location(file()[0])+"\n"+a
func route():
	if past_clara():return iv.route()
	if complete():return community.route()
	var here=g.world.kind
	if at_case():
		if x.stage==1:return clue_pos
		return g.world.npc_positions.get(here,Vector2(344,210))
	if here not in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
	if g.world.exits.has(file()[0]):return g.world.exits[file()[0]]
	return g.city.edge(D.parent(file()[0]))
func tracker():
	var h=g.quest_drawer.find_child("QuestHeading",true,false)
	if h:h.text=title()
	g.quest_status.text="%d / 3"%(3 if finished() else (x.act+1 if past_clara() else (x.phase+1 if complete() else x.stage)))
	g.objective_label.text=objective()
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d    [Q]"%(mini(40,21+x.chapter+x.book) if complete() else 11+x.case)
func near(p):
	if g.nearby=="exit" or g.mission.locked:return
	if iv.near(p):return
	if community.near(p):return
	if at_case() and x.stage==1 and p.distance_to(clue_pos)<40:
		g.nearby="trace90"
		g.world.place_names.trace90=pair(file(),12)
		g.nearby_resident=null
	elif is_instance_valid(scene) and g.nearby=="":scene.near(p)
const HOURS={"kapehan":[330,1320],"hardware":[420,1080],"botika":[360,1380],"store":[300,1380]}
func schedule(id):
	var h=HOURS[id]
	return "%02d:%02d – %02d:%02d"%[floori(h[0]/60.),h[0]%60,floori(h[1]/60.),h[1]%60]
func closed(id):
	if community.weather_closure(id):return true
	if id not in HOURS:return false
	var hours=HOURS[id]
	if g.game_minutes>=hours[0] and g.game_minutes<hours[1]:return false
	if g.ext.target()==id or g.city.cases.stop_id()==id:return false
	return g.quest_step==g.Step.DONE and g.life.state.q>=11
func interact(action):
	if iv.interact(action):return true
	if community.interact(action):return true
	if action=="trace90":inspect_scene();return true
	if action=="shed90":departures();return true
	if action=="vendor90":vendor();return true
	if action=="rescue90":rescue();return true
	if action in HOURS and closed(action):
		g.info(g.district.label(action),t("Sarado. Oras ng bukas    ","Closed. Opening hours    ")+schedule(action),g.close_modal)
		return true
	return false
func visit(id):
	if at_case():page();return
	var j=D.PORTS.keys().find(id)
	var v=card(location(id))
	var tide=g.vigil.estate.tide
	if id=="island" and g.vigil.estate.resolved():
		if tide.here():
			note(v,t("Belen   ·   Tingnan mo ang pirma sa talaan ng parola. Kapag umilaw ulit, pakinggan mo ang radyo.","Belen   ·   Check the signature in the lighthouse log. When the light comes back on, listen to the radio."))
			btn(v,tide.title(8),tide.desk,true)
			g.mission.voice.speak("laot197_14")
		elif tide.x.coast>8:
			note(v,t("Belen   ·   Nakilala ko ang pirma. Si Ramon ang sumagip sa amin.","Belen   ·   I recognized the signature. Ramon was the one who saved us."))
		else:
			note(v,t("Belen   ·   Matagal nang walang bantay sa parola. Sino kaya ang nagsisindi ng ilaw?","Belen   ·   The lighthouse has been empty for years. Who keeps turning on the light?"))
	else:
		note(v,Data.FILES[j][5]+"   ·   "+t("Bumalik kapag hawak mo na ang tamang sobre.","Come back with the right envelope."))
	if id=="depot":btn(v,"LRT",departures.bind(true))
	if id=="busport":btn(v,"Bus",departures)
	btn(v,t("Mga tala","Records"),album)
	btn(v,t("Isara","Close"),g.close_modal)
func atlas():
	var v=card(t("Silangan ng Sierra Verde","East of Sierra Verde"),"",986)
	var selected_id=file()[0] if has_route() and not complete() else ""
	if g.vigil.estate.tide.guiding():selected_id=g.vigil.estate.tide.entrance()
	for area in D.NEW_STREETS:
		note(v,g.district.label(area)+("   ·   "+t("Narito ka","You are here") if D.district(g.world.kind)==area else ""),19)
		for part in 2:
			var pins=row(v)
			for id in D.DOORS[area]:
				if (D.DOORS[area][id].y>200)!=(part==1):continue
				var pin=col(pins,location(id),site_info.bind(id),selected_id==id)
				pin.add_theme_font_size_override("font_size",15)
	if unlocked():note(v,objective(),16)
	var r=row(v)
	col(r,t("Labas ng bayan","Outskirts"),g.district.outskirts)
	col(r,t("Mga ruta","Routes"),g.life.open.bind("routes"))
	col(r,t("Isara","Close"),g.close_modal)
func site_info(id):
	var v=card(location(id))
	var pt=D.DOORS[D.parent(id)][id]
	note(v,g.district.label(D.parent(id))+"   ·   "+(t("Hilaga","North") if pt.y<180 else t("Timog","South"))+"   ·   "+(t("Kanluran","West") if pt.x<300 else (t("Silangan","East") if pt.x>400 else t("Gitna","Center"))))
	note(v,t("Saksi","Witness")+"   ·   "+Data.FILES[D.PORTS.keys().find(id)][5])
	btn(v,t("Mga ruta","Routes"),g.life.open.bind("routes"))
	btn(v,t("Bumalik","Back"),atlas)
func page():
	if not unlocked():g.city.cases.page();return
	if past_clara():iv.page();return
	if complete():community.case_page();return
	if at_case() and x.stage==2:board();return
	var talk=at_case() and x.stage==0
	var v=card(title(),"line90_%d_0"%x.case if talk else "")
	g.modal.name="Investigation"
	note(v,objective())
	if talk:
		g.text(v,file()[5]+"     "+pair(file(),6),21)
		btn(v,t("Itala ang pahayag","Record testimony"),accept,true)
	elif at_case():
		if time_ok():btn(v,t("Siyasatin sa may marka","Inspect the marker"),inspect_scene,true)
		else:btn(v,t("Maghintay hanggang ","Wait until ")+str([21,1,21,0,21,21,21,21,21,21][x.case])+":00",g.wait_until.bind([21,1,21,0,21,21,21,21,21,21][x.case]),true)
	else:
		note(v,t("Dumaan sa Sierra Verde o gamitin ang biyahe sa ibaba. Libre ang paglalakad.","Walk east past Sierra Verde or take a ride. Walking is free."))
		btn(v,t("Biyahe","Travel"),g.life.open.bind("routes"),true)
	var r=row(v)
	col(r,t("Mapa","Map"),atlas)
	col(r,t("Ebidensiya","Evidence"),album)
	col(r,t("Kaso 010","Case 010"),g.city.cases.end_card)
	btn(v,t("Ituloy ang lakad","Return to play"),g.close_modal)
func accept():
	if not at_case() or x.stage!=0:return
	x.stage=1
	g.life.save()
	page()
func time_ok():
	if x.case==1:return g.game_minutes>=60 and g.game_minutes<120
	if x.case==3:return g.game_minutes<60
	return g.time_button.is_night
func inspect_scene(ready=false):
	if inspecting or not at_case():return
	if x.stage!=1 or not time_ok():page();return
	if is_instance_valid(g.modal):g.close_modal()
	if (g.pos*S).distance_to(clue_pos)>42:
		g.life.toast(t("Lumapit sa gintong marka.","Approach the gold marker."))
		return
	if not ready:
		fieldwork.start()
		return
	inspecting=true
	token+=1
	var token_at=token
	scene.scare(x.case)
	await g.get_tree().create_timer(1.25).timeout
	if token!=token_at or not at_case():return
	if is_instance_valid(g.modal):inspecting=false;return
	if DisplayServer.get_name()!="headless":
		scene.camera=true
		scene.queue_redraw()
		await RenderingServer.frame_post_draw
		if token!=token_at or not at_case():return
		var image=g.get_viewport().get_texture().get_image()
		if image and not image.is_empty():
			var size=image.get_size()
			var pic=image.get_region(Rect2i(Vector2i(Vector2(size)*Vector2(.2,.13)),Vector2i(Vector2(size)*Vector2(.6,.65))))
			pic.resize(608,372,Image.INTERPOLATE_NEAREST)
			var id=str(int(Time.get_unix_time_from_system()*1000000))
			if pic.save_png("user://bakas_"+id+".png")==OK:g.city.s.photos["S"+str(x.case)]=id
		scene.camera=false
		scene.queue_redraw()
	inspecting=false
	x.stage=2
	g.life.save()
	evidence(x.case,true)
func photo(v,i):
	var stamp=str(g.city.s.photos.get("S"+str(i),""))
	if not stamp.is_valid_int():return
	var file_path="user://bakas_"+stamp+".png"
	if not FileAccess.file_exists(file_path):return
	var image=Image.load_from_file(file_path)
	if not image:return
	var pic=TextureRect.new()
	pic.texture=ImageTexture.create_from_image(image)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size=Vector2(0,171)
	v.add_child(pic)
	if complete() or (g.time_button.is_night and i%3==1):community.haunt(pic)
func evidence(i,active=false):
	var a=Data.FILES[i]
	var v=card("%03d    "%(11+i)+pair(a,10),"line90_%d_1"%i)
	photo(v,i)
	note(v,a[5]+"    ·    "+pair(a,6),17)
	g.text(v,pair(a,8),19)
	if active:btn(v,t("Buksan ang lupon","Evidence board"),board,true)
	else:btn(v,t("Mga tala","Records"),album)
	btn(v,t("Bumalik","Back"),g.close_modal)
func album():
	var v=card(t("Lupon ng ebidensiya","Evidence board"))
	for j in 5:
		var r=row(v)
		for i in [j,j+5]:
			var found=x.case>i or (x.case==i and x.stage==2)
			col(r,"%03d    "%(i+11)+(pair(Data.FILES[i],10)+("   ·   "+Data.FILES[i][5] if i<x.case else "") if found else "···"),evidence.bind(i),false,not found)
	btn(v,t("Mga naunang kaso","Earlier cases"),g.city.cases.page if not unlocked() else g.city.cases.end_card)
	btn(v,t("Isara","Close"),g.close_modal)
func board():
	pattern.clear()
	selected=""
	query()
func query():
	if not at_case() or x.stage!=2:return
	var a=file()
	var v=card(title(),"",899)
	note(v,t("Pahayag","Testimony")+"    ·    "+pair(a,6))
	var r=row(v)
	btn(r,t("Larawan","Photo")+"   ·   "+pair(a,10),evidence.bind(x.case,true))
	var witness=g.text(r,t("Saksi","Witness")+"   ·   "+(selected if selected!="" else "···"),18,g.MINT)
	witness.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	witness.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if selected=="":
		note(v,t("Kanino mo iuugnay ang ebidensiya?","Whose statement matches this evidence?"))
		r=row(v)
		var names=[(x.case+2)%10,x.case,(x.case+5)%10]
		for k in 3:
			var who=Data.FILES[names[(k+x.case)%3]][5]
			col(r,who,connect_witness.bind(who))
	else:
		var questions=[["Ano ang may butas na bituin?","What bears the star punch?"],["Ipasok ang tatlong numero sa tamang ayos.","Enter the three digits in order."],["Ano ang nabasa sa salamin?","What did the mirror show?"],["Patunugin ang kampana sa tamang ayos.","Repeat the bell signal."],["Ilang bata ang nasa kuha?","How many children are in the shot?"],["Anong lugar ang itinago sa mga pangalan?","What town did the initials hide?"],["Aling linya ang sinagot?","Which line was answered?"],["Sindihan ang tatlong ilaw sa tamang ayos.","Light all three lamps in order."],["Saan ipinark ang ambulansya?","Which level held the ambulance?"],["Sino ang unang nagbayad?","Who paid first?"]]
		var options=pair(a,14).split("|")
		var entered=[]
		for k in pattern:entered.append(options[k])
		g.text(v,pair(questions[x.case],0)+"   "+"  ·  ".join(entered),20)
		r=row(v)
		for k in options.size():col(r,options[k],solve.bind(k))
	btn(v,t("Balikan mamaya","Return later"),g.close_modal)
func connect_witness(who):
	if who!=file()[5]:mistake();return
	selected=who
	query()
func mistake():
	g.life.fright(8)
	g.mission.sounds.play("knock")
	g.info(title(),t("May hindi tugma. Balikan ang larawan at pahayag.","That doesn't fit. Review the image and testimony."),evidence.bind(x.case,true))
func solve(k):
	if not at_case() or x.stage!=2 or selected!=file()[5]:return
	var seq=PATTERNS.get(x.case,[file()[16]])
	if pattern.size()>=seq.size():return
	if k!=seq[pattern.size()]:mistake();return
	pattern.append(k)
	if pattern.size()<seq.size():
		g.mission.sounds.play("key",-4,.8+.2*k)
		query()
		return
	if x.case==9:
		var v=card(title())
		g.text(v,pair(file(),8),19)
		for i in 3:btn(v,pair(Data.ENDINGS[i],0),resolve.bind(i))
		return
	resolve(-1)
func resolve(choice):
	if x.stage!=2 or not at_case() or (x.case==9)!=(choice>=0):return
	x.links.append(file()[5])
	x.case+=1
	x.stage=0
	x.ending=choice
	g.coins+=750
	g.life.earn(75,2)
	g.life.fright(-18)
	g.mission.sounds.play("release")
	g.life.save()
	if complete():ending()
	else:page()
func ending():
	var v=card(t("Salina   ·   Wakas","Salina   ·   Epilogue"),"end90_"+str(x.ending))
	g.text(v,pair(Data.ENDINGS[x.ending],2),21)
	note(v,[t("Doble ang kita sa puwesto.","Your stall earns double."),t("Kalahati ang takot.","Fear grows half as fast."),t("Libre na ang bus at tren.","Buses and trains are free.")][x.ending])
	btn(v,t("Mga larawan at salaysay","Photos and statements"),album)
	btn(v,t("Ang lihim ni Clara","Clara’s secret"),community.case_page,true)
	if g.vigil.estate.plus_ready():btn(v,"New Game +",g.ext.plus)
	btn(v,t("Bumalik sa bayan","Return to town"),g.close_modal,true)
const LRT=["hub","campus","avenida","central","salina","silong"]
const SHIFTS=[[5,14],[6,19],[10,22],[7,17]]
const EXTRA={
"Raketero":[["palengke","Maghatid ng almusal","Deliver breakfast"],["busport","Ibalik ang nawalang sukli","Return the missing change"],["orphan","Iabot ang baon sa mga bata","Bring lunches to the children"]],
"Drayber":[["terminal","Kunin ang tala ng biyahe","Collect the logbook"],["bridge","Hanapin ang lumang rota","Trace the old route"],["busport","Iabot ang tala kay Selo","Bring Selo the logbook"]],
"Nico":[["net","Kopyahin ang lumang mensahe","Copy the old message"],["center7","Hanapin ang pinagmulan","Trace the call"],["depot","Ibalik ang naiwang bag","Return the bag"]],
"Maya":[["hospital","Kunin ang kahon ng gamot","Collect medical supplies"],["island","Maghatid ng gamot","Deliver the medicine"],["orphan","Bisita sa mga bata","Check on the children"]],
"Albularyo":[["church","Humingi ng basbas","Receive a blessing"],["convent","Kunin ang kandila","Collect the candle"],["cemetery","Alayan ng liwanag ang puntod","Light a grave candle"]]}
func links(v):
	var r=row(v)
	col(r,t("Biyahe","Travel"),departures)
	col(r,t("Hanapbuhay","Livelihood"),livelihood)
	col(r,t("Salina","Salina"),atlas)
	col(r,t("Serbisyo","Services"),community.services)
func recognize(v,person):
	var prev=x.known.get(person,0)
	var msg=person+"    ·    "+(t("Ikaw pala, ","It's you, ") if prev else t("Kumusta, ","Hi, "))+g.player_name+". "
	if complete():msg+=t("May pangalan na ulit ang Salina.","Salina has its name back.")
	elif g.city.s.arc>=0:msg+=t("Narinig mo rin ang kuwento ni Luz sa sinehan?","Did you hear Luz's story about the cinema?")
	elif g.quest_step==g.Step.DONE:msg+=t("Tahimik na ang court mula nang tulungan mo si Elena.","The court has been quiet since you helped Elena.")
	elif g.mission_active():msg+=t("May umiiyak pa rin sa court. Ingat ka.","Someone's crying at the court. Be careful.")
	else:msg+=t("Sa barangay ka ba pupunta?","Heading to the hall?")
	note(v,msg,15)
	x.known[person]=g.life.state.day
func departures(rail=false):
	var v=card("San Isidro    ·    "+("LRT" if rail else "Bus"))
	var here=D.parent(g.world.kind)
	var can=g.world.kind in D.ROUTE or g.world.kind in ["depot","busport"]
	var dests=LRT if rail else ["apartment_map","hub","bayan","campus","avenida","harbor","plaza","salina","silong"]
	var hour=g.game_minutes/60.0
	var open=not rail or (hour>=5 and hour<23) or x.ending==2
	var allowed=can and open and (not rail or here in LRT) and not g.city.road.driving and not g.quiet_night()
	note(v,(t("LRT mula 5 AM hanggang 11 PM sa mga estasyon sa ibaba.","LRT runs 5 AM to 11 PM at the stations below.") if rail else t("Bus sa pangunahing kalsada. May bababa bago ka sumakay.","Main-road service. Let passengers off before boarding."))+"   ·   ₱"+str(g.coins))
	if not rail and allowed and scene.work_zone:
		var next_stop="central" if here=="avenida" else "hills"
		btn(v,t("May ginagawa sa daan. Libreng ikot sa ","Roadwork. Free shuttle to ")+g.district.label(next_stop),ride.bind(next_stop,false))
	if not allowed:note(v,t("Lumabas sa kalsada o pumunta sa tamang estasyon. Sarado sa gabing may multo.","Go outside or to a listed station. Closed on haunted nights."),16)
	var r
	for i in dests.size():
		if i%2==0:r=row(v)
		var id=dests[i]
		var cost=price(id,rail)
		col(r,g.district.label(id)+"   ₱"+str(cost),ride.bind(id,rail),id==here,not allowed or id==here or cost>g.coins)
	if g.world.kind=="depot" and rail and not open:btn(v,t("Maghintay ng 7 AM","Wait until 7 AM"),g.wait_until.bind(7))
	r=row(v)
	col(r,"Bus" if rail else "LRT",departures.bind(not rail))
	col(r,t("Dyip","Jeepney"),g.life.open.bind("routes"))
	col(r,t("Isara","Close"),g.close_modal)
func price(id,rail):
	if rail and x.verdict4==1:return 0
	if x.ending==2:return 0
	if not rail and is_instance_valid(scene) and scene.work_zone and id==("central" if g.world.kind=="avenida" else "hills"):return 0
	return maxi(5,(12 if rail else 8)+absi(D.ROUTE.find(D.parent(g.world.kind))-D.ROUTE.find(id))*(2 if rail else 3)-2*x.perks[0])
func ride(id,rail):
	if g.world.kind not in D.ROUTE and g.world.kind not in ["busport","depot"]:return
	if g.district.travelling or g.city.road.driving or g.quiet_night() or id not in D.ROUTE or id==D.parent(g.world.kind):return
	if rail and (id not in LRT or D.parent(g.world.kind) not in LRT or (x.ending!=2 and (g.game_minutes<300 or g.game_minutes>=1380))):return
	var fare=price(id,rail)
	if g.coins<fare:return
	g.coins-=fare
	g.district.travelling=true
	var v=card(("LRT" if rail else "Bus")+"    ·    "+g.district.label(id),"selo90" if not rail else "",850)
	var anim=Trip.new()
	anim.custom_minimum_size=Vector2(788,253)
	anim.clip_contents=true
	v.add_child(anim)
	anim.trip(self,rail)
	if rail:
		var inside=iv.SequenceArt.new()
		inside.setup(g,"train")
		inside.set_meta("destination",g.district.label(id))
		anim.add_child(inside)
	note(v,t("Pamasahe","Fare")+"   ₱%d     ·     "%fare+g.district.label(id))
	var tween=g.modal.create_tween()
	tween.tween_method(anim.update_trip,0.0,5.8,5.8)
	tween.tween_callback(arrive.bind(id))
func arrive(id):
	if not g.district.travelling:return
	g.district.travelling=false
	g.district.alight(id)
	g.life.save()
func on_shift(i):
	var hr=g.game_minutes/60.0
	return hr>=SHIFTS[i][0] and hr<SHIFTS[i][1]
func livelihood():
	var v=card(t("Hanapbuhay","Livelihood"))
	note(v,t("Araw","Day")+" %d    ·    ₱%d    ·    Lv %d"%[g.life.state.day,g.coins,g.life.level()])
	var task=EXTRA[g.player_role][mini(x.motif,2)]
	note(v,g.tr(g.player_role)+"    ·    %d / 3   "%x.motif+(pair(task,1)+"   ·   "+g.district.label(task[0]) if x.motif<3 else t("Tapos","Complete")))
	btn(v,t("Gawin ang misyon","Complete task")+"   ₱225",personal,false,x.motif>=3 or g.world.kind!=task[0])
	var info=t("Maghatid ng pagkain mula sa palengke","Collect a food order at the market") if x.errand=="" else t("Ihatid sa ","Deliver to ")+g.district.label(x.errand)
	btn(v,info+"   ·   ₱230",delivery,false,x.shift==g.life.state.day or g.world.kind!=("palengke" if x.errand=="" else x.errand))
	var r=row(v)
	col(r,t("Puwesto sa palengke","Market stall"),business)
	col(r,t("Mga trabaho","Jobs"),g.life.open.bind("work"))
	col(r,t("Talento","Skills"),perks)
	if x.business:note(v,t("Paninda %d    ·    Kita ₱%d","Stock %d    ·    Proceeds ₱%d")%[x.stock,x.income])
	btn(v,t("Isara","Close"),g.close_modal)
func personal():
	if x.motif>=3 or g.world.kind!=EXTRA[g.player_role][x.motif][0]:return
	x.motif+=1
	g.coins+=225
	g.life.earn(35,2)
	g.life.save()
	livelihood()
func delivery():
	if x.shift==g.life.state.day:return
	if x.errand=="" and g.world.kind=="palengke":
		x.errand=["campus","hub","salina","bayan"][g.life.state.day%4]
	elif x.errand==g.world.kind:
		x.errand=""
		x.shift=g.life.state.day
		g.coins+=230
		g.life.earn(30,1)
	else:return
	g.life.save()
	livelihood()
func business():
	var v=card(t("Puwesto sa palengke","Market stall"))
	var here=g.world.kind=="palengke"
	var trading=here and stall_open()
	if here and not trading:
		note(v,t("Bagyo. Sarado ang puwesto.","Storm. The stall is closed.") if g.world.downpour else t("Bukas mula 5 AM hanggang 5 PM.","Open from 5 AM to 5 PM."),16)
	var rank=g.vigil.estate.town.d.business
	note(v,t("Antas %d   ·   Hanggang %d paninda bawat araw   ·   ₱%d bawat isa","Tier %d   ·   Up to %d sales per day   ·   ₱%d each")%[rank+1,4+2*rank,(45+x.perks[2]*5)*(2 if x.ending==0 else 1)])
	note(v,t("Paninda %d   ·   Kita ₱%d   ·   Hawak ₱%d","Stock %d   ·   Revenue ₱%d   ·   Wallet ₱%d")%[x.stock,x.income,g.coins])
	if not x.business:btn(v,t("Bilhin","Purchase")+"   ₱850",trade.bind(0),true,not trading or g.coins<850)
	else:
		btn(v,t("Magdagdag ng 5","Restock 5")+"   ₱80",trade.bind(1),false,not trading or x.stock>94 or g.coins<80)
		btn(v,t("Kolektahin","Collect"),trade.bind(2),true,not here or x.income<=0)
		if rank<3:
			var price_tag=400*(rank+1)
			btn(v,t("Palawakin","Expand")+"   +2 / "+t("araw","day")+"    ₱"+str(price_tag),upgrade_shop.bind(rank),false,not here or not stall_open() or g.coins<price_tag)
		if rank>0:note(v,t("Kapag kulang ang stock sa umaga, ₱80 mula sa kita ang pambili ng 5.","If stock runs low, spend ₱80 from sales on 5 more portions each morning."),16)
		var done=g.vigil.estate.x.shop==g.life.state.day
		btn(v,t("Naihatid na ang order","Order delivered") if done else t("Ihanda ang order   ·   1 oras","Pack an order   ·   1 hour"),order_page,false,done or not here or x.stock<1 or not stall_open())
	btn(v,t("Bumalik","Back"),livelihood)
func upgrade_shop(expected):
	var d=g.vigil.estate.town.d
	if g.world.kind!="palengke" or not stall_open() or not x.business:return
	if d.business!=expected or expected>=3 or not g.ext.spend(400*(expected+1)):return
	d.business+=1
	g.life.save()
	business()
func order_size():
	return 1+posmod(g.life.state.day*5+2,3)

func stall_open():
	return not g.world.downpour and g.game_minutes>=300 and g.game_minutes<=1020

func can_pack():
	return x.business and g.world.kind=="palengke" and stall_open() and g.vigil.estate.x.shop!=g.life.state.day and x.stock>=order_size()

func order_page(retry=false):
	var qty=order_size()
	var v=card(t("Pakyawan","Bulk order"))
	note(v,t("Pakiabot ang %d balot. Heto ang ₱200.","I need %d portions. Here’s ₱200.")%qty,22)
	note(v,t("₱55 bawat balot    ·    May %d sa puwesto.","₱55 per portion    ·    %d in stock.")%x.stock)
	if x.stock<qty:note(v,t("Kulang ang paninda. Magdagdag muna.","Restock before filling this order."))
	elif retry:note(v,t("Pakibilang ulit ang sukli.","Please count the change again."))
	var r=row(v)
	for i in 3:
		var change=200-55*qty+(i-posmod(g.life.state.day*7,3))*10
		col(r,t("Sukli","Change")+"  ₱"+str(change),pack_order.bind(change),false,not can_pack())
	btn(v,t("Bumalik","Back"),business)

func pack_order(change):
	if not can_pack():return
	var qty=order_size()
	if change!=200-55*qty:
		order_page(true)
		return
	g.vigil.estate.x.shop=g.life.state.day
	x.stock-=qty
	x.income=mini(99999999,x.income+qty*55)
	g.life.earn(12,1)
	g.life.hours(1)
	g.life.save()
	g.mission.sounds.play("charm")
	business()

func trade(i):
	if g.world.kind!="palengke" or (i in [0,1] and not stall_open()):return
	if i==0 and not x.business and g.ext.spend(850):x.business=true;x.stock=5
	elif i==1 and x.business and x.stock<=94 and g.ext.spend(80):x.stock+=5
	elif i==2 and x.income>0:g.coins+=x.income;x.income=0
	g.life.save()
	business()
func morning():
	iv.morning()
	if g.vigil.data.final==1:
		g.city.s.hunger=100.
		g.city.s.thirst=100.
	if not x.business or g.world.downpour:return
	var rank=g.vigil.estate.town.d.business
	if rank>0 and x.income>=80 and x.stock<4+2*rank:
		x.income-=80
		x.stock+=5
		if is_instance_valid(iv.town):iv.town.delivery=14.
	var sold=mini(x.stock,2*rank+(4 if g.ext.festival() else 2+g.life.state.day%3))
	x.stock-=sold
	x.income=mini(99999999,x.income+sold*(45+x.perks[2]*5)*(2 if x.ending==0 else 1))
func available():return g.life.level()-1-g.life.state.skills.size()-g.ext.spent()
func perks():
	var v=card(t("Bagong talento","Advanced skills"))
	note(v,t("Puntos","Points")+"   %d   ·   Lv %d / 50"%[available(),g.life.level()])
	var labels=[t("Komyuter   ·   bawas ₱2 / biyahe","Commuter   ·   ₱2 fare discount"),t("Tibay   ·   bawas 8% sa takot","Resolve   ·   8% less fear"),t("Negosyante   ·   dagdag ₱5 / benta","Merchant   ·   ₱5 more per sale")]
	for j in 3:btn(v,labels[j]+"   ·   %d/4"%x.perks[j],upgrade.bind(j),false,available()<1 or x.perks[j]>=4 or (j>0 and x.perks[j-1]==0))
	btn(v,t("Bumalik","Back"),livelihood)
	btn(v,t("Kasanayan","Mastery"),iv.skills)
func upgrade(i):
	if available()<1 or x.perks[i]>=4 or (i>0 and x.perks[i-1]<1):return
	x.perks[i]+=1
	g.life.save()
	perks()
func vendor():
	var v=card(scene.vendor_name)
	note(v,t("Mainit pa. Kain na!","Fresh off the cart!"))
	btn(v,t("Bumili","Buy")+"   ₱15",snack,true,g.coins<15)
	btn(v,t("Paalam","Bye"),g.close_modal)
func snack():
	if not g.ext.spend(15):return
	g.city.daily.eat("meal")
	g.life.tiredness(16)
	g.close_modal()
	g.life.save()
func rescue():
	if x.safe_day==g.life.state.day:return
	x.safe_day=g.life.state.day
	g.life.earn(35,3)
	g.close_modal()
	g.district.arrive("hub",Vector2(346,172))
	g.open_interior("hall")
	g.life.toast(t("Nakalikas na sa barangay hall ang pamilya.","The family reached the barangay hall."))
	g.life.save()
func play_action(id):
	if id=="cell" or not is_instance_valid(g.actor):return
	var a=Trip.new()
	g.ui.add_child(a)
	a.action(g,id)
