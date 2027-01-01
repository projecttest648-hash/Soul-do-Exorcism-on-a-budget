extends RefCounted
## Stall, Bayong and Supplies all read the same saved purchase counts.
const D=preload("res://scripts/district_data.gd")
# Filipino, English, price, daily quantity, energy, calm
const GOODS={
	"fish":[["Inihaw na bangus","Grilled milkfish",48,4,65,5],["Daing na pusit","Dried squid",35,5,39,8],["Tuyo","Salted fish",12,9,19,0]],
	"fruit":[["Mangga","Mango",16,7,24,6],["Saging na lakatan","Banana",9,12,16,2],["Pakwan","Watermelon",21,5,28,10]],
	"books":[["Komiks","Comic book",30,4,0,28],["Mga tula","Poems",52,2,0,48],["Kuwentong-bayan","Folk tales",75,1,0,65]],
	"bakery":[["Pandesal","Bread roll",6,18,12,0],["Ensaymada","Cheese bun",18,6,26,5],["Pan de coco","Coconut bun",15,8,23,2]],
	"rice":[["Dinorado","Dinorado rice",55,8,85,8],["Sinandomeng","Sinandomeng rice",42,10,70,4],["Malagkit","Sticky rice",31,7,49,7]],
	"flowers":[["Sampaguita","Jasmine",15,7,0,16],["Rosal","Gardenia",28,4,0,30],["Ilang-ilang","Ylang-ylang",40,3,0,47]]
}
var owner_ref:WeakRef
var h:
	get:return owner_ref.get_ref()
func _init(system):owner_ref=weakref(system)
func restock():
	if h.x.stock_day==h.g.life.state.day:return
	h.x.stock_day=h.g.life.state.day
	h.x.market.clear()
	h.x.receipts.clear()
func npc_buy(id,index):
	if id not in GOODS or h.g.world.downpour:return false
	restock()
	var who=h.g.life.neighbors.NAMES[index%24]
	if who in h.x.receipts or (who=="Bea" and h.x.fate==1):return false
	var cash=int(h.x.wallets.get(who,80+index*3))
	var need=int(h.x.needs.get(who,32+index%30))
	var food=id not in ["books","flowers"]
	var choices=[0,1,2]
	if cash<50 or need>=70:choices.sort_custom(func(a,b):return GOODS[id][a][2]<GOODS[id][b][2])
	else:
		for j in (index+h.x.stock_day)%3:choices.append(choices.pop_front())
	for i in choices:
		var item=GOODS[id][i]
		var key=id+str(i)
		var units=int(h.x.market.get(key,item[3]))
		if units<=0 or cash<item[2]:continue
		h.x.market[key]=units-1
		h.x.wallets[who]=cash-item[2]
		h.x.needs[who]=maxi(0,need-(35 if food else 0))
		h.x.receipts[who]=key
		return true
	return false
func can_trade(id):
	var g=h.g
	return not g.world.downpour and g.world.kind=="palengke" and id in GOODS and (not id in D.DAY_STALLS or not g.time_button.is_night) and g.world.exits[id].distance_to(g.pos*Vector2(6.88,3.84))<33
func cost(item):
	var l=h.g.life
	return maxi(1,roundi(item[2]*(.8 if 4 in l.state.skills else 1.)*(.9 if l.state.rep>=10 else 1.)))
func shop(id):
	if not can_trade(id):return
	restock()
	var v=h.card(h.g.district.label(id)+"    ·    "+D.VENDORS[id],"",790)
	h.note(v,"₱%d     ·     "%h.g.coins+h.t("Bagong paninda bukas","Restocks tomorrow"))
	for i in 3:
		var item=GOODS[id][i]
		var key=id+str(i)
		var stock=int(h.x.market.get(key,item[3]))
		var count=int(h.x.purchases.get(key,0))
		h.g.text(v,h.pair(item,0)+"     ·     "+h.t("Natitira %d     Nasa bag %d","In stock %d     In bag %d")%[stock,count],19)
		var r=h.row(v)
		h.col(r,h.t("Bili","Buy")+"   ₱%d"%cost(item),trade.bind(id,i,true),true,stock<=0 or h.g.coins<cost(item))
		h.col(r,h.t("Benta","Sell")+"   ₱%d"%floori(item[2]*.5),trade.bind(id,i,false),false,count<=0)
		h.col(r,action(id),use.bind(id,i,true),false,count<=0)
	h.btn(v,h.t("Isara","Close"),h.g.close_modal)
func trade(id,i,buy):
	if not can_trade(id) or i not in range(3):return
	restock()
	var item=GOODS[id][i]
	var key=id+str(i)
	var stock=int(h.x.market.get(key,item[3]))
	var count=int(h.x.purchases.get(key,0))
	if (buy and (stock<1 or h.g.coins<cost(item))) or (not buy and count<1):return
	if buy and not h.iv.can_carry(key):return
	h.g.coins+=-cost(item) if buy else floori(item[2]*.5)
	h.x.market[key]=stock+(-1 if buy else 1)
	h.x.purchases[key]=count+(1 if buy else -1)
	if buy:
		h.g.kit.unread=true
		h.g.kit.category=0
		h.g.kit.bag_page=0
		h.g.kit.chosen=key
		if is_instance_valid(h.g.counter_life):h.g.counter_life.purchase()
	elif is_instance_valid(h.g.gesture):h.g.gesture.perform("pay")
	h.g.life.save()
	shop(id)
func action(id):
	if id=="rice":return h.t("Isaing at kainin","Cook and eat")
	if id=="books":return h.t("Basahin","Read")
	if id=="flowers":return h.t("Ialay","Offer")
	return h.t("Kainin","Eat")
func carried():
	var counts={}
	for id in GOODS:
		for i in 3:
			var key=id+str(i)
			var amount=int(h.x.purchases.get(key,0))
			if amount>0:counts[key]=amount
	return counts

func entry(key):
	var id=key.left(-1)
	var item=GOODS[id][int(key.right(1))]
	var line=h.t("Palengke   ·   %d ang dala","Market   ·   %d carried")%int(h.x.purchases.get(key,0))
	if item[4]>0:
		line+="\n"+h.t("+%d lakas   ·   +%d busog","+%d energy   ·   +%d fullness")%[item[4],maxi(15,item[4])]
	if id=="fruit":line+="\n"+h.t("+24 tubig","+24 hydration")
	if item[5]>0:line+="\n"+h.t("−%d takot","−%d fear")%item[5]
	return [key if id=="fruit" else id,h.pair(item,0),line]

func bag(page=0):
	var keys=carried().keys()
	page=clampi(page,0,maxi(0,ceili(keys.size()/5.0)-1))
	var v=h.card(h.t("Bayong","Market bag"))
	if keys.is_empty():h.note(v,h.t("Dito mapupunta ang pinamili mo sa palengke.","Your purchases from the market go here."))
	for key in keys.slice(page*5,page*5+5):
		var id=key.left(-1)
		var i=int(key.right(1))
		var item=GOODS[id][i]
		h.btn(v,"%s  ×%d     ·     %s     ·     "%[h.pair(item,0),h.x.purchases[key],action(id)]+h.t("+%d lakas   −%d takot","+%d energy   −%d fear")%[item[4],item[5]],use.bind(id,i,false,page))
	var r=h.row(v)
	if page>0:h.col(r,h.t("Nakaraan","Previous"),bag.bind(page-1))
	if keys.size()>(page+1)*5:h.col(r,h.t("Susunod","Next"),bag.bind(page+1))
	h.col(r,h.t("Balik sa bag","Back to bag"),h.g.kit.show_bag)
func use(id,i,at_stall,page=0,from_supplies=false):
	var key=id+str(i)
	if h.x.purchases.get(key,0)<1:return
	var item=GOODS[id][i]
	h.x.purchases[key]-=1
	if item[4]>0:
		h.g.city.s.hunger=minf(100,h.g.city.s.hunger+maxi(15,item[4]))
		if id=="fruit":h.g.city.s.thirst=minf(100,h.g.city.s.thirst+24)
	h.g.life.tiredness(item[4])
	h.g.life.fright(-item[5])
	h.g.life.save()
	if from_supplies:h.g.kit.show_bag()
	elif at_stall:shop(id)
	else:bag(page)
