extends Control
signal film_ended
const Reel=preload("res://scripts/ligaya_reel.gd")
const LINES=[
 [
  ["Tatlong gabi nang hindi umuuwi si Tatay.","Papa had been out at sea for three nights."],
  ["Bawat kislap ng parola, sinasagot niya ng dalawa.","For each flash of the lighthouse, he answered with two."],
  ["Nang mamatay ang ilaw, narinig ko ang sagwan.","When the light went out, I heard an oar."],
  ["Walang sakay ang bangka. Dalawa ang kislap sa ilalim ng tubig.","The boat was empty. Two lights blinked under the water."]
 ],
 [
  ["Isang tiket na lang ang hawak naming magkapatid.","My brother and I had just one ticket left."],
  ["Pinauna ko siya. Ako raw sa susunod na ikot.","I let him go first. He promised me the next ride."],
  ["Isinara ang perya nang gabing iyon. Hindi siya nakababa.","The fair closed that night. He never got off."],
  ["Ngayon, dalawa na kami sa anino ng gondola.","Tonight the gondola casts two shadows."]
 ]
]
var reel
var age=0.0
var story
var g

func setup(game,i):
	g=game
	story=LINES[i-2]
	custom_minimum_size=Vector2(704,292)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	reel=Reel.new()
	reel.number=i
	reel.story=true
	reel.set_process(false)
	add_child(reel)
	resized.connect(center_screen)
	center_screen()

func center_screen():
	reel.scale=Vector2(3,3)
	reel.position=Vector2(roundf((size.x-732)*.5),0)

func _process(dt):
	age+=dt
	reel.elapsed=age
	reel.queue_redraw()
	queue_redraw()
	if age>=20:
		set_process(false)
		film_ended.emit()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("07111b"))
	var line=g.life.pair(story[mini(3,int(age/5.0))],0)
	if age>=20:line=g.life.t("Wakas","The end")
	draw_string(ThemeDB.fallback_font,Vector2(0,285),line,HORIZONTAL_ALIGNMENT_CENTER,size.x,18,Color("ffe6b6"))
