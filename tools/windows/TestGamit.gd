extends SceneTree
## Run with graphics for a pixel check. No player slots are opened.
const World=preload("res://scripts/pixel_world.gd")
const Furniture=preload("res://scripts/gamit.gd")
const Icon=preload("res://scripts/case_art.gd")
const Plant=preload("res://scripts/tubig.gd")
const Fixtures=preload("res://scripts/eresa_fittings.gd")
const Chase=preload("res://scripts/eresa_hunt.gd")
const EXPECTED=[
	"reader","console","end","end:vase","end:bare","seat:426863","pew:704332","mirror","divider","rack",
	"mat:285354","rug:753e49","runner:773646","projector","mix","press","lesson","locker:506974","trophy",
	"keybox","deskbell","garden:flowers","showcase:snacks","showcase:rx","showcase:bag","rx","screen",
	"monitor","timbang","laruan","pasada:316068","banka:ae5639","parola","rail","valve","bumper",
	"banderitas","cell","kabaong","wreath","bag","map","notes","lens","recorder","tape","torch",
	"phone","cell","key","ticket_stub","fare_change","coffee","fish","books","flowers","salt","ward",
	"desk:office","desk:game","shelf","archive","cool:school","cool:clinic","plant:pink","plant:orchid",
	"plant:snake","plant:leaf"]
const MOTION=[0,13,14,15,27,28,32,36,38,44,47,52,59,62,63,64,65,66,67]
var checks:=0
var failures:=0
var graphics:=false
var view:SubViewport

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func _initialize():
	call_deferred("run")

func run():
	graphics=DisplayServer.get_name()!="headless"
	view=SubViewport.new()
	view.transparent_bg=true
	view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	await catalogue()
	view.size=Vector2i(1376,768)
	for id in Fixtures.ROOMS:
		await visit(id)
	view.free()
	print("Gamit | 68 designs, 19 animations, 6 interiors | graphics ",graphics," | checks ",checks," failures ",failures)
	quit(1 if failures else 0)

func catalogue():
	view.size=Vector2i(1728,2448)
	var board:=Node2D.new()
	view.add_child(board)
	var pieces:=[]
	var cells:=[]
	var frames:={}
	for i in EXPECTED.size():
		var key:String=EXPECTED[i].get_slice(":",0)
		var detail:String=EXPECTED[i].get_slice(":",1)
		var icon:=i>=40 and i<58
		var cell:=Rect2i(i%3*576+288,floori(i/3.)*96,288,96)
		if key=="runner":cell=Rect2i(288,2208,288,240)
		cells.append(cell)
		var anchor:=Node2D.new()
		anchor.position=Vector2(cell.end)-Vector2(144,48 if icon else 6)
		board.add_child(anchor)
		var item
		if icon:item=Icon.new(key)
		elif i>=62:item=Plant.new(key,detail)
		else:
			item=Furniture.new()
			item.kind=key
			item.detail=detail
		anchor.add_child(item)
		check(item.is_processing()==(i in MOTION),"updates "+EXPECTED[i])
		item.set_process(false)
		pieces.append(item)
		frames[i]=[]
	if graphics:
		for phase in 8:
			if phase>0:
				for i in MOTION:
					pieces[i]._process(.26 if i>=62 else (.2 if i>=40 and i<58 else .25))
			await process_frame
			await RenderingServer.frame_post_draw
			var picture:=view.get_texture().get_image()
			for i in EXPECTED.size():
				if phase>0 and i not in MOTION:continue
				var tile:=picture.get_region(cells[i])
				check(tile.get_used_rect().has_area(),"blank "+EXPECTED[i])
				var signature:=hash(tile.get_data())
				if signature not in frames[i]:frames[i].append(signature)
		for i in MOTION:check(frames[i].size()>1,"frozen "+EXPECTED[i])
	board.free()

func visit(id:String):
	var world=World.new()
	view.add_child(world)
	world.build(id)
	world.process_mode=Node.PROCESS_MODE_DISABLED
	var room=world.wild
	for part in Fixtures.ROOMS[id]:
		for foot in Fixtures.footprints(part):
			check(not room.walkable(foot.get_center()),id+" overlap "+part[0])
	for key in room.points:
		var goal:Vector2=room.points[key]
		check(room.walkable(goal),id+" approach "+key)
	if id=="eresa_chapel":
		for mark in Chase.SEALS:check(room.walkable(mark),"seal "+str(mark))
	if id=="eresa_hall":
		for mark in Chase.TRAIL:check(room.walkable(mark),"chase "+str(mark))
		for y in range(185,267):
			for x in [114,573]:
				check(room.walkable(Vector2(x,y)),"side aisle "+str(Vector2(x,y)))
		for x in range(436,578):
			check(room.walkable(Vector2(x,250)),"chair gap "+str(x))
		if graphics:
			# Bright test markers at the player's depth must remain visible from head to shoe.
			for foot in [Vector2(577,246),Vector2(500,211),Vector2(531,250),Vector2(575,228),Vector2(486,196)]:
				var probe:=ColorRect.new()
				probe.size=Vector2(18,56)
				probe.position=foot-Vector2(9,56)
				probe.color=Color.MAGENTA
				probe.z_index=int(foot.y)
				world.add_child(probe)
				await process_frame
				await RenderingServer.frame_post_draw
				var image:=view.get_texture().get_image()
				var covered:=0
				for x in range(-9,9):
					for y in range(-56,0):
						var p:=Vector2i(foot)+Vector2i(x,y)
						var color:=image.get_pixelv(p*2)
						if color.r<.92 or color.b<.92 or color.g>.1:covered+=1
				check(covered==0,"hidden at "+str(foot)+" pixels "+str(covered))
				probe.free()
	world.free()
