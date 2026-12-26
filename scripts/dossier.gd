extends Control
## A read-only index across the ten existing case controllers. Never advances story flags.
const Skyline=preload("res://scripts/skyline.gd")
var g
var estate
var current
var selected
var section
func t(a,b):return g.life.t(a,b)
func number():
	if g.quest_step<g.Step.DONE:return 1
	if g.life.state.q<11:return 2
	if g.ext.x.q3<7:return 3
	if g.ext.x.q3<10:return 4
	if g.city.s.arc<18:return 5+g.city.cases.number()
	for pair in [[11,g.expansion.x.case],[21,g.expansion.x.chapter],[31,g.expansion.x.book],[41,g.vigil.data.episode],[51,estate.x.n],[61,estate.x.coast],[71,estate.x.radio],[81,estate.x.uling],[91,estate.x.finale]]:
		if pair[1]<10:return pair[0]+int(pair[1])
	return 101
func heading(n):
	if n>current:return t("Nakasara","Locked")
	var j=(n-1)%10
	if n<=4:return [t("Ang Ilaw sa Court","The Light at the Court"),t("Ang Huling Pasahero","The Last Passenger"),t("Ang Huling Bell ng Paaralan","The Last School Bell"),t("Ang Unang Hanay","Front Row")][j]
	if n<=10:return g.life.pair(g.city.cases.TITLES[n-5],0)
	if n<=20:return g.life.pair(g.expansion.Data.FILES[j],3)
	if n<=30:return g.life.pair(g.expansion.community.Data.CASES[j],1)
	if n<=40:return g.life.pair(g.expansion.iv.Data.CASES[j],1)
	if n<=50:return estate.p(g.vigil.book.Files.TITLES[j])
	if n<=60:return estate.p(estate.D.TITLES[j])
	if n<=70:return estate.p(estate.tide.FILES[j][1])
	if n<=80:return estate.p(estate.radio.TAPES[j][2])
	if n<=90:return estate.p(estate.uling.CASES[j][2])
	return estate.p(estate.finale.FILES[j][2])
func landmark(n):
	var i=(n-1)%10
	if n<5:return ["court","terminal","old","old"][i]
	if n<=10:return g.city.cases.ENTRIES[n-5][0]
	if n<=20:return g.expansion.Data.FILES[i][0]
	if n<=30:return g.expansion.community.Data.CASES[i][0]
	if n<=40:return g.expansion.iv.Data.CASES[i][0]
	if n<=50:return "silangan"
	if n<=60:return estate.D.ROOMS[i]
	if n<=70:return estate.tide.FILES[i][0]
	if n<=80:return estate.radio.TAPES[i][0]
	if n<=90:return estate.uling.CASES[i][0]
	return estate.finale.FILES[i][0]

func location(n):
	if n>current:return ""
	if n==1:return t("Basketbolan ng San Isidro","San Isidro court")
	if n>=41 and n<=50:return g.vigil.book.place(n-41)
	return g.district.label(landmark(n))

func reward(n):
	var i=(n-1)%10
	if n<=4:return ["₱500  /  50 XP","₱900  /  100 XP","₱1,200  /  75 XP","₱950  /  35 XP"][i]
	if n<=10:return "₱650  /  50 XP"
	if n<=20:return "₱750  /  75 XP"
	if n<=30:return "₱850  /  90 XP"
	if n<=40:return "₱%d  /  %d XP"%[g.expansion.iv.reward_cash(i),g.expansion.iv.reward_xp(i)]
	if n<=50:return "₱%d  /  %d XP"%[650+i*105,175+i*10]
	var k=int((n-51)/10.)
	return "₱%d  /  %d XP"%[[700,850,900,1000,1100][k]+i*(75 if k==1 else 100),[240,260,300,350,400][k]+i*(10 if k==1 else 15)]
func label(s,x,y,w,h,px,col):
	return g.kit.caption(self,s,Rect2(x,y,w,h),px,col)
func button(s,x,y,w,h,fn,on=false):
	return g.kit.button(self,s,Rect2(x,y,w,h),fn,on,15)
func open(game):
	g=game
	estate=g.vigil.estate
	current=number()
	g.quest_drawer.hide()
	g.kit.layout("dossier",t("Talaan ng kaso","Case journal"))
	g.kit.root.add_child(self)
	size=Vector2(1144,612)
	g.vigil.fade(self)
	render(mini(100,current))
func pin():
	g.district.tracked=""
	g.city.s.active=""
	g.vigil.pin("")
	g.update_world()
	g.life.toast(t("Sinusundan ang pangunahing kaso.","Tracking the main case."))
func personal():
	var r=g.life.ROLES[g.player_role]
	g.info(g.life.pair(r,6),g.life.pair(r,8)+"\n\n%d / 2     ·     ₱600    /    50 XP"%g.life.state.personal,g.close_modal)
func secret():
	g.info("Season 2",t("May bagong mensahe pagkatapos ng credits.","A new message follows the credits."),g.close_modal)
func evidence():
	var n=selected
	var i=(n-1)%10
	if n==1:g.close_modal();g.mission.notebook()
	elif n==2:g.life.open("case")
	elif n==current:
		if n>=51:estate.desk()
		elif n>=41:g.vigil.journal(3)
		else:g.life.open("case")
	elif n<5:g.vigil.journal()
	elif n<=10:g.city.cases.journal((n-5)*3+1)
	elif n<=20:g.expansion.evidence(i)
	elif n<=30:g.expansion.community.journal(i)
	elif n<=40:g.expansion.iv.journal(i)
	elif n<=50:g.vigil.journal(3)
	elif n<=60:estate.recall(i)
	elif n<=70:estate.tide.replay(i)
	elif n<=80:estate.radio.archive(i)
	elif n<=90:estate.uling.archive(i)
	else:estate.finale.archive(i)
func render(n):
	selected=n
	section=int((n-1)/10.)
	for c in get_children():
		remove_child(c)
		c.queue_free()
	button(t("Pangunahin","Main"),279,0,131,41,render.bind(mini(current,100)),true)
	button(t("Pabor","Favors"),420,0,113,41,g.city.favors)
	button(t("Personal","Personal"),543,0,119,41,personal)
	button("Season 2",672,0,135,41,secret).disabled=current<=100
	var first=section*10+1
	button("−",6,73,46,38,render.bind(maxi(1,first-10))).disabled=section==0
	button("+",358,73,46,38,render.bind(first+10)).disabled=section==9
	label("%03d – %03d      /      100"%[first,first+9],107,74,243,38,17,g.GOLD)
	for j in 10:
		var id=first+j
		var b=button("%03d    "%id+heading(id),6,121+49*j,398,43,render.bind(id))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.disabled=id>current
		b.add_theme_constant_override("h_separation",11)
		g.Silay.glyph(b,"star" if id<current else ("quest" if id==current else "case"))
		if id==n:
			b.add_theme_stylebox_override("normal",g.style(Color("173d4c"),g.MINT,5))
			b.grab_focus()
	var banner=Control.new()
	g.place(banner,Rect2(432,76,705,145))
	banner.clip_contents=true
	add_child(banner)
	var art=Skyline.new()
	art.chapter=section if n<=current else 0
	art.case_no=n if n<=current else 0
	art.site=landmark(n) if n<=current else ""
	art.scale=Vector2(1.82,1.82)
	banner.add_child(art)
	if n==1 and n<current:
		var elena=preload("res://scripts/elena.gd").new()
		elena.fit_height(120.)
		elena.position=Vector2(620,135)
		banner.add_child(elena)
	if n<current and n in range(51,71):
		var face=Sprite2D.new()
		face.texture=estate.tide.cast.frame((n-1)%10,0.) if n>60 else estate.cast.frame("Maniningil" if n>=59 else ("Luz" if n>=54 else "Isabel"),0.)
		face.scale=Vector2.ONE*1.8
		face.position=Vector2(617,84)
		banner.add_child(face)
	var active=n==current
	var locked=n>current
	var state=t("Sarado","Locked") if locked else (t("Kasalukuyan","In progress") if active else t("Tapos na","Completed"))
	label("%03d   /   "%n+state.to_upper(),451,90,430,28,15,g.MINT)
	label(heading(n),451,119,434,92,25,g.PAPER)
	label(t("Natapos","Completed")+"   %d / 100"%(current-1),433,227,350,38,16,g.MINT)
	if not locked:
		var place=label(location(n),737,227,397,38,16,g.PAPER)
		place.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		place.autowrap_mode=TextServer.AUTOWRAP_OFF
		place.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	g.menu_rule(self,Rect2(432,267,702,5),Color("243950"))
	g.menu_rule(self,Rect2(432,267,7.02*(current-1),5),g.MINT)
	if locked:
		label(t("Tapusin ang kaso %03d para magpatuloy.","Complete case %03d to continue.")%current,433,307,689,77,20,g.PAPER)
		return
	label(t("LAYUNIN","OBJECTIVE") if active else t("TALA","RECORD"),433,296,250,28,14,g.GOLD)
	label(g.objective_label.text if active else t("Naisara na ang kasong ito.","This case is closed."),433,329,695,114,18,g.PAPER)
	var tool=t("Kuwaderno","Notebook") if n<11 else t("Kamera at rekorder","Camera and recorder")
	if n in [59,60,70]:tool=t("Tanglaw at asin","Light and salt")
	var mode=[t("Banayad","Story"),t("Karaniwan","Normal"),t("Bangungot","Nightmare")][g.ext.x.hard]
	for j in 3:
		var x=433+j*235
		label([t("KAGAMITAN","EQUIPMENT"),t("HIRAP","DIFFICULTY"),t("BATAYANG GANTIMPALA","BASE REWARD")][j],x,447,234,30,14,g.MINT)
		label([tool,mode,reward(n)][j],x,483,228,56,17,g.PAPER)
	button(t("Katibayan","Evidence"),433,556,202,49,evidence)
	button(t("Aklat ng multo","Spirit Guide"),645,556,212,49,g.life.open.bind("ghosts"))
	button(t("Sundan ang kaso","Pin main route"),867,556,269,49,pin,true).disabled=not active
