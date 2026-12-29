extends RefCounted
const Himay=preload("res://scripts/himay.gd")
# Saved gameplay state is separate from short-lived room and battle effects.
var owner
var book:
	get:return owner.get_ref()
var g:
	get:return book.g
var d:
	get:return book.x.daily
func setup(estate):owner=weakref(estate)
func defaults():
	return {"hot":["bread","tea","cell"],"chest":{},"duels":0,"best":0,"bonds":{},"shadow":0,"business":0,"style":0,"hat":0,"haircut":0}
func restore(record):
	var data=record.get("daily",{})
	for k in defaults():
		if not data.has(k):data[k]=defaults()[k]
		if defaults()[k] is int:data[k]=int(data[k])
		elif data[k] is Dictionary:
			for id in data[k]:data[k][id]=int(data[k][id])
	record.daily=data
func valid(data):
	if not data is Dictionary:return false
	var def=defaults()
	var caps={"shadow":3,"business":3,"style":3,"hat":3,"haircut":3}
	for k in data:
		if not def.has(k):return false
		var a=data[k]
		if def[k] is int:
			if not g.saves.whole(a,0,caps.get(k,2147483647)):return false
		elif def[k] is Array:
			if not a is Array or a.size()!=3:return false
			for i in a:
				if k=="hot" and not i in ["bread","meal","tea","cell","coffee"]:return false
		else:
			if not a is Dictionary or a.size()>64:return false
			for id in a:
				if not id is String or not g.saves.whole(a[id],0,99999999):return false
				if k=="bonds" and (id not in g.life.neighbors.NAMES or a[id]>3):return false
				if k=="chest" and a[id]>99:return false
				if k=="chest" and not id in ["bread","meal","tea","cell","coffee"]:return false
	return true

var v:
	get:return book.v
func t(a,b):return g.life.t(a,b)
func caption(id):return g.tr(g.kit.inventory.ITEMS[id][1])
func count(id):return g.kit.inventory.extra.get(id,0)
const STOCK=["bread","meal","tea","coffee","cell"]
func belt():
	g.kit.refresh()
	var card=v.panel(t("Baon at imbakan","Supplies and storage"),960)
	v.note(card,t("Palitan ang laman ng bawat puwesto. Gamitin ang 7, 8 o 9 habang naglalakad.","Cycle each slot. Use 7, 8 or 9 during exploration."))
	for i in 3:
		var r=v.row(card)
		var id=d.hot[i]
		v.col(r,"%d     %s   ×%d"%[7+i,caption(id),count(id)],cycle.bind(i))
		v.col(r,t("Gamitin","Use"),quick.bind(i),true,count(id)==0)
	var actions=v.row(card)
	v.col(actions,t("Imbakan sa bahay","Home cabinet"),cabinet,false,not g.ext.at_home())
	v.col(actions,t("Pagluluto","Kitchen"),cookbook,false,not g.ext.at_home())
	v.col(actions,t("Ihambing","Compare"),compare)
	var follow=v.row(card)
	v.col(follow,t("Mga habilin","Friends' requests"),requests)
	v.col(follow,t("Gabay sa multo","Spirit guide"),guide)
	v.btn(card,t("Bumalik sa bag","Back to bag"),g.kit.show_bag)

func cycle(i):
	d.hot[i]=STOCK[(STOCK.find(d.hot[i])+1)%5]
	g.life.save()
	belt()

func quick(i):
	if i<0 or i>2 or g.mission.locked or g.district.travelling or g.life.match_game.active:return
	var id=d.hot[i]
	if count(id)<1:
		g.life.toast(t("Ubos ang ","Out of ")+caption(id))
		return
	if is_instance_valid(g.modal):g.close_modal()
	g.life.consume(id,true)

func cabinet():
	if not g.ext.at_home():return
	var card=v.panel(t("Imbakan sa bahay","Home cabinet"),960)
	v.note(card,g.expansion.iv.carry_label()+"    ·    "+t("Bag    /    Imbakan","Bag    /    Stored"))
	for id in STOCK:
		var r=v.row(card)
		var stored=d.chest.get(id,0)
		var label=g.text(r,"%s    %d / %d"%[caption(id),count(id),stored],18,g.PAPER)
		label.custom_minimum_size.x=350
		v.col(r,t("Itabi","Store"),transfer.bind(id,true),false,count(id)<1)
		v.col(r,t("Kunin","Take"),transfer.bind(id,false),false,stored<1)
	v.btn(card,t("Bumalik","Back"),belt)

func transfer(id,depo):
	if not g.ext.at_home() or id not in STOCK:return
	g.kit.refresh()
	var amount=d.chest.get(id,0)
	if depo:
		if amount>=99 or not g.life.remove_one(id):return
	else:
		if amount<1 or not g.expansion.iv.can_carry(id):return
		if not g.kit.inventory.add_pickup(id):return
	d.chest[id]=amount+(1 if depo else -1)
	g.kit.refresh()
	g.life.save()
	cabinet()

const MEALS=[["Lugaw|Rice porridge",0,2,"meal"],["Sabaw na may itlog|Egg drop soup",1,6,"meal"],["Sinangag at itlog|Egg fried rice",1,0,"meal"],["Kanin at sabaw|Rice and broth",0,6,"meal"]]
func cookbook():
	if not g.ext.at_home():return
	var card=v.panel(t("Kusina","Kitchen"),920)
	v.note(card,t("Kumuha ng mga sangkap sa tindahan o sa palengke. Ang resulta ay mapupunta sa bag.","Get ingredients at the market or store. The dish goes into your bag."))
	for i in MEALS.size():
		var a=MEALS[i]
		var msg=book.p(a[0])+"    ·    "+g.life.pair(g.ext.GOODS[a[1]],0)+" + "+g.life.pair(g.ext.GOODS[a[2]],0)+"    /    "+caption(a[3])
		v.btn(card,msg,cook.bind(i),false,min(g.ext.x.goods[a[1]],g.ext.x.goods[a[2]])<1)
	v.btn(card,t("Bumalik","Back"),belt)
func cook(i):
	if not g.ext.at_home() or i not in range(MEALS.size()):return
	var a=MEALS[i]
	if min(g.ext.x.goods[a[1]],g.ext.x.goods[a[2]])<1 or not g.expansion.iv.can_carry(a[3]):return
	if not g.kit.inventory.add_pickup(a[3]):return
	for j in [a[1],a[2]]:g.ext.x.goods[j]-=1
	g.ext.award("craft")
	g.mission.sounds.play("coffee")
	g.life.save()
	cookbook()

func compare():
	var card=v.panel(t("Paghahambing ng gamit","Compare equipment"),940)
	var s=g.life.state
	v.note(card,t("Antas    ·    Abot    ·    Tibay    ·    Halaga ng pagkumpuni","Level    ·    Reach    ·    Condition    ·    Repair cost"))
	for i in 3:
		var wear=g.expansion.x.wear[i]
		var msg=g.life.pair(g.life.TOOLS[i],0)+"    /    Lv %d    ·    %d px    ·    %d%%    ·    ₱%d"%[s.gear[i],43+17*s.gear[i],wear,ceili((100-wear)*.5)]
		v.btn(card,msg,v.equip.bind(i),i==s.tool)
	v.btn(card,t("Ayusin","Repair"),g.expansion.iv.pack)
	v.btn(card,t("Bumalik","Back"),belt)

func wardrobe():
	var card=v.panel(t("Pananamit","Wardrobe"),790)
	var portrait=TextureRect.new()
	portrait.custom_minimum_size.y=154
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var img=AtlasTexture.new()
	img.atlas=g.ext.dress(g.player_sheet(g.player_role))
	img.region=Rect2(64,0,64,64)
	portrait.texture=img
	card.add_child(portrait)
	var labels=[["Buhok|Hair","Suklay|Side part","Kulot|Curls","Tirintas|Braids"],["Damit|Clothes","Kamiseta|Stripes","Maong|Denim","Pang-ulan|Rain vest"],["Palamuti|Accessory","Panyo|Bandana","Salamin|Glasses","Bonete|Beanie"]]
	for i in 3:
		var key=["haircut","style","hat"][i]
		v.btn(card,book.p(labels[i][0])+"    ·    "+(t("Orihinal","Original") if d[key]==0 else book.p(labels[i][d[key]])),change.bind(key))
	v.btn(card,t("Isuot at bumalik","Wear and return"),g.close_modal,true)
func change(key):
	d[key]=(d[key]+1)%4
	g.avatar.texture=g.ext.dress(g.player_sheet(g.player_role))
	g.gesture.perform("wear")
	g.life.save()
	wardrobe()

const WEAK=[
	"Ang parol ang tandaan, hindi ang basket.|Remember the lantern, not the basket.",
	"Unahan ang dyip. May panganib sa tulay.|Warn the driver about the bridge.",
	"Magtabi ng pagkain para sa bunso.|Keep a portion for the youngest.",
	"Dalawang katok na ang narinig. Kumpletuhin ang tatlo.|Two taps heard. Complete the signal.",
	"Burado ang apelyido sa likod ng talaan.|Restore the surname on the back of the sheet.",
	"Dalawang ilaw ang kailangan sa hagdan.|Light both candles for the stairs."]
const ESTATE=[
	["Isabel","Sa sala, naiwan ang himig na nagdurugtong kina Isabel at Luz.|A tune in the hall still binds Isabel and Luz.","Hintayin ang huling nota. Gumamit ng Tanglaw para makita ang daan.|Wait for the last note. Use Light to reveal the path."],
	["Luz","Sa likod ng mga pinto sa itaas, paulit-ulit ang mga yapak niya.|Her steps echo behind the upstairs doors.","Huwag tumakbo sa tabi ng taguan. Lumayo bago tumigil.|Do not sprint past a hiding place. Break contact first."],
	["Maniningil","May kapalit ang bawat pangalang naitala sa kasunduan.|Every name on the deed carries a price.","Ilag sa bugso. Asin para maputol ang pag-atake. Kumilos habang mahina ang bantay.|Dodge the wave. Salt interrupts the attack. Act while its guard is down."]]
func guide(i=0,from_coast=false):
	var records=g.life.cases
	var unlocked=book.open()
	var total=9 if unlocked else 6
	if book.resolved():total+=mini(10,book.x.coast+1)
	i=posmod(i,total)
	var card=v.panel(t("Gabay sa mga kaluluwa","Spirit guide")+"    %02d  /  %02d"%[i+1,total],885)
	var row=v.row(card)
	var portrait=TextureRect.new()
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size=Vector2(130,152)
	row.add_child(portrait)
	var notes=VBoxContainer.new()
	notes.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(notes)
	var clue=""
	if i<6:
		var key=records.GHOSTS.keys()[i]
		var info=records.GHOSTS[key]
		portrait.texture=Himay.portrait(g.Haunting.SPIRIT_NAMES.keys().find(key))
		portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		g.text(notes,info[0]+"   ·   "+g.life.pair(records.LOCATIONS[i],0),21,g.GOLD)
		g.text(notes,g.life.pair(info,1),18,g.PAPER)
		clue=g.life.pair(info,7) if key in g.cleared_spirits else book.p(WEAK[i])
	elif i<9:
		var info=ESTATE[i-6]
		portrait.texture=book.cast.frame(info[0],.6)
		g.text(notes,info[0]+"   ·   Hasyenda Eresa",22,g.GOLD)
		g.text(notes,book.p(info[1]),18,g.PAPER)
		clue=book.p(info[2])
	else:
		var n=i-9
		var coast=book.tide
		portrait.texture=coast.cast.frame(n,.7,3 if n==9 else 0)
		portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		var place=g.district.label(coast.FILES[n][0]) if n!=6 else t("Ingat-yaman","Treasury")
		var who=coast.cast.NAMES[n] if n!=9 else t("Ang Tagalunod","The Drowner")
		g.text(notes,who+"   ·   "+place,22,g.GOLD)
		g.text(notes,book.p(coast.cast.LORE[n]),18,g.PAPER)
		clue=coast.title(n)+"\n“"+book.p(coast.cast.LINES[n])+"”"
		v.btn(card,t("Pakinggan","Listen"),g.mission.voice.speak.bind("laot197_"+str(n)))
	v.note(card,clue)
	var nav=v.row(card)
	v.col(nav,t("Nauna","Previous"),guide.bind(i-1,from_coast))
	v.col(nav,t("Kasunod","Next"),guide.bind(i+1,from_coast),true)
	v.btn(card,t("Mga lumang tala","Town records"),g.life.open.bind("ghosts"))
	v.btn(card,t("Bumalik","Back"),book.tide.desk if from_coast else belt)

func requests(page=0):
	var people=g.life.neighbors
	var active=[]
	for person in people.NAMES:
		if people.bonded(person):active.append(person)
	var card=v.panel(t("Mga habilin","Friends' requests"),900)
	if active.is_empty():v.note(card,t("Tumulong sa kapitbahay at magkasamang magbantay.","Help a neighbor and keep watch together."))
	for i in range(page*5,mini(active.size(),page*5+5)):
		var person=active[i]
		var step=d.bonds.get(person,0)
		var site=g.district.label(people.LIST[person][1])
		var instruction=[t("Kausapin","Ask"),site,t("Magbalik ng balita","Report back"),t("Natapos","Complete")][step]
		v.btn(card,person+"     ·     "+instruction,request.bind(person),step==1,step==3)
	if active.size()>5:
		var nav=v.row(card)
		v.col(nav,t("Nauna","Previous"),requests.bind(page-1),false,page==0)
		v.col(nav,t("Kasunod","Next"),requests.bind(page+1),false,page*5+5>=active.size())
	v.btn(card,t("Balik","Back"),belt)

func request(person):
	var n=g.life.neighbors
	if not n.bonded(person):return
	var step=d.bonds.get(person,0)
	var card=v.panel(person+"   ·   "+t("Ikalawang pagbabantay","Second watch"),834)
	var site=n.LIST[person][1]
	var here=g.world.kind==site
	g.text(card,g.life.pair(n.MEMORIES[person],2),19)
	v.note(card,n.whereabouts(person))
	var action=book.p(["Kunan ng larawan|Take a photograph","Irekord ang mga tunog|Record the sounds","Magbantay hanggang lumipas ang isang oras|Stand watch for an hour"][n.NAMES.find(person)%3])
	if step<2:
		v.note(card,g.district.label(site)+"   ·   "+action)
		if step==1 and here and n.NAMES.find(person)%3!=2:
			v.note(card,t("Kailangan ng isang karga at maayos na gamit.","Requires one charge and a working tool."),16)
	if step==0:v.btn(card,t("Tanggapin","Accept"),progress.bind(person,0),true,not n.present(person))
	elif step==1:v.btn(card,action,progress.bind(person,1),true,not here)
	elif step==2:v.btn(card,t("Ikuwento ang nakita","Share the findings"),progress.bind(person,2),true,not n.present(person))
	else:v.note(card,t("Natapos ang pagbabantay","Watch complete")+"    +35 XP    +3 "+t("tiwala","trust"))
	v.btn(card,t("Mga habilin","Requests"),requests)
	v.btn(card,t("Isara","Close"),g.close_modal)

func progress(person,expected):
	var n=g.life.neighbors
	if not n.bonded(person) or d.bonds.get(person,0)!=expected or expected not in [0,1,2]:return
	if expected==1:
		if g.world.kind!=n.LIST[person][1]:return
		var mode=n.NAMES.find(person)%3
		if mode==2:g.life.hours(1)
		else:
			if g.life.state.battery<1:
				g.life.toast(t("Walang karga.","Battery empty."))
				return
			if not g.expansion.iv.use_tool(1-mode):return
			g.life.state.battery-=1
			g.gesture.perform("camera" if mode==0 else "radio")
			g.mission.sounds.play("paper" if mode==0 else "static145",-7)
	elif not n.present(person):return
	d.bonds[person]=expected+1
	if expected==2:
		g.life.earn(35,3,person)
		g.life.fright(-10)
	g.life.save()
	request(person)
