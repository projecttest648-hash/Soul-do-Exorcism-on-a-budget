extends Node
# Older story cues are synthesized once. New recordings share the same FX level.
const HZ := 22050
var cache := {}

const PROCEDURAL := ["ward_beep","ward_cry","sms","knock","ball","horn","key","paper","flicker","wind","appear","bell145","static145","eresa_piano","estate_step","arc189","crack189","counter189","step189","drop189"]
var level := .8

func set_level(value:float) -> void:
	level=clampf(value,0,1)
	for player in get_children():
		if player is AudioStreamPlayer:
			player.volume_db=linear_to_db(maxf(.0001,level))+float(player.get_meta("trim",-8.0))
			if level==0: player.stop(); player.queue_free()

func play(cue: String, trim:=0.0, pitch:=1.0) -> AudioStreamPlayer:
	if level<=0: return null
	var legacy:=cue in PROCEDURAL
	if not cache.has(cue):
		var path:="res://assets/audio40/fx/"+cue+".wav"
		cache[cue]=synth(cue) if legacy else load(path)
	if not cache[cue]: return null
	var player:=AudioStreamPlayer.new()
	player.stream=cache[cue]
	player.pitch_scale=pitch
	var gain:=trim+(-8.0 if legacy else 0.0)
	player.volume_db=linear_to_db(level)+gain
	player.set_meta("trim",gain)
	player.set_meta("cue",cue)
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
	return player

func synth(cue: String) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = cue.hash()
	var length: float = {"ward_cry":2.9,"ward_beep":.18,"eresa_piano":1.38,"sms":0.49,"horn":0.92,"wind":2.0,"flicker":0.45,"appear":1.2}.get(cue,0.35)
	var pcm := PackedByteArray()
	var samples := int(length*HZ)
	pcm.resize(samples*2)
	var air := 0.0
	for i in range(samples):
		var t := float(i)/HZ
		var n := rng.randf_range(-1,1)
		var a := t*TAU
		var s := 0.0
		match cue:
			"ward_beep":s=.21*sin(910*a)*smoothstep(0.,.012,t)
			"ward_cry":
				var sob=pow(maxf(0.,sin(5.6*t)),.6)
				air=lerpf(air,n,.08)
				var phase=a*286.+33.*sin(4.9*t)+.87*sin(t*38.)
				s=(.28*sin(phase)+.16*sin(phase*2.)+.11*sin(phase*3.)+air*.31)*sob*sin(PI*t/length)
			"arc189":
				air=lerpf(air,n,.11+.55*sin(t*8.))
				s=air*.63*sin(PI*minf(1.,t/.21))
			"crack189":
				s=(sin(a*(143.-t*230.))*.69+n*.58*exp(-33*t))*exp(-12*t)
			"counter189":
				s=(sin(a*690)+.58*sin(a*1470)+.47*sin(a*2130))*exp(-11*t)*.37
			"step189":
				s=(n*.33+sin(a*(80.+t*190.))*.54)*exp(-19*t)
			"drop189":
				s=(sin(a*(510.+890.*t))*.26+n*.24)*exp(-24*t)
			"sms":
				var u := t if t<0.17 else t-0.17
				s = sin(TAU*u*(740 if t<0.17 else 988))*exp(-12*u)*0.43
			"knock","ball":
				var f := 172 if cue=="knock" else 86
				s = (sin(a*f+2.8*(1-exp(-90*t)))+sin(a*f*1.57)*0.48)*exp(-22*t)*0.58+n*exp(-75*t)*0.55
			"horn":
				var u := t if t<0.34 else t-0.34
				var d := 0.18 if t<0.34 else 0.38
				s = (sin(398*a)+sin(493*a)+0.31*sin(796*a))*0.25*smoothstep(0,0.014,u)*(1-smoothstep(d,d+0.045,u))
			"estate_step":
				s=(.51*sin(97*a)+.22*sin(158*a)+n*.31)*exp(-24*t)
				if t>.084:s+=(.31*sin(83*a)+.16*n)*exp(-27*(t-.084))
			"eresa_piano":
				# Detuned strings, quick hammer contact and damping of the high partials.
				var strings=sin(261.63*a)+.45*sin(262.26*a)
				var overtones=.58*sin(523.48*a)+.28*sin(786.3*a)+.16*sin(1050.6*a)
				s=.32*(strings*exp(-2.65*t)+overtones*exp(-6.8*t)+n*.23*exp(-95*t))*smoothstep(0.,.004,t)
			"bell145":s=(sin(523*a)+sin(1046*a)*.41+sin(1573*a)*.22)*exp(-5*t)*.45
			"static145":s=(n*.19+sin(777*a)*.07)*sin(PI*t/length)
			"key": s=(sin(a*1430)+sin(a*2312))*exp(-18*t)*0.24
			"paper": s=n*0.30*absf(sin(23*t))*exp(-6*t)
			"flicker": s=(sin(120*a)+n)*0.16*(1 if sin(46*t)>0.15 else 0)
			"wind","appear":
				air=lerpf(air,n,0.032)
				s=(air*1.7+sin(a*(160-t*28))*0.08)*sin(PI*t/length)
		pcm.encode_s16(i*2,int(clampf(s*(1-smoothstep(length-0.035,length,t)),-1,1)*32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = HZ
	wav.data = pcm
	return wav
