extends Control
## Preview uses the actual 64 px gameplay frames, including custom garments.
var g
var portrait
var input
var role_keys=[]
var fields={}
var legend
var biography
var talent
var perk
var duty=false
var walking=false
var direction=0
var elapsed=0.0
var swap
var walk
var styles
var pack
var tones=[]
func t(a,b):return g.life.t(a,b)
func label(value,x,y,w,h,px,col):
	return g.kit.caption(self,value,Rect2(x,y,w,h),px,col)
func button(value,x,y,w,h,fn,on=false):
	return g.kit.button(self,value,Rect2(x,y,w,h),fn,on,16)
func build(game):
	g=game
	name="Fitting"
	size=Vector2(1376,768)
	g.ui.add_child(self)
	var dim=ColorRect.new()
	dim.color=Color("081222ef")
	dim.size=size
	add_child(dim)
	g.menu_rule(self,Rect2(54,95,1268,1),Color("344962"))
	label(t("Piliin ang iyong tauhan","Choose your character"),57,27,750,52,33,g.PAPER)
	label("LV  %02d     •     %d XP     /     ₱%d"%[g.life.level(),g.life.state.xp,g.coins],847,34,310,42,17,g.MINT)
	button(t("Bumalik","Back"),1170,31,148,45,g.show_menu)
	var card=Panel.new()
	card.add_theme_stylebox_override("panel",g.Silay.slate(0))
	g.place(card,Rect2(54,120,370,588))
	add_child(card)
	legend=label("",64,141,350,44,28,g.GOLD)
	legend.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	portrait=TextureRect.new()
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	g.place(portrait,Rect2(79,186,320,320))
	add_child(portrait)
	pack=ColorRect.new()
	pack.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pack.visible=false
	add_child(pack)
	pack.draw.connect(draw_pack)
	biography=label("",78,500,322,78,16,g.PAPER)
	biography.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(t("Ikot","Turn"),76,592,102,42,turn)
	walk=button("",186,592,216,42,toggle_walk)
	swap=button("",76,644,326,42,toggle_outfit)
	label(t("PANGALAN","NAME"),467,118,390,28,14,g.MINT)
	input=LineEdit.new()
	input.max_length=16
	input.text=g.player_name
	input.add_theme_stylebox_override("normal",g.style(Color("081120"),Color("415572"),10))
	input.add_theme_stylebox_override("focus",g.style(Color.TRANSPARENT,g.MINT,10))
	g.place(input,Rect2(467,151,398,48))
	add_child(input)
	g.ext.difficulty(g.ui)
	g.place(g.ui.get_node("Difficulty"),Rect2(888,151,428,48))
	label(t("ANTAS NG HIRAP","DIFFICULTY"),888,118,410,28,14,g.MINT)
	label(t("HANAPBUHAY","ROLE"),467,221,540,26,14,g.MINT)
	for i in 5:
		role_keys.append(button(g.ROLES[i],467+i*172,253,161,48,select.bind(i)))
	talent=label("",467,314,842,30,20,g.GOLD)
	perk=label("",467,348,842,42,17,g.PAPER)
	g.menu_rule(self,Rect2(467,401,848,1),Color("344962"))
	styles={
		"gender":[t("Kasarian","Gender"),[t("Di tinukoy","Unspecified"),t("Lalaki","Male"),t("Babae","Female"),"Nonbinary"]],
		"hair":[t("Buhok","Hair"),[t("Orihinal","Original"),t("Nakatali","Ponytail"),"Spikes",t("Ipit","Clip"),"Bun",t("Kulot","Curls"),"Bangs",t("Tirintas","Braid")]],
		"shirt":[t("Damit","Shirt"),[t("Orihinal","Original"),"Denim","Jersey","Mint","Gold","Ube","Rosal","Olive","Laguna"]],
		"shoes":[t("Sapatos","Shoes"),[t("Orihinal","Original"),"White","Red","Teal","Gold"]],
		"charm":[t("Aksesorya","Accessory"),[t("Wala","None"),t("Agimat","Amulet"),"Boots",t("Panyo","Scarf"),"Cap"]],
		"bag_tint":[t("Bag","Pack"),["Cognac","Laguna","Olive","Ube"]]}
	var i=0
	for key in styles:
		fields[key]=button("",467+432*(i%2),420+56*floori(i/2.),416,44,cycle.bind(key))
		i+=1
	label(t("KULAY NG BALAT","SKIN TONE"),467,607,164,33,14,g.MINT)
	for j in 5:
		var b=button("",639+j*54,603,44,40,skin.bind(j))
		b.tooltip_text=t("Orihinal","Original") if j==0 else str(j)
		tones.append(b)
	label(t("Lakas","Energy")+"  %d     /     "%g.life.cap()+t("Takot","Fear")+"  %d"%g.life.state.fear,467,663,411,38,17,g.PAPER)
	button("SIMULAN ANG KUWENTO",920,641,396,64,begin,true)
	select(g.ROLES.find(g.player_role))
	g.vigil.fade(self)
func draw_pack():
	if direction!=3:return
	var col=g.ext.bag_color()
	var y=341-abs([-1,0,1,0][int(elapsed/.18)%4])*5 if walking else 341
	for a in [[192,y,94,94,Color("201d2b")],[197,y+5,84,84,col],[197,y+5,84,30,col.lightened(.25)],[232,y+30,14,17,g.GOLD]]:
		pack.draw_rect(Rect2(a[0],a[1],a[2],a[3]),a[4])
func skin(j):
	g.ext.x.skin=j
	refresh()
func cycle(key):
	var data=g.expansion.x if key=="shoes" else g.ext.x
	data[key]=(data[key]+1)%styles[key][1].size()
	if key=="bag_tint":direction=3
	refresh()
func turn():
	direction=(direction+1)%4
	refresh()
func toggle_walk():
	walking=not walking
	refresh()
func toggle_outfit():
	duty=not duty
	refresh()
func select(i):
	if input.text.strip_edges() in ["",g.origin().name]:input.text=g.Story.ORIGINS[g.ROLES[i]].name
	g.player_role=g.ROLES[i]
	for j in 5:g.Silay.dress(role_keys[j],i==j,5)
	var role=g.player_role
	var skill=g.life.ROLES[role]
	legend.text=g.tr(role)
	biography.text=g.tr(g.origin().home)+"\n"+g.tr(g.DESCRIPTIONS[i])
	talent.text=g.life.pair(skill,0)+"    /    "+g.life.pair(skill,6)
	perk.text=g.life.pair(skill,2)
	refresh()
func refresh():
	for key in fields:
		var data=g.expansion.x if key=="shoes" else g.ext.x
		fields[key].text=styles[key][0]+"    ·    "+styles[key][1][data[key]]
	for j in 5:
		var b=tones[j]
		var s=g.style(Color(["e7ac77","ffdbad","dc9862","a96143","774431"][j]),g.MINT if j==g.ext.x.skin else Color("172534"),3)
		s.set_border_width_all(3)
		b.add_theme_stylebox_override("normal",s)
		b.text="✓" if j==g.ext.x.skin else ""
		b.add_theme_color_override("font_color",Color.WHITE if j>2 else g.Silay.INK)
	var a=AtlasTexture.new()
	a.atlas=g.ext.dress(g.player_sheet(g.player_role,duty))
	portrait.texture=a
	swap.text=t("Suot","Outfit")+"   /   "+(t("Pangmisyon","Exorcist") if duty else t("Pang-araw-araw","Everyday"))
	walk.text=t("Tumigil","Stand still") if walking else t("Maglakad","Walk")
	pack.visible=direction==3 and not g.HumanWalk.has_stride(a.atlas)
	_process(0.)
func _process(dt):
	elapsed+=dt
	var step=g.HumanWalk.player_pose(portrait.texture.atlas,direction,elapsed,walking)
	var region=Rect2(step%4*64,(step >> 2)*64,64,64)
	if portrait.texture.region!=region:
		portrait.texture.region=region
		pack.queue_redraw()
func begin():
	g.player_name=input.text.strip_edges()
	if g.player_name.is_empty():g.player_name=g.origin().name
	g.intro_index=0
	g.life.prologue(0)
