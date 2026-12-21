extends RefCounted
const D=preload("res://scripts/district_data.gd")
const S=Vector2(6.88,3.84)
var g
var l
var s:Dictionary
var road=preload("res://scripts/motor_pool.gd").new()
var phone=preload("res://scripts/phone.gd").new()
var cases=preload("res://scripts/after_hours.gd").new()
var daily=preload("res://scripts/household.gd").new()
func setup(game):
	g=game
	l=g.life
	for part in [road,phone,cases,daily]:part.g=g
	reset()
func t(a,b):return l.t(a,b)
func reset():
	s={"active":"","mail":[],"unread":0,"last_call":-1,"missed":"","answered":{},"arc":-1,"verdict":-1,"snapshots":[],"photos":{},"wrong":0,"clue":false,"repelled":0,"vehicles":[],"fuel":100.0,"damage":0,"paint":0,"parking":"","park_x":144.0,"passenger":"","rides":0,"last_trip":0,"style":0,"house":"","homes":[],"layouts":{},"hunger":90.0,"thirst":90.0,"partner":"","date_day":0,"team":0,"round":0,"cups":0,"wins":0,"losses":0,"blocks":0,"steals":0,"dunks":0,"boards":0,"points":0,"jersey":0,"chores":[],"workday":0,"jobscore":0,"last_scare":0}
	leave()
	road.driving=false
	phone.timer=0
func restore(data):
	reset()
	if data is Dictionary:
		for k in s:
			if not data.has(k):continue
			var v=data[k]
			if s[k] is int and (v is int or v is float):s[k]=int(v)
			elif s[k] is float and (v is int or v is float):s[k]=float(v)
			elif typeof(s[k])==typeof(v):s[k]=v
	for k in ["paint","style","round","team","jersey"]:s[k]=clampi(s[k],0,2)
	s.arc=clampi(s.arc,-1,18)
	var album=[]
	for key in s.snapshots:
		if not (key is float or key is int):continue
		var idx=int(key)
		if idx in [1,4,7,10,13,16] and idx not in album:album.append(idx)
	s.snapshots=album
	s.verdict=clampi(s.verdict,-1,2)
	if s.active not in l.neighbors.LIST or l.neighbors.mark(s.active) not in [1,2]:s.active=""
	if s.passenger not in D.ROUTE:s.passenger=""
	if g.ext.x.ride>0 and not str(g.ext.x.ride) in s.vehicles:s.vehicles.append(str(g.ext.x.ride))
func leave():
	road.detach()
	phone.detach()
	cases.detach()
	daily.moving=-1
func mount():
	road.mount()
	phone.mount()
	cases.mount()
	daily.mount()
func tick(dt):
	if l.match_game.active or not g.ext.live():return
	phone.tick(dt)
	if is_instance_valid(g.modal):return
	daily.tick(dt)
	if not road.driving:cases.tick(dt)
func hotkey(k):
	if not g.ext.live() or l.match_game.active:return false
	if is_instance_valid(g.modal):
		if g.modal.name=="Investigation":
			if k==KEY_H:g.close_modal();return true
			if k==KEY_Z and (g.expansion.at_case() or (cases.at_stop() and cases.progress()%3==1)):cases.scan();return true
		if k==KEY_Y and g.modal.name=="Phone":g.close_modal();return true
		return false
	if cases.hunting:
		if k in [KEY_ENTER,KEY_E]:cases.hide_or_escape()
		return k!=KEY_ESCAPE
	if daily.moving>=0:return daily.key(k)
	match k:
		KEY_Y:phone.open()
		KEY_X:road.toggle()
		KEY_K:road.garage()
		KEY_Z:cases.scan()
		KEY_N:daily.open()
		KEY_E,KEY_ENTER:
			if road.driving:road.toggle()
			elif cases.can_hide():cases.hide_or_escape()
			else:return false
		_ :return false
	return true
func focus():
	if s.active=="Bea" and g.expansion.x.fate==1:return ""
	if s.active!="" and l.neighbors.mark(s.active) in [1,2]:return s.active
	return ""
func destination():
	var who=focus()
	if who=="":return ""
	if l.neighbors.mark(who)==1:return l.neighbors.LIST[who][3]
	var area=l.neighbors.destination(l.neighbors.NAMES.find(who),int(g.game_minutes/60),l.state.day)
	# A neighbor who has gone home lives in another unit.
	if area==l.neighbors.LIST[who][0]:return "apartment_map"
	return area
func guidance():
	var who=focus()
	if who=="":return ""
	return who+"   ·   "+(l.neighbors.item(who)+"   /   "+l.neighbors.place(who) if l.neighbors.mark(who)==1 else l.neighbors.whereabouts(who))
func marker():
	var dest=destination()
	var here=g.world.kind
	if dest==here:
		if l.neighbors.mark(focus())==2:
			for p in g.population.people:
				if p.display_name==focus():return p.feet.position
			return Vector2.INF
		return Vector2(344,208) if here in D.ROUTE else Vector2(344,239)
	if g.world.exits.has(dest):return g.world.exits[dest]
	if D.hall(here) and D.school_room(dest):
		var n=int(here.right(1))
		return g.world.exits.get("floor"+str(n+signi(int(dest.left(1))-n)),Vector2.INF)
	if not here in D.ROUTE:return g.world.exits.get("exit",Vector2.INF)
	var district=D.district(dest)
	if dest in g.NPCS or dest=="court":district="hub"
	if dest==g.origin().room:district="apartment_map"
	if district==here:return g.world.exits.get("gate",Vector2.INF)
	return edge(district)
func edge(district):
	return Vector2(651 if D.ROUTE.find(g.world.kind)<D.ROUTE.find(district) else 36,203)
func pin(who):
	s.active="" if focus()==who else who
	g.district.tracked=""
	g.close_modal()
	l.save()
	g.update_world()
	l.toast(guidance() if focus()!="" else t("Balik sa kaso","Tracking the main case"))
func favors(page=0):
	var names=[]
	var done=0
	for person in l.neighbors.NAMES:
		var m=l.neighbors.mark(person)
		if m in [1,2]:names.append(person)
		if m==3:done+=1
	var box=g.mission.card(t("Pakiusap sa barangay","Neighborhood favors"),810)
	g.modal.name="Errands"
	box.add_theme_constant_override("separation",10)
	g.text(box,t("Aktibo","Active")+"   %d     /     "%names.size()+t("Tapos","Done")+"   %d / 24"%done,17,g.MINT)
	if names.is_empty():g.text(box,t("Kausapin ang kapitbahay na may apat na tiwala. Sa Mga kakilala makikita ang iskedyul nila.","Spend time with a neighbor at four trust. Find their schedules in Contacts."),18)
	for i in range(page*5,mini(names.size(),page*5+5)):
		var person=names[i]
		var note=l.neighbors.place(person) if l.neighbors.mark(person)==1 else l.neighbors.whereabouts(person)
		var btn=g.button(box,person+"    ·    "+l.neighbors.item(person)+"    /    "+note,l.neighbors.details.bind(person,0,false),person==focus())
		btn.add_theme_font_size_override("font_size",16)
	var row=HBoxContainer.new()
	box.add_child(row)
	if page>0:g.button(row,t("Likod","Previous"),favors.bind(page-1))
	if names.size()>(page+1)*5:g.button(row,t("Sunod","Next"),favors.bind(page+1))
	g.button(row,t("Mga kakilala","Contacts"),l.contacts)
	g.button(row,t("Mga padala","Deliveries"),g.district.journal)
	g.button(row,t("Isara","Close"),g.close_modal)
