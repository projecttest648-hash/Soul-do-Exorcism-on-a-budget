extends Node
const KEYS=[KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_E,KEY_Q,KEY_R,KEY_B,KEY_M,KEY_T,KEY_G,KEY_F,KEY_C,KEY_V,KEY_H,KEY_P,KEY_J,KEY_F5,KEY_TAB,KEY_SPACE,KEY_Y,KEY_X,KEY_K,KEY_Z,KEY_N]
const TAGS=["Up","Left","Down","Right","Sprint","Interact","Quest","Journal","Bag","Map","Tool","Spirits","Ability","Talent","Life","Case","Play","Favors","Save","Notes","Shot","Phone","Drive","Garage","Scan","Daily"]
const FILE="user://input60.cfg"
var h
var g
var config=ConfigFile.new()
var bindings=[]
var listening:=-1
var pg:=0
var device:=-1
var tracking:=false
var archive=preload("res://scripts/archive90.gd").new()
func setup(ext):
	h=ext
	g=h.g
	g.mission.add_child(self)
	config.load(FILE)
	bindings=KEYS.duplicate()
	for i in KEYS.size():bindings[i]=int(config.get_value("keys",str(i),KEYS[i]))
	archive.g=g
	if config.has_section("save"):config.erase_section("save")
func store_settings():
	for i in KEYS.size():config.set_value("keys",str(i),bindings[i])

	config.save(FILE)
	g.kit.rename_keys()
	if is_instance_valid(g.quest_toggle):g.refresh_quest_drawer()
func direction():
	var k=Vector2(int(Input.is_key_pressed(bindings[3]))-int(Input.is_key_pressed(bindings[1])),int(Input.is_key_pressed(bindings[2]))-int(Input.is_key_pressed(bindings[0])))
	k+=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if device>=0:
		var stick=Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y))
		if stick.length()>.22:k+=stick
	return k.limit_length()
func sprint():return Input.is_key_pressed(bindings[4]) or (device>=0 and Input.is_joy_button_pressed(device,JOY_BUTTON_LEFT_SHOULDER))
func handle(ev):
	if ev is InputEventJoypadMotion:device=ev.device;return false
	if ev is InputEventKey:
		if ev.get_meta("mapped",false):return false
		if listening>=0:
			if ev.pressed and not ev.echo:
				if ev.keycode!=KEY_ESCAPE and ev.keycode not in [KEY_ENTER,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_1,KEY_2,KEY_3,KEY_NONE]:
					var idx=bindings.find(ev.keycode)
					if idx>=0:bindings[idx]=bindings[listening]
					bindings[listening]=int(ev.keycode)
					store_settings()
				listening=-1
				h.menu(8)
			return true
		if g.get_viewport().gui_get_focus_owner() is LineEdit:return false
		if h.live() and not ev.echo:
			var i=bindings.find(ev.keycode)
			var code=KEYS[i] if i>=0 else ev.keycode
			if is_instance_valid(h.trial) and ev.pressed and h.trial.key(code):return true
			if i>=0 and code!=ev.keycode:
				inject(code,ev.pressed)
				return true
			if i<0 and ev.keycode in KEYS and not is_instance_valid(g.modal):return true
		return false
	if not ev is InputEventJoypadButton:return false
	device=ev.device
	var b=ev.button_index
	var modal=is_instance_valid(g.modal)
	if g.life.match_game.active:
		if b in [JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_B,JOY_BUTTON_START]:
			inject(KEY_SPACE if b==JOY_BUTTON_A else KEY_E if b==JOY_BUTTON_X else KEY_ESCAPE,ev.pressed)
			return true
		return false
	if not ev.pressed:return false
	if not modal and h.live() and Input.is_joy_button_pressed(device,JOY_BUTTON_LEFT_SHOULDER) and b in [JOY_BUTTON_Y,JOY_BUTTON_X,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_BACK]:
		inject({JOY_BUTTON_Y:KEY_Y,JOY_BUTTON_X:KEY_X,JOY_BUTTON_RIGHT_SHOULDER:KEY_K,JOY_BUTTON_RIGHT_STICK:KEY_Z,JOY_BUTTON_BACK:KEY_N}[b],true)
		return true
	if is_instance_valid(h.trial) and h.trial.kind=="chase" and b==JOY_BUTTON_A:return h.trial.key(KEY_E)
	if g.mission.locked:
		if b in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_B]:
			g.mission.handle_key({JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}[b])
			return true
	if b in [JOY_BUTTON_START,JOY_BUTTON_B]:
		inject(KEY_ESCAPE,true)
		return true
	if modal or not h.live():
		var root=g.modal if modal else g.ui
		var buttons=root.find_children("*","Button",true,false).filter(func(it):return it.is_visible_in_tree() and not it.disabled and it.focus_mode!=Control.FOCUS_NONE)
		var current=g.get_viewport().gui_get_focus_owner()
		if b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_UP] and not buttons.is_empty():
			var inc=-1 if b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP] else 1
			var index=buttons.find(current)
			buttons[posmod(index+inc,buttons.size()) if index>=0 else 0].grab_focus()
			return true
		if b==JOY_BUTTON_A:
			if current in buttons:
				if current.toggle_mode:current.button_pressed=not current.button_pressed
				current.pressed.emit()
			elif not buttons.is_empty():buttons[0].grab_focus()
			else:inject(KEY_E,true)
			return true
		return false
	var keys={JOY_BUTTON_A:KEY_E,JOY_BUTTON_X:KEY_T,JOY_BUTTON_Y:KEY_V,JOY_BUTTON_BACK:KEY_R,JOY_BUTTON_RIGHT_SHOULDER:KEY_F,JOY_BUTTON_LEFT_STICK:KEY_C,JOY_BUTTON_RIGHT_STICK:KEY_H,JOY_BUTTON_DPAD_UP:KEY_Q,JOY_BUTTON_DPAD_DOWN:KEY_B,JOY_BUTTON_DPAD_LEFT:KEY_M,JOY_BUTTON_DPAD_RIGHT:KEY_J}
	if keys.has(b):
		inject(keys[b],true)
		return true
	return false
func inject(code,down):
	var k=InputEventKey.new()
	k.keycode=code
	k.pressed=down
	k.set_meta("mapped",true)
	g.get_viewport().push_input(k,true)
func settings():
	h.label(h.t("Palitan ang pindutan   /   Esc para kanselahin","Rebind keys   /   Escape to cancel"),68,48,18,g.MINT)
	for i in range(pg*8,mini(pg*8+8,KEYS.size())):
		h.button(TAGS[i]+"     ·     "+("…" if listening==i else OS.get_keycode_string(bindings[i])),125+int((i%8)/2.0)*53,listen.bind(i),i%2)
	h.button(h.t("Kasunod","Next")+"   %d / 4"%(pg+1),345,next)
	h.button(h.t("Orihinal","Defaults"),345,defaults,1)
	h.button(h.t("Lokal na reserba","Local recovery"),411,archive.panel)
	h.label(h.t("Awtomatikong may reserba sa PC. Isama ang mga litrato sa paglipat gamit ang .soul file.","Local backups are automatic. Use a .soul file to transfer progress and photos."),470,90,16,g.MUTED)
func listen(i):
	listening=i
	h.menu(8)
func defaults():
	bindings=KEYS.duplicate()
	store_settings()
	h.menu(8)
func next():
	pg=(pg+1)%4
	h.menu(8)

