extends SceneTree
## Run with --headless --script tools/windows/TestPuwesto.gd.
## Exercise the built maps without opening or creating a save.
const W=preload("res://scripts/pixel_world.gd")
const Nav=preload("res://scripts/walk_routes.gd")
const Props=preload("res://scripts/room_props.gd")
var n=0
var bad=0
var doors=0
var count=0
func check(flag,id,kind,pos):
	n+=1
	if not flag:
		print("FAIL ",id," ",kind," ",pos)
		bad+=1
func _initialize():call_deferred("run")
func run():
	for id in Props.ITEMS:
		var w=W.new()
		root.add_child(w)
		var parent=id
		if id.begins_with("mall"):parent="mall"
		elif id in W.Isidro.RIDES:parent="fair"
		elif id=="cloister":parent="convent"
		w.build(parent,"" if parent==id else id)
		w.process_mode=Node.PROCESS_MODE_DISABLED
		count+=1
		check(w.has_node("RoomDetails"),id,"props",0)
		var base=Vector2(344,298) if w.is_indoor() else Vector2(344,204)
		var main=w.Layout.serves(id)
		if main:
			for p in [base,Vector2(344,338),Vector2(344,296),Vector2(344,313)]:check(w.free_at(p/Nav.UNIT),id,"arrival",p)
		# Forest paths use their own walkable masks and are covered in TestRoutes.
		if w.wild:
			w.free()
			continue
		if not w.free_at(base/Nav.UNIT):base=Nav.nearest(w,base,Vector2.ZERO)
		if not base.is_finite() and w.exits.has("exit"):base=Nav.nearest(w,w.exits.exit,Vector2.ZERO)
		for key in w.exits:
			doors+=1
			var at=w.exits[key]
			var ok=false
			if base.is_finite():
				for off in [Vector2.ZERO,Vector2.DOWN*12,Vector2.UP*12,Vector2.RIGHT*16,Vector2.LEFT*16,Vector2.UP*23,Vector2.DOWN*23,Vector2.RIGHT*26,Vector2.LEFT*26]:
					var dest=at+off
					if w.free_at(dest/Nav.UNIT) and (base.distance_to(dest)<5 or Nav.path(w,base,dest,Vector2.ZERO).size()>0):
						ok=true
						break
			check(ok,id,"door "+key,at)
		if main and w.npc_positions.has(id):
			var host=w.npc_positions[id]
			check(w.free_at(host/Nav.UNIT),id,"host",host)
			var ok=false
			for j in 16:
				var point=host+Vector2.from_angle(j*TAU/16)*52
				if w.free_at(point/Nav.UNIT) and Nav.path(w,base,point,Vector2.ZERO).size()>0:
					ok=true
					break
			check(ok,id,"contact",host)
		if id in ["store","hall","net","terminal","cinema","botika","hospital","kapehan","tower","triage_er","ward2","ward3","ward4"]:
			for p in w.host_path:check(Nav.fits(w,p,Nav.PERSON),id,"clerk",p)
		if id=="court":
			for x in [105,201,274,412,531]:check(not w.free_at(Vector2(x,342)/Nav.UNIT),id,"fence/seat",x)
			for y in range(299,355):check(w.free_at(Vector2(344,y)/Nav.UNIT),id,"opening",y)
		if id=="campus":
			for x in [285,345,405]:
				check(not w.free_at(Vector2(x,324)/Nav.UNIT),id,"pot",x)
				check(w.free_at(Vector2(x+28,324)/Nav.UNIT),id,"gap",x)
		if id=="202":
			for x in [163,246,442,525]:
				for y in [210,298]:
					check(not w.free_at(Vector2(x,y+10)/Nav.UNIT),id,"seat",Vector2(x,y))
					check(not w.free_at(Vector2(x,y-21)/Nav.UNIT),id,"desk",Vector2(x,y))
			for y in range(135,339):check(w.free_at(Vector2(344,y)/Nav.UNIT),id,"aisle",y)
		if id=="hills":
			for x in [242,446,454]:check(not w.free_at(Vector2(x,299)/Nav.UNIT),id,"bench",x)
		if id=="terminal":
			for x in [272,417]:check(not w.free_at(Vector2(x,318)/Nav.UNIT),id,"pot",x)
		if id=="net":
			for y in range(130,339):check(w.free_at(Vector2(344,y)/Nav.UNIT),id,"aisle",y)
			check(not w.free_at(Vector2(166,295)/Nav.UNIT),id,"counter",166)
		w.free()
		if count%12==0:await process_frame
	print(count," maps. ",doors," exits. ",n," checks. ",bad," failures.")
	quit(0 if bad==0 else 1)
