extends Node2D

## A single cue clock keeps the lights and figures in sync, even after a dropped frame.
const COVER_EFFECT := preload("res://scripts/title_atmosphere.gdshader")
const WORDMARK := preload("res://assets/soul-do-wordmark.png")
const LOOP_SECONDS := 24.0
const LIGHT_SECONDS := 12.0
const TICKS := 60
# Start of dissolution, fully dispersed, start of return, fully visible.
# Leave a quiet interval between clouds and keep the shop blackout on the first exit.
const SPIRITS := {
	"lady": [Vector4(1.53, 3.67, 4.24, 5.93), Vector4(7.06, 9.07, 9.77, 11.51)],
	"roof": [Vector4(1.30, 2.70, 3.51, 4.97), Vector4(6.41, 7.93, 8.90, 10.10)],
	"sky": [Vector4(0.65, 1.98, 2.44, 3.62), Vector4(8.83, 10.21, 10.62, 11.94)],
	"green": [Vector4(2.57, 3.81, 4.57, 5.82), Vector4(6.38, 7.61, 8.13, 9.29)],
	"alley": [Vector4(1.70, 2.80, 3.44, 4.32), Vector4(5.70, 6.75, 7.18, 8.12), Vector4(9.50, 10.53, 11.00, 11.94)],
}
# (start, end, remaining light). No full-screen flashes.
const SHOP := [
	Vector3(2.39,2.54,0.12), Vector3(2.64,2.73,0.58), Vector3(2.86,4.14,0.015),
	Vector3(4.14,4.24,0.37), Vector3(4.24,4.41,0.04), Vector3(4.41,4.55,0.71),
	Vector3(7.94,8.06,0.16), Vector3(8.29,9.14,0.015), Vector3(9.14,9.31,0.52),
	Vector3(10.45,10.62,0.18),
]
const STREET := [
	Vector3(0.49,0.61,0.18), Vector3(0.82,1.81,0.0), Vector3(1.81,1.96,0.47),
	Vector3(1.96,2.07,0.06), Vector3(5.07,5.22,0.5), Vector3(5.32,5.94,0.0),
	Vector3(6.95,7.08,0.11), Vector3(9.73,9.88,0.19), Vector3(10.09,11.04,0.0),
	Vector3(11.04,11.16,0.45),
]
const JEEP := [Vector3(1.41,1.68,0.18), Vector3(5.82,6.51,0.03), Vector3(8.78,8.96,0.35), Vector3(10.36,10.94,0.05)]

var cover_material: ShaderMaterial
var elapsed := 0.0
var last_tick := -1

func attach_to(cover: TextureRect) -> void:
	cover_material = ShaderMaterial.new()
	cover_material.shader = COVER_EFFECT
	cover_material.set_shader_parameter("lettering", WORDMARK)
	cover.material = cover_material
	last_tick = -1
	set_title_time(0.0)

func lamp(cues: Array, t: float) -> float:
	for slot: Vector3 in cues:
		if t >= slot.x and t < slot.y:
			return slot.z
	return 1.0

# Each arc starts in a new place, travels through the mist, and ends
# while fully hidden. The first arc crosses the loop boundary.
const ARCS := {
	"lady": [
		[Vector2(294,546), Vector2(465,616), Vector2(545,440)],
		[Vector2(833,488), Vector2(686,585), Vector2(580,464)],
		[Vector2(83,534), Vector2(199,610), Vector2(351,493)],
		[Vector2(1292,505), Vector2(1153,590), Vector2(1032,457)],
	],
	"roof": [
		[Vector2(307,97), Vector2(185,212), Vector2(92,116)],
		[Vector2(486,81), Vector2(633,103), Vector2(800,56)],
		[Vector2(1277,112), Vector2(1176,48), Vector2(1040,131)],
		[Vector2(922,85), Vector2(794,104), Vector2(658,51)],
	],
	"sky": [
		[Vector2(1103,145), Vector2(973,66), Vector2(811,75)],
		[Vector2(1089,261), Vector2(1174,364), Vector2(1295,233)],
		[Vector2(54,173), Vector2(202,41), Vector2(350,122)],
		[Vector2(636,72), Vector2(525,102), Vector2(385,64)],
	],
	"green": [
		[Vector2(810,417), Vector2(931,460), Vector2(1062,405)],
		[Vector2(74,259), Vector2(192,341), Vector2(305,281)],
		[Vector2(535,429), Vector2(717,493), Vector2(843,419)],
		[Vector2(1293,370), Vector2(1190,281), Vector2(1094,328)],
	],
	"alley": [
		[Vector2(1319,381), Vector2(1252,470), Vector2(1121,416)],
		[Vector2(558,470), Vector2(434,394), Vector2(277,435)],
		[Vector2(828,93), Vector2(965,36), Vector2(1074,90)],
		[Vector2(859,452), Vector2(1021,387), Vector2(1188,437)],
		[Vector2(327,220), Vector2(189,299), Vector2(63,223)],
		[Vector2(505,423), Vector2(638,442), Vector2(835,471)],
	],
}

# The four components sent to the material are the centre, facing and mist age.
# Age advances from 0 to 1 during departure, 1 to 2 during arrival.
func flight(key: String, seconds: float) -> Vector4:
	var windows: Array = SPIRITS[key]
	var t := fposmod(seconds, LIGHT_SECONDS)
	var cycle := floori(seconds / LIGHT_SECONDS)
	var i := 0
	var start: float = windows.back().z - LIGHT_SECONDS
	var age := 0.0
	for cue: Vector4 in windows:
		if t < cue.y:
			if t > cue.x:
				age = inverse_lerp(cue.x, cue.y, t)
			break
		if t <= cue.z:
			age = 1.0
			break
		start = cue.z
		i += 1
		if t < cue.w:
			age = 1.0 + inverse_lerp(cue.z, cue.w, t)
			break
	var finish: float = windows[i].y if i < windows.size() else windows[0].y + LIGHT_SECONDS
	var fraction := clampf(inverse_lerp(start,finish,t),0.0,1.0)
	var index: int = (cycle * windows.size() + i) % ARCS[key].size()
	var arc: Array = ARCS[key][index]
	var from: Vector2 = arc[0]
	var via: Vector2 = arc[1]
	var to: Vector2 = arc[2]
	var location := from.lerp(via,fraction).lerp(via.lerp(to,fraction),fraction)
	var facing := signf(to.x - from.x)
	if key in ["sky","green"]:
		facing = -facing
	return Vector4(location.x,location.y,facing,age)

func set_title_time(seconds: float) -> void:
	elapsed = fposmod(seconds, LOOP_SECONDS)
	var tick := floori(elapsed * TICKS + 0.0001) % int(LOOP_SECONDS*TICKS)
	if tick == last_tick:
		return
	last_tick = tick
	var t := float(tick) / TICKS
	var phase := fposmod(t, LIGHT_SECONDS)
	cover_material.set_shader_parameter("mist_phase", t / LOOP_SECONDS)
	cover_material.set_shader_parameter("tick", phase*30.)
	cover_material.set_shader_parameter("lamps", Vector3.ONE if get_meta("steady",false) else Vector3(lamp(SHOP,phase),lamp(STREET,phase),lamp(JEEP,phase)))
	for key in SPIRITS:
		cover_material.set_shader_parameter(key, flight(key,t))

func _process(delta: float) -> void:
	set_title_time(elapsed + delta)
