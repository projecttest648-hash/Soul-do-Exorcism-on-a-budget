extends RefCounted
## Detached mall rooms keep "mall" as the map key. Validate the actual
## storefront and the customer's position again before charging anything.
const Inventory=preload("res://scripts/inventory.gd")
const S=Vector2(6.88,3.84)
const GOODS={
	"mall_0":["fever","wrap","rehydrate"],
	"mall_1":["flowers0","flowers1","flowers2"],
	"mall_2":["bakery0","bakery1","bakery2"],
	"mall3_1":["books0","books1","books2"],
	"mall3_2":["cell"],
	"mall4_2":["coffee","tea"]
}
const FITTING=[
	["Pumili ng damit","Choose an outfit","shirt",["Denim","Mint","Ube","Olive"],[1,3,5,7]],
	["Pumili ng sapatos","Choose shoes","shoes",["Puti|White","Pula|Red","Teal","Dilaw|Yellow"],[1,2,3,4]],
	["Kulay ng bag","Pack color","bag_tint",["Cognac","Laguna","Olive","Ube"],[0,1,2,3]],
	["Subukan ang sumbrero","Try on a hat","charm",["Sumbrero|Cap","Alisin|Remove"],[4,0]]
]
const MEALS={
	"mall4_0":["Pancit bihon","Rice noodles",35,42,0],
	"mall4_1":["Inihaw na manok","Grilled chicken",48,60,0],
	"mall4_3":["Sorbetes na ube","Ube ice cream",15,10,22]
}
const HOME=["Alpombra|Rug","Halamang paso|Potted plant","Lampara|Lamp","Istante|Bookshelf"]

static func serving(g,id:String)->bool:
	return g.world.kind=="mall" and g.world.design.id==id and g.world.design.checkout_zone.has_point(g.pos*S)

static func label_for(g,entry:String)->String:
	if "|" not in entry:return entry
	return g.life.t(entry.get_slice("|",0),entry.get_slice("|",1))

static func offer(g,key:String)->Array:
	if key in Inventory.STACKABLE:
		return [g.tr(Inventory.ITEMS[key][1]),g.life.price(key),int(g.kit.inventory.extra.get(key,0))]
	var h=g.expansion
	var item=h.market.GOODS[key.left(-1)][int(key.right(1))]
	return [h.pair(item,0),h.market.cost(item),int(h.x.purchases.get(key,0))]

static func open(g,id:String):
	if not serving(g,id):return
	var h=g.expansion
	var design=g.world.design
	var floor_index:int=design.FLOORS.find(id.get_slice("_",0))
	var index:=int(id.right(1))
	var title=design.SHOPS[floor_index][index]
	if id=="mall_3":
		g.city.daily.shop()
		return
	var v=h.card(title+"    ·    Liwasan Mall    /    %dF"%(floor_index+1),"",698)
	h.note(v,"₱%d     ·     "%g.coins+h.iv.carry_label())
	if id in GOODS:
		var first:String=GOODS[id][0]
		var group=g.kit.belong(first,first not in Inventory.STACKABLE)
		h.note(v,"Bag    ·    "+g.kit.category_labels()[group])
		var room:int=h.iv.capacity()-h.iv.load_weight()
		if GOODS[id].any(func(key):return h.iv.weight(key)>room):
			h.note(v,h.t("Kulang ang puwang sa bag. Gumamit o magbenta muna ng gamit.","Not enough room. Use or sell an item to free up space."))
		for key in GOODS[id]:
			var data=offer(g,key)
			var line=data[0]+"   ₱%d    ·    "%data[1]+h.t("Nasa bag %d","In bag %d")%data[2]
			var heavy:bool=h.iv.weight(key)>room
			line+="   ·   %.1f kg"%(h.iv.weight(key)*.1)
			if heavy:line+=h.t("   Puno","   No space")
			h.btn(v,line,buy.bind(g,id,key),true,heavy or g.coins<data[1]).name="Buy_"+key
	elif id in MEALS:
		var item=MEALS[id]
		var gain=h.t("Busog +%d","Food +%d")%item[3]
		if item[4]:gain+=h.t("    ·    Tubig +%d","    ·    Water +%d")%item[4]
		h.note(v,h.pair(item,0)+"    ·    "+gain)
		var full:bool=g.city.s.hunger>=100 and (not item[4] or g.city.s.thirst>=100)
		h.btn(v,h.t("Kumain dito","Eat here")+"    ₱%d"%item[2],dine.bind(g,id),true,full or g.coins<item[2]).name="Dine"
	elif floor_index==1:
		var options=FITTING[index]
		h.note(v,h.pair(options,0)+h.t("    ·    Libreng pagsukat","    ·    Free fitting"))
		var data=h.x if index==1 else g.ext.x
		for j in options[4].size():
			var value=options[4][j]
			h.btn(v,label_for(g,options[3][j]),fit.bind(g,id,j),data[options[2]]==value).name="Fit%d"%j
	elif id=="mall3_0":
		h.note(v,h.t("Sa bahay mo puwedeng ilabas ang biniling gamit.","Place your purchases from the home menu when you get home."))
		for j in HOME.size():
			var owned:bool=str(j) in g.ext.x.gear
			var cost:=120+j*65
			h.btn(v,label_for(g,HOME[j])+("    ✓" if owned else "    ₱%d"%cost),furnish.bind(g,id,j),false,owned or g.coins<cost).name="Home%d"%j
	elif id=="mall3_3":
		h.note(v,h.t("Subukan ang piyano. Pindutin ang mga nota.","Try the piano. Press a note to play it."))
		var row=h.row(v)
		for j in 7:
			h.col(row,["Do","Re","Mi","Fa","Sol","La","Si"][j],g.mission.sounds.play.bind("eresa_piano",-4.,pow(2.,[0,2,4,5,7,9,11][j]/12.))).name="Note%d"%j
	h.btn(v,h.t("Isara","Close"),g.close_modal)

static func buy(g,id:String,key:String):
	if not serving(g,id) or key not in GOODS[id]:return
	var cost:int=offer(g,key)[1]
	if g.coins<cost or not g.expansion.iv.can_carry(key):return
	if key in Inventory.STACKABLE:
		if not g.kit.inventory.add_pickup(key):return
	else:
		var bag=g.expansion.x.purchases
		bag[key]=int(bag.get(key,0))+1
	g.coins-=cost
	g.kit.unread=true
	g.kit.category=g.kit.belong(key,key not in Inventory.STACKABLE)
	g.kit.bag_page=0
	g.kit.chosen=key
	g.counter_life.purchase()
	g.world.design.cast.sale()
	g.life.save()
	open(g,id)

static func dine(g,id:String):
	if not serving(g,id):return
	var item=MEALS[id]
	var s=g.city.s
	if s.hunger>=100 and (not item[4] or s.thirst>=100):return
	if not g.ext.spend(item[2]):return
	s.hunger=minf(100,s.hunger+item[3])
	s.thirst=minf(100,s.thirst+item[4])
	g.close_modal()
	g.gesture.perform("eat")
	g.life.save()

static func fit(g,id:String,j:int):
	if not serving(g,id):return
	var options=FITTING[int(id.right(1))]
	var data=g.expansion.x if options[2]=="shoes" else g.ext.x
	data[options[2]]=options[4][j]
	g.avatar.texture=g.ext.dress(g.player_sheet(g.player_role))
	g.life.save()
	open(g,id)

static func furnish(g,id:String,j:int):
	if not serving(g,id) or str(j) in g.ext.x.gear or not g.ext.spend(120+j*65):return
	g.ext.x.gear.append(str(j))
	g.life.save()
	open(g,id)
