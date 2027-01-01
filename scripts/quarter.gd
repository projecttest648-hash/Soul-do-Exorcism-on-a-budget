extends Node2D
var h
var g
var elapsed:=0.0
var haunted:=0.0
var phase:=0
var street:=false
var roof:=false
var lanes=[]
var rumble:AudioStreamPlayer
var rain:AudioStreamPlayer
var strike:=0.0
var wait:=9.0
var tick:=0.0
var paint_time:=0.0
var had_haunt:=false
var level:=0
var decorations=[]
var service
var sheet:ColorRect
var overlay:ColorRect
var mist:=0.0
var wet:=0.0
var sky:=0.0
var thunder:=-1.0
var flashes:=0
var peals:=0
var weather_clock:=0.0
var weather_frame:=0.0
var last_position:=Vector2.ZERO
var wakes=[]
var poles=[]
var road_units=[]
var grates
func light_vehicles():
	var day=g.time_button.daylight
	var outage=g.expansion.scene.outage if is_instance_valid(g.expansion.scene) else 0.
	var ride=g.city.road.unit
	if is_instance_valid(ride) and ride not in road_units:road_units.append(ride)
	for unit in road_units:
		if not is_instance_valid(unit) or not unit.visible:continue
		var local=0.
		if day<1.0:
			var nearest:=78.0*78.0
			for pole in poles:
				if outage>pole.x*.002 and outage<6.96-pole.x*.004:continue
				nearest=minf(nearest,unit.position.distance_squared_to(pole))
			local=1.-smoothstep(8.,78.,sqrt(nearest))
		var power=clampf(lerpf(.62+.58*local,1.,day)-.105*wet,.38,1.2)
		if unit is Sprite2D:
			unit.get_node("RunningGear").floor_shade.modulate.a=minf(power,1.)
		else:unit.shade_power=power

func road_info(unit,kind,braking):
	var direction=signf(unit.scale.x)
	if unit is Sprite2D:
		direction=(-1. if kind in [3,15] else 1.)*(-1. if unit.flip_h else 1.)
	var model:int={3:0,2:1,15:3,16:2}.get(kind,5)
	if unit.get_script()==preload("res://scripts/city_traffic.gd"):
		if unit.special>0:model=5+unit.special
		elif kind==15 and unit.variant%2:model=4
	return Vector4(direction,kind,float(braking),model)
var shade:Node2D
var shutters={}
func street_detail():
	shade=Node2D.new()
	shade.name="SunShadows"
	shade.z_index=-1
	g.world.add_child(shade)
	shade.draw.connect(paint_shade)
	for id in g.expansion.HOURS:
		if not g.world.exits.has(id):continue
		var p=g.world.exits[id]
		var gate=Node2D.new()
		gate.position=p-Vector2(0,7)
		gate.z_index=int(p.y)-6
		g.world.add_child(gate)
		var worker=preload("res://scripts/human_walk.gd").new(1,24)
		gate.add_child(worker)
		shutters[id]=[gate,worker,float(g.expansion.closed(id))]
		gate.draw.connect(paint_gate.bind(id))

func paint_gate(id):
	var gate=shutters[id][0]
	var height=roundi(shutters[id][2]*25)
	if height<1:return
	gate.draw_rect(Rect2(-10,-26,20,height),Color("41454a"))
	for j in range(0,height,3):gate.draw_rect(Rect2(-10,j-26,20,1),Color("737979"))
	gate.draw_rect(Rect2(-3,height-28,6,2),Color("bb9d68"))

func paint_shade():
	if not is_instance_valid(g.time_button):return
	var sun=g.time_button.daylight
	var dx=clampf((720.-g.game_minutes)/355.,-1.,1.)
	var ink=Color(.06,.07,.16,(.045+.16*sun)*(1.-.19*level))
	for tree in g.world.swaying_trees:
		if not is_instance_valid(tree) or not tree.visible:continue
		var offset=Vector2(dx*23+tree.rotation*30,7)
		shade.draw_line(tree.position,tree.position+offset,ink,5)
		shade.draw_set_transform(tree.position+offset,0,Vector2(1.,.33))
		shade.draw_circle(Vector2.ZERO,20,ink)
		shade.draw_set_transform(Vector2.ZERO)
	for e in g.world.eaves:
		var edge=Vector2(e.x-e.z,e.y)
		var far=edge+Vector2(e.z*2,0)
		var cast=Vector2(dx*16,4+absf(dx)*6)
		shade.draw_colored_polygon(PackedVector2Array([edge,far,far+cast,edge+cast]),ink)

func weather_detail(dt):
	var w=g.world
	w.gust_strength=(.8+.4*level)*(.86+.27*sin(elapsed*1.8)+.21*sin(elapsed*.73)+.16*sin(elapsed*2.5))
	if not is_instance_valid(shade):return
	for id in shutters:
		var row=shutters[id]
		var stop=float(g.expansion.closed(id))
		var worker=row[1]
		worker.visible=row[2]!=stop
		if not worker.visible:continue
		row[2]=move_toward(row[2],stop,dt*.42)
		var progress=row[2] if stop==1. else 1.-row[2]
		worker.position=Vector2(-10-16*absf(progress*2-1),3)
		worker.walk(Vector2(1. if progress<.5 else -1.,0))
		row[0].queue_redraw()
	shade.queue_redraw()

func verge():
	if not is_instance_valid(shade):return
	for tree in g.world.swaying_trees:
		if not is_instance_valid(tree) or not tree.visible:continue
		var p=tree.position
		if absf(p.y-g.world.street_y(p.x))<36:continue
		for n in 7:
			var x=roundf(p.x+n*3-9)
			var y=roundf(p.y+4+sin(n*7)*2)
			var lean=roundf(g.world.gust_strength*(1.2+sin(elapsed*3+x*.09)))
			draw_line(Vector2(x,y),Vector2(x+lean,y-3-n%3),Color("718448ab"),1.)

# Contact points are sampled once per outdoor scene. A roof has a top, lip and landing.
var cloud:=0.
var drops:=0.
var sunbreak:=0.
var catchments=[]
var showers=[]
const TILES={
	"hub":[Rect2(61,62,116,80),Rect2(273,32,143,108),Rect2(490,62,116,80),Rect2(76,259,94,60),Rect2(216,250,104,94)],
	"avenida":[Rect2(32,57,153,96),Rect2(273,42,146,111),Rect2(499,73,151,80),Rect2(61,230,138,85),Rect2(289,230,108,83),Rect2(482,230,135,84)]
}
func catch_rain():
	if roof:return
	var rng=RandomNumberGenerator.new()
	rng.seed=absi(hash(g.world.kind))+31
	if TILES.has(g.world.kind):
		catchments=TILES[g.world.kind]
	elif street or g.world.kind in ["village","subdi","island","busport","eresa","pier","fair","depot"]:
		for r in g.world.solids:
			if r is Rect2 and r.position.y>4 and r.size.x>55 and r.size.x<300 and r.size.y>42 and r.size.y<165:
				catchments.append(r)
		for e in g.world.eaves:
			var found=false
			for r in catchments:
				if r.grow(16).has_point(Vector2(e.x,e.y)):found=true
			if not found and e.z>23:catchments.append(Rect2(e.x-e.z,e.y-60,e.z*2,60))
	for i in 458:
		var pos=Vector2(rng.randi_range(0,687),rng.randi_range(1,383))
		var ground=true
		for r in catchments:
			if r.has_point(pos):ground=false
		var on_top=not catchments.is_empty() and i%5==0
		if on_top:
			var r=catchments[rng.randi_range(0,catchments.size()-1)]
			pos=Vector2(rng.randi_range(r.position.x+5,r.end.x-5),r.position.y+rng.randi_range(4,15))
		showers.append([pos,rng.randf(),rng.randf_range(1.1,2.2),i%3,2 if on_top else (1 if ground else 0)])
func air(dt):
	if roof:return
	if level>0:
		cloud=move_toward(cloud,1.,dt*.32)
		if cloud>.72 or drops>0.:drops=move_toward(drops,float(level),dt*1.4)
		sunbreak=0.
	else:
		drops=move_toward(drops,0.,dt*1.16)
		cloud=move_toward(cloud,0.,dt*.205)
		sunbreak=sin(PI*cloud)*g.time_button.daylight
	g.set_meta("rain_front",Vector2(cloud,drops))
func splash(pos,u,roof_hit,tint):
	var strength=1.-u
	var radius=roundi(1.+5*u)
	var edge=Color(.75,.92,1.,strength*tint)
	if u<.37:draw_rect(Rect2(pos-Vector2(1,0),Vector2(3,1)),edge)
	for s in [-1,1]:
		var speck=(pos+Vector2(s*radius,-sin(u*PI)*(4 if roof_hit else 2))).round()
		draw_rect(Rect2(speck,Vector2(1,1)),edge)
		if not roof_hit:
			draw_rect(Rect2(pos+Vector2(radius*s,0),Vector2(1,1)),edge)
			draw_rect(Rect2(pos+Vector2(-radius*.5,s).round(),Vector2(radius,1)),Color(.68,.84,.93,strength*tint*.52))
func shower():
	var size=clampf(drops/3.,0.,1.)
	var tilt=.14+.062*sin(weather_clock*.93)
	var count=int((237 if g.vigil.prefs.low else 458)*pow(size,.64))
	for i in count:
		var slot=showers[i]
		var u=fposmod(weather_clock*slot[2]+slot[1],1.)
		var at=slot[0]
		var deep=slot[3]
		var hit=slot[4]
		var tint=.33+.09*deep+.07*size
		if u<.74:
			var span=(1.-u/.74)*(128.+deep*27.)
			var tip=at+Vector2(tilt,-1.)*span
			# Rain above the edge re-enters at the bottom of the viewport.
			tip.y=fposmod(tip.y,384.)
			tip.x=fposmod(tip.x,688.)
			var start=tip+Vector2(tilt,-1.)*(4+deep*2+size*2)
			draw_line(start.round(),tip.round(),Color(.68,.84,1.,tint*.72),1.)
			if deep==2:draw_rect(Rect2(tip.round(),Vector2(1,2)),Color(.78,.92,1.,tint))
		elif hit>0:
			splash(at,(u-.74)/.26,hit==2,tint*(1.55 if hit==2 else 1.))
	if drops<.05:return
	for r in catchments:
		var lip=r.position.y+clampf(r.size.y*.23,13.,25.)
		for j in range(2 if drops<1.4 else 5):
			var x=r.position.x+r.size.x*[.04,.95,.75,.14,.62][j]
			var u=fposmod(weather_clock*(1.1+.09*j)+j*.47+r.position.x*.02,1.)
			var e=Vector2(x,lip).round()
			draw_rect(Rect2(e-Vector2(2,0),Vector2(5,1)),Color(.75,.87,.91,.28))
			if u<.74:
				var fall=(r.end.y+1.-lip)*u*u/.5476
				var drip=e+Vector2(-u,fall).round()
				draw_line(drip,drip-Vector2(0,1+roundi(8*u)),Color(.68,.86,.98,.54),1.)
				draw_rect(Rect2(drip,Vector2(1,2)),Color(.86,.93,1.,.85))
			else:splash(Vector2(roundi(x)-1,r.end.y+1),(u-.74)/.26,false,.94)

func setup_layer():
	overlay=ColorRect.new()
	overlay.name="StreetWeather"
	overlay.size=Vector2(688,384)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.z_index=-7
	add_child(overlay)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scripts/monsoon.gdshader")
	overlay.material=mat
	mat.set_shader_parameter("outdoors",not roof)
	if street:
		grates=preload("res://scripts/kanal.gd").new()
		grates.install(g.world)
		sheet=ColorRect.new()
		sheet.name="WetAsphalt"
		sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
		sheet.position=Vector2(0,146)
		sheet.size=Vector2(688,110)
		sheet.z_index=-18
		g.world.add_child(sheet)
		var surface=ShaderMaterial.new()
		surface.shader=preload("res://scripts/wet_road.gdshader")
		sheet.material=surface
		var road_data=Image.create(688,1,false,Image.FORMAT_RF)
		for x in 688:road_data.set_pixel(x,0,Color(g.world.street_y(x)/384.0,0,0))
		surface.set_shader_parameter("asphalt",ImageTexture.create_from_image(road_data))
		surface.set_shader_parameter("fleet",preload("res://scripts/pasada_art.gd").FLEET)
		surface.set_shader_parameter("curb",28. if g.world.design else 23.)
		for unit in g.world.get_children():
			if unit.has_node("RunningGear") or unit.get_script()==preload("res://scripts/city_traffic.gd"):
				road_units.append(unit)
		var lights=PackedVector4Array()
		for light in g.world.night_lights:
			if light.z in [69.,73.] and absf(light.y-201)<40:
				poles.append(Vector2(light.x,light.y))
				lights.append(Vector4(light.x,7 if light.y<201 else -7,0,0))
		surface.set_shader_parameter("count",mini(14,lights.size()))
		lights.resize(14)
		surface.set_shader_parameter("lights",lights)
	mist=1.0 if g.quiet_night() and not roof else 0.0
	wet=0.0 if roof else float(g.get_meta("road_moisture",0.0))
	last_position=g.pos*Vector2(6.88,3.84)
	update_layer(0.0)

func update_layer(dt):
	air(dt)
	weather_clock+=dt
	if street:weather_detail(dt)
	var ghost_night=g.quiet_night()
	var fog=1.0 if not roof else (.46 if g.world.kind in ["hall","store"] else 0.0)
	mist=move_toward(mist,fog if ghost_night else 0.0,dt*.44)
	wet=move_toward(wet,drops if not roof else 0.0,dt*(.082 if wet>=1.35 and level==3 else .17 if wet>2 else .72))
	if not roof:g.set_meta("road_moisture",wet)
	elif g.has_meta("road_moisture"):g.set_meta("road_moisture",maxf(0.,g.get_meta("road_moisture")-dt*.04))
	var enabled=cloud>.001 or mist>.001 or wet>.001 or sky>0
	if street:
		light_vehicles()
		sheet.visible=wet>.001
		grates.update(weather_clock,wet)
	overlay.visible=cloud>.001 or mist>.001 or sky>0.0
	var feet=g.pos*Vector2(6.88,3.84)
	if not enabled:
		wakes.clear()
		last_position=feet
		return
	var mat=overlay.material
	mat.set_shader_parameter("t",weather_clock)
	mat.set_shader_parameter("cloud",cloud)
	mat.set_shader_parameter("sunbreak",sunbreak)
	mat.set_shader_parameter("flash",sky if g.vigil.prefs.flash else 0.)
	mat.set_shader_parameter("mist",mist)
	mat.set_shader_parameter("player",feet)
	if not street or wet<=.001:return
	mat=sheet.material
	mat.set_shader_parameter("t",weather_clock)
	mat.set_shader_parameter("wet",wet)
	mat.set_shader_parameter("daylight",g.time_button.daylight)
	var cars=PackedVector4Array()
	var info=PackedVector4Array()
	for lane in lanes:
		var v=lane[0]
		if v.visible:
			info.append(road_info(v,lane[5].kind,lane[5].braking))
			cars.append(Vector4(v.position.x,v.position.y,lane[6],lane[5].rolling))
	var ride=g.city.road
	if is_instance_valid(ride.unit):
		info.append(road_info(ride.unit,[0,2,15,4][ride.model()],ride.decel))
		var p=ride.unit.position
		cars.append(Vector4(p.x,p.y,34 if ride.model()==3 else 24,minf(1,absf(ride.speed)/81.0)))
	mat.set_shader_parameter("car_count",cars.size())
	info.resize(11)
	mat.set_shader_parameter("vehicle_info",info)
	cars.resize(11)
	mat.set_shader_parameter("cars",cars)
	if not ride.driving and feet.distance_to(last_position)>6.5:
		if absf(feet.y-g.world.street_y(feet.x))<25 and wet>.38 and last_position!=Vector2.ZERO:wakes.append([feet,weather_clock])
		last_position=feet
	while not wakes.is_empty() and weather_clock-wakes[0][1]>.75:wakes.pop_front()

func setup(host):
	h=host
	g=h.g
	z_index=589
	scale=Vector2(2,2)
	street=g.world.kind in h.D.ROUTE
	roof=g.world.is_indoor() and g.world.kind not in ["subdi","woods","village","pier","busport","depot","island","fair","uwakan","eresa","cemetery","campo_lane","bridge","court"]
	if street:
		service=preload("res://scripts/street_service.gd").new()
		service.setup(self)
		street_detail()
	if not roof:
		rain=AudioStreamPlayer.new()
		rain.stream=load("res://assets/monsoon60.wav")
		rain.volume_db=-28
		add_child(rain)
		rain.finished.connect(rain.play.bind(0.0))
		rumble=AudioStreamPlayer.new()
		rumble.stream=load("res://assets/storm60.wav")
		rumble.volume_db=-12
		add_child(rumble)
	catch_rain()
	decorate()
	refresh()
	if not roof and level>0:
		var front=g.get_meta("rain_front",Vector2.ZERO)
		cloud=front.x
		drops=front.y
	setup_layer()
# 30-day months follow the rent cycle. Cumulative odds per six-hour period.
const WEATHER=[[82,97,100],[88,98,100],[93,99,100],[94,99,100],[68,90,98],[42,73,95],[30,64,89],[27,60,86],[35,68,92],[45,75,95],[61,85,97],[74,92,99]]
func month_id(day):
	return floori((day-1)/30.0)%12
func seasonal(day,hour):
	var odds=WEATHER[month_id(day)]
	var roll=posmod(hash("isidro-%d-%d"%[day,floori(hour/6.0)]),100)
	if hour>=12 and hour<18:roll+=4
	roll=mini(roll,99)
	for i in 3:
		if roll<odds[i]:return i
	return 3
func summer():
	return month_id(h.l.state.day) in [2,3,4] and g.game_minutes>=540 and g.game_minutes<1020 and level==0
func calendar():
	var day=h.l.state.day
	var m=month_id(day)
	var season=h.t("Amihan","Cool season") if m<2 or m==11 else (h.t("Tag-init","Summer") if m<5 else h.t("Tag-ulan","Rainy season"))
	return h.t("Ene Peb Mar Abr May Hun Hul Ago Set Okt Nob Dis","Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec").split(" ")[m]+" "+str((day-1)%30+1)+"    ·    "+season
func refresh():
	var d=h.l.state.day
	var hour=int(g.game_minutes/60)
	var old=level
	level=seasonal(d,hour) if h.x.weather<0 else h.x.weather
	if h.x.weather<0 and h.x.final=="alarm" and level==3:level=2
	if street:service.sync_mode()
	if roof:return
	if level<2:
		strike=0.0
		thunder=-1.0
		sky=0.0
	if drops<.02:
		if rain.playing:rain.stop()
	elif not rain.playing and g.audio.fx_percent>0:rain.play()
	var fx=g.audio.fx_percent*.01
	rain.volume_db=-80.0 if fx<=0 else -30+drops*3+linear_to_db(fx*minf(1.,maxf(.01,drops)))
	rumble.volume_db=-80.0 if fx<=0 else -12+linear_to_db(fx)
	if fx<=0:
		rain.stop()
		rumble.stop()
	if level>1 and old<2:wait=randf_range(4,12)
func forecast():return h.t("Mainit","Hot") if summer() else [h.t("Maaliwalas","Clear"),h.t("Ulan","Rain"),h.t("Kulog at ulan","Storm"),h.t("Baha","Flood")][level]
func flood():return wet>=2.55 and street and absf(g.pos.y*3.84-g.world.street_y(g.pos.x*6.88))<27
func _process(dt):
	if not is_instance_valid(g.world) or h.view!=self or g.closing:return
	if is_instance_valid(g.modal):return
	tick+=dt
	if tick>.35:
		refresh()
		tick=0
	haunted=maxf(0,haunted-dt)
	if not roof and level>=2 and drops>1.:
		wait-=dt
		if wait<=0:
			strike=.47
			thunder=randf_range(.46,1.65)
			flashes+=1
			wait=randf_range(12.0,25.0)
		if thunder>0:
			thunder-=dt
			if thunder<=0:
				if g.audio.fx_percent>0:rumble.play()
				peals+=1
		strike=maxf(0.0,strike-dt)
		var age=.47-strike
		sky=.26*exp(-age*9.0)+.075*exp(-pow((age-.22)*23.0,2))
		if strike==0:sky=0
	if street:service.step(minf(dt,.1))
	weather_frame+=dt
	if weather_frame>=(.067 if g.vigil.prefs.low else .033) or strike>0.0:
		update_layer(weather_frame)
		weather_frame=0
	paint_time+=dt
	if roof and haunted==0 and not had_haunt and not h.at_home():return
	if paint_time>=(.2 if roof and haunted==0 and not had_haunt else 1.0/30.0):
		paint_time=0.0
		had_haunt=haunted>0
		queue_redraw()
func box(x,y,w,b,c):draw_rect(Rect2(round(x),round(y),w,b),Color(c))
func _draw():
	if h==null or h.view!=self:return
	if roof:
		if h.at_home() and "2" in h.x.living and h.x.electric==0:
			var pos=h.g.city.s.layouts.get(g.world.kind+"2",[433,104])
			for j in 15:draw_circle(Vector2(pos[0],pos[1]-29),48-j*3,Color(1,.82,.41,.02))
		if haunted>0:
			draw_rect(Rect2(0,0,688,384),Color(.03,.01,.07,.52+.15*sin(haunted*5)))
			for x in [287,298]:box(x,147+sin(haunted*3)*2,4,2,"f0da95")
		return
	verge()
	if summer() and cloud<.07:draw_rect(Rect2(0,0,688,384),Color(1,.63,.19,.065))
	if street:
		if h.x.ride>0:
			box(60,232,30,3,"82d9d4")
		if h.festival():
			for i in 48:
				var x=i*15
				var y=63+8*sin(i*.38)
				draw_line(Vector2(x,y),Vector2(x+15,63+8*sin((i+1)*.38)),Color("#5b493c"),1)
				draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+10,y),Vector2(x+6+sin(i+elapsed*3)*3,y+14)]),Color(["edad4d","b74543","419e9c","fcd378"][i%4]))
	if drops>0.:
		if street and wet>1.5:
			for lane in lanes:
				if not lane[0].visible:continue
				var movement=lane[5].rolling
				var feet=lane[0].position
				for side in [-1,1]:
					var track=36 if lane[5].kind==16 else (22 if lane[5].kind==3 else 14)
					var contact=feet+Vector2(side*track,-1)
					for j in 8:
						var age=fposmod(weather_clock*3.7+.618*j,1)
						var splash=contact+Vector2(side*(age*9-4),-sin(age*PI)*(1+j%4)*movement)
						draw_rect(Rect2(splash.round(),Vector2(2,1)),Color(.78,.91,1,(1-age)*.54*movement))
		shower()
		for wake in wakes:
			var u=(weather_clock-wake[1])/.75
			for side in [-1,1]:
				for k in 3:
					var dy=sin(minf(1,u*1.8)*PI)*(5+3*k)
					if u<.55:draw_rect(Rect2((wake[0]+Vector2(side*(4+u*(13+k*7)),1-dy+k)).round(),Vector2(1,2)),Color(.78,.94,1,.84-u))
				for k in 8:
					var a=PI*k/8
					draw_rect(Rect2((wake[0]+Vector2(cos(a)*14,sin(a)*5*side)*u).round(),Vector2(2,1)),Color(.76,.92,1,.54*(1-u)))

func decorate():
	if not h.at_home():return
	for old in decorations:
		old.hide()
		old.queue_free()
	decorations=[]
	var w=g.world
	if "0" in h.x.living:
		var rug=w.object("decor-v3.png",2,Vector2(245,330),Vector2(100,54))
		rug.modulate=[Color("ffab8c"),Color("9fdbff"),Color("efd594")][h.x.paint]
		rug.z_index=-7
		decorations.append(rug)
	if "1" in h.x.living:decorations.append(w.object(w.PROPS,14,Vector2(564,335),Vector2(42,47)))
	if "2" in h.x.living:decorations.append(w.object(w.PROPS,15,Vector2(432,104),Vector2(28,42)))
	if "3" in h.x.living:decorations.append(w.object(w.PROPS,2,Vector2(293,96),Vector2(50,55)))
	g.city.daily.arrange()
