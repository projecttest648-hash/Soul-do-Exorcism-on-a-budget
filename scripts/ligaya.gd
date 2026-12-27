extends RefCounted
## First floor sales, upstairs admission and playback. A stub is punched
## at the end of a screening, so leaving early never costs a second fare.
const D=preload("res://scripts/district_data.gd")
const First=preload("res://scripts/pelikula.gd")
const Second=preload("res://scripts/gunita_art.gd")
const Short=preload("res://scripts/ligaya_short.gd")
const PRICE=15
const MENU=[
 ["Popcorn","Popcorn",12,"bread",12],
 ["Hotdog sa tinapay","Hot dog",20,"meal",23],
 ["Gulaman","Gulaman",10,"tea",8],
 ["Tubig","Water",5,"water",0]
]

static func near(c,p):
	var w=c.g.world
	var id=w.kind
	if id=="cinema":
		if p.y>=182 and p.y<=215:
			if p.x>=105 and p.x<=272:return c.prompt("ligaya_box",c.t("Bumili ng ticket","Buy a ticket"))
			if p.x>=406 and p.x<=581:return c.prompt("ligaya_food",c.t("Pagkain at inumin","Snacks and drinks"))
		if absf(p.x-344)<=43 and p.y<=187:
			# Preserve the original film evidence, including the camera in case 002.
			if c.g.nearby=="inspect":return false
			if c.g.nearby=="trail" and p.y<169 and c.g.ext.target()=="cinema":return false
			return c.prompt("ligaya_up",c.t("Umakyat sa 2F","Upstairs to 2F"))
	elif id=="ligaya_2f":
		for i in 4:
			if p.distance_to(w.exits[D.SCREENS[i]])<32:
				var label=c.g.district.label(D.SCREENS[i])
				if not owns(c,i):label+=c.t("   ·   Walang ticket","   ·   No ticket")
				return c.prompt(D.SCREENS[i],label)
	elif id in D.SCREENS and p.y<295:
		return c.prompt("ligaya_watch",c.t("Manood","Watch film") if owns(c,D.SCREENS.find(id)) else c.t("Bumalik sa pasilyo","Return to hallway"))
	return false

static func interact(c,key):
	var id=c.g.world.kind
	if id=="cinema":
		match key:
			"ligaya_box":booth(c)
			"ligaya_food":concessions(c)
			"ligaya_up":
				c.go("ligaya_2f")
				c.g.gesture.stairs(true)
			_:return false
		return true
	if id=="ligaya_2f":
		if key=="exit":
			c.go("cinema",Vector2(344,202))
			c.g.gesture.stairs(false)
			return true
		if key in D.SCREENS:
			var index=D.SCREENS.find(key)
			if owns(c,index):
				c.go(key,Vector2(344,276))
			else:
				var v=c.h.card(c.g.district.label(key))
				c.h.note(v,c.t("Sa takilya sa unang palapag mabibili ang ticket para dito.","Buy this ticket at the box office downstairs."))
				c.h.btn(v,c.t("Bumaba sa takilya","Go to box office"),c.go.bind("cinema",Vector2(187,200)),true)
				c.h.btn(v,c.t("Bumalik","Back"),c.g.close_modal)
			return true
	if id in D.SCREENS:
		var i=D.SCREENS.find(id)
		if key=="exit" or (key=="ligaya_watch" and not owns(c,i)):
			c.go("ligaya_2f",Vector2(177+125*i,211))
			return true
		if key=="ligaya_watch":
			play(c,i)
			return true
	return false

static func owns(c,i):
	return (c.x.tickets & (1<<i))!=0

static func booth(c):
	if c.g.world.kind!="cinema":return
	var v=c.h.card(c.t("Sine Ligaya   /   Takilya","Sine Ligaya   /   Box office"),"",800)
	c.h.note(v,c.t("₱%d sa bulsa     ·     Pumili ng pelikula at umakyat sa 2F.","Wallet  ₱%d     ·     Choose a film and head upstairs.")%c.g.coins)
	for i in 4:
		var row=c.h.row(v)
		var line=c.g.text(row,"0%d     %s"%[i+1,c.h.pair(D.FILMS[i],0)],20)
		line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var caption=c.t("May ticket na","Ticket held") if owns(c,i) else c.t("Bilhin   ₱%d","Buy   ₱%d")%PRICE
		var buy=c.h.btn(row,caption,issue.bind(c,i),not owns(c,i),owns(c,i) or c.g.coins<PRICE)
		buy.name="Ticket"+str(i+1)
		buy.custom_minimum_size.x=190
	if c.x.tickets!=0:
		c.h.note(v,c.t("Hawak mo ang ticket hanggang matapos ang pelikula.","Your ticket stays valid until the film ends."),16)
	var links=c.h.row(v)
	c.h.col(links,c.t("Kausapin si Luz","Talk to Luz"),c.g.district.talk.bind("cinema"))
	c.h.col(links,c.g.district.label("wing_cinema"),c.g.ext.enter.bind("wing_cinema")).name="ProjectionBooth"
	c.h.col(links,c.t("Siyasatin","Investigate"),c.g.ext.casebook)
	c.h.btn(v,c.t("Isara","Close"),c.g.close_modal)

static func issue(c,i):
	if c.g.world.kind!="cinema" or i<0 or i>=4 or owns(c,i):return
	if not c.g.ext.spend(PRICE):return
	c.x.tickets|=1<<i
	c.g.mission.sounds.play("paper")
	c.g.life.save()
	booth(c)

static func concessions(c):
	if c.g.world.kind!="cinema":return
	var v=c.h.card(c.t("Meryenda sa Ligaya","Ligaya snack bar"),"",782)
	var s=c.g.city.s
	c.h.note(v,c.t("₱%d    ·    Busog  %d%%    ·    Tubig  %d%%","₱%d    ·    Food  %d%%    ·    Water  %d%%")%[c.g.coins,s.hunger,s.thirst])
	c.g.text(v,c.t("Kakain o iinom ka rito pagkabili.","Enjoy your order here as soon as you buy it."),17)
	for i in MENU.size():
		var item=MENU[i]
		var drink=i>=2
		var row=c.h.row(v)
		var txt=c.h.pair(item,0)+"    ·    "+(c.t("Pawi-uhaw +60","Hydration +60") if drink else c.t("Busog +55","Food +55"))
		if item[4]>0:txt+=c.t("    Lakas +","    Energy +")+str(item[4])
		var info=c.g.text(row,txt,18)
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var label=c.t("Inumin","Drink") if drink else c.t("Kainin","Eat")
		var buy=c.h.btn(row,label+"    ₱"+str(item[2]),eat.bind(c,i),true,c.g.coins<item[2])
		buy.custom_minimum_size.x=170
		buy.name="Snack"+str(i+1)
	c.h.btn(v,c.t("Isara","Close"),c.g.close_modal)

static func eat(c,i):
	if c.g.world.kind!="cinema" or i<0 or i>=MENU.size():return
	var item=MENU[i]
	if not c.g.ext.spend(item[2]):return
	c.g.city.daily.eat(item[3])
	c.g.life.tiredness(item[4])
	c.g.mission.sounds.play("coffee")
	c.g.life.save()
	concessions(c)

static func play(c,i):
	if c.g.world.kind!=D.SCREENS[i] or not owns(c,i):return
	var v=c.h.card(c.g.district.label(D.SCREENS[i]),"",914)
	var film
	if i==0:
		film=First.new()
		film.setup(c.g,"movie")
	elif i==1:
		film=Second.new()
		film.setup(c.g,"film")
	else:
		film=Short.new()
		film.setup(c.g,i)
	film.name="LigayaFilm"
	v.add_child(film)
	var row=c.h.row(v)
	var pause=c.h.col(row,c.t("Ihinto","Pause"),toggle.bind(c,film))
	pause.name="PauseFilm"
	c.h.col(row,c.t("Bumalik sa upuan","Return to seat"),c.g.close_modal,true).name="ReturnSeat"
	film.film_ended.connect(finish.bind(c,i,film),CONNECT_ONE_SHOT)

static func toggle(c,film):
	if not is_instance_valid(film):return
	film.set_process(not film.is_processing())
	c.g.modal.find_child("PauseFilm",true,false).text=c.t("Ihinto","Pause") if film.is_processing() else c.t("Ituloy","Resume")

static func finish(c,i,film):
	if not is_instance_valid(c.g.modal) or not c.g.modal.is_ancestor_of(film):return
	if c.g.world.kind!=D.SCREENS[i] or not owns(c,i):return
	c.x.tickets &= ~(1<<i)
	c.x.film=true
	var relief=13 if i==1 else 12
	c.g.life.fright(-relief)
	c.g.life.save()
	var pause=c.g.modal.find_child("PauseFilm",true,false)
	pause.disabled=true
	pause.text=c.t("Wakas   ·   Takot −","The end   ·   Fear −")+str(relief)
	film.queue_redraw()
