extends RefCounted
## A field test precedes each Salina photograph. The evidence board is unchanged.
const HINTS=[
	["Basa ang sahig sa huling hanay. Sundan ang patak at silipin ang ilalim ng upuan.","The last row is wet. Follow the drops and check under a seat."],
	["Huli ang orasan ng estasyon. Itapat ang mga kamay sa oras ng huling tren, ala-una.","The station clock is slow. Set the hands to the last train at 1 AM."],
	["172 ang nasa susi. Pagpalitin ang magkatabing piraso para mabasa ito mula sa salamin.","The key reads 172. Swap neighboring shards to read the digits in reverse."],
	["Buhol-buhol ang mga lubid. Bawat hila ay nagpapalit sa lubid na iyon at sa katabi nito. Luwagan ang tatlo.","Each pull switches that rope and its neighbors. Loosen all three."],
	["May ikaanim na anino sa bangka. Itutok ang lente sa 4 m at bawasan ang silaw nang isang antas.","A sixth shadow is in the boat. Focus at 4 m and lower exposure by one stop."],
	["Magkapares ang mga kumot. Itugma ang tatlong burda para makita ang pulang talaan.","Match the three pairs of embroidered blankets to reveal the red register."],
	["Hanapin ang tugtog ng perya sa kaliwang linya. Lumilinaw ang boses habang lumalakas ang signal.","Find the fairground music on the left line. A stronger signal clears the voice."],
	["Pitong ampere ang kaya ng piyus. Pumili ng tatlong ilaw na eksaktong aabot sa pito.","The fuse takes seven amps. Pick three lights that draw exactly seven."],
	["Sundan ang bakas ng gulong hanggang sa B2. Iwasan ang mga haligi.","Follow the tire marks to B2. Avoid the pillars."],
	["Ayusin ang apat na bagay ayon sa pagkakasunod ng mga kaso. Kaninong sulat ang nabubuo?","Place the four objects in case order. Whose handwriting emerges?"]
]
var ref:WeakRef
var h:
	get:return ref.get_ref()
var which=-1
var mark=0
var setting=0
var tiles=[]
var matches=[]
var message=""
func _init(host):ref=weakref(host)
func t(a,b):return h.t(a,b)
func start():
	which=h.x.case
	mark=[-1,35,0,0,2,0,0,0,0,0][which]
	setting=0
	tiles=([1,7,2] if which==2 else [0,0,0] if which==3 else [])
	matches=[]
	message=""
	panel()
func passed():
	match which:
		0:return mark==5
		1:return mark==60
		2:return tiles==[2,7,1]
		3:return tiles==[1,1,1]
		4:return mark==4 and setting==-1
		5:return matches.size()==6
		6:return mark==2 and setting==7
		7:return tiles.size()==3 and amps()==7
		8:return mark==11
		9:return tiles==[2,0,3,1]
	return false
func amps():
	var total=0
	for i in tiles:total+=[2,6,4,1][i]
	return total
func choices(v,titles,picked=[]):
	var r=h.row(v)
	for i in titles.size():h.col(r,titles[i],step.bind(i),i in picked)
func panel():
	var v=h.card(h.title(),"",844)
	h.g.modal.name="Fieldwork"
	h.note(v,h.pair(HINTS[which],0),19)
	var display=Control.new()
	display.custom_minimum_size.y=91
	display.mouse_filter=Control.MOUSE_FILTER_IGNORE
	display.draw.connect(paint.bind(display))
	v.add_child(display)
	match which:
		0:
			for j in 3:
				var r=h.row(v)
				for i in 2:
					var seat=j*2+i
					h.col(r,str(j+1)+("A" if not i else "B"),step.bind(seat),mark==seat)
		1:choices(v,["−15 min","−5 min","+5 min","+15 min"])
		2:choices(v,[t("Kaliwa at gitna","Left and center"),t("Gitna at kanan","Center and right")])
		3:
			var ropes=[]
			for i in 3:ropes.append(str(i+1)+"   ·   "+(t("Maluwag","Loose") if tiles[i] else t("Buhol","Tied")))
			choices(v,ropes)
		4:choices(v,[t("Lapit","Nearer"),t("Layo","Farther"),"− EV","+ EV"])
		5:
			for j in 2:
				var r=h.row(v)
				for i in 3:
					var k=j*3+i
					var revealed=k in tiles or k in matches
					h.col(r,["SA","NA","LI","LI","SA","NA"][k] if revealed else t("Kama ","Bed ")+str(k+1),step.bind(k),revealed,k in matches)
		6:
			choices(v,[t("Kanan","Right"),t("Gitna","Center"),t("Kaliwa","Left"),"− 1","+ 1"],[mark])
		7:choices(v,["2 A","6 A","4 A","1 A"],tiles)
		8:choices(v,[t("Pataas","Up"),t("Pakaliwa","Left"),t("Pakanan","Right"),t("Pababa","Down")])
		9:choices(v,[t("Rosaryo","Rosary"),t("Karatula","Sign"),t("Tiket","Ticket"),t("Rekording","Recording")],tiles)
	if passed():
		h.note(v,t("Malinaw na ang bakas. Kunan ito bago mawala.","The trace is clear. Capture it before it fades."))
		h.btn(v,t("Kunan ng larawan","Take photograph"),capture,true)
	elif message!="":h.g.text(v,message,17,h.g.GOLD)
	var row=h.row(v)
	h.col(row,t("Ulitin","Reset"),start)
	h.col(row,t("Balikan mamaya","Leave for now"),h.g.close_modal)
func step(i):
	if not h.at_case() or which!=h.x.case or h.x.stage!=1:return
	message=""
	match which:
		0:
			mark=i
			message=t("Tuyo rito. Nasa gawing bintana ang barya.","Dry here. The coin is by the window.") if i<4 else t("May patak patungo sa kanan.","The drops lead to the right.")
		1:mark=posmod(mark+[-15,-5,5,15][i],720)
		2:
			var old=tiles[i]
			tiles[i]=tiles[i+1]
			tiles[i+1]=old
		3:
			for j in 3:
				if absi(i-j)<2:tiles[j]=1-tiles[j]
			h.g.mission.sounds.play("charm",-6,1.4-i*.31)
		4:
			if i<2:mark=clampi(mark+(1 if i else -1),1,7)
			else:setting=clampi(setting+(1 if i==3 else -1),-2,2)
		5:
			if i in matches:return
			if tiles.size()==2:tiles.clear()
			if i in tiles:return
			tiles.append(i)
			if tiles.size()==2:
				if [4,5,3,2,0,1][i]==tiles[0]:
					matches.append_array(tiles)
					tiles.clear()
				else:message=t("Magkaiba ang burda. Pumili ulit.","Different stitches. Pick again.")
		6:
			if i<3:mark=i
			else:setting=clampi(setting+(1 if i==4 else -1),0,9)
			if passed():h.g.mission.sounds.play("incoming",-8)
		7:
			if i in tiles:tiles.erase(i)
			else:tiles.append(i)
			if amps()>7:
				tiles.clear()
				message=t("Pumutok ang piyus. Nireset ang panel.","Fuse blown. Panel reset.")
				h.g.mission.sounds.play("knock")
		8:
			var target=mark+[-4,-1,1,4][i]
			if target in [0,1,5,6,7,8,9,11] and absi(mark%4-target%4)<2:mark=target
			else:message=t("May nakaharang.","Blocked.")
		9:
			if i in tiles:tiles.resize(tiles.find(i))
			else:tiles.append(i)
			if tiles.size()==4 and not passed():message=t("Hindi nagdugtong ang sulat. Pindutin ang bagay na babalikan.","The ink doesn't line up. Tap an object to undo from there.")
	panel()
func capture():
	if which==h.x.case and passed() and h.at_case() and h.x.stage==1:await h.inspect_scene(true)
func paint(c):
	var gold=Color("#f6cb76")
	var mint=Color("#8fe2c3")
	var dim=Color("#456265")
	var middle=c.size.x*.5
	var font=ThemeDB.fallback_font
	c.draw_rect(Rect2(0,0,c.size.x,91),Color("#112a32"))
	var heading=""
	match which:
		0:
			for i in 6:
				var p=Vector2(middle-57+i%2*66,8+floorf(i/2.0)*27)
				c.draw_rect(Rect2(p,Vector2(46,20)),gold if i==mark else dim)
				c.draw_rect(Rect2(p+Vector2(3,4),Vector2(40,3)),mint)
			for i in 5:c.draw_circle(Vector2(middle-2+i*5,45+i*6),2,Color("#7ccef2"))
		1:
			c.draw_arc(Vector2(middle-102,45),36,0,TAU,40,mint,2)
			for i in 2:
				var p=Vector2(middle-102,45)
				c.draw_line(p,p+Vector2.UP.rotated(mark*TAU/[720.0,60.0][i])*(20+i*10),gold,3)
			heading="%02d:%02d"%[maxi(1,floori(mark/60.0)) if mark>=60 else 12,mark%60]
		2:heading="%d       %d       %d"%tiles
		3:
			for j in 3:
				var x=middle+(j-1)*123
				c.draw_line(Vector2(x,0),Vector2(x,64),gold,4)
				if not tiles[j]:c.draw_arc(Vector2(x,41),11,0,TAU,20,gold,5)
				c.draw_circle(Vector2(x,65),10,mint if tiles[j] else dim)
		4:
			for j in 6:
				var tint=dim if j==5 and not passed() else mint
				var p=Vector2(middle-113+j*45,22)
				c.draw_circle(p,7,tint)
				c.draw_rect(Rect2(p+Vector2(-10,8),Vector2(20,8)),tint)
			heading="%d m      %+d EV"%[mark,setting]
		5:heading="S A L I N A" if passed() else "%d   /   3"%floori(matches.size()/2.0)
		6:
			var signal_strength=9-absi(7-setting) if mark==2 else 1
			for i in 9:c.draw_rect(Rect2(middle-138+i*31,12,26,19),mint if i<signal_strength else dim)
			heading="CH   %02d"%setting
		7:heading="%d A    /    7 A"%amps()
		8:
			for i in 12:
				var p=Vector2(middle-116+i%4*60,6+floorf(i/4.0)*27)
				c.draw_rect(Rect2(p,Vector2(53,24)),gold if i==mark else (dim if i not in [2,3,4,10] else Color("#142029")))
				if i==11:c.draw_string(font,p+Vector2(16,18),"B2",HORIZONTAL_ALIGNMENT_LEFT,-1,16,mint)
		9:
			for i in tiles:heading+=["013","019","011","017"][i]+"   "
			if passed():heading=h.g.player_name
	if heading!="":c.draw_string(font,Vector2(0,70 if which in [4,6] else 56),heading,HORIZONTAL_ALIGNMENT_CENTER,c.size.x,27,gold)
