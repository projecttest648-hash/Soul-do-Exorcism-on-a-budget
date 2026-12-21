extends Control
## Check marks, route and totals all use the same step as MissionOne.
const Story = preload("res://scripts/story_data.gd")
const Step = Story.Step
const GOLD := Color("#f1ca7e")
const MINT := Color("#90e0be")
const MUTED := Color("#a1b6b8")
const LINE := Color("#405c60")
const PITCH := 23
var step := -1
var found := -1
var search: Dictionary

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	name = "QuestChecklist"

func refresh(current: int, collected: int, items: Dictionary) -> void:
	if step==current and found==collected: return
	step=current
	found=collected
	search=items
	custom_minimum_size.y = 12+PITCH*Step.DONE+(50 if step==Step.SEARCH else 0)
	queue_redraw()

func _notification(what: int) -> void:
	if what==NOTIFICATION_TRANSLATION_CHANGED: queue_redraw()

func mark(p: Vector2, done: bool, now: bool, small := false) -> void:
	var r:=6 if small else 7
	if done:
		draw_circle(p,r,MINT)
		draw_polyline(PackedVector2Array([p+Vector2(-3,0),p+Vector2(-1,2),p+Vector2(4,-3)]),Color("#12322e"),2)
	elif now:
		draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-6),p+Vector2(5,0),p+Vector2(-4,6)]),GOLD)
	else:
		draw_circle(p,r-1,Color("#658082"),false,1.5,true)

func caption(index: int) -> String:
	if index==Step.ELENA and step<Step.FIRST: return tr("Pangalawang pagdalaw")
	if index==Step.PHOTO and step<Step.PHOTO: return tr("Suriin ang bangko")
	var label:=tr(Story.TASKS[index][0])
	if index==Step.SEARCH and step>=Step.SEARCH:
		var total:=0
		for entry in search.values():
			if found & entry[0]: total+=1
		label+="  %d/4" % total
	return label

func _draw() -> void:
	if step<0: return
	var font := get_theme_font("font","Label")
	var pitch:=size.x/Step.DONE
	for i in Step.DONE:
		draw_rect(Rect2(i*pitch,0,pitch-2,4),MINT if i<step else (GOLD if i==step else LINE))
	var y:=12
	for i in Step.DONE:
		var active:=i==step
		var tint:=MINT if i<step else (GOLD if active else MUTED)
		if active: draw_rect(Rect2(0,y,size.x,PITCH),Color("#3a3730"))
		mark(Vector2(13,y+11),i<step,active)
		draw_string(font,Vector2(30,y+16),caption(i),HORIZONTAL_ALIGNMENT_LEFT,size.x-154,15,tint)
		draw_string(font,Vector2(size.x-125,y+16),tr(Story.TASKS[i][1]),HORIZONTAL_ALIGNMENT_RIGHT,118,13,tint if active else MUTED)
		y+=PITCH
		if active and i==Step.SEARCH:
			var j:=0
			for entry in search.values():
				var at:=Vector2(22+(j%2)*(size.x-10)/2,y+12+(int(j/2.0))*22)
				var done:bool=(found & entry[0])!=0
				mark(at,done,entry[0]==8 and found==7,true)
				draw_string(font,at+Vector2(13,5),tr(entry[1]),HORIZONTAL_ALIGNMENT_LEFT,147,13,MINT if done else Color("#f4e3be"))
				j+=1
			y+=50
