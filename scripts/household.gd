extends RefCounted
var g
var moving=-1
var preview
var origin=Vector2.ZERO
var instruction
var timer=0.0
const S=Vector2(6.88,3.84)
func s():return g.city.s
func t(a,b):return g.life.t(a,b)
func mount():
	if g.ext.at_home():arrange()
func tick(dt):
	timer+=dt
	if timer<4:return
	timer=0.0
	s().hunger=maxf(0,s().hunger-.25)
	s().thirst=maxf(0,s().thirst-.35)
	if minf(s().hunger,s().thirst)<12:g.life.tiredness(-6)
func eat(id):
	if id in ["coffee","tea","water","meal","bread","rice"]:g.expansion.play_action(id)
	if id in ["coffee","tea","water"]:s().thirst=minf(100,s().thirst+60)
	if id in ["meal","bread","rice"]:s().hunger=minf(100,s().hunger+55)
func open():
	var v=g.mission.card(t("Buhay sa barangay","Daily life"),814)
	g.expansion.links(v)
	v.add_theme_constant_override("separation",7)
	g.text(v,t("Busog %d%%    ·    Tubig %d%%    ·    ₱%d","Food %d%%    ·    Water %d%%    ·    ₱%d")%[s().hunger,s().thirst,g.coins],19,g.MINT)
	g.text(v,t("Kumain at uminom para sa buong bilis. May gupitan at patahian sa Liwasan Mall.","Eat and drink for full speed. Visit the barber and tailor at Liwasan Mall."),17)
	g.button(v,t("Tubig   ₱5","Water   ₱5"),drink).disabled=g.coins<5 or s().thirst>=100
	g.button(v,t("Bahay at upa","Homes and rent"),housing)
	g.button(v,t("Ayusin ang muwebles","Arrange furniture"),organize).disabled=not g.ext.at_home()
	g.button(v,t("Mga kasama","Companions"),friends)
	g.button(v,t("Gupitan at damit","Barber and tailoring"),shop).disabled=g.world.kind!="mall"
	g.button(v,t("Liga ng barangay","Barangay league"),g.life.match_game.league)
	g.button(v,t("Isara","Close"),g.close_modal)
func drink():
	if s().thirst>=100 or not g.ext.spend(5):return
	eat("water")
	g.mission.sounds.play("coffee")
	g.life.save()
	open()
func shop():
	if g.world.kind!="mall":return
	var v=g.mission.card(t("Gupitan at patahian","Barber and tailor"),700)
	g.text(v,t("Piliin ang kulay ng bagong uniporme sa liga. Kasama ang bagong gupit.","Choose a league uniform color. A haircut is included."),18)
	for j in 3:
		g.button(v,[t("Alab","Ember"),t("Dagat","Tide"),t("Ginto","Gold")][j]+"    ₱85",style.bind(j),s().jersey==j).disabled=g.coins<85
	g.button(v,t("Subukan ang damit","Try on clothes"),g.ext.menu.bind(2))
	g.button(v,t("Bumalik","Back"),g.close_modal)
func style(j):
	if g.world.kind!="mall" or not g.ext.spend(85):return
	s().jersey=j
	g.ext.x.shirt=j+1
	g.ext.x.hair=1+(j+1)%3
	g.avatar.texture=g.ext.dress(g.player_sheet(g.player_role))
	g.life.save()
	g.close_modal()
func housing():
	var v=g.mission.card(t("Mga tahanan","Housing")+"   ·   ₱%d"%g.coins,776)
	v.add_theme_constant_override("separation",11)
	g.text(v,t("Sa hanay ng mga bahay ang lahat ng tirahan. Ang bayad sa paglipat ay para sa kasalukuyang buwan. Puwedeng bilhin ang kasalukuyang tirahan.","All homes are in the residential district. Moving covers the current month. You can buy your current home."),17,g.MINT)
	for role in g.ROLES:
		var home=g.Story.ORIGINS[role]
		var here=home.room==g.origin().room
		var amount=0 if home.room in s().homes else (6800 if here else 1200)
		var msg=t("Pag-aari","Owned") if amount==0 else t("Bilhin","Buy") if here else t("Upahan","Rent")
		var btn=g.button(v,g.tr(home.home)+"    /    "+msg+("   ₱%d"%amount if amount else ""),move_home.bind(role),here)
		btn.disabled=g.coins<amount or (here and amount==0) or g.city.road.driving or g.city.cases.hunting
	g.button(v,t("Isara","Close"),g.close_modal)
func move_home(role):
	var place=g.Story.ORIGINS[role].room
	var here=place==g.origin().room
	var amount=0 if place in s().homes else (6800 if here else 1200)
	if g.city.road.driving or g.city.cases.hunting or not g.ext.spend(amount):return
	if here and place not in s().homes:s().homes.append(place)
	s().house=role
	g.life.state.paid=true
	g.close_modal()
	g.open_interior(place)
	g.life.save()
func friends():
	var v=g.mission.card(t("Oras para sa kaibigan","Time with friends"),763)
	v.add_theme_constant_override("separation",9)
	g.text(v,t("Sa kapihan, makipagkita sa matalik na kaibigang nasa hustong gulang. Maaari ring manatiling magkaibigan.","Meet an adult close friend at the café. You can also choose to stay friends."),17)
	for who in ["Lita","Arnel","Rina","Olan","Neri","Mang Isko","Aling Tess","Manong Ed"]:
		var done=g.life.neighbors.mark(who)==3
		var b=g.button(v,who+"   ·   "+(t("Magkape","Coffee") if done else t("Tapusin ang pakiusap","Finish their favor")),date.bind(who),s().partner==who)
		b.disabled=not done or g.world.kind!="kapehan" or s().date_day==g.life.state.day or g.coins<35
	g.button(v,t("Isara","Close"),g.close_modal)
func date(who):
	if g.world.kind!="kapehan" or g.life.neighbors.mark(who)!=3 or s().date_day==g.life.state.day:return
	var v=g.mission.card(who,670)
	g.text(v,t("Mahalaga sa akin ang oras natin. Gusto mo ba akong makasama bukas?","I love spending time with you. Want to see each other again tomorrow?"),20)
	g.button(v,t("Bilang kaibigan   ₱35","As friends   ₱35"),coffee.bind(who,false))
	g.button(v,t("Bilang magkasintahan   ₱35","As a couple   ₱35"),coffee.bind(who,true)).disabled=who in ["Mang Isko","Aling Tess","Manong Ed"] or s().partner not in ["",who]
	g.button(v,t("Sa susunod","Another time"),g.close_modal)
func coffee(who,romantic):
	if s().date_day==g.life.state.day or not g.ext.spend(35):return
	if romantic:s().partner=who
	elif s().partner==who:s().partner=""
	s().date_day=g.life.state.day
	g.life.earn(15,2,who)
	g.life.fright(-25)
	g.close_modal()
	eat("coffee")
	g.life.hours(1)
	g.life.save()
	g.life.toast(who+"   ·   "+t("Salamat sa oras mo.","Thanks for spending time with me."))
func organize():
	if not g.ext.at_home():return
	var v=g.mission.card(t("Ayos ng tahanan","Room layout"),675)
	for j in 4:
		var name=[t("Alpombra","Rug"),t("Paso","Planter"),t("Ilawan","Lamp"),t("Istante","Shelf")][j]
		g.button(v,name,move_item.bind(j)).disabled=str(j) not in g.ext.x.living
	g.button(v,t("Bilhin o ilabas","Buy or display"),g.ext.menu.bind(3))
	g.button(v,t("Bumalik","Back"),g.close_modal)
func arrange():
	if not g.ext.at_home() or not is_instance_valid(g.ext.view):return
	var index=0
	for j in 4:
		if not str(j) in g.ext.x.living:continue
		if index>=g.ext.view.decorations.size():break
		var node=g.ext.view.decorations[index]
		var point=s().layouts.get(g.world.kind+str(j),[])
		if point is Array and point.size()==2:
			node.position=Vector2(point[0],point[1])
		if g.world.home_plan and not apartment_space(j,node.position):
			# Pre-partition saves may put a shelf across a doorway. Leave stored data intact.
			node.position=g.world.home_plan.point([Vector2(497,219),Vector2(562,206),Vector2(401,168),Vector2(295,319)][j])
		if j!=0:node.z_index=int(node.position.y)
		index+=1
func move_item(j):
	if not g.ext.at_home():return
	var ids=g.ext.x.living.duplicate()
	ids.sort()
	if not str(j) in ids:return
	g.close_modal()
	moving=j
	preview=g.ext.view.decorations[ids.find(str(j))]
	origin=preview.position
	instruction=g.kit.button(g.ui,t("WASD Ilipat    E Itakda    Esc Kanselahin","WASD Move    E Place    Esc Cancel"),Rect2(343,650,690,55),key.bind(KEY_E),true)
func apartment_space(j,p:Vector2) -> bool:
	var size:Vector2=[Vector2(82,28),Vector2(30,14),Vector2(15,10),Vector2(34,21)][j]
	var base:=Rect2(p-Vector2(size.x/2,size.y),size)
	if not Rect2(102,100,484,242).encloses(base):return false
	if base.intersects(Rect2(320,278,48,68)) or base.intersects(g.world.home_plan.footprint(Rect2(147,172,52,32))):return false
	var plan=g.world.home_plan
	for x in plan.WALLS:
		if base.intersects(Rect2(x-19,plan.OPEN_TOP-2,38,plan.OPEN_BOTTOM-plan.OPEN_TOP+6)):return false
	for obstacle in g.world.solids:
		if obstacle.intersects(base):return false
	return true
func allowed(p):
	if g.world.home_plan:
		if not apartment_space(moving,p):return false
	else:
		if not Rect2(162,126,368,199).has_point(p) or p.distance_to(Vector2(344,332))<41:return false
		if moving!=0 and not g.world.free_at(p/S):return false
	for other in g.ext.view.decorations:
		if other!=preview and other.position.distance_to(p)<45:return false
	return true
func adjust(dir,dt):
	var next=preview.position+dir*dt*110
	preview.position=next.clamp(Vector2(112,120),Vector2(575,337)) if g.world.home_plan else next.clamp(Vector2(154,120),Vector2(534,328))
	preview.modulate=Color("#9dffb4") if allowed(preview.position) else Color("#fb807d")
func key(k):
	if k in [KEY_E,KEY_ENTER,KEY_ESCAPE] and moving>=0:
		if k!=KEY_ESCAPE and not allowed(preview.position):return true
		if k!=KEY_ESCAPE:s().layouts[g.world.kind+str(moving)]=[round(preview.position.x),round(preview.position.y)]
		moving=-1
		instruction.queue_free()
		g.ext.view.decorate()
		g.life.save()
	return true
func monitor_room():
	var v=g.mission.card("CCTV   /   "+g.kit.location(),742)
	var img=TextureRect.new()
	img.custom_minimum_size=Vector2(620,306)
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.modulate=Color("#aadcbd")
	v.add_child(img)
	if DisplayServer.get_name()!="headless":
		var frame=g.get_viewport().get_texture().get_image()
		if frame!=null:img.texture=ImageTexture.create_from_image(frame)
	g.text(v,g.city.cases.objective()+"    ·    "+t("Larawan","Photos")+" %d / 6"%s().snapshots.size(),17,g.MINT)
	g.button(v,t("Isara","Close"),g.close_modal)
const WORK={
	"pier":["Timbang sa daungan","Weigh the catch","May %d kaing, tig-%d kilo. Ilang kilo sa lahat?","There are %d baskets of %d kilos. What's the total weight?",155],
	"warehouse":["Bilang sa bodega","Check inventory","May %d sako. Naipadala na ang %d. Ilan ang natitira?","You had %d sacks and shipped %d. How many remain?",175],
	"plant":["Sukat sa patahian","Measure fabric","May %d metrong tela. Tig-%d metro bawat kurtina. Ilan ang magagawa?","You have %d meters of fabric and need %d per curtain. How many can you make?",195]
}
var task_index=0
var current_job=""
var correct=0
func offer(v,id):
	var row=WORK[id]
	var btn=g.button(v,g.life.pair(row,0)+"   ·   ₱%d"%row[4],start_work.bind(id))
	btn.disabled=int(s().workday)==int(g.life.state.day) and id in s().chores
func start_work(id):
	if id!=g.world.kind or id not in WORK:return
	if s().workday!=g.life.state.day:
		s().workday=g.life.state.day
		s().chores=[]
	if id in s().chores:return
	current_job=id
	task_index=0
	question()
func question():
	var row=WORK[current_job]
	var a=randi_range(3,9)
	var amount=randi_range(2,7)
	var total=a*amount
	correct=total if current_job=="pier" else (total-amount if current_job=="warehouse" else a)
	var v=g.mission.card(g.life.pair(row,0)+"   /   %d · 3"%(task_index+1),724)
	g.text(v,g.life.pair(row,2)%[a if current_job=="pier" else total,amount],20,g.MINT)
	var picks=[correct,correct-randi_range(1,2),correct+randi_range(1,3)]
	picks.shuffle()
	for n in picks:g.button(v,str(n),submit.bind(n))
	g.button(v,t("Itigil","Leave"),g.close_modal)
func submit(n):
	if current_job!=g.world.kind or current_job not in WORK or current_job in s().chores:return
	if n!=correct:
		g.info(g.life.pair(WORK[current_job],0),t("Hindi tugma sa talaan. Subukan muli.","The figures don't match the ledger. Try again."),question)
		return
	task_index+=1
	if task_index<3:question();return
	s().chores.append(current_job)
	var pay=WORK[current_job][4]
	g.close_modal()
	g.coins+=pay
	g.life.earn(14,1)
	s().jobscore+=1
	g.life.save()
	g.life.toast(t("Tapos ang trabaho","Job complete")+"   +₱%d"%pay)
