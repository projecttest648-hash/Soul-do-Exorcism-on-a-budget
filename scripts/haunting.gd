extends Node2D

const Elena=preload("res://scripts/elena.gd")
const Himay=preload("res://scripts/himay.gd")
const SPIRIT_NAMES := {
	"sari_lane":"Anino sa eskinita",
	"road":"Multo sa kalsada",
	"parking":"Multo sa paradahan",
	"junk_shadow":"Anino sa junk shop",
	"court_side":"Multo sa gilid ng court",
	"store_wisp":"Multo sa loob ng tindahan",
}
const REACH := 36.0
const ELENA_FADE_SECONDS := Himay.FALL
const HUB_SPIRITS := [
	["sari_lane",0,Vector2(229,174),Vector2(24,26)],
	["road",0,Vector2(430,203),Vector2(27,29)],
	["parking",1,Vector2(103,247),Vector2(26,28)],
	["junk_shadow",2,Vector2(242,275),Vector2(27,32)],
	["court_side",1,Vector2(577,287),Vector2(27,29)],
]

class Spirit:
	var holder: Node2D
	var anchor := Vector2.ZERO
	var phase := 0.0
	var elena := false
	var body:Elena
	var mist:Himay
	var presence:=0.
	var at_release:=1.
	var glow:Sprite2D
	var release_time:=-1.0
	var fade := -1.0
	var start_fade_at := Vector2.ZERO
	var tint := Color.WHITE

var spirits: Dictionary[String, Spirit] = {}
var halo: GradientTexture2D
var clock := 0.0
var actor_height:float
var observer:=Vector2.INF
var focus:=""
var approach:=0.0
var motes := PackedVector3Array()

func populate(area: String, cleared: Array[String], show_elena: bool, height:float) -> void:
	actor_height=height
	name = "HauntedBarangay"
	scale = Vector2(2,2)
	z_index = 592
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match area:
		"hub":
			for entry in HUB_SPIRITS:
				if entry[0] not in cleared:
					add_spirit(entry[0],entry[1],entry[2],entry[3])
		"store":
			if "store_wisp" not in cleared:
				add_spirit("store_wisp",0,Vector2(448,236),Vector2(28,30))
		"court":
			if show_elena:
				add_elena(Vector2(344,217))
	var rng := RandomNumberGenerator.new()
	rng.seed = 339
	for i in range(28 if area == "hub" else 16):
		var low := Vector2(112,104) if area == "store" else Vector2(10,44)
		var high := Vector2(575,341) if area == "store" else Vector2(676,366)
		motes.append(Vector3(rng.randf_range(low.x,high.x),rng.randf_range(low.y,high.y),rng.randf_range(0,TAU)))

func add_elena(at:Vector2) -> Spirit:
	return add_spirit("elena",3,at,Vector2(actor_height*0.82,actor_height))

func comfort_elena() -> void:
	var spirit:=spirits.get("elena") as Spirit
	if not spirit or spirit.release_time>=0: return
	spirit.release_time=0.0
	spirit.body.change(Elena.Mood.PEACEFUL)
	spirit.body.visible=true
	spirit.body.material=ShaderMaterial.new()
	spirit.body.material.shader=Himay.VEIL
	spirit.body.material.set_shader_parameter("cell",Vector2(64,96))
	spirit.mist.visible=false
	spirit.tint=Color("#ffda89")
	var t:=spirit.glow.create_tween()
	t.tween_property(spirit.glow,"modulate",Color("#fff4bbec"),0.26)
	t.tween_property(spirit.glow,"modulate",Color("#ffdc906e"),0.94)

func add_spirit(key: String, shape: int, point: Vector2, size: Vector2) -> Spirit:
	var spirit := Spirit.new()
	spirit.anchor = point
	spirit.phase = float(spirits.size())*0.67
	spirit.tint = [Color("#70f8bc"),Color("#82d9ff"),Color("#718ac0"),Color("#97ffd8")][shape]
	spirit.holder = Node2D.new()
	spirit.holder.name = "Spirit_"+key
	if key!="elena":spirit.holder.modulate.a=0.0
	spirit.holder.position = point
	add_child(spirit.holder)
	var shadow := Sprite2D.new()
	shadow.texture = glow_texture()
	shadow.scale = Vector2(size.x/35.0,size.y/42.0)
	shadow.modulate = Color(spirit.tint,0.36 if shape != 2 else 0.18)
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shadow.position.y = -size.y*0.52
	spirit.holder.add_child(shadow)
	if key=="elena":
		spirit.elena=true
		spirit.body=Elena.new()
		spirit.body.fit_height(actor_height)
		spirit.body.visible=false
		spirit.mist=Himay.new()
		spirit.mist.configure(12,actor_height)
		spirit.holder.add_child(spirit.mist)
		spirit.glow=shadow
		spirit.holder.add_child(spirit.body)
		spirits[key]=spirit
		return spirit
	var id:=SPIRIT_NAMES.keys().find(key)
	spirit.mist=Himay.new()
	spirit.mist.configure(id,actor_height)
	spirit.holder.add_child(spirit.mist)
	shadow.hide()
	spirits[key] = spirit
	return spirit

func glow_texture() -> GradientTexture2D:
	if halo == null:
		var ramp := Gradient.new()
		ramp.set_color(0,Color(1,1,1,0.85))
		ramp.set_color(1,Color(1,1,1,0.0))
		halo = GradientTexture2D.new()
		halo.gradient = ramp
		halo.fill = GradientTexture2D.FILL_RADIAL
		halo.fill_from = Vector2(0.5,0.5)
		halo.fill_to = Vector2(1,0.5)
		halo.width = 64
		halo.height = 64
	return halo

func nearby_spirit(point: Vector2, limit: float) -> String:
	var closest := ""
	var distance := minf(REACH,limit)
	for key in spirits:
		var spirit := spirits[key]
		if spirit.elena or spirit.fade >= 0.0 or spirit.holder.modulate.a < 0.28: continue
		var range_to := point.distance_to(spirit.holder.position)
		if range_to >= distance: continue
		closest = key
		distance = range_to
	return closest

func dissipate(key: String) -> bool:
	if not spirits.has(key) or spirits[key].fade >= 0.0: return false
	var spirit := spirits[key]
	spirit.fade = 0.0
	spirit.at_release=spirit.presence
	spirit.start_fade_at = spirit.holder.position
	return true

func rest():
	focus=""
	observer=Vector2.INF
	approach=0.0
	for s in spirits.values():
		if not s.elena:
			s.holder.modulate.a=0
			s.presence=0.

func _process(delta: float) -> void:
	clock += delta
	var choice:=""
	var nearest:=64.0
	for id in spirits:
		var ghost:=spirits[id]
		if ghost.elena or ghost.fade>=0.0:continue
		var distance:=observer.distance_to(ghost.anchor)
		if distance<nearest:
			choice=id
			nearest=distance
	if choice!=focus:
		focus=choice
		approach=0
	approach+=delta
	for key in spirits.keys():
		var spirit := spirits[key]
		if spirit.fade >= 0.0:
			spirit.fade += delta
			var fade_seconds := ELENA_FADE_SECONDS if spirit.elena else Himay.FALL
			var t := minf(1.0,spirit.fade/fade_seconds)
			if spirit.elena:
				spirit.holder.position=spirit.start_fade_at+Vector2(0,-9)*t
				var fall:=smoothstep(0.,1.,t)
				spirit.mist.pose(clock,1.-fall,true)
				if spirit.body.visible:
					spirit.body.material.set_shader_parameter("disperse",fall)
				spirit.holder.modulate.a=1.-fall*fall
			else:
				spirit.mist.pose(clock,spirit.at_release*(1.-smoothstep(0.,1.,t)),true)
			if t >= 1.0:
				spirit.holder.queue_free()
				spirits.erase(key)
			continue
		var wave := clock+spirit.phase
		var drift := 1.25 if spirit.elena else 2.0
		var rise := 0.9 if spirit.elena else 1.0
		spirit.holder.position = spirit.anchor+Vector2(sin(wave*1.15)*drift,sin(wave*2.4)*rise)
		spirit.holder.rotation = sin(wave*2.0)*(0.016 if spirit.elena else 0.0)
		if spirit.elena:
			if spirit.release_time>=0: spirit.release_time+=delta
			else:spirit.mist.pose(clock,smoothstep(0.,Himay.RISE,clock),false)
			spirit.holder.modulate.a = 0.95+sin(wave*2.1)*0.04
		else:
			var showing:bool=key==focus and approach>1.45
			spirit.presence=move_toward(spirit.presence,1. if showing else 0.,delta/(Himay.RISE if showing else Himay.FALL))
			var strength:=smoothstep(0.,1.,spirit.presence)
			spirit.holder.modulate.a=smoothstep(0.,.32,strength)
			if strength>0:spirit.mist.pose(wave,strength,not showing)
	queue_redraw()

func _draw() -> void:
	if focus=="" and not spirits.has("elena") and not spirits.values().any(func(s):return s.fade>=0.0):return
	for mote in motes:
		var wave := clock*0.75+mote.z
		var pulse := maxf(0.0,sin(wave))
		if pulse < 0.27: continue
		var point := Vector2(mote.x+sin(wave)*14,mote.y+cos(wave*1.4)*7)
		draw_circle(point,3.2,Color(0.24,0.88,0.66,pulse*0.11))
		draw_circle(point,1.0,Color(0.59,1.0,0.82,pulse*0.69))
	for spirit: Spirit in spirits.values():
		if spirit.release_time>=0.0 and spirit.release_time<1.6 and spirit.fade<0:
			var u:=spirit.release_time/1.6
			for j in 14:
				var a:=j*2.4
				var dx:=sin(a)*(9.0+u*12)
				var dy:=cos(a)*9.0-11.0-u*(13.0+j)
				var dust:=spirit.holder.position+Vector2(dx,dy)
				draw_rect(Rect2(dust.round(),Vector2.ONE*(1+j%2)),Color(spirit.tint,sin(PI*u)))
		if spirit.fade < 0.0: continue
		var t := spirit.fade
		for i in range(12):
			var angle := TAU*i/12.0
			var ray := Vector2(cos(angle),sin(angle))
			var point := spirit.start_fade_at+Vector2(0,-12-t*22)+ray*t*(29+i%3*9)
			draw_circle(point,1.2,Color(spirit.tint,maxf(0.0,1.0-t/0.8)))
