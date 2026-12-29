extends RefCounted
## Reads the existing case state. Never starts, pays or advances a case.
const D=preload("res://scripts/district_data.gd")
const Story=preload("res://scripts/story_data.gd")
const Step=Story.Step
var g
var code:=""
var place:=""
var hours:=""
var task:=""
var target:=""
var via:=""

func t(tl,en):return g.life.t(tl,en)
func key(i):return g.vigil.hint(i)

func read(game):
	g=game
	code=""
	place=""
	hours=""
	task=""
	target=""
	via=""
	var pin:String=g.vigil.data.pin
	if pin!="" and pin!=g.world.kind and not g.world.wild:
		target=pin
		code=t("Marka","Pin")
		task=t("Alisin ang marka sa mapa para sundan ulit ang kaso.","Clear the map pin to resume the case route.")
	elif g.city.focus()!="":
		target=g.city.destination()
		code=t("Pabor","Favor")
		task=g.city.guidance()
	elif g.district.tracked!="":
		target=g.district.task_contact()
		code=t("Pabor","Errand")
		task=g.district.instruction(g.district.tracked)
	else:
		main_case()
	if place=="" and target!="":place=g.district.label(target)
	if place=="":place=t("Mga kaso","Cases")
	if target!="" and target!=g.world.kind:via=waypoint()
	if target=="mall" and code=="005":place="Liwasan Mall · 1F"
	var venue=g.world.design
	if venue and venue.in_annex() and target!="":
		var step=t("Labasan","Exit")
		if venue.id in venue.FLOORS and target=="mall" and code=="005":
			step=t("Hagdan papuntang 1F","Stairs to 1F")
		elif "_" in venue.id and g.world.kind=="mall":
			step=t("Balik sa pasilyo","Back to hall")
		via=venue.local_label(g)+"  ·  "+step
	task=" ".join(task.replace("\n"," ").split(" ",false))

func main_case():
	var night=t("Gabi","Night")
	var ext=g.expansion
	var s=ext.x
	var e=g.vigil.estate
	if g.quest_step<Step.DONE or g.mission.teaser_pending:
		code="001"
		if g.mission.teaser_pending:
			target="hub"
			task=g.tr(g.mission.objective())
			return
		target=g.mission.destination()
		task=g.tr(Story.OBJECTIVES[g.quest_step])
		if g.quest_step==Step.SEARCH:task=g.tr(g.mission.objective())
		if g.quest_step in [Step.FIRST,Step.ELENA]:
			hours=night
			if not g.time_button.is_night:
				task=t("Pindutin ang orasan at maghintay hanggang gabi bago pumunta sa court.","Click the clock and wait for night before visiting the court.")
		if g.quest_step==Step.HALL:
			if g.world.kind=="hall":
				task=t("Lumapit kay Dado. Pindutin ang %s para kausapin siya tungkol sa itim na sobre.","Walk up to Dado. Press %s to ask about the black envelope.")%key(5)
			elif g.world.kind=="hub":
				task=t("Pindutin ang %s sa pinto ng Barangay Hall. Kausapin si Dado sa loob.","Press %s at the Barangay Hall door. Talk to Dado inside.")%key(5)
			elif g.world.kind=="apartment_map":
				task=t("Sundan ang kalsada pakanan hanggang sa kanto. Hanapin si Dado sa Barangay Hall.","Follow the road to the right. Find Dado inside Barangay Hall at the corner.")
			elif g.world.kind==g.origin().room:
				task=t("Pumunta sa pinto sa ibaba at pindutin ang %s. Sa labas, sundan ang daan pakanan.","Walk to the door at the bottom and press %s. Outside, follow the road to the right.")%key(5)
	elif g.life.state.q<11:
		code="002"
		target=g.life.cases.dest()
		hours=night
		task=g.life.cases.title(g.life.state.q)+". "+key(5)+t(" sa kumikislap na bakas."," at the glowing clue.")
		if target=="terminal":task=key(5)+" "+g.life.cases.title(g.life.state.q)+t(" sa harap ng counter."," at the ticket counter.")
		if target=="bank":task=key(5)+t(" Siyasatin ang manibela sa pantalan gamit ang ilaw."," Inspect the steering wheel on the pier with the lamp.")
	elif g.ext.x.q3<10:
		code="003" if g.ext.x.q3<7 else "004"
		target=g.ext.target()
		if target=="505":place=t("Silid 505 · 5F","Room 505 · 5F")
		if code=="003":hours=night
		task=g.ext.clue().replace(" H ", " "+key(15)+" ")
	elif not ext.unlocked():
		var cases=g.city.cases
		code="%03d"%(5+cases.number())
		target=cases.stop_id()
		if not cases.active():
			task=key(15)+t(" Buksan ang mga kaso para sa tawag ni Luz."," Open the casebook for Luz’s call.")
			place="Sine Ligaya"
		else:
			if cases.progress()%3==1:hours=night
			task=cases.hint()
	elif not ext.complete():
		code="%03d"%(11+s.case)
		target=ext.file()[0]
		if s.stage==1:
			hours={1:"1–2 AM",3:"12–1 AM"}.get(s.case,night)
		task=ext.objective().get_slice("\n",1)
		# These prompts have one fixed shortcut. Never re-map a player's custom binding twice.
		if "[H]" in task:task=task.replace("[H]",key(15))
		elif "[Z]" in task:task=task.replace("[Z]",key(24))
	elif not ext.past_clara():
		code="%03d"%(21+s.chapter)
		target=ext.community.case_row()[0]
		if s.chapter==1:
			target="patient404"
			place=t("Ospital · 4F · 404","Hospital · 4F · 404")
		task=ext.community.objective().get_slice("\n",1).replace("[H]",key(15))
	elif not ext.finished():
		code="%03d"%(31+s.book)
		target=ext.iv.row()[0]
		if s.act<2:hours="%02d:00–04:00"%ext.iv.start_hour()
		task=ext.iv.objective().get_slice("\n",1).replace("[H]",key(15))
	elif not e.open():
		var episode:int=g.vigil.data.episode
		code="%03d"%(41+episode)
		place=g.vigil.book.place(episode)
		hours=night
		var action=[t("Hanapin ang tala","Find the record"),t("Suriin ang ebidensiya","Examine the evidence"),t("Kausapin ang kaluluwa","Talk to the spirit")]
		task=key(15)+"  "+t("Silangan","East district")+" · "+action[g.vigil.data.stage]
	elif not e.resolved():
		code="%03d"%(51+e.x.n)
		target=e.D.ROOMS[e.index()]
		task=e.objective()
	elif not e.plus_ready():
		code="%03d"%(e.last_completed()+1)
		target=e.tide.FILES[e.x.coast][0] if e.tide.active() else e.tide.entrance()
		task=e.objective().get_slice("\n",1)
	else:
		code="100"
		place=t("Tapos na ang Season 1","Season 1 complete")
		task=key(15)+"  "+t("Balikan ang huling kaso.","Review the final case.")

# Only measure to a point on this map. A new leg starts after each transition.
func waypoint():
	var here:String=g.world.kind
	var exits:Dictionary=g.world.exits
	if g.world.wild:
		if here=="eresa_hall":
			if target.begins_with("eresa_"):return t("Hagdan pa-2F","Stairs to 2F")
			return t("Labasan","Exit")
		if here=="eresa_landing":
			if target=="eresa_hall":return t("Bumaba sa 1F","Downstairs to 1F")
			return t("2F · Pinto ng ","2F · Door to ")+g.district.label(target) if target.begins_with("eresa_") else t("Bumaba sa 1F","Downstairs to 1F")
		if here.begins_with("eresa_") and here!="eresa_hall":return t("Balik sa pasilyo sa 2F","Back to 2F hallway")
		return t("Susunod na daan","Next passage")
	if target.begins_with("eresa") or target=="uwakan":
		if here in ["hub","apartment_map"]:
			return t("Hilagang daan","North trail") if target=="uwakan" else t("Timog na daan","South trail")
	if D.hall(here) and D.school_room(target):
		var n=int(here.right(1))
		var goal=int(target.left(1))
		if n!=goal:return t("%dF · Hagdan pa-%dF","%dF · Stairs to %dF")%[n,n+signi(goal-n)]
		return t("Pinto ng silid %s","Door to room %s")%target
	if target=="505" and here=="campus":return t("Pasukan ng paaralan","School entrance")
	if target=="patient404" and here in D.HOSPITAL and here!="ward4":return "Elevator · 4F"
	if target=="patient404" and here=="ward4":return t("Pinto ng silid 404","Door to room 404")
	if here in D.LUNTIAN and target in D.LUNTIAN:return "Elevator · %dF"%(D.LUNTIAN.find(target)+1)
	if here=="old" and target=="wing_old":return t("Pisara sa harap","Blackboard")
	if here=="campo_lane":return t("Dulo ng daanan","End of passage")
	if here=="palengke" and target=="books":return t("Puwesto ng aklat","Book stall")
	if exits.has(target):return t("Pasukan","Entrance")
	if here not in D.ROUTE:return t("Labasan","Exit")
	if target=="patient404" and here=="central":return t("Pasukan ng ospital","Hospital entrance")
	if exits.has(D.parent(target)):return g.district.label(D.parent(target))
	var point:Vector2=g.kit.small_map.target
	if not point.is_finite():return ""
	var index=D.ROUTE.find(here)
	if point.x>=645 and index+1<D.ROUTE.size():
		return t("Pakanan","Right")+" · "+g.district.label(D.ROUTE[index+1])
	if point.x<=42 and index>0:
		return t("Pakaliwa","Left")+" · "+g.district.label(D.ROUTE[index-1])
	return t("Dulo ng kalsada","Road exit")
