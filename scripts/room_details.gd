extends Node2D
## Place details once when a room is built. Rugs and shadows always stay under feet.
const Sheet=preload("res://assets/isidro/small_props.png")
const Plan=preload("res://scripts/room_props.gd")
const Nena=preload("res://scripts/nena_interior.gd")
const Hall=preload("res://scripts/hall_interior.gd")
const Municipal=preload("res://scripts/municipal_interior.gd")
const School=preload("res://scripts/school_interior.gd")
const STANDING=[40,41,42,46,47,48,49,62,64,65,66,67,68,69]
var panels:Array[Node2D]=[]
var lamps:Array=[]
var shade:ColorRect
var time:=0.
var frame:=0
var vents:Array=[]
var cool=true
# Wall opposite the existing family item and clear of the window trim.
const HOME={"rivera":[95,223],"santos":[81,475],"reyes":[73,223],"agbay":[72,475],"flores":[82,475],"marin":[91,223],"navarro":[77,475],"dizon":[94,223],"lim":[73,223]}

static func install(w,id:String):
	if not Plan.ITEMS.has(id):return
	var layer=new()
	layer.name="RoomDetails"
	layer.shade=w.get_node_or_null("Oras")
	for node in w.get_children():
		if node is Nena or node is Hall or node is Municipal or node is School:
			layer.panels.append(node)
	layer.lamps=Plan.LIGHTS.get(id,[])
	# Thin contact shadows are painted below shoes and the desk, never over the UI.
	if w.Layout.serves(id):
		for footprint:Rect2 in w.solids:
			if footprint.size.x>=21 and footprint.size.x<230 and footprint.end.y>145:
				var base=Vector2(footprint.get_center().x,footprint.end.y-1)
				w.contact_shadow(base,Vector2(footprint.size.x*.53,clampf(footprint.size.y*.14,2.,6.)),.13)
	layer.z_index=0

	w.add_child(layer)
	for item in Plan.ITEMS[id]:layer.place(w,id,item)
	if HOME.has(id):
		var keepsake=HOME[id]
		layer.place(w,id,[keepsake[0],keepsake[1],72,.78])
	layer.set_process(not layer.panels.is_empty() or not layer.vents.is_empty())

func place(w,id:String,item:Array):
	var k:int=item[0]
	var at:=Vector2(item[1],item[2])
	var side:=roundi(64*item[3])
	var tile:=Sprite2D.new()
	tile.texture=Sheet
	tile.region_enabled=true
	tile.region_rect=Rect2(k%12*64,floori(k/12.)*64,64,64)
	tile.centered=false
	tile.offset=Vector2(-32,-54)
	tile.scale=Vector2.ONE*side/64.
	tile.position=at
	tile.z_as_relative=true
	var ground:=k in [43,44,50,51,52,53,54,55,56,57,58,59,60,61,63]
	if ground:
		tile.z_index=-2
	elif k==89 and id.begins_with("ward"):
		tile.z_index=265
	elif k>=70:
		tile.z_index=0 if w.is_indoor() else int(at.y)
	else:
		tile.z_index=int(at.y)
		if k<40:
			# The tabletop is painted above its clerk. Details share its front edge.
			var face:int={"store":222,"hall":188,"terminal":171,"net":322,"cinema":181,"municipio":204}.get(id,0)
			if id in w.D.DEPARTMENTS:face=226
			if at.y>=face-65 and at.y<=face:tile.z_index=face
			for rect:Rect2 in w.solids:
				if at.x>=rect.position.x and at.x<rect.end.x and at.y>=rect.position.y-18 and at.y<=rect.end.y:
					tile.z_index=maxi(tile.z_index,mini(int(at.y)+53,int(rect.end.y)))
		elif k in STANDING and not w.wild:
			var wide:=roundi((24 if k in [47,64,66,67] else 16)*item[3])
			var depth:=maxi(4,roundi(8*item[3]))
			var bounds:=Rect2(at-Vector2(wide*.5,depth),Vector2(wide,depth+1))
			w.solids.append(bounds)
	if w.wild:tile.modulate=Color(.66,.73,.82,.88)
	if k<40:
		var shade_tile=Sprite2D.new()
		shade_tile.texture=Sheet
		shade_tile.region_enabled=true
		shade_tile.region_rect=tile.region_rect
		shade_tile.centered=false
		shade_tile.offset=tile.offset
		shade_tile.scale=tile.scale
		shade_tile.modulate=Color("28172945")
		shade_tile.position=at+Vector2(1,2)
		shade_tile.z_index=tile.z_index
		add_child(shade_tile)
	add_child(tile)
	if k==75:vents.append(at)

func daylight(light:float):
	if shade:shade.material.set_shader_parameter("gabi",clampf(1.-light,0.,1.))
	for panel in panels:
		if panel.night!=(light<.37):
			panel.night=light<.37
			panel.queue_redraw()

func _process(delta:float):
	time+=delta
	if time<.15:return
	time=fmod(time,.15)
	frame=(frame+1)%24
	if not vents.is_empty():queue_redraw()
	for panel in panels:
		if panel is School or panel.part.begins_with("live_") or panel.part in ["moving","sit","service","lobby_sit"]:
			panel.phase=frame%12 if panel is School else frame
			panel.queue_redraw()

func _draw():
	for vent in vents:
		if not cool:break
		for n in [-7,0,7]:
			var h=fposmod(frame+n,12.)/12.
			var v=vent+Vector2(n+round(sin(h*3.+n)),1+round(8*h))
			draw_line(v,v+Vector2(1,3),Color(.69,.93,.99,.38*sin(h*PI)),1.)
	for lamp in lamps:
		var tint:=Color("ffc75f" if lamp[0]==0 else "7adbea")
		for i in range(18,0,-1):
			tint.a=.018*(1.-i*.044)
			draw_circle(Vector2(lamp[1],lamp[2]),i*3.,tint)
