extends Control
## The patient stays under a drape. The player's only task is the theatre signal board.
const Walk=preload("res://scripts/human_walk.gd")
const Bed=preload("res://scripts/bedside.gd")
const Art=preload("res://scripts/clinical_art.gd")
const SIGNALS=[["Ilaw ng silid","Theatre lights"],["Tulong sa pangkat","Assist the team"],["Paglipat sa ICU","ICU transfer"]]
const CENTERS=[.35,.68,.5]
var c
var done:Callable
var phase=0
var age=0.
var clock=0.
var lock=0.
var label
var main
var skip
var bed
var medics=[]
var lamp
var root
var cancel
var treatment=""
var auto=false
var sent=false
var marker=0.

static func patient_profile(g,personal):
	if not personal:return 204
	return {"Maya":303,"Nico":403,"Albularyo":203,"Drayber":302}.get(g.player_role,201)

func setup(community,v,personal,callback):
	c=community
	treatment=("injury" if c.x.injury else "ill") if personal else "assist"
	done=callback
	custom_minimum_size=Vector2(788,289)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	root=Node2D.new()
	root.scale=Vector2(2,2)
	add_child(root)
	root.draw.connect(backdrop)
	clip_contents=true
	bed=Bed.new()
	bed.position=Vector2(170,119)
	bed.room=patient_profile(c.g,personal)
	bed.profile=bed.resting_profile()
	bed.accent="338b89"
	for i in 2:
		var p=Walk.new(Walk.Look.NENA if i==0 else Walk.Look.LITA,56.)
		root.add_child(p)
		p.face(Vector2.DOWN)
		p.draw.connect(uniform.bind(p,i))
		medics.append(p)
	root.add_child(bed)
	bed.set_process(false)
	bed.draw.connect(hands)
	lamp=Art.new()
	lamp.kind="lamp"
	root.add_child(lamp)
	label=c.g.text(v,"",17,c.g.MINT)
	main=c.h.btn(v,"",signal_team,true)
	skip=c.h.btn(v,c.t("Ipaubaya sa pangkat","Let the team handle it"),assist)
	cancel=c.h.btn(v,c.t("Umalis nang walang singil","Leave without charge"),c.g.close_modal)
	main.grab_focus()
	prompt()
	update_scene()

func prompt():
	label.text=c.t("Pindutin ang Enter o i-click ang gintong pindutan kapag nasa berde ang marka.","Press Enter or click the gold button when the marker enters the green zone.")
	var signal_step=SIGNALS[phase]
	if phase==1 and treatment=="injury":signal_step=["Ihanda ang suporta","Set the support"]
	if phase==1 and treatment=="ill":signal_step=["Bantayan ang pulso","Watch the pulse"]
	main.text="%d / 3    "%(phase+1)+c.h.pair(signal_step,0)

func uniform(p,i):
	var teal=Color("478b93" if i==0 else "4d748a")
	p.draw_rect(Rect2(-9,-49,18,6),teal)
	p.draw_rect(Rect2(-7,-51,14,3),teal.lightened(.22))
	p.draw_rect(Rect2(-7,-36,14,6),Color("addecf"))
	p.draw_rect(Rect2(-7,-28,14,17),teal)
	p.draw_rect(Rect2(-3,-28,6,2),Color("265363"))
	p.draw_rect(Rect2(2,-23,4,3),Color("d9e8db"))

func hands():
	if phase==0 and lock==0.:return
	for i in 2:
		var shoulder=medics[i].position-bed.position+Vector2(6-i*12,-26)
		var glove=Vector2(-6+15*i+roundf(sin(age*3+i)*2),-38+roundf(cos(age*5+i)*2))
		bed.draw_line(shoulder,glove,Color("254958"),7)
		bed.draw_line(shoulder,glove,Color("75a9a9"),5)
		bed.draw_rect(Rect2(glove-Vector2(3,2),Vector2(6,5)),Color("eef7dc"))

func backdrop():
	var n=root
	n.draw_rect(Rect2(0,0,394,144),Color("192e3e"))
	for y in 6:
		for x in 15:
			n.draw_rect(Rect2(2+x*26,2+y*20,25,19),Color("34575e" if y<4 else "547475"))
	n.draw_rect(Rect2(2,71,390,6),Color("203f4c"))
	for x in [21,259]:
		n.draw_rect(Rect2(x,11,14,41),Color("254952"))
		n.draw_rect(Rect2(x+3,13,8,37),Color("fff0bd"))
		for r in 5:n.draw_circle(Vector2(x+7,31),14+4*r,Color(1.,.9,.59,.023))
	for x in [39,46,53,60,67]:
		n.draw_rect(Rect2(x,14,6,60),Color("4b8584" if x%2 else "427271"))
	n.draw_rect(Rect2(39,10,34,4),Color("a5c3bb"))
	n.draw_rect(Rect2(121,115,100,7),Color("17253873"))
	if phase>0 or lock>0.:
		for k in 6:n.draw_circle(Vector2(169,79),44+4*k,Color(1.,.95,.71,.055))
	n.draw_rect(Rect2(288,9,97,97),Color("102431"))
	n.draw_rect(Rect2(291,12,91,91),Color("183341"))
	n.draw_string(ThemeDB.fallback_font,Vector2(301,30),"ECG",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("93ebc6"))
	n.draw_string(ThemeDB.fallback_font,Vector2(344,31),str(92-7*phase+roundi(sin(age*2.))),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("fff4cc"))
	for i in 80:
		var d=posmod(i-int(age*29),28)
		var h=[0,-1,0,2,-12,6,-2,0,0,-2,-2,0][d] if d<12 else 0
		n.draw_rect(Rect2(296+i,50+h,1,2),Color("80eed1"))
	for k in 3:
		n.draw_rect(Rect2(297+27*k,70,23,5),Color("f2c171" if k==phase else "65d5b1" if k<phase else "415769"))
	n.draw_string(ThemeDB.fallback_font,Vector2(297,94),"OR    /    03",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("b0cfce"))
	n.draw_rect(Rect2(10,126,374,12),Color("122530"))
	if phase<3:
		n.draw_rect(Rect2(12+370*(center()-.13),128,96,8),Color("459e80"))
		n.draw_rect(Rect2(11+370*marker,124,3,16),Color("ffce77"))
	else:n.draw_rect(Rect2(12,128,370,8),Color("459e80"))

func update_scene():
	bed.age=age
	bed.queue_redraw()
	for i in 2:
		var side=1-2*i
		var reach=0. if phase==0 else 11.
		medics[i].position=Vector2(170-side*(29-reach),88+roundf(sin(age*2+i)))
	lamp.position=Vector2(170+roundf(4*sin(age*.7)),66)
	root.queue_redraw()

func center():
	return .27 if treatment=="injury" and phase==1 else CENTERS[phase]

func assist():
	if sent or auto or phase>=3:return
	auto=true
	skip.disabled=true
	main.disabled=true
	label.text=c.t("Pinangangasiwaan na ni Dra. Flores ang operasyon.","Dr. Flores has taken charge of the operation.")

func signal_team():
	if lock>0. or phase>=3 or sent:return
	if not auto and absf(marker-center())>.13:
		label.text=c.t("Hintayin ang berdeng bahagi. Puwedeng ulitin nang walang dagdag na singil.","Wait for the green zone. You can retry at no extra cost.")
		return
	phase+=1
	c.g.mission.sounds.play("ward_beep",-8)
	lock=1.35
	main.disabled=true
	label.text=[c.t("Nakahanda ang ilaw.","Lights in position."),c.t("Isinasagawa ni Dra. Flores ang operasyon.","Dr. Flores is operating."),c.t("Matagumpay ang operasyon. Papunta na sa ICU.","Surgery complete. Transferring to ICU.")][phase-1]
	if phase==3:
		# Commit when the last signal succeeds, before another UI event can cancel.
		sent=true
		skip.disabled=true
		cancel.disabled=true
		done.call()

func _process(dt):
	if sent or not is_visible_in_tree():return
	age+=dt
	if lock>0.:
		lock=maxf(0.,lock-dt)
		if lock==0.:
			clock=0.
			main.disabled=auto
			prompt()
			if auto:label.text=c.t("Ang pangkat ang nagpapatakbo ng panel.","The team is operating the panel.")
			else:main.grab_focus()
	else:
		clock+=dt
		marker=pingpong(clock*(.43+phase*.06+(.09 if treatment=="injury" and phase==1 else 0.)),1.)
		if auto and absf(marker-center())<.13:signal_team()
	update_scene()
