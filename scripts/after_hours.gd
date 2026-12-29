extends RefCounted
const D=preload("res://scripts/district_data.gd")
const ENTRIES=[["cinema","Luz","Akala ko tapos na ang palabas. Pero nang umalis ka, may batang sumilip sa puting telon. Hawak niya ang resibo ng patahian.","I thought the show was over. After you left, a child peeked through the screen holding a tailor's receipt."],["mall","Nina","Tinahi ko ang uniporme niya. Sa loob ng manggas, may burdang pangalan at numero ng kuwarto sa motel.","I made that uniform. A name and a motel room number are stitched inside the sleeve."],["motel","Ben","Tumatakbo ang bata sa pelikula. Sa talaan namin, nars ang kasama niya. Saan mo nakita ang pangalan?","The child runs across the film. Our register says a nurse brought her in. Where did you find her name?"],["hospital","Nars Lina","Labintatlo ang numero ng silid. May pasyente kaming ayaw matulog hangga't hindi niya hawak ang pulang sinulid.","Room thirteen. One patient couldn't sleep without holding a red thread."],["plant","Mang Pilo","Tuwing may batang inililikas, itinatali namin ito sa pulso. Sa kanal ang dulo ng mga sinulid na naputol.","We tied a thread around each child we evacuated. The broken ends washed down the drain."],["drain","Rosa","Nasa ilalim ng rehas ang pulseras. Putik ang nakatakip sa pangalan. Ano ang kulay ng sinulid ng mga bata?","A bracelet lies beneath the grate. Mud covers the name. What color thread marked the children?"],["cemetery","Ka Berto","May munting lapida rito na walang pangalan. May gumuguhit ng bangka sa lupa tuwing umuulan.","There's a little nameless grave. Someone draws a boat in the mud every time it rains."],["pier","Ate Belen","Bangka ni Tatay iyan. May dalawang busina siyang narinig bago siya lumusong. May mga damit sa bodega.","That was Dad's boat. He heard two blasts before he waded in. The clothes are in the warehouse."],["warehouse","Tomas","Sapin lang ang nasa kahon, wala roong bangkay. May tumawag para humingi ng saklolo. Ilang busina ang narinig?","There was only a blanket in the box, no body. Someone signaled for help. How many blasts did they hear?"],["terminal","Mang Ely","May isang biyahe kaming hindi isinulat sa rota. Sinundan namin ang mga ilaw papuntang tulay.","One trip never made it onto our route sheet. We followed the lights toward the bridge."],["bridge","haunted","Huwag mong sundan ang boses. Tingnan mo ang gulong sa putik. Paakyat sa bundok ang bakas.","Don't follow the voice. Look at the tire marks in the mud. They lead uphill."],["woods","Ka Berto","Nagbalatkayo ang tikbalang na parang konduktor. Ano ang sinundan mo para makarating dito?","The trickster took the shape of a conductor. What did you follow to get here?"],["subdi","Aling Linda","Sa dulo ng eskinita nakatira ang batang inuwi ng nars. Sumusulat pa rin siya sa mga naiwang pamilya.","The nurse brought the girl to the end of this alley. She still writes to the families left behind."],["mansion","Mang Pio","Hindi minana ng mga Vergara ang bahay. Ginawa nila itong kanlungan. Hanapin sa baryo ang nagtatago ng mga susi.","The Vergaras didn't inherit this house. They turned it into a refuge. The keeper of the keys lives in the hamlet."],["village","Aling Paz","Ako ang batang hinahanap ninyo. Inilibing nila ang kumot ko para tumigil ang paghahanap. Ano ang laman ng kahon?","I'm the child you've been looking for. They buried my blanket so the search would stop. What was inside the box?"],["municipio","Aling Pilar","Si Sinta ang nagpadala ng unang sobre. Pero ang sagot ng mga nakaligtas, itinago sa lumang paaralan.","Sinta sent the first envelope. The survivors' replies were hidden at the old school."],["old","Lolo Ben","Ang mga bilog ay mga nakauwi. Ang guhit sa tabi ng bilog ay mga bumalik para magsagip. May huling sulat kay Dado.","Circles marked those who got home. A stroke beside a circle marked those who went back to help. Dado has one last letter."],["hall","Dado","Ako ang nagbura ng pangalan ni Paz. Noon, may naghahanap sa mga nakasaksi. Ngayon siya na ang humihiling na marinig ang lahat.","I erased Paz's name. Someone was looking for the witnesses back then. Now she wants the whole story heard."]]
const TITLES=[["Ang Huling Palabas","The Last Screening","Sa manggas","Inside the sleeve","Sa resibo","On the receipt","Sa telon","On the screen","0"],["Ang Pasyente sa Silid 13","The Patient in Room 13","Itim","Black","Pula","Red","Bughaw","Blue","1"],["Ang Batang Walang Pangalan","The Nameless Child","Isa","One","Tatlo","Three","Dalawa","Two","2"],["Ang Huling Pasada","The Last Run","Bakas ng gulong","Tire tracks","Boses","A voice","Agos","The current","0"],["Ang Bahay sa Dulo ng Eskinita","The House at the End of the Alley","Mga susi","Keys","Kumot","A blanket","Liham","Letters","1"],["Ang Lihim ng Itim na Sobre","The Black Envelope","Ibalita sa radyo","Broadcast the names","Ibalik ang mga liham","Return the letters","Ingatan ang talaan","Keep the archive","-1"]]
const ENDINGS=[["DJ Amihan","Narinig ni Nanay ang pangalan ko sa radyo. Sa unang pagkakataon, sumagot siya.","Mom heard my name on the radio. For the first time, she answered."],["Aling Paz","Isa-isa nating inihatid ang mga sulat. Ngayong gabi, walang bakanteng upuan sa hapag.","We delivered every letter. Tonight there isn't an empty seat at the table."],["Dado","Binuksan natin ang talaan sa mga pamilya. Tuwing may nakikilalang pangalan, may isang ilaw na namamatay sa paaralan.","We opened the archive to the families. Each time someone recognizes a name, a light at the school goes out."]]
const SPIRITS=["White Lady","Manananggal","Tiyanak","Tikbalang","Kapre","Anino"]
const S=Vector2(6.88,3.84)
var g
var spirit
var refuge
var tint
var watching=false
var previous=Vector2.ZERO
var still=0.0
var hunting=false
var hidden=false
var seconds=0.0
var idle=90.0
var hazard=0.0
var optional=false
var view
var pending_photo:Image
func t(a,b):
	var line=g.life.t(a,b)
	# Each prompt uses one action. A rebound H must not replace a Z key twice.
	if "[H]" in line:return line.replace("[H]",g.vigil.hint(15))
	if "[Z]" in line:return line.replace("[Z]",g.vigil.hint(24))
	return line
func s():return g.city.s
func progress():return s().arc
func active():return g.ext.x.q3>=10 and progress()>=0 and progress()<18
func number():return clampi(int(int(maxi(0,progress())/3.0)),0,5)
func heading():
	if progress()==18:return t("Ang huling sulat","The last letter")
	return "%03d    "%(number()+5)+g.life.pair(TITLES[number()],0)
func stop_id():return ENTRIES[progress()][0] if active() else ""
func at_mall():
	return active() and stop_id()=="mall" and g.world.kind=="mall"

func at_stop():
	return active() and g.world.kind==stop_id() and not (g.world.design and g.world.design.in_annex())

func trace_point()->Vector2:
	# Keep the trace and its interaction radius south of the 1F stairs.
	if at_mall():return Vector2(344,266)
	if stop_id()=="pier":return Vector2(365,276)
	return Vector2(344,218)

func in_range(p:Vector2)->bool:
	return at_stop() and p.distance_to(trace_point())<(34. if at_mall() else 45.)

func hunt_allowed()->bool:
	# Shops, ride booths and the cloister share their district with the lobby.
	return not (g.world.design and g.world.design.in_annex())
func objective():
	if not active():return heading() if g.ext.x.q3>=10 else t("Tingnan ang mga kaso sa Q","Check cases in Q")
	return ("%03d   /   "%(5+number()))+g.district.label(stop_id())+"    ·    "+(t("Gabi    [Z]","Night    [Z]") if progress()%3==1 else g.vigil.hint(15))
func tracker():
	if g.expansion.unlocked():g.expansion.tracker();return
	var title=g.quest_drawer.find_child("QuestHeading",true,false)
	if title:title.text=heading()
	g.quest_status.text="%d / 3"%(3 if progress()==18 else maxi(0,progress())%3)
	if not g.quest_drawer.visible:g.quest_toggle.text="%03d   [Q]"%(number()+5)
	if progress()==-1:g.objective_label.text=t("May tawag si Luz tungkol sa Sine Ligaya. Buksan ang mga kaso [H].","Luz called about Sine Ligaya. Open the casebook [H].")
	elif progress()==18:g.objective_label.text=t("Tapos na ang mga kaso. Mga pahayag at litrato [H].","All cases closed. Read statements and see photos [H].")
	else:g.objective_label.text=objective()+"\n"+hint()
func hint():
	if not active():return ""
	if progress()==7:return t("Sa harap ng Tulingan, pindutin ang ","In front of Tulingan, press ")+g.vigil.hint(24)+t(". Huwag gumalaw nang 4 na segundo.",". Stand still for 4 seconds.")
	if progress()==1:return t("Sa gabi, siyasatin ang pasilyo sa 1F sa tapat ng hagdan. ","At night, inspect the 1F hall in front of the stairs. ")+g.vigil.hint(24)+"  "+instruction()
	if progress()%3==1:return t("Sa gabi, kunan ang bakas sa gitna [Z]. ","At night photograph the center [Z]. ")+instruction()
	if progress()%3==2:return t("Piliin ang sagot ayon sa naunang mga pahayag.","Use the witness accounts to answer.")
	return t("Pindutin ang [H] sa lokasyon upang makinig sa saksi.","Press [H] at the location to hear the witness.")
func instruction():
	var notes=[
		["Magtago sa may ilaw [E].","Hide by the light [E]."],
		["Kapag nakatingin siya, tumigil. Kumubli sa ilaw [E].","Freeze while watched. Hide at the light [E]."],
		["Huwag gumalaw nang 4 na segundo.","Hold still for 4 seconds."],
		["Nagpapalit ng puwesto ang kublihan. Sundan ito [E].","Follow the moving refuge [E]."],
		["Hindi siya kita. Pakinggan, lumayo at kumubli [E].","Invisible. Listen, move away and hide [E]."],
		["Sa dilim lang puwedeng sumilong sa ilaw [E].","Hide by the light while the shadow fades [E]."]]
	return g.life.pair(notes[0 if optional and hunting else number()],0).replace("[E]",g.vigil.hint(5))
func route():
	if not active():return Vector2.INF
	if at_mall() and not at_stop():return g.world.design.portals.get("floors",g.world.exits.exit)
	if at_stop():return trace_point()
	var here=g.world.kind
	if g.world.exits.has(stop_id()):return g.world.exits[stop_id()]
	if here not in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
	return g.city.edge("hub" if stop_id()=="hall" else D.district(stop_id()))
func talk(id):
	var v=g.mission.card(D.ROOMS[id][2],702,"v73_"+id)
	g.text(v,g.life.pair(D.NEW[id],2),20)
	if at_stop():g.button(v,heading(),page,true)
	if id in g.city.daily.WORK:g.city.daily.offer(v,id)
	if id=="mall":g.button(v,t("Gupitan at damit","Barber and clothing"),g.city.daily.shop)
	if id in ["motel","mansion"]:g.button(v,t("Mga tirahan","Housing"),g.city.daily.housing)
	g.button(v,t("Paalam","Goodbye"),g.close_modal)
func begin():
	if g.ext.x.q3<10 or progress()!=-1:return
	s().arc=0
	g.city.s.active=""
	g.district.tracked=""
	g.life.save()
	page()
func page():
	if g.expansion.unlocked():g.expansion.page();return
	if g.ext.x.q3<10:return
	if progress()==18:end_card();return
	var v=g.mission.card(heading(),819)
	g.modal.name="Investigation"
	v.add_theme_constant_override("separation",12)
	if progress()==-1:
		g.text(v,t("Tumawag si Luz. May gumagalaw pa sa telon ng Sine Ligaya kahit patay na ang proyektor.","Luz called. Something is moving on the screen at Ligaya even with the projector off."),20)
		g.button(v,t("Tanggapin ang kaso","Accept the case"),begin,true)
	else:
		g.text(v,objective(),19,g.GOLD)
		g.text(v,hint(),18,g.MINT)
		if at_stop():
			g.button(v,t("Makinig","Listen") if progress()%3!=1 else t("Siyasatin   [Z]","Scan   [Z]"),read.bind(progress()) if progress()%3!=1 else scan,true)
		if progress()>0:g.button(v,t("Balikan ang mga pahayag","Review accounts"),journal.bind(progress()-1))
		g.button(v,t("Ruta ng imbestigasyon","Track this case"),track)
	g.button(v,t("Mga naunang kaso","Earlier cases"),g.ext.legacy_casebook)
	g.button(v,t("Mga lugar","Districts"),g.district.outskirts)
	g.button(v,t("Isara","Close"),g.close_modal)
func track():
	s().active=""
	g.district.tracked=""
	g.close_modal()
	g.life.save()
func journal(i):
	var row=ENTRIES[i]
	var v=g.mission.card("%03d   /   "%(5+int(i/3))+row[1],788,"v73_scene"+str(i))
	g.text(v,g.life.pair(row,2),20)
	var stamp=str(s().photos.get(str(i),""))
	if stamp.is_valid_int() and i<progress():
		var path="user://bakas_"+stamp+".png"
		if FileAccess.file_exists(path):
			var picture=Image.load_from_file(path)
			if picture!=null:
				var photo=TextureRect.new()
				photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				photo.custom_minimum_size=Vector2(0,190)
				photo.texture=ImageTexture.create_from_image(picture)
				v.add_child(photo)
	if i>0:g.button(v,t("Nauna","Previous"),journal.bind(i-1))
	if i<progress()-1:g.button(v,t("Susunod","Next"),journal.bind(i+1))
	g.button(v,t("Bumalik","Back"),page)
func vignette(v,chapter):
	var box=CenterContainer.new()
	v.add_child(box)
	var frame=Control.new()
	frame.custom_minimum_size=Vector2(720,148)
	frame.clip_contents=true
	box.add_child(frame)
	var scene=preload("res://scripts/apparition.gd").new()
	scene.variant=7+chapter
	scene.scale=Vector2(2,2)
	frame.add_child(scene)
	box.modulate.a=0.0
	box.create_tween().tween_property(box,"modulate:a",1.0,.38)
func read(i):
	if not active() or i!=progress() or not at_stop():return
	if i%3==1 and not s().clue:return
	var row=ENTRIES[i]
	var v=g.mission.card(heading()+"   /   "+row[1],806,"v73_scene"+str(i))
	v.add_theme_constant_override("separation",11)
	if i%3==0:vignette(v,number())
	var line=g.text(v,g.life.pair(row,2),20)
	line.visible_ratio=0.0
	line.create_tween().tween_property(line,"visible_ratio",1.0,1.45)
	if i%3==2:
		for j in 3:g.button(v,g.life.pair(TITLES[number()],2+j*2),answer.bind(i,j))
		g.button(v,t("Mga pahayag","Accounts"),journal.bind(i-1))
	else:g.button(v,t("Itala","Record"),advance.bind(i),true)
func answer(i,j):
	if progress()!=i or not at_stop() or i%3!=2:return
	if i!=17 and j!=int(TITLES[number()][8]):
		s().wrong+=1
		g.life.fright(12)
		g.life.save()
		g.info(heading(),t("Hindi tugma sa salaysay. Balikan ang mga pahayag.","That contradicts the account. Review the testimony."),journal.bind(i-1))
		return
	if i==17:s().verdict=j
	advance(i)
func advance(i):
	if not active() or i!=progress() or not at_stop():return
	if i%3==1 and not s().clue:return
	g.close_modal()
	s().arc+=1
	s().clue=false
	g.life.earn(25,1)
	if i%3==2:
		g.coins+=650
		g.life.earn(50,2)
	g.life.save()
	if progress()==18:end_card()
	else:g.life.toast(objective())
func end_card():
	var ending=clampi(s().verdict,0,2)
	var v=g.mission.card(heading(),761,"v73_end"+str(ending))
	g.text(v,g.life.pair(ENDINGS[ending],1),21)
	g.text(v,t("Mga larawan   ","Photos   ")+str(s().snapshots.size())+"    /    "+t("Maling sagot   ","Errors   ")+str(s().wrong),17,g.MINT)
	g.button(v,t("Mga pahayag","Review accounts"),journal.bind(17))
	g.button(v,t("Mga naunang kaso","Earlier cases"),g.ext.legacy_casebook)
	g.button(v,t("Ituloy sa Salina","Continue to Salina"),g.expansion.page)
	g.button(v,t("Bumalik","Return"),g.close_modal)
func mount():
	if at_stop() and progress()%3==1:spawn()
func detach():
	pending_photo=null
	hunting=false
	hidden=false
	spirit=null
	refuge=null
	tint=null
	view=null
func spawn():
	if is_instance_valid(spirit):return
	spirit=preload("res://scripts/apparition.gd").new()
	spirit.variant=number() if at_stop() else randi_range(0,5)
	g.world.add_child(spirit)
	spirit.position=Vector2(351,155)
	spirit.z_index=585
	spirit.hide()
func scan():
	if g.expansion.past_clara() and g.expansion.iv.at_site():g.expansion.iv.page();return
	if g.expansion.community.active():g.expansion.community.case_page();return
	if g.expansion.at_case():g.expansion.inspect_scene();return
	if hunting:return
	if is_instance_valid(g.modal):g.close_modal()
	if at_mall() and not at_stop():
		g.life.toast(t("Sa pasilyo ng 1F, sa harap ng hagdan ang bakas.","Find the trace in the 1F hall, in front of the stairs."))
		return
	if not at_stop() or progress()%3!=1:
		g.city.daily.monitor_room()
		return
	if s().clue:read(progress());return
	if not g.time_button.is_night or (g.pos*S).distance_to(trace_point())>(38. if at_mall() else 84.):
		g.life.toast(t("Sa gabi, lumapit sa gintong marka.","At night, approach the gold marker."));return
	start_hunt(false)
func start_hunt(random_event):
	if hunting or not hunt_allowed():return
	spawn()
	optional=random_event
	watching=false
	previous=g.pos*S
	still=0
	pending_photo=null
	hidden=false
	hunting=true
	seconds=0.0
	hazard=0.0
	spirit.position=Vector2(350,148)
	spirit.show()
	spirit.restart()
	var goal=Vector2.INF
	# Both sides of the crossing stay on the bridge deck, clear of the river.
	var candidates=[Vector2(266,278),Vector2(416,270),Vector2(344,298),Vector2(344,235)]
	if g.world.kind=="mall":
		# Stay in the open aisle below the benches, to the far side of the player.
		spirit.position=Vector2(415 if previous.x<=344 else 273,292)
		candidates=[Vector2(176,315),Vector2(512,315),Vector2(252,312),Vector2(436,312)]
		if previous.x<344:candidates.reverse()
	if g.world.kind=="pier":
		spirit.position=Vector2(286 if previous.x>344 else 400,285)
	if g.world.kind=="bridge":
		candidates=[Vector2(286,218),Vector2(402,218)]
	for pt in candidates:
		if not g.free_at(pt/S):continue
		if not goal.is_finite() or pt.distance_to(previous)>goal.distance_to(previous):goal=pt
		if goal.distance_to(previous)>40:break
	if not goal.is_finite():
		hunting=false
		spirit.hide()
		g.life.toast(t("Walang ligtas na taguan. Subukang muli.","No safe refuge. Try again."))
		return
	refuge=preload("res://scripts/apparition.gd").new()
	refuge.variant=6
	g.world.add_child(refuge)
	refuge.position=goal
	refuge.visible=optional or number()!=2
	refuge.z_index=584
	if g.world.kind=="mall":
		refuge.modulate.a=0.
		refuge.create_tween().tween_property(refuge,"modulate:a",1.,.45)
	if is_instance_valid(g.kit.route):g.kit.route.hide()
	if is_instance_valid(g.prompt):g.prompt.hide()
	view=g.text(g.ui,"",17,g.MINT)
	view.add_theme_stylebox_override("normal",g.style(Color("#101c24f5"),g.MINT,10))
	view.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	view.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	g.place(view,Rect2(284,680,805,56))
	g.mission.sounds.play("appear")
	g.quest_drawer.hide()
	update_hint()
	g.mission.flicker()
	if not optional and g.saves.slot>0 and DisplayServer.get_name()!="headless":
		# The first rendered frame contains only mist. Tie the shutter to this hunt.
		var shutter=refuge.create_tween()
		shutter.tween_interval(spirit.Himay.RISE*.82)
		shutter.tween_callback(arm_camera.bind(spirit))
func arm_camera(source):
	if hunting and is_instance_valid(source) and source==spirit:
		RenderingServer.frame_post_draw.connect(capture.bind(source),CONNECT_ONE_SHOT)
func capture(source):
	if not hunting or not is_instance_valid(source) or source!=spirit:return
	var shot=g.get_viewport().get_texture().get_image()
	if shot==null or shot.is_empty():return
	# Keep the evidence frame inside the play area, away from the HUD.
	var frame:=Vector2i(shot.get_width()*.52,shot.get_height()*.57)
	var focus:Vector2=(source.position-Vector2(0,23))*Vector2(shot.get_size())/Vector2(688,384)
	var origin:=Vector2i(clampi(int(focus.x-frame.x*.5),0,shot.get_width()-frame.x),
		clampi(int(focus.y-frame.y*.5),int(shot.get_height()*.1),int(shot.get_height()*.87)-frame.y))
	shot=shot.get_region(Rect2i(origin,frame))
	shot.resize(608,372,Image.INTERPOLATE_NEAREST)
	pending_photo=shot
func can_hide():return hunting
func hide_or_escape():
	if hidden:return
	if not optional and number()==2:return
	if not optional and number()==5 and spirit.visible:
		g.life.toast(t("Hintaying maglaho ang anino.","Wait for the shadow to fade."))
		return
	if (g.pos*S).distance_to(refuge.position)<35:
		hidden=true
		g.actor.hide()
		seconds=0.0
		g.mission.sounds.play("door")
	else:g.life.toast(t("Lapitan ang kublihan na may ilaw.","Reach the lit hiding spot."))
func tick(dt):
	if not hunting:
		if hunt_allowed() and not g.world.wild and g.world.is_indoor() and g.time_button.is_night and g.quest_step>=g.Step.DONE and not g.quiet_night() and not at_stop() and not g.expansion.at_case() and not g.expansion.inspecting:
			idle-=dt
			if idle<=0:
				idle=randf_range(135,245)
				start_hunt(true)
		return
	seconds+=dt
	var target=g.pos*S
	var mode=0 if optional else number()
	var moving=target.distance_squared_to(previous)>.001
	previous=target
	watching=mode==1 and fmod(seconds,4.0)>2.55
	if not hidden:
		if mode==1 and watching and moving:hazard+=dt*83
		if mode==2:
			still=0.0 if moving else still+dt
			if still>=4.0:finish(true);return
			spirit.position=target+Vector2.from_angle(seconds*2.4)*(50-8*still)
		elif seconds>1.4 and not watching:
			if mode==3 and int(seconds/4.5)>int((seconds-dt)/4.5):
				var second=Vector2(688-refuge.position.x,refuge.position.y)
				if second!=refuge.position and g.free_at(second/S):refuge.position=second
			if mode==4:
				spirit.vanish()
				if int(seconds/2)>int((seconds-dt)/2) and is_instance_valid(g.expansion.scene):
					g.expansion.scene.effect("whisper",spirit.position,-8)
			if mode==5:
				var part=fmod(seconds,3.4)
				if part<1.9:
					if not spirit.visible:spirit.show()
					if part>1.46:spirit.vanish(.43)
				else:spirit.hide()
			spirit.position=spirit.position.move_toward(target,dt*(25+6*g.ext.x.hard))

	if hidden:spirit.position=spirit.position.move_toward(Vector2(340,76),dt*72)
	hazard=clampf(hazard+dt*(52 if not hidden and spirit.position.distance_to(target)<28 else -8),0,100)
	update_hint()
	if hidden and seconds>2.4:finish(true)
	elif hazard>=100 or seconds>30:finish(false)
func update_hint():
	var task=instruction()
	if hidden:task=t("Manatiling nakatago","Stay hidden")
	elif watching:task=t("Hinto! Nakatingin siya.","Stop! She's watching.")
	elif not optional and number()==2:task+="   %d / 4"%int(still)
	view.text=SPIRITS[spirit.variant]+"    ·    "+task+"    ·    "+t("Sapi ","Possession ")+"%d%%"%int(hazard)
func finish(success):
	g.actor.show()
	spirit.vanish()
	refuge.queue_free()
	view.queue_free()
	hunting=false
	hidden=false
	idle=170
	if not success:
		var echo=preload("res://scripts/apparition.gd").new()
		echo.variant=spirit.variant
		echo.instant=true
		echo.position=Vector2(688,555)
		echo.scale=Vector2(4,4)
		echo.z_index=605
		g.ui.add_child(echo)
		var zoom=echo.create_tween()
		zoom.tween_property(echo,"scale",Vector2(10,10),.22).set_trans(Tween.TRANS_QUAD)
		zoom.tween_property(echo,"modulate:a",0.0,.47)
		zoom.tween_callback(echo.queue_free)
		g.mission.sounds.play("wind")
		g.life.fright(30)
		g.life.toast(t("Nasapian ka. Magpahinga muna.","Possessed. Rest for a while.") if optional else t("Nasapian ka. Bumalik at pindutin ang [Z].","Possessed. Return and press [Z] to retry."))
	elif optional:
		g.life.fright(-15)
		g.life.earn(15,1)
	else:
		if pending_photo!=null:
			var stamp=str(int(Time.get_unix_time_from_system()*1000000))
			if pending_photo.save_png("user://bakas_"+stamp+".png")==OK:s().photos[str(progress())]=stamp
			pending_photo=null
		s().clue=true
		if not progress() in s().snapshots:s().snapshots.append(progress())
		s().repelled+=1
		g.life.save()
		read(progress())
