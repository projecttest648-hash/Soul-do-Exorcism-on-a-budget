extends RefCounted
## Painted once on entry at the map's native pixel scale. Each cell is a
## recessed concrete niche with its own marble tablet and lip for offerings.
const CELL=44
const TIER=26
const NAMES=["CRUZ","REYES","SANTOS","ONG","RIVERA","DIAZ","GOMEZ","GARCIA","TAN","RAMOS","UY","LOPEZ","YU","PEREZ","MATA","LUNA","SOLIS","SY","RIVAS","PAZ","LAO","FLORES","TUAZON","TOLDO","PILAR","PASCUAL","DE LEON","ORTIZ","FELIX","SILVA","SOTTO","ABAD","LIM","CASTRO","ROSA","DIZON","CHUA","TORRES","JOSE","NERI","VASCO","VEGA","SISON","SALAS","TAPIA","GO","DAVID","LARA","ABEL","FAJARDO","SIA","TOMAS","NAVA","SAMSON","LUCAS","FERRER"]
# Each digit stores one three-pixel row of a cut letter.
const TYPE={
	"A":"25755","B":"65656","C":"34443","D":"65556","E":"74647","F":"74644",
	"G":"34553","H":"55755","I":"72227","J":"11152","K":"55655","L":"44447",
	"M":"57755","N":"57555","O":"25552","P":"65644","Q":"25573","R":"65655",
	"S":"34216","T":"72222","U":"55557","V":"55552","W":"55775","X":"55255",
	"Y":"55222","Z":"71247"," ":"00000"
}
const STONE=["c6c4bd","d4d3cf","d8d7cf","cbcaca","cfccc4","c3c3c0","c9c8c2"]
const VASES=["235574","84523d","f1dfbf","416c62","adaba4"]
const PETALS=["f7f3df","f3b73c","eb6655","e65c99","fdc866"]
const MORTAR="615f5d"
var inscriptions:Array=NAMES
var pic:Image
var rng=RandomNumberGenerator.new()
var w:int
var h:int
var flames:Array[Vector2]=[]

func dab(x:int,y:int,width:int,height:int,shade:String):
	if width==1 and height==1:
		pic.set_pixel(x,y,Color(shade))
	else:
		pic.fill_rect(Rect2i(x,y,width,height),Color(shade))

func band(x,y,width,colors):
	for j in colors.size():dab(x,y+j,width,1,colors[j])

func chip(x,y,span,count,col):
	for i in count:dab(x+rng.randi_range(0,span),y+rng.randi_range(0,1),rng.randi_range(1,3),1,col)

func engrave(cx,y,label,col):
	var left=cx-2*label.length()+1
	for letter in label:
		var form=TYPE[letter]
		for row in 5:
			var bits=int(form[row])
			for j in 3:
				if bits & (4>>j):dab(left+j,y+row,1,1,col)
		left+=4

func plaque(x,y,idx,is_blue,blank):
	var label=inscriptions[idx%inscriptions.size()]
	var edge=rng.randi_range(0,4)
	var half=clampi(label.length()*2+1,10,15)
	var granite=["817e76","625e56","928c80","74736f","aaa499","979184"][rng.randi_range(0,5)]
	var ink="4d4b47" if granite in ["aaa499","979184"] else "e5ddc6"
	var thin="6f6860" if ink=="46474a" else "c1b9a4"
	if is_blue:
		granite="357c9b"
		ink="e1f6ef"
		thin="8bc9d8"
		edge=1
	if blank:granite="a29c92"
	dab(x-half,y+6,2*half+3,15,"898579")
	for j in 20:
		var inset=0
		if j<5:
			match edge:
				0:inset=[8,5,3,2,1][j]
				1:inset=[2,1,0,0,0][j]
				2:inset=[6,5,4,2,2][j]
				3:inset=[4,3,1,1,0][j]
		var dx=half-inset
		dab(x-dx,y+j,dx*2+1,1,"544f49" if j>0 else "756e65")
		if j in [0,19]:continue
		dab(x-dx+1,y+j,dx*2-1,1,granite)
		dab(x-dx+1,y+j,1,1,"72abc0" if is_blue else "c0b9a9")
	if blank:
		# A tiny boat on the unnamed tablet mentioned by Ka Berto.
		dab(x-6,y+12,13,1,"645e55")
		dab(x-4,y+13,9,1,"746d62")
		dab(x,y+5,1,7,MORTAR)
		for i in 5:dab(x+1,y+6+i,i+1,1,"e9dfc9")
		return
	dab(x,y+2,1,5,ink)
	dab(x-2,y+3,5,1,ink)
	if idx%3!=1:
		for side in [-1,1]:
			for i in 3:dab(x+side*(4+i),y+6-i,2,1,thin)
	engrave(x,y+8,label,ink)
	dab(x-half+3,y+14,half*2-5,1,thin)
	for dx in range(-half+4,half-3,2):
		dab(x+dx,y+16,1,1,thin)
		if dx%5!=0:dab(x+dx,y+17,1,1,thin)
	for dx in [-half+2,half-2]:dab(x+dx,y+17,1,1,"d9c286")

func bouquet(x,y,k):
	var petal=PETALS[k%PETALS.size()]
	for i in 10:
		var dx=rng.randi_range(-5,5)
		var dy=rng.randi_range(7,14)
		for j in range(5,dy):
			dab(x+roundi(dx*j/float(dy)),y-j,1,1,"33503a")
		dab(x+dx-1,y-dy,3,2,"517337" if i%2 else "324e33")
	for i in 5:
		var dx=x+[-3,2,0,-2,3][i]
		var dy=y-[11,10,15,13,13][i]
		var col="fff1d0" if i==1 or i==3 and k%3==1 else petal
		dab(dx-2,dy-1,5,2,"834630" if k%2 else "7d5951")
		dab(dx-1,dy-2,3,3,col)
		dab(dx-2,dy,5,1,col)
		dab(dx,dy-1,1,1,"ffbc4f")
		dab(dx-1,dy-2,1,1,"fff8ca")
	dab(x-3,y-6,7,6,"393a3d")
	dab(x-2,y-5,5,5,VASES[k%VASES.size()])
	dab(x-2,y-5,1,4,"c4d2c3")
	dab(x-3,y-7,7,1,"807360")

func offering(x,y,k):
	match k:
		0,1,2,3,4:bouquet(x,y,k)
		5:
			dab(x-3,y-9,8,9,"473431")
			dab(x-2,y-8,6,7,"dac59d")
			dab(x,y-7,2,3,"7f6258")
			dab(x-1,y-4,4,3,"535760")
		_:
			dab(x-2,y-7,5,7,"854235")
			dab(x-1,y-6,3,5,"eb8653" if k==6 else "ffe2a2")
			dab(x-1,y-6,1,4,"ffdea4")
			flames.append(Vector2(x,y-8))

func niche(x,y,idx,blue,blank,gift):
	var marble=STONE[rng.randi_range(0,STONE.size()-1)]
	dab(x,y,44,25,marble)
	# Recess, sunlit reveal and the dark streaks below the concrete joints.
	band(x,y,44,["64666a","84858a","a4a4a1"])
	for j in 6:
		dab(x+4+j,y+3,1,20,["96959a","9c9ea3","a8a9ac","b1b2b3","b7b8bb","bdbebd"][j])
		dab(x+4,y+3+j,11-j,1,"8c8e93")
	for j in 4:
		dab(x+2+j,y+2,1,22,["72747a","87868a","8b8d93","96969a"][j])
		dab(x+38+j,y+3,1,20,["d7d8d5","dedfda","edede9","d6d6d5"][j])
	for j in 5:
		dab(x+rng.randi_range(6,38),y+3,1,rng.randi_range(1,4),"b3aea2")
	for j in 5:
		dab(x+rng.randi_range(5,38),y+rng.randi_range(6,22),1,1,"a49f94")
	if idx%7==3:
		for j in 10:
			dab(x+38-roundi(j*.46)+j%2,y+2+j,1,1,"928c80")
	plaque(x+22,y+3,idx,blue,blank)
	dab(x,y,4,25,"efefed")
	dab(x+1,y,1,24,"fffcf2")
	dab(x,y,3,1,"b9babd")
	if idx%5==1:
		for i in range(4,14):
			if i%3:dab(x+1,y+i,1,1,"c3c2b6")
	dab(x+3,y,1,24,"9b988f")
	if idx%3==1:chip(x,y+17,2,2,"c4bda8")
	if gift>=0:
		var at=x+(7 if idx%2==0 else 38)
		dab(at-2,y+22,7,1,"746757")
		offering(at,y+23,gift)

func paint(cols:int,rows:int,seed_id:int,garden:bool,offerings:Dictionary={}):
	rng.seed=349+seed_id*911
	w=cols*CELL+8
	h=rows*TIER+12
	pic=Image.create_empty(w,h,false,Image.FORMAT_RGBA8)
	var main=cols==11
	var gifts={2:4,8:5,12:3,14:0,16:6,19:2,24:6,27:5,30:4,33:2,36:1,40:7,41:3,43:1}
	if garden:gifts={1:0,3:1,6:3,10:2,12:5,16:7,18:0,20:1,22:4,24:3,28:7,30:2,32:1,35:0,40:3,43:0}
	if not offerings.is_empty():gifts=offerings
	elif not main:gifts={0:0,2:5,4:6} if seed_id==1 else {1:3,3:7,5:4}
	dab(1,3,w-2,h-3,"4f4e47")
	dab(2,4,w-4,h-7,"ebe5d7")
	for row in rows:
		var y=7+row*TIER
		for col in cols:
			var i=row*cols+col
			var first=0 if main else (44 if offerings.is_empty() else 0)+cols*rows*(seed_id-1)
			var code=(i+first+(31 if garden else 0))%inscriptions.size()
			niche(2+col*CELL,y,code,main and i==38 and not garden,main and i==35 and not garden,gifts.get(i,-1))
		band(1,y+23,w-2,["fffdf1","e4e3e1","989997"])
		for j in cols:
			chip(2+j*CELL,y+24,38,3,"b8b3a3")
	# Coping and plinth.
	band(0,0,w,["656568","c7c7be","dbdad4","f5f6f4","fffef5","ebebe7","a3a3a8"])
	for j in cols:chip(j*CELL+3,1,37,4,"c0baac")
	band(1,h-5,w-2,["b3b0a3","9f9d90","949181","767665","545645"])
	for j in cols:
		var x=4+j*CELL+rng.randi_range(0,23)
		for i in 14:
			var length=rng.randi_range(1,4)
			dab(x+i,h-length-1,1,length,["71764d","676853","979377","4f5b42"][i%4])
	if main:
		for start in [8,72,207,373,473]:
			for j in range(13):
				var vx=start+j+rng.randi_range(-1,1)
				var vy=2+int(j*.75)+rng.randi_range(-1,2)
				dab(vx,vy,2,2,"41513c")
				if j%3!=0:
					dab(vx-2,vy-1,3,2,"6e8843")
					dab(vx-2,vy-1,1,1,"9cab5b")
	return ImageTexture.create_from_image(pic)
