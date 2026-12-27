extends "res://scripts/gunita_life.gd"
const Trial=preload("res://scripts/gunita_trial.gd")
func row():return Data.CASES[mini(9,x.book)]
func title():return "%03d    "%mini(40,31+x.book)+h.pair(row(),1)
func location():
	var id=row()[0]
	var district=D.district(id)
	if id=="hall":district="hub"
	return (g.district.label(district)+"   /   " if district!=id else "")+g.district.label(id)
func objective():
	if h.finished():return g.vigil.book.objective()
	return location()+"\n"+[t("Lumapit sa bakas","Approach the trace"),t("Isagawa ang ritwal","Perform the ritual"),t("Basahin ang tala","Read the record")][x.act]+"   [H]"
func start_hour():return [19,21,20,18,22,21,23,19,22,23][mini(9,x.book)]
func dark():return g.game_minutes>=60*start_hour() or g.game_minutes<240
func route():
	if h.finished():return Vector2.INF
	var w=g.world
	var dest=row()[0]
	if w.kind==dest:
		if dest=="palengke":return Vector2(266,177)
		for p in [Vector2(344,259),Vector2(325,273),Vector2(365,227),Vector2(344,293),Vector2(344,175)]:
			if w.free_at(p/S):return p
		return Vector2(344,277)
	if w.kind in D.LUNTIAN and dest in D.LUNTIAN:return D.LIFT_STOP
	if w.exits.has(dest):return w.exits[dest]
	var region=D.parent(dest)
	if w.exits.has(region):return w.exits[region]
	if w.kind not in D.ROUTE:return w.exits.get("exit",Vector2.INF)
	return g.city.edge("hub" if dest=="hall" else D.district(dest))
func at_site():
	return h.past_clara() and not h.finished() and g.world.kind==row()[0] and (g.pos*S).distance_to(route())<26
func near(p):
	if h.past_clara() and at_site() and g.world.kind!="palengke" and g.nearby not in ["exit","wing_tower"]:
		return h.community.prompt("iv112",title())
	if h.complete() and g.world.kind=="palengke" and ((x.chapter==3 and g.nearby=="books") or (x.chapter==10 and x.book==0 and g.nearby=="fruit")):
		g.world.place_names[g.nearby]=g.district.label(g.nearby)+"   ·   [H] "+t("Kaso","Case")
		return not g.world.downpour
	return false
func interact(action):
	if action=="iv112":page();return true
	return false
func page():
	if not h.past_clara():return
	if h.finished():g.vigil.book.index_page();return
	var file=row()
	var ready=at_site()
	var voice="gunita_%d_%d"%[x.book,int(x.act==2)] if ready and (dark() or x.act==2) else ""
	var v=h.card(title(),voice,866)
	g.modal.name="Investigation"
	h.note(v,"IV   ·   %d / 3    "%(x.act+1)+location()+"    ·    %02d:00 – 04:00"%start_hour())
	if not ready:
		g.text(v,t("Sundan ang marka at pindutin ang H sa tabi ng bakas.","Follow the marker and press H beside the trace."),19)
		var hints=[["Sa prutasan. E para sa tindera, H para sa resibo.","At the fruit stand. E for the vendor, H for the receipt."],["Sa pagitan ng mga dyip.","Between the jeepneys."],["Sa itaas na kanan ng hanay ng mga bahay.","Upper right in the residential district."],["Sa silungan sa Silong.","At the orphanage in Silong."],["Sa gitna ng simbahan.","In the church aisle."],["Sa gitnang daanan ng resepsiyon sa 1F.","In the center aisle of reception on 1F."],["Sa lumang istasyon sa Salina.","At the old station in Salina."],["Sa bulwagan ng mansiyon.","In the mansion hall."],["Sa imprenta sa 5F. Sumakay sa elevator.","Use the elevator to reach the press on 5F."],["Sa gitna ng Barangay Hall.","Inside the barangay hall."]]
		h.note(v,h.pair(hints[x.book],0))
	elif not dark() and x.act<2:
		h.btn(v,t("Maghintay hanggang ","Wait until ")+"%02d:00"%start_hour(),wait_night,true)
	else:
		art(v,x.book)
		g.text(v,file[3]+"    ·    "+h.pair(file,6 if x.act==2 else 4),19)
		if x.act==2:h.note(v,t("Narekober","Recovered")+"    ·    "+h.pair(file,8),16)
		if x.act<2:
			h.note(v,weakness(file[10]),16)
			if x.book in g.vigil.data.clues or x.act==1:h.btn(v,t("Sundan ang multo","Follow the spirit"),enter,true)
			else:h.btn(v,t("Suriin ang bakas","Examine the trace"),g.vigil.book.begin.bind(x.book),true)
		elif x.book==9:
			h.note(v,h.pair(Data.LINES[x.fate],1),16)
			h.btn(v,t("Isulat ang dalawang pangalan","Sign both names"),resolve.bind(0),true)
			h.btn(v,t("Pakawalan si Elisa","Let Elisa go"),resolve.bind(1))
		else:h.btn(v,t("Itala ang ebidensiya","File evidence")+"    ·    +%d XP    ₱%d"%[reward_xp(x.book),reward_cash(x.book)],resolve.bind(-1),true)
	var r=h.row(v)
	h.col(r,t("Talaan","Archive"),journal)
	h.col(r,t("Wakas ng 030","Case 030"),h.community.case_page)
	h.col(r,t("Isara","Close"),g.close_modal)
func wait_night():
	if not at_site():return
	g.wait_until(start_hour())
	page()
func weakness(kind):
	return [t("Usok   ·   Ilawan ang tatlong anting-anting nang malapitan.","Smoke   ·   Shine your lamp on each of the three charms up close."),t("Alingawngaw   ·   Patayin ang ilaw at huminto sa bawat kampana.","Echo   ·   Turn the lamp off and stand still at each bell."),t("Anino   ·   Sumilong muna bago kunin ang bawat larawan.","Shadow   ·   Hide before collecting each photograph.")][kind]
func art(v,i):
	var a=SequenceArt.new()
	a.index=i
	a.setup(g,"story")
	v.add_child(a)
func enter():
	if not at_site() or not dark() or x.act==2:return
	x.act=1
	g.life.save()
	challenge(false)
func nightmare():challenge(true)
func challenge(dream):
	var v=h.card(t("Bangungot","Nightmare") if dream else title(),"gunita_extra7" if dream else "",920)
	g.modal.name="Haunt112"
	field=Trial.new()
	field.slots=preload("res://scripts/combat_slots.gd").mount(g.modal,true,g,field,"ritual")
	field.setup(g,dream)
	v.add_child(field)
	h.note(v,g.vigil.ritual_keys(),16)
	var r=h.row(v)
	h.col(r,t("Ilaw","Lamp"),field.switch_light)
	h.col(r,t("Gamitin","Interact"),field.interact,true)
	h.col(r,t("Alaga","Pet"),field.pet_hint,false,x.training==0)
	h.col(r,t("Gumising","Wake up") if dream else t("Umatras","Retreat"),leave_trial.bind(dream))
func handle(event):
	if not is_instance_valid(g.modal) and event is InputEventKey and event.keycode==KEY_T and event.pressed and not event.echo:
		if is_instance_valid(h.community.fx) and h.community.fx.scare==4:
			identify_page()
			return true
	if not is_instance_valid(g.modal):return false
	if not is_instance_valid(field) or not g.modal.is_ancestor_of(field):return false
	if not event is InputEventKey:return false
	if event.pressed and not event.echo:
		match g.vigil.map_key(event):
			KEY_E,KEY_SPACE,KEY_ENTER:field.interact()
			KEY_F:field.switch_light()
			KEY_P:field.pet_hint()
			KEY_ESCAPE:leave_trial(field.dream)
	return true
func leave_trial(dream):
	if dream:
		g.life.finish_sleep()
		g.life.fright(34)
		g.life.save()
	else:g.close_modal()
func trial_end(dream,won):
	if not is_instance_valid(g.modal) or not is_instance_valid(field) or not g.modal.is_ancestor_of(field):return
	if dream:
		x.nightmares+=1
		if won:
			g.life.finish_sleep()
			g.life.earn(25,1)
			g.life.save()
		else:leave_trial(true)
		return
	if not at_site() or x.act!=1:return
	if won:
		x.act=2
		g.mission.sounds.play("release")
		g.life.save()
		page()
	else:
		g.life.fright(14)
		g.life.save()
		var v=h.card(t("Naabutan ka ng anino","The shadow caught you"))
		h.note(v,weakness(row()[10]))
		h.btn(v,t("Ulitin","Retry"),enter,true)
		h.btn(v,t("Umatras","Retreat"),g.close_modal)
func reward_cash(i):return 720+65*i+(250 if i in [4,9] else 0)
func reward_xp(i):return 125+i*10+(25 if i in [4,9] else 0)
func resolve(choice):
	if not at_site() or x.act!=2:return
	if (x.book==9 and choice not in [0,1]) or (x.book<9 and choice!=-1):return
	x.book+=1
	x.act=0
	x.verdict4=choice
	g.coins+=reward_cash(x.book-1)
	g.life.earn(reward_xp(x.book-1),3)
	g.life.fright(-25)
	g.life.save()
	g.update_world()
	if x.book==10:reveal(0)
	else:page()
func reveal(i):
	var role=role_id()
	var v=h.card(t("Ang Mga Nakalimutan","The Forgotten"),"gunita_role%d"%role if i==0 else "gunita_extra%d"%x.fate)
	art(v,9)
	g.text(v,h.pair(Data.ROLES[role],5) if i==0 else h.pair(Data.LINES[x.fate],1),20)
	h.btn(v,t("Ituloy","Continue"),reveal.bind(1) if i==0 else epilogue,true)
func epilogue():
	if not h.finished():return
	var v=h.card(t("040   ·   Pag-uwi","040   ·   Homecoming"),"gunita_extra%d"%(3+x.verdict4))
	art(v,9)
	g.text(v,h.pair(Data.LINES[3+x.verdict4],1),21)
	h.note(v,t("Dalawang lagda. Mas mahina ang takot tuwing gabi.","Two signatures. Fear grows more slowly at night.") if x.verdict4==0 else t("Huling tiket. Libre na ang pamasahe sa tren.","Last ticket. All train journeys are free."))
	var r=h.row(v)
	h.col(r,t("Balikan","Replay"),reveal.bind(0))
	h.col(r,t("Mga tala","Records"),journal)
	h.btn(v,t("Silangan    ·    041–050","East district    ·    041–050"),g.vigil.book.silangan,true)
	if g.vigil.estate.plus_ready():h.btn(v,"New Game +",g.ext.plus)
	h.btn(v,t("Bumalik sa bayan","Back to town"),g.close_modal,true)
func journal(i=-1):
	var v=h.card(t("Mga bakas   ·   IV","Traces   ·   IV"))
	if x.book>0:
		i=clampi(x.book-1 if i<0 else i,0,x.book-1)
		var f=Data.CASES[i]
		h.note(v,"%03d    "%(31+i)+h.pair(f,1))
		h.note(v,t("Ebidensiya","Evidence")+"    ·    "+h.pair(f,8),16)
		g.text(v,h.pair(f,4),19)
		g.text(v,h.pair(f,6),19)
		var r=h.row(v)
		h.col(r,t("Nakaraan","Previous"),journal.bind(i-1),false,i==0)
		h.col(r,t("Susunod","Next"),journal.bind(i+1),false,i==x.book-1)
	else:h.note(v,t("Sa prutasan nagsisimula ang bagong tala.","The next entry starts at the fruit stall."))
	h.btn(v,t("Mga kaso 021–030","Cases 021–030"),h.community.journal)
	h.btn(v,t("Balik","Back"),page)
