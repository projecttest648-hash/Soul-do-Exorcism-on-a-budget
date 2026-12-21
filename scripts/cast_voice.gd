extends AudioStreamPlayer
## One dialogue channel for the entire story. Only load the line currently heard.
const SETTINGS := "user://voice.cfg"
const LEGACY := {"count3":"count","twist0":"twist"}
var enabled := true
var _nearby := ""
var _delay := Timer.new()
var _phone: AudioStreamPlayer

func _ready() -> void:
 _delay.one_shot = true
 _delay.wait_time = 0.28
 add_child(_delay)
 _delay.timeout.connect(_greet)
 var settings := ConfigFile.new()
 if settings.load(SETTINGS)==OK:
  enabled = settings.get_value("audio","voice",true)
 volume_db = -2.0

func set_enabled(value: bool) -> void:
 enabled = value
 silence()
 _nearby = ""
 var settings := ConfigFile.new()
 settings.set_value("audio","voice",enabled)
 if settings.save(SETTINGS)!=OK: push_warning("Could not save voice preference")

static func path_for(cue: String) -> String:
 var locale := "en" if TranslationServer.get_locale().begins_with("en") else "tl"
 if LEGACY.has(cue):
  return "res://assets/elena_%s_%s.wav" % [locale,LEGACY[cue]]
 return "res://assets/voices/vo38_%s_%s.wav" % [cue,locale]

# The FX player leaves the tree after playback, or when effects are muted.
# Skipping a line releases its ring and cancels the associated voice.
func phone_active() -> bool:
 return is_instance_valid(_phone)

func after_phone(cue: String, alert: AudioStreamPlayer) -> void:
 silence()
 if alert==null:
  speak(cue)
  return
 _phone=alert
 alert.tree_exiting.connect(_answer.bind(alert,cue),CONNECT_ONE_SHOT)

func _answer(alert: AudioStreamPlayer,cue: String) -> void:
 if alert!=_phone: return
 _phone=null
 if is_inside_tree(): speak(cue)

func silence() -> void:
 _delay.stop()
 if phone_active():
  _phone.stop()
  _phone.queue_free()
  _phone=null
 stop()
 stream = null

func leave() -> void:
 silence()
 _nearby = ""

func speak(cue: String) -> void:
 _delay.stop()
 if not enabled or cue.is_empty():
  silence()
  return
 var path := path_for(cue)
 # Opening the same greeting with E keeps its original playback position.
 if playing and stream.resource_path == path: return
 silence()
 if not ResourceLoader.exists(path):
  push_warning("Missing voice clip: "+path)
  return
 stream = load(path)
 play()

func approach(cue: String) -> void:
 # Called every frame. Speak once per encounter, after the player slows down.
 if cue == _nearby: return
 silence()
 _nearby = cue
 if enabled and not cue.is_empty(): _delay.start()

func _greet() -> void:
 speak(_nearby)
