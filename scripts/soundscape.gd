extends Node
## Music and environmental sound survive the UI rebuild on each story page.
const D = preload("res://scripts/district_data.gd")
const Step = preload("res://scripts/story_data.gd").Step
const SETTINGS := "user://sound.cfg"
const ROOMS := {
	"apartment":"origin","maya_home":"origin","driver_home":"origin",
	"albularyo_home":"origin","nico_home":"origin","apartment_map":"paupahan",
	"hub":"kanto","store":"kanto","hall":"hall","hardware":"hall","junk":"junk",
	"bayan":"bayan","kapehan":"cafe","municipio":"hall","botika":"hall",
	"palengke":"palengke","campus":"school"
}
const PROLOGUE := {
	"Raketero":["coffee","incoming","torch"],"Albularyo":["page","knocking","charm"],
	"Drayber":["motor","incoming","zip"],"Maya":["parcel","incoming","zip"],
	"Nico":["parcel","incoming","torch"]
}
const ROLE_PITCH := {"Raketero":1.0,"Albularyo":1.1892,"Drayber":0.8409,"Maya":1.3348,"Nico":1.4983}

# Two players per layer. Reversing direction mid-fade reuses the previous stream.
class Layer:
	var folder:String
	var current:=""
	var players:Array[AudioStreamPlayer]=[]
	var names:=["",""]
	var gains:=[0.0,0.0]
	var active:=0
	func _init(parent:Node,group:String):
		folder="res://assets/audio40/"+group+"/"
		for i in 2:
			var player:=AudioStreamPlayer.new()
			player.name=group+str(i)
			player.volume_db=-80.0
			parent.add_child(player)
			players.append(player)
	func change(key:String) -> void:
		if current==key: return
		var other:=1-active
		if names[other]!=key:
			var resource:=folder+key+".ogg"
			var loop:=load(resource) as AudioStreamOggVorbis
			if loop==null: return
			loop.loop=true
			if gains[other]>gains[active]: other=active
			players[other].stop()
			gains[other]=0.0
			players[other].volume_db=-80.0
			players[other].stream=loop
			players[other].play()
			names[other]=key
		if current=="": gains[other]=0.28
		active=other
		current=key
	func fade(delta:float,level:float) -> void:
		for i in 2:
			if names[i]=="": continue
			gains[i]=move_toward(gains[i],1.0 if i==active else 0.0,delta*0.8)
			var gain:float=sin(gains[i]*PI*0.5)*level
			players[i].stream_paused=level<=0.0
			players[i].volume_db=linear_to_db(maxf(0.0001,gain))
			if gains[i]<=0 and i!=active:
				players[i].stop()
				players[i].stream=null
				names[i]=""

var game
var music:Layer
var air:Layer
var effects
var music_percent:=70
var fx_percent:=80
var peaceful:=false
var location:=""
var screen:=""
var voice_gain:=1.0
var mood_gain:=1.0
var hush:=0.
var ambient_gain:=1.
var voice_hold:=0.0
var hover_cooldown:=0.0
var stride:=0.0
var left:=false
var dirty:=false
var save_wait:=0.0
var room_delay:=3.0

func setup(owner_game) -> void:
	game=owner_game
	effects=game.mission.sounds
	music=Layer.new(self,"music")
	air=Layer.new(self,"ambience")
	var cfg:=ConfigFile.new()
	if cfg.load(SETTINGS)==OK:
		music_percent=clampi(int(cfg.get_value("audio","music",70)),0,100)
		fx_percent=clampi(int(cfg.get_value("audio","effects",80)),0,100)
	effects.set_level(fx_percent*0.01)

func save_settings() -> void:
	if not dirty: return
	var cfg:=ConfigFile.new()
	cfg.set_value("audio","music",music_percent)
	cfg.set_value("audio","effects",fx_percent)
	if cfg.save(SETTINGS)!=OK: push_warning("Could not save sound levels")
	dirty=false

func _exit_tree() -> void:
	save_settings()

func set_level(group:String,amount:float) -> void:
	var value:=clampi(roundi(amount),0,100)
	if group=="music": music_percent=value
	else:
		fx_percent=value
		effects.set_level(fx_percent*0.01)
		if is_instance_valid(game.expansion.scene):game.expansion.scene.adjust(value)
		if is_instance_valid(game.ext.view):game.ext.view.refresh()
	dirty=true
	save_wait=0.24

func controls(parent:Control) -> void:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",22)
	parent.add_child(row)
	for group in ["music","effects"]:
		var part:=HBoxContainer.new()
		part.add_theme_constant_override("separation",10)
		part.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(part)
		var title:Label=game.text(part,"Tugtog" if group=="music" else "Mga tunog",16,game.PAPER)
		title.autowrap_mode=TextServer.AUTOWRAP_OFF
		title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var slider:=HSlider.new()
		slider.name=group.capitalize()+"Volume"
		slider.custom_minimum_size=Vector2(115,32)
		slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		slider.min_value=0
		slider.max_value=100
		slider.step=5
		slider.value=music_percent if group=="music" else fx_percent
		slider.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		for state in ["slider","grabber_area","grabber_area_highlight"]:
			var bar:StyleBoxFlat=game.style(Color("#30484a") if state=="slider" else game.MINT,Color.TRANSPARENT,2)
			slider.add_theme_stylebox_override(state,bar)
		part.add_child(slider)
		var amount:Label=game.text(part,str(int(slider.value))+"%",15,game.MINT)
		amount.custom_minimum_size.x=46
		amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		amount.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		amount.autowrap_mode=TextServer.AUTOWRAP_OFF
		slider.value_changed.connect(func(level:float):
			amount.text=str(roundi(level))+"%"
			set_level(group,level)
		)
		if group=="effects": slider.drag_ended.connect(func(changed:bool):
			if changed: effects.play("tap")
		)

func wire(button:BaseButton,primary:=false) -> void:
	button.mouse_entered.connect(hover.bind(button))
	button.focus_entered.connect(hover.bind(button))
	button.pressed.connect(press.bind(button,primary))

func hover(button:BaseButton) -> void:
	if button.disabled or hover_cooldown>0.0 or not button.is_visible_in_tree(): return
	hover_cooldown=0.1
	effects.play("hover",-4.0)

func press(button:BaseButton,primary:bool) -> void:
	if button.disabled: return
	hover_cooldown=0.20
	var title:String=button.text if button is Button else ""
	if button.name=="TitleStart": effects.play("start")
	elif ROLE_PITCH.has(title): effects.play("select",0.0,ROLE_PITCH[title])
	elif title in ["BALIK SA TITLE","Isara","MAIN MENU","BALIK SA LARO","MAMAYA NA"]: effects.play("back")
	elif game.current_screen in ["origin_intro","story"] or game.mission.locked: effects.play("tap",-5)
	elif primary: effects.play("yes",-1.5)
	else: effects.play("tap")

func prologue(role:String,index:int) -> void:
	var line:="intro_"+role+str(index)
	var sound:String=PROLOGUE[role][index]
	if sound=="incoming":
		game.mission.voice.after_phone(line,effects.play(sound))
	else:
		effects.play(sound,-5)
		game.mission.voice.speak(line)

func walked(distance:float,inside:bool) -> void:
	stride+=distance
	if stride<11.5: return
	stride=fmod(stride,11.5)
	left=not left
	var pitch=1. if inside else 1.09
	var volume=-10.
	if inside and game.world.kind in ["apartment","eresa_hall","church","cinema","mansion"]:pitch=.77
	if game.world.kind in ["woods","campo_lane","cemetery"]:pitch=.82;volume=-14.
	if is_instance_valid(game.ext.view) and game.ext.view.level>0 and not inside:pitch=.87
	effects.play("shoe" if inside else "sandal",volume,pitch*(.94 if left else 1.04))

func theme(place:String,night:bool) -> String:
	if place in D.DEPARTMENTS:return "hall"
	if place=="court":
		if not night: return "court"
		if game.quest_step>=Step.PHOTO or peaceful: return "liwanag"
		return "anino" if game.mission_active() else "himbing"
	if night and place in D.ROUTE: return "himbing"
	if place=="campo_lane":return "anino" if night else "school"
	if place in D.SITES:
		if place in ["cinema","tower","old","bank","cemetery","wing_cemetery"]:return "anino" if night else "school"
		return "liwanag" if place=="church" else ("cafe" if place in ["net","terminal"] else "hall")
	if place in ["avenida","central","rosario","bridge"]:return "liwanag" if place in ["rosario","bridge"] else "bayan"
	if D.school_room(place) or D.hall(place) or place=="campus":
		return "anino" if night else "school"
	return ROOMS.get(place,"origin")

func sync() -> void:
	var mode:String=game.current_screen
	var place:=mode
	var track:="title"
	var bed:="title_air"
	if mode=="title":
		if screen!=mode: effects.play("intro",-2.5)
	elif mode in ["menu","character_select"]:
		bed="night"
	elif mode in ["origin_intro","story"]:
		var outside:bool=mode=="story" and game.story_index==1
		track="himbing" if outside else "origin"
		bed="kuliglig" if outside else "room"
	elif is_instance_valid(game.world) and is_instance_valid(game.time_button):
		place=game.world.kind
		var night:bool=game.time_button.is_night
		track=theme(place,night)
		if mode=="interior" and place not in ["bank","cemetery","campo_lane","wing_cemetery"]:
			bed="empty" if track=="anino" else "room"
		elif night: bed="kuliglig"
		else: bed="plaza" if place in ["bayan","palengke"] else "day"
		if game.world.wild:
			track="anino"
			bed="empty" if game.world.wild.in_manor() else "kuliglig"
		if screen!="" and screen!=mode and ("interior" in [screen,mode] or screen=="story"):
			effects.play("door",-6)
		if mode=="interior" and screen==mode and place!=location and not (D.hall(place) and D.hall(location)):
			effects.play("door",-6)
	if place!="court": peaceful=false
	if location!=place:
		room_delay=randf_range(2.5,6.)
		hover_cooldown=.16
		stride=0
	screen=mode
	location=place
	if is_instance_valid(game.modal) and game.modal.name=="Daybreak":
		track=game.modal.track
		bed="empty" if track=="anino" else ("day" if track=="liwanag" else "kuliglig")
	music.change(track)
	air.change(bed)

func _process(delta:float) -> void:
	if game==null:return
	sync()
	hover_cooldown=maxf(0,hover_cooldown-delta)
	if not is_instance_valid(game.modal) and not game.mission.voice.playing and screen in ["district","interior","hub","apartment_map"]:
		room_delay-=delta
		if room_delay<=0:
			room_delay=randf_range(12.,24.)
			match location:
				"harbor","pier","island","bridge","bank":effects.play("horn",-18,.54)
				"church","rosario","convent":effects.play("bell145",-19,.73)
				"warehouse","drain","plant","woods":effects.play("wind",-17,.67)
				"navarro","net","center7":effects.play("static145",-22,.8)
				"botika","hardware","palengke","store":effects.play("paper",-18)
				"kapehan":effects.play("coffee",-18)
	if dirty:
		save_wait-=delta
		if save_wait<=0: save_settings()
	if game.mission.voice.playing or game.mission.voice.phone_active(): voice_hold=.20
	else: voice_hold=maxf(0,voice_hold-delta)
	# Hold through short gaps in dialogue. Let the music breathe back in slowly.
	voice_gain=move_toward(voice_gain,.31 if voice_hold>0 else 1.0,delta*(9.0 if voice_hold>0 else 1.25))
	var target:=1.0 if screen in ["title","menu","character_select"] else .66
	if is_instance_valid(game.modal) and not game.mission.locked: target*=.70
	if screen=="court":
		# Keep the story cues underneath the crickets at night.
		if air.current=="kuliglig" and music.current!="himbing": target*=.40
		target*=lerpf(.48,1.0,game.mission.power)
	mood_gain=move_toward(mood_gain,target,delta*1.9)
	if is_instance_valid(game.modal) and game.modal.name=="Daybreak" and game.modal.paused:
		music.fade(delta,0.)
		air.fade(delta,0.)
		return
	hush=maxf(0.,hush-delta)
	ambient_gain=move_toward(ambient_gain,0. if hush>0. else 1.,delta*(8. if hush>0. else .9))
	music.fade(delta,music_percent*.009*mood_gain*voice_gain*ambient_gain)
	air.fade(delta,fx_percent*.0027*ambient_gain*lerpf(.53,1.0,voice_gain))
