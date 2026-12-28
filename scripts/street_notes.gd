extends Node2D
## One layer per active stop. All coordinates use the world's 688 by 384 pixel grid.
const D=preload("res://scripts/district_data.gd")
const Walk=preload("res://scripts/human_walk.gd")
const STOPS={
	"precinct":[466,241,"Panayam","Interview"],
	"municipio":[150,248,"Kumuha ng numero","Queue ticket"],
	"201":[208,201,"Hiraman ng aklat","Library desk"],
	"205":[208,201,"Basahin ang tala","Read the log"],
	"301":[204,206,"Sampol ng tubig","Water samples"],
	"104":[202,222,"Talaan ng klase","Class log"],
	"wing_cinema":[205,218,"Paandarin ang proyektor","Play the reel"],
	"net":[493,226,"Gamitin ang PC","Use computer"],
	"church":[181,151,"Magsindi ng kandila","Light a candle"],
	"terminal":[485,162,"Talaan ng biyahe","Dispatch board"],
	"apartment":[459,163,"Kusina at CR","Kitchen and washroom"]}
const MANOR=["eresa_hall","eresa_suite","eresa_nursery","eresa_library","eresa_chapel"]
const INK="162331"
const GOLD="ffd182"
const SEA="76d9c1"
var c
var w
var g
var site
var t=0.
var chair
var away=0.
var omen=0.
var candle=false
var projector=false
var chosen=-1
var queue_number=0
var called=false
var report=0
var played=false

func prepare(owner):
	c=owner
	g=c.g
	w=g.world
	site=w.kind
	name="LocalDetails"
	z_index=105
	if site=="precinct":
		chair=Walk.new(Walk.Look.DADO,50.)
		w.add_child(chair)
		chair.position=Vector2(475,209)
		chair.z_index=208
		chair.face(Vector2.DOWN)
	if site in ["net","terminal","wing_cinema","church","municipio","301","201","205","104","apartment","precinct"]:
		z_index={"wing_cinema":206,"church":138,"precinct":216,"301":210,"terminal":149,"net":290,"201":198,"205":198,"104":202,"apartment":139}.get(site,207)
	if site=="church":candle=c.x.candle_day==g.life.state.day
	if site in MANOR:z_index=94

func near(p):
	if site not in STOPS or g.nearby!="":return false
	var stop=STOPS[site]
	if p.distance_to(Vector2(stop[0],stop[1]))>34:return false
	return c.prompt("inspect_stop",c.h.pair(stop,2))

func read():
	if site not in STOPS:return
	g.gesture.perform("clue")
	var title=c.h.pair(STOPS[site],2)
	match site:
		"precinct":
			var v=c.h.card(title)
			c.h.note(v,c.t("Saksi sa terminal   ·   21:17","Terminal witness   ·   21:17"))
			c.h.btn(v,c.t("Sino ang huling bumaba?","Who got off last?"),witness.bind(0),true)
			c.h.btn(v,c.t("Ano ang nakita sa bintana?","What did you see in the window?"),witness.bind(1))
			c.h.btn(v,c.t("Tingnan ang ebidensiya","Review evidence"),c.records)
			close(v)
		"municipio":
			var v=c.h.card(title)
			var n=0
			for key in D.DEPARTMENTS:
				n+=1
				c.h.btn(v,"%02d    ·    "%n+g.district.label(key),ticket.bind(n,key),chosen==n)
			close(v)
		"201","205":
			var v=c.h.card(title)
			c.h.note(v,c.t("Binalik sa aklatan ang mga kuwaderno mula sa evacuation center.","Notebooks from the evacuation center have been returned to the library."))
			c.h.btn(v,c.t("Basahin ang huling pahina","Read the last page"),excerpt)
			c.h.btn(v,c.t("Isauli ang kuwaderno","Return notebook") if c.x.loan else c.t("Hiramin ang kuwaderno","Borrow notebook"),lend,true)
			close(v)
		"301":samples()
		"104":g.info(title,c.t("Unang klase, 7:30. Sa araw ng paglikas, tatlong pangalan ang binura sa talaan. Nasa aklatan ang orihinal.","Class started at 7:30. On evacuation day, three names were crossed out. The original is in the library."),g.close_modal)
		"net":c.games()
		"wing_cinema":screening()
		"terminal":
			var v=c.h.card(title)
			var left=15-int(g.game_minutes)%15
			c.h.note(v,c.t("Tala ng dispatcher   ·   Kada labinlimang minuto","Dispatcher’s timetable   ·   Every fifteen minutes"))
			c.h.note(v,c.t("Susunod na tawag sa pila   ·   %d minuto","Next queue call   ·   %d minutes")%left)
			c.h.note(v,c.t("Bumili ng tiket sa kaliwa. Sa tapat ng jeep ang sakayan.","Buy your ticket on the left. Board in front of the jeep."))
			close(v)
		"church":
			if c.x.candle_day!=g.life.state.day:
				c.x.candle_day=int(g.life.state.day)
				candle=true
				g.life.fright(-5)
				g.life.save()
				g.mission.sounds.play("paper",-8)
			g.info(title,c.t("Isa para sa mga nakauwi. Isa para sa mga hinihintay pa.","One for those who made it home. One for those we’re still waiting for."),g.close_modal)
		"apartment":
			var v=c.h.card(title)
			if g.ext.at_home():c.h.btn(v,c.t("Magluto","Cook"),g.vigil.estate.town.cookbook,true)
			c.h.btn(v,c.t("Maligo at magpalit","Shower and change"),wash)
			c.h.btn(v,c.t("Umupo sa bangko","Sit on the stool"),rest)
			if c.x.loan:c.h.btn(v,c.t("Basahin ang kuwaderno","Read notebook"),excerpt)
			close(v)

func rest():
	g.close_modal()
	if g.world.kind!="apartment":return
	g.gesture.perform("sit")
	g.life.tiredness(4.)
	g.life.toast(c.t("Nagpahinga ka sandali.","You took a short break."))

func wash():
	c.x.wetness=0
	g.gesture.wet=0.
	g.gesture.perform("wear")
	g.mission.sounds.play("drop189",-10)
	g.life.save()
	g.info(c.t("Paliguan","Washroom"),c.t("Nakapagpalit ka na ng tuyong damit.","You changed into dry clothes."),g.close_modal)

func close(v):
	c.h.btn(v,c.t("Isara","Close"),g.close_modal)

func witness(i):
	report|=1<<i
	var text=c.t("Babae. Hawak niya ang pulang kahon ng barya. Naaalala ko ang tunog ng mga piso.","A woman. She carried a red fare box. I remember the coins rattling.") if i==0 else c.t("Wala nang sakay, pero sa salamin may bata pang kumakaway.","The jeep was empty, but in the window a child was still waving.")
	g.info(c.t("Saksi","Witness")+"    %d / 2"%(2 if report==3 else 1),text,read)

func ticket(n,key):
	chosen=n
	queue_number=1+int(g.game_minutes/12.)%99
	called=false
	g.mission.sounds.play("paper")
	g.info(g.district.label(key)+"    %02d–%02d"%[n,queue_number],c.t("Dalhin ang numero sa pinto %d mula sa kaliwa. Hintayin ang tawag ng kawani.","Take this number to door %d from the left. Wait for the clerk to call you.")%n,g.close_modal)

func lend():
	c.x.loan=not c.x.loan
	g.life.save()
	g.mission.sounds.play("paper")
	g.info(c.t("Aklatan","Library"),(c.t("Nasa iyo na ang kuwaderno. Puwede mo itong basahin dito o sa apartment.","You borrowed the notebook. Read it here or at the apartment.") if c.x.loan else c.t("Nasa estante na ulit ang kuwaderno.","The notebook is back on the shelf.")),g.close_modal)

func excerpt():
	g.info(c.t("Huling pahina","Last page"),c.t("Kapag humupa ang tubig, huwag ninyong burahin ang guhit sa pader. Iyon ang taas na inabot ng kamay ni Tatay nang iahon niya ako.","When the water recedes, leave the mark on the wall. That’s how high Papa reached when he lifted me to safety."),g.close_modal)

func samples():
	var v=c.h.card(c.t("Agham    /    Pagsukat","Science    /    Measuring samples"))
	c.h.note(v,c.t("Alin ang unang lumampas sa guhit na 25 mL? Basahin mula A hanggang C.","Which sample first passed the 25 mL line? Read from A to C."))
	for i in 3:
		c.h.btn(v,["A   ·   17 mL","B   ·   28 mL","C   ·   31 mL"][i],sample.bind(i))
	close(v)

func sample(i):
	g.info("301",c.t("Tama. Mula ito sa ilog noong gabing sumara ang tulay.","Correct. Taken at the river the night the bridge closed.") if i==1 else c.t("Suriin muli ang dami at pagkakasunod ng mga bote.","Check the volumes and the order of the bottles again."),g.close_modal if i==1 else samples)

func screening():
	projector=true
	var v=c.h.card(c.t("Ligaya   ·   Bago ang baha","Ligaya   ·   Before the flood"))
	var reel=preload("res://scripts/projection.gd").new()
	v.add_child(reel)
	c.h.note(v,c.t("Kopya ng operator   ·   Ilog ng San Isidro","Projectionist’s print   ·   San Isidro River"),16)
	close(v)

func advance(dt):
	t+=dt
	if chair:chair.rest(dt,report!=0)
	if site=="municipio" and chosen>0 and not called:
		var key=D.DEPARTMENTS.keys()[chosen-1]
		var feet=g.pos*Vector2(6.88,3.84)
		if feet.distance_to(D.DEPARTMENTS[key])<54:
			called=true
			g.mission.sounds.play("paper",-4)
			g.life.toast(c.t("Numero %02d–%02d, tuloy po sa ","Number %02d–%02d, please enter ")%[chosen,queue_number]+g.district.label(key))
	if site in MANOR:
		if g.facing==0:away+=dt
		else:away=0.
		if away>1.7 and not played and g.time_button.is_night and g.quest_step==g.Step.DONE and g.vigil.estate.x.get("ending",-1)!=2 and c.x.omen_day!=g.life.state.day and not g.mission.locked:
			played=true
			c.x.omen_day=int(g.life.state.day)
			omen=5.
			g.mission.sounds.play("wind",-5)
		if omen>0.:
			omen=maxf(0.,omen-dt)
			if omen==0.:queue_redraw();played=false
	if (site in STOPS or (site in MANOR and played)) and int(t*9.)!=int((t-dt)*9.):queue_redraw()

func r(x,y,width,height,tint):
	draw_rect(Rect2(roundf(x),roundf(y),width,height),Color(tint))

func sign_at(x,y,width,value):
	r(x,y,width,16,"142d3d")
	r(x+1,y+1,width-2,1,SEA)
	draw_string(ThemeDB.fallback_font,Vector2(x,y+12),value,HORIZONTAL_ALIGNMENT_CENTER,width,10,Color(GOLD))

func book(x,y):
	r(x,y,25,13,INK)
	r(x+1,y+1,11,10,"eedba9")
	r(x+13,y+1,11,10,"fbeac9")
	for i in 3:
		for k in [3,14]:r(x+k,y+3+3*i,7,1,"93715a")
	r(x+16,y+8,2,7,"ae3d48")

func _draw():
	match site:
		"precinct":
			r(308,102,57,41,INK)
			r(310,104,53,37,"735541")
			for i in 3:
				r(313+16*i,107+3*(i%2),13,21,"e5d9ae")
				r(316+16*i,110+3*(i%2),6,7,"675555")
				r(317+16*i,106+3*(i%2),4,3,"d74e46")
			draw_polyline(PackedVector2Array([Vector2(318,123),Vector2(348,131),Vector2(334,120)]),Color("de6a54"),1.)
			r(181,150,50,3,"e1a34c")
			r(205,149,6,7,INK)
		"municipio":
			sign_at(56,164,52,"%02d  %02d"%[maxi(0,chosen),queue_number])
			if chosen>0:
				var dest=D.DEPARTMENTS.values()[chosen-1]
				var light=SEA if called else GOLD
				r(dest.x-18,146,36,3,light)
				r(dest.x-10,151,20,2,light)
		"201","205","104":
			book(216,169 if site!="104" else 183)
			if site!="104":
				for j in 4:r(465+j*4,125,2,13,["e5c27d","aa5453","609c8a","6783b8"][j])
		"301":
			for i in 3:
				var x=255+i*11
				r(x,154,8,23,INK)
				r(x+1,155,6,21,"c6dcd5")
				var fill=[8,14,16][i]
				r(x+1,176-fill,6,fill,["69b2bb","518f9c","438692"][i])
				r(x,161,5,1,"82334a")
		"wing_cinema":
			for x in [188,212,471,494]:
				for i in 4:
					var angle=i*PI/2+t*(3. if projector else .42)
					r(x+6*cos(angle)-1,164+6*sin(angle)-1,3,3,"a5b0af")
			if projector:
				draw_colored_polygon(PackedVector2Array([Vector2(237,177),Vector2(394,129),Vector2(394,219),Vector2(237,183)]),Color("ffdc852a"))
		"net":
			for x in [159,253,433,526]:
				for y in [92,172,252]:
					var offset=int(x+y)
					r(x-17,y-8,35,15,"142333")
					for i in 9:
						var h=3+posmod(i*7+offset,9)
						r(x-17+i*4,y+6-h,3,h,"314e6e")
						r(x-16+i*4,y+7-h,1,2,"ffbe73")
					r(x-17+fposmod(t*12+offset,31.),y+2,4,3,SEA)
					r(x-16,y-7,10,1,"e57565")
		"church":
			for i in 5:
				var p=Vector2(163+i*9,115+i%2*7)
				var alpha=.17+.05*sin(t*5+i)
				draw_circle(p,11,Color(1.,.71,.24,alpha))
				r(p.x,p.y,2,8,"ffeabd")
				r(p.x,p.y-3+sin(7*t+i),2,4,"ffb55c")
			if candle:
				for i in 6:draw_circle(Vector2(344,106),18+6*i,Color(1.,.63,.2,.045))
			for x in [155,232,452,527]:
				for j in 4:r(x+j*6,119+j*6,5,34,["eec26b21","e56d7622","4fbbd622","ffe3a626"][j])
		"terminal":
			sign_at(466,60,81,"%02d   MIN"%(15-int(g.game_minutes)%15))
		"apartment":
			for x in [458,472]:
				for i in 4:r(x+2*sin(t*4+i),109-fposmod(t*8+i*6,22.),2,4,"f2ead184")
			r(544,118,13,12,"f5ddb0")
			r(547,119,6,2,"aa4949")
	if site in MANOR and omen>0.:
		if site=="eresa_hall":
			r(145,48,95,42,"0a1122")
			for x in [169,193,217]:
				draw_circle(Vector2(x,67),9,Color("343248"))
				for d in [-3,3]:r(x+d,66,2,2,"c3f7cf")
		else:
			var x=344+83*sin((5.-omen)*.9)
			for j in 8:draw_circle(Vector2(x,83),17+j*3,Color(.48,.85,.8,.016*omen))
			r(x-7,74,14,18,"1a222c")
			for d in [-3,3]:r(x+d,81,2,2,"d8ffcf")
