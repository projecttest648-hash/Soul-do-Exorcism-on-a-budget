extends Node2D
## Exterior details use the same feet and sorting layers as the original art.
const FIELD=preload("res://scripts/bakuran.gdshader")
const GRADE=preload("res://scripts/halaman.gdshader")
const LEAVES=["193a35","315933","568237","83a63f","bfcf65"]
const BLOOMS=["f4b9ad","ffdf8e","f6edd3","ff9c76"]
const TILES=["a8553e","426c70","496886","8b5144","527468","85513e"]
var mode=""
var pick=0
var cell=0
var seed_px=0
var size_px=0
var rng=RandomNumberGenerator.new()

static func detail(w,what,at,z,seed_value):
	var node=new()
	node.mode=what
	node.position=at.round()
	node.z_index=z
	node.seed_px=seed_value
	w.add_child(node)
	return node

static func field(w,poly,tile,depth):
	var id=4 if tile==3 and depth in [-27,-26] else tile
	if not w.yard_materials.has(id):
		var mat=ShaderMaterial.new()
		mat.shader=FIELD
		mat.set_shader_parameter("material_id",id)
		var r=w.kind.hash()
		mat.set_shader_parameter("origin",Vector2(r%791,(r>>6)%563))
		w.yard_materials[id]=mat
	poly.material=w.yard_materials[id]

static func grade(w,sprite,file,id,feet,dimensions):
	var index=absi(int(feet.x*71+feet.y*37)+id*41+w.kind.hash())
	var plants=file==w.FLORA
	var key=(10 if plants else 20)+index%5
	if not w.yard_materials.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=GRADE
		mat.set_shader_parameter("foliage",plants)
		mat.set_shader_parameter("variant",(index%5)*.5-1.)
		w.yard_materials[key]=mat
	sprite.material=w.yard_materials[key]
	if plants:
		if id>=4 and id<=7:
			# Trim stray pixels from the neighboring row without moving the roots.
			var tex=sprite.texture
			tex.region=Rect2(tex.region.position+Vector2(0,16),tex.region.size-Vector2(0,16))
			sprite.offset.y+=8.
		if id in [0,2,3,4]:sprite.flip_h=index%2==1
		return
	var home=file==w.HOMES
	var trim=detail(w,"home" if home else "block",feet,int(feet.y),index)
	trim.cell=id
	trim.pick=index%6
	trim.scale=dimensions/116.
	if w.kind in w.D.ROUTE and (home or id<=5):
		var glass=[[-17,-31],[-10,-77],[21,-26],[-21,-63],[15,-27],[-15,-59],[-17,-29],[-18,-30]] if home else [[-10,-28],[1,-57],[-9,-28],[-1,-31],[-19,-25],[-19,-59]]
		var pt=feet+Vector2(glass[id][0],glass[id][1])*trim.scale
		if pt.y>18 and (not home or index%4!=1):
			w.window_lights.append(Vector4(pt.x,pt.y,22*trim.scale.y,.91))
	# Each facade has a different amount of empty space on its sheet.
	var wide=[90,43,94,84,99,78,89,89] if home else [90,94,92,94,96,102,90,90]
	var cast=detail(w,"foundation",feet,-8,index)
	w.sundials.append(cast)
	cast.size_px=roundi(wide[id]*dimensions.x/116.)
	cast.pick=roundi(dimensions.y*.12)
	if dimensions.x>=94. and home and id in [2,3,7]:
		var side=int(cast.size_px*.5)-4
		detail(w,"pots",feet+Vector2(-side if index%2 else side,1),int(feet.y)+1,index).scale=Vector2(.82,.82)

static func shade(w,p,palm):
	var n=int(p.x*47+p.y*59)
	var shadow=detail(w,"frond" if palm else "shade",p,-8,n)
	w.sundials.append(shadow)
	shadow.scale.x=.92+(n%5)*.06
	detail(w,"roots",p,int(p.y),n)
static func bushes(w,x,y,width,index,layer):
	var node=detail(w,"shrub",Vector2(x,y),layer,index)
	node.size_px=width

static func border(w):
	var seed_value=w.kind.hash()
	# Small groups at lot boundaries. Leave doors, shorelines and exits clear.
	var empty=[]
	match w.kind:
		"bridge","harbor":empty=[Vector2(215,463)]
		"hub":empty=[Vector2(180,232)]
		"apartment_map":empty=[Vector2(309,379)]
		"salina":empty=[Vector2(0,688)]
		"bayan","campus","hills","rosario","central","avenida","estates","works","plaza","palengke","court","silong":pass
		_:return
	var random=RandomNumberGenerator.new()
	random.seed=seed_value
	for i in 18:
		var x=7+i*40+random.randi_range(-6,6)
		if not empty.is_empty() and x>=empty[0].x and x<=empty[0].y:continue
		var h=random.randi_range(70,119)
		var feet=Vector2(x,random.randi_range(27,48))
		var top=w.object(w.FLORA,0 if i%4 else 3,feet,Vector2(h*1.08,h))
		top.z_index=1
		top.modulate=Color(.70,.82,.81)
		var low=w.object(w.FLORA,[4,6,7][i%3],feet+Vector2(7,2),Vector2(62,52))
		low.modulate=Color(.76,.85,.88)
		low.z_index=2
	# Foreground foliage frames the lower edge without hiding the player.
	var edge=[]
	match w.kind:
		"bridge","harbor":edge=[[8,382,91],[152,386,73],[528,387,86],[638,385,70]]
		"hub","apartment_map","court":edge=[[12,389,91],[197,389,70],[492,390,61],[665,386,78]]
		_:edge=[[20,388,100],[135,392,69],[539,389,85],[643,387,85]]
	for entry in edge:
		bushes(w,entry[0],entry[1],entry[2],seed_value+entry[0],392)
	if w.kind=="apartment_map":
		for row in [[141,159,47],[301,154,30],[569,155,41],[131,312,30],[291,317,22]]:
			bushes(w,row[0],row[1],row[2],seed_value+row[0],row[1])
	if w.kind=="hub":
		for row in [[112,154,26],[286,153,28],[400,147,26],[279,287,24]]:
			bushes(w,row[0],row[1],row[2],seed_value+row[0],row[1])
	if w.kind in ["hub","apartment_map","court"]:return
	for side in [0,1]:
		var x=138 if side==0 else 550
		if w.kind not in ["estates","silong","salina","hills","palengke","bridge","harbor","bayan"]:
			var fence=detail(w,"fence",Vector2(x,376),374,seed_value+x)
			fence.size_px=79
			bushes(w,x-28 if side else x+28,381,51,seed_value+x,382)

func b(x,y,width,height,c):
	draw_rect(Rect2(roundf(x),roundf(y),width,height),Color(c) if c is String else c)
func stamp(x,y,width,height,c):
	var a=width*.5
	var d=height*.5
	for j in range(-floori(d),ceili(d)):
		var radius=maxi(1,roundi(a*sqrt(maxf(0.,1.-pow((j+.5)/d,2.)))))
		b(x-radius,y+j,radius*2,1,c)
func spray(x,y,r,flowers=false):
	# Overlapping jagged clumps, shaded from lower right.
	stamp(x,y,r*2,r*1.45,LEAVES[0])
	for n in 12:
		var a=rng.randf()*TAU
		var px=x+cos(a)*r*.87
		var py=y+sin(a)*r*.57
		b(px-2,py-2,4,4,LEAVES[1 if py<y else 0])
	for i in 4:
		var offset=r*.4-i*r*.27
		for j in range(r+2):
			var u=rng.randi_range(-r+2,r-2)
			var v=offset+rng.randi_range(-1,1)+absf(u)*.21
			b(x+u-2,y+v-2,3,2,LEAVES[i])
			b(x+u-1,y+v-2,2,1,LEAVES[i+1])
			if i==3 and flowers and j%4==0:
				b(x+u-1,y+v-3,3,3,"a84551")
				b(x+u,y+v-4,2,2,BLOOMS[seed_px%4])
				b(x+u-1,y+v-3,1,1,"ffe8a4")
func shade_patch():
	for j in 3:
		var ink=Color("102c33")
		ink.a=.068+.033*j
		stamp(15-j*3,-6,61-11*j,20-j*4,ink)
	for j in 22:
		stamp(rng.randi_range(3,40),rng.randi_range(-14,1),rng.randi_range(4,14),rng.randi_range(2,5),"11273517")
func draw_bushes():
	var u=-size_px*.5
	while u<size_px*.5:
		var rad=rng.randi_range(7,12)
		stamp(u+2,-4,rad*2.5,7,"14283455")
		spray(u,-rad+2,rad,rng.randf()<.25)
		u+=rad*1.35
func box_planter(x,y,wide):
	b(x-1,y-4,wide+2,6,"332931")
	b(x,y-3,wide,4,"96513b")
	b(x+1,y,wide-2,1,"593839")
	b(x+1,y+2,wide,1,"34252664")
	b(x,y-3,wide,1,"df9760")
	for i in range(3,wide,6):spray(x+i,y-6,4,true)
func climber(x,y,h):
	var u=x
	for i in h:
		u=clampi(u+rng.randi_range(-1,1),x-3,x+3)
		b(u,y+i,2,2,"36492a")
		if i%2==0:
			var dx=2 if i%4 else -2
			b(u+dx,y+i,3,3,LEAVES[1])
			b(u+dx,y+i,2,2,LEAVES[rng.randi_range(2,4)])
			if i%8==0:b(u+dx,y+i-1,2,2,"eb9991")
func roof(x,y,width,h):
	var clay=Color(TILES[pick])
	b(x-1,y+h-1,width+2,4,"442e2c90")
	for j in h:
		var inset=roundi((h-j)*.32)
		b(x+inset-1,y+j,width+2-inset*2,1,"322531")
		b(x+inset,y+j,width-inset*2,1,clay.lightened(.23*(1.-float(j)/h)))
		for n in range(3,width-2,5):
			var u=x+n+roundi(inset*(1.-2.*n/width))
			b(u,y+j,1,1,clay.darkened(.38))
			b(u-1,y+j,1,1,clay.lightened(.35))
			if n%3==0 and j%6==4:b(u+1,y+j,2,1,"693b2f6a")
		if j==h-1 or (j%5==4 and pick in [0,3,5]):b(x+inset,y+j,width-inset*2,1,"48292a65")
	b(x+4,y-2,width-8,2,"3d3131")
	b(x+5,y-2,width-10,1,clay.lightened(.4))
	b(x-1,y+h,width+2,2,"402c2d")
	b(x,y+h,width,1,clay.darkened(.25))
func shutter(x,y,tall):
	var c=Color(TILES[pick]).darkened(.26)
	b(x,y,6,tall,"30262b")
	b(x+1,y+1,4,tall-2,c)
	for i in range(2,tall-1,3):b(x+1,y+i,4,1,c.lightened(.28))
func facade():
	if mode=="home":
		match cell:
			0,2,4,6,7:
				roof(-49,[-65,0,-64,0,-68,0,-68,-67][cell],98,17)
				if cell==0 or cell==6:
					shutter(-39,-37,17)
					shutter(-1,-37,17)
					box_planter(-29,-14,18)
				if cell==7:climber(-34,-49,22)
				if cell==4:box_planter(8,-16,16)
			1:
				roof(-31,-95,62,8)
				box_planter(-17,-53,12)
				climber(17,-65,24)
			3:
				roof(-42,-88,84,12)
				climber(-35,-39,29)
			5:
				box_planter(-32,-45,18)
				b(-31,-69,66,2,"5e7d7e")
		return
	match cell:
		0:
			roof(-46,-75,93,21)
			climber(-40,-54,22)
			for u in [-29,28]:
				b(u-1,-39,3,4,"723e1f")
				b(u,-39,2,3,"ffdc7d")
		1:
			for u in [-48,39]:
				b(u,-66,8,29,"453d3a")
				b(u+1,-66,6,28,"d0bea4")
				b(u+1,-65,2,27,"f5e1b8")
			b(-46,-70,92,2,"6a8187")
			for u in [-30,21]:box_planter(u,-39,13)
		2:
			roof(-47,-74,95,20)
			for i in range(-41,39,6):
				b(i,-52,2,3,"4c3225")
		3:
			climber(42,-50,23)
			b(-42,-51,29,1,"d8ab74")
		4:
			b(-45,-70,89,2,"957456")
			box_planter(-39,-42,17)
			climber(-42,-70,24)
		5:
			roof(-52,-80,61,9)
			climber(-45,-69,23)
			box_planter(-36,-38,13)
			if pick%2==0:climber(41,-38,24)
func _draw():
	rng.seed=seed_px
	match mode:
		"block","home":facade()
		"pots":
			b(-5,-6,9,7,"6a372a")
			b(-4,-5,6,5,"b46440")
			b(-6,-7,11,2,"d58953")
			spray(-1,-10,6,true)
		"foundation":
			var w=size_px
			for j in pick:
				var a=j*.92
				b(-w*.5+a,-pick+j,w,1,"20202c42")
			b(-w*.5+4,0,w-1,2,"20202c45")
			b(-w*.5+10,2,w-9,1,"20202c34")
		"frond":
			stamp(4,0,25,6,"1d31304b")
			for i in 30:b(i,-i*.26-1,2,2,"16282938")
			for j in 8:
				var v=Vector2.from_angle(j*TAU/8.+.23)
				for i in 23:
					var p=v*i
					b(28+p.x,-8+p.y*.36,2 if i<16 else 1,3 if i<17 else 1,"152b3029")
		"shade":shade_patch()
		"roots":
			for n in 12:
				var x=rng.randi_range(-12,12)
				if absi(x)<4:continue
				var y=rng.randi_range(-2,1)
				b(x,y,3,1,LEAVES[0])
				b(x+1,y-2,1,2,LEAVES[2])
				b(x+2,y-1,1,1,LEAVES[4])
		"shrub":draw_bushes()
		"fence":
			for y in [-9,-4]:
				b(-40,y,size_px,3,"4e392e")
				b(-40,y,size_px,1,"c49559")
			for x in range(-40,41,20):
				b(x-2,-14,5,15,"45332e")
				b(x-1,-14,3,14,"946239")
				b(x-1,-14,1,13,"dfac67")
				b(x-2,-15,5,2,"cf9f6d")
				b(x-2,-6,5,1,"533e2b")
