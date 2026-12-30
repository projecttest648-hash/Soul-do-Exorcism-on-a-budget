extends Node2D
## Pixel objects shared by the map, dialogue portraits, and notebook.
const INK := Color("#141e26")
const IVORY := Color("#fff0c6")
const GOLD := Color("#f0c571")
const MINT := Color("#98e3c5")
const WALK = preload("res://scripts/human_walk.gd")
var kind: String
var clock := 0.0

static func draw_stand(canvas:CanvasItem,at:Vector2,time:float):
	var edge:=14+roundi(sin(time*3.1))
	for side in [-1,1]:
		for end in [-1,1]:
			var corner:=at+Vector2(side*edge,end*6)
			var points:=PackedVector2Array([corner-Vector2(side*5,0),corner,corner-Vector2(0,end*3)])
			canvas.draw_polyline(points,INK,3.)
			canvas.draw_polyline(points,GOLD,1.)

func _init(which: String) -> void:
	kind=which
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(kind in ["glint","phone","shine","foot_mark"])

func _process(delta: float) -> void:
	clock+=delta
	queue_redraw()

func box(x: float,y: float,w: float,h: float,color: Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)

func line(x: float,y: float,x2: float,y2: float,c: Color,w:=1.0) -> void:
	draw_line(Vector2(x,y),Vector2(x2,y2),c,w)

const FRUIT_INK := {
	"#": INK, "s": Color("904522"), "o": Color("dc802e"), "y": Color("fbc347"),
	"h": Color("fff6b0"), "l": Color("94d959"), "g": Color("339067"),
	"r": Color("d94348"), "p": Color("ff8070"), "w": Color("fff4c4")
}
const FRUIT := {
	"fruit0": [
		".....##....###..",".....#s####llg#.",".....##s#lllgg#.","......#sgggg##..",
		"....###s####....","...#oyyyyyo#....","..#oyhhyyyyo#...","..#yhhyyyyyo#...",
		"..#yhyyyyyyo#...","..#yyyyyyyoo#...","..#oyyyyyoo#....","..#oyyyooos#....",
		".#oyyyooss#.....",".#oooooss#......","..#ssss##.......","...####........."],
	"fruit1": [
		".........###....",".........#sg#...","..........#o#...",".........#yy#...",
		"........#yhyo#..",".......#yyhyo#..",".##...#yyhyoyo#.",".#y###yyhyooyo#.",
		".#oyyyyyyooyyo#.","..#ooooooyyhyo#.","...####yyhyyoo#.",".##yyhhyyyyoos#.",
		".#oyyyyyyyoos#..","..#oooooooss#...","...##sssss##....",".....#####......"],
	"fruit2": [
		"................",".......##.......","......#pp#......",".....#prrr#.....",
		"....#prr#rr#....","...#prrrrrrr#...","..#prr#rrr#rr#..",".#p#rrrr#rrrrr#.",
		"#wrrrrrrrrr#rrw#","#lwwrr#rrrrrwwl#","#glwwwwwwwwwwlg#",".#gllllllllllg#.",
		"..#gggggggggg#..","...##########...","................","................"]
}

# One pixel drawing for the actual prop, its inventory view and the finale.
# The cream variant is the ordinary letter. The sealed black one carries the sender's mark.
const LETTER := [
	".##########################.",
	"#hhhhgggggggggggggggggggggd#",
	"#ghhllllllllllllllllllllggd#",
	"#gblhhmmmmmmmmmmmmmmmmgglbd#",
	"#lbblggmmmmmmmmmmmmmmgglbbd#",
	"#lbmbblggmmmmmmmmmmgglbbmbd#",
	"#lbmmmbbggmmmmmmmmggbbmmmbd#",
	"#lbmmmmmbbh######gbbmmmmmbd#",
	"#lbmmmmmb#ssRRRrrr#bmmmmmbd#",
	"#lbmmmlbb#RhRYYYrr#bblmmmbd#",
	"#lbmglbmm#RrrdrYrd#mmbllmbd#",
	"#lbglbmmm#RrrrYrrd#mmmbllbd#",
	"#ggbmmmmm#Rrrrrrdd#mmmmmbgd#",
	"#gbmmmmmmm#RrrYdd#mmmmmmmbd#",
	"#glmmmmmmmb######bmmmmmmmlb#",
	"#gllllllmmmmmbbmmmmlllllllb#",
	"#aaaaaaaaaaaaaaaaaaaaaaaaaa#",
	".##########################.",
]
const LETTER_SIZE := Vector2(28,18)
const PROP_SCALE := 0.5
static var letters := {}

static func letter_texture(cream:bool) -> Texture2D:
	if not letters.has(cream):
		var colors := {
			"#": Color("11131e"), "h": Color("ffe6a5"), "g": Color("dba05a"),
			"l": Color("495669"), "m": Color("253247"), "b": Color("131b2b"),
			"s": Color("ff9760"), "R": Color("ec5c39"), "r": Color("ac2e2a"),
			"d": Color("5a282c"), "a": Color("111a28"), "Y": Color("ffdd85"),
		}
		if cream:
			colors.merge({"l":Color("e5b77a"),"m":Color("ffe3ae"),"b":Color("ac7053"),
				"g":Color("be814b"),"a":Color("835047"),"Y":Color("da462f")},true)
		var img:=Image.create(int(LETTER_SIZE.x),int(LETTER_SIZE.y),false,Image.FORMAT_RGBA8)
		for y in LETTER.size():
			for x in LETTER[y].length():
				var key:String=LETTER[y][x]
				if key!=".":img.set_pixel(x,y,colors[key])
		letters[cream]=ImageTexture.create_from_image(img)
	return letters[cream]

static func draw_letter(canvas:CanvasItem,center:Vector2,zoom:float,cream:=false):
	var extent:=LETTER_SIZE*zoom
	var rect:=Rect2(center-extent*.5,extent)
	canvas.draw_texture_rect(letter_texture(cream),rect,false)

func _draw() -> void:
	if kind in FRUIT:
		for y in 16:
			var row:String=FRUIT[kind][y]
			for x in row.length():
				if row[x]!=".":box(x*2-16,y*2-16,2,2,FRUIT_INK[row[x]])
		return
	match kind:
		"fish":
			for j in range(-2,3):
				var half:=10-absi(j)*2
				box(-half,j*2,half*2+3,2,IVORY if j>0 else MINT)
				box(-14,j*2,6-absi(j)*2,2,Color("509591"))
			box(6,-2,2,2,INK)
			box(-1,-2,3,5,Color("4b8e9c"))
		"flowers":
			for at in [Vector2i(-7,-1),Vector2i(0,-7),Vector2i(7,0)]:
				line(0,12,at.x,at.y,Color("6baf61"),3)
				box(at.x-5,at.y-2,10,5,IVORY)
				box(at.x-2,at.y-5,5,10,IVORY)
				box(at.x-1,at.y-1,3,3,GOLD)
			box(-4,6,9,3,Color("e48764"))
		"books":
			for j in 3:
				var y:=3-j*7
				box(-11+j,y,23,7,[Color("549892"),Color("d97858"),Color("eec072")][j])
				box(-7+j,y+2,18,3,IVORY)
		"bag":
			box(-8,-17,16,10,INK)
			box(-6,-15,12,5,Color("#ae7650"))
			box(-4,-14,8,4,Color("#17353a"))
			box(-15,-11,30,26,INK)
			box(-13,-9,26,22,Color("#995338"))
			box(-11,-4,22,15,Color("#c18349"))
			box(-15,-10,30,12,INK)
			box(-13,-9,26,9,Color("#e3aa60"))
			box(-12,-8,24,1,IVORY)
			for x in [-9,5]:
				box(x,-9,4,19,Color("#7b4735"))
				box(x,0,4,4,GOLD)
				box(x+1,1,2,2,INK)
		"map":
			for i in 3:
				var x: int=-17+11*i
				var y: int=-12+3*(i%2)
				box(x,y,13,25,INK)
				box(x+1,y+1,11,23,IVORY if i!=1 else Color("#d6c193"))
				box(x+2,y+3,8,9,Color("#82ab76"))
				box(x+4,y+9,5,7,Color("#82ab76"))
				box(x+2,y+17,7,3,Color("#87bebf"))
			line(-15,1,-3,4,Color("#914831"),2)
			line(-3,4,9,-3,Color("#914831"),2)
			box(6,-7,6,6,Color("#b93e30"))
			box(8,-5,2,2,IVORY)
		"notes":
			box(-12,-15,24,30,INK)
			box(-10,-13,20,26,IVORY)
			box(-10,-13,20,23,Color("#466f65"))
			box(-8,-13,2,23,Color("#284443"))
			box(-4,-8,11,7,IVORY)
			box(-2,-6,7,1,INK)
			box(-2,-4,4,1,INK)
			box(3,7,3,9,Color("#dd744a"))
		"tape":
			box(-16,-11,32,22,INK)
			box(-14,-9,28,13,IVORY)
			box(-14,-9,28,3,Color("#d57454"))
			box(-11,-4,22,6,Color("#55454b"))
			for x in [-8,6]: box(x,-3,3,4,MINT)
			box(-10,6,20,3,GOLD)
		"recorder":
			box(-10,-12,20,24,INK)
			box(-9,-11,18,22,Color("506885"))
			box(-6,-16,2,6,IVORY)
			box(3,-14,4,4,GOLD)
			box(-7,-8,14,6,INK)
			box(-6,-7,12,4,MINT)
			box(1,-7,1,4,Color("ba6649"))
			for i in 3:box(-6,1+3*i,8,2,INK)
			box(4,2,3,5,GOLD)
		"lens":
			box(-14,-8,28,18,INK)
			box(-8,-11,11,4,INK)
			box(-12,-6,24,4,Color("8faabc"))
			box(-12,-2,24,10,Color("364963"))
			box(-10,-5,5,2,IVORY)
			box(8,-10,4,2,GOLD)
			for r in [8,6,4]:draw_circle(Vector2(2,1),r,{8:INK,6:MINT,4:Color("183551")}[r])
			box(0,-1,3,2,IVORY)
		"torch":
			box(-5,-3,10,17,INK)
			box(-3,-2,6,14,Color("426176"))
			box(-8,-10,16,10,INK)
			box(-6,-8,12,6,Color("5c808e"))
			box(-9,-12,18,5,INK)
			box(-7,-11,14,3,IVORY)
			box(-1,2,3,4,GOLD)
			box(-3,9,6,2,MINT)
		"grain","salt":
			box(-7,-13,14,3,IVORY)
			box(-5,-10,10,3,Color("966149"))
			box(-9,-7,18,18,Color("b98451"))
			box(-7,-7,13,17,Color("efc790") if kind=="grain" else Color("bbd4e3"))
			box(-9,-3,18,10,Color("90513b") if kind=="grain" else Color("397286"))
			for i in 3:box(-4+i*3,0+i%2,2,3,IVORY)
		"egg":
			for i in [0,1]:
				var x=-4+i*9
				draw_circle(Vector2(x,2),7,Color("b78155"))
				draw_circle(Vector2(x,-2),6,IVORY)
				box(x-4,-2,9,6,IVORY)
			box(-12,6,24,4,Color("4a8991"))
		"thread","wick":
			box(-9,-10,18,20,Color("966149"))
			box(-7,-8,14,16,Color("b44d4d") if kind=="thread" else Color("b7c4bd"))
			for i in 4:box(-6,-7+i*4,10,2,Color("ff9480") if kind=="thread" else IVORY)
			box(7,5,3,8,GOLD)
		"ward":
			for i in range(-11,12):
				var w=12-absi(i)
				box(-w,i,w*2,1,GOLD if w<=4 else Color("cb7745"))
			box(-5,-1,10,2,IVORY)
			box(-1,-5,2,10,IVORY)
		"broth","silog":
			box(-13,-3,26,10,Color("528e99"))
			box(-9,6,18,3,MINT)
			box(-13,-4,26,4,IVORY)
			box(-10,-6,20,5,Color("db7d38"))
			if kind=="silog":
				draw_circle(Vector2(-4,-6),6,IVORY)
				draw_circle(Vector2(-4,-6),3,GOLD)
			else:
				for x in [-5,2]:box(x,-12,2,4,IVORY)
			box(5,-7,4,3,MINT)
		"bread","bakery":
			for x in [-6,5]:
				draw_circle(Vector2(x,0),10,INK)
				draw_circle(Vector2(x,0),9,Color("#ae603a"))
				draw_circle(Vector2(x,-2),7,Color("#e9ac61"))
				for j in range(-4,5):box(x+j-1,-j-2,3,2,IVORY)
		"meal","rice":
			box(-14,-3,28,9,INK)
			box(-11,5,22,6,INK)
			box(-10,4,20,5,Color("#548d96"))
			box(-13,-2,26,6,MINT)
			for i in range(6):draw_circle(Vector2(-9+i*3,-4-i%3),4,IVORY if i<3 else Color("#c8753f"))
			box(6,-12,3,10,GOLD)
		"fever","rehydrate":
			var drink:=kind=="rehydrate"
			var top:=-11 if drink else -9
			var tint:=Color("#55bdb6") if drink else Color("#b96835")
			box(-6,top-4,12,7,INK)
			box(-5,top-3,10,4,MINT if drink else IVORY)
			for x in [-3,0,3]:box(x,top-3,1,4,Color("#797e74"))
			box(-8,top+1,16,13-top,INK)
			box(-10,top+4,20,8-top,INK)
			box(-7,top+2,14,11-top,tint.darkened(.16))
			box(-8,top+5,16,6-top,tint)
			box(-6,top+3,3,5,Color("#fff1bd99"))
			box(-8,-2,16,10,IVORY)
			box(-7,-2,2,10,Color("#dfcaab"))
			if drink:
				for i in 4:box(-i,-1+i,2*i+1,2,Color("#448ca4"))
				box(-2,4,5,2,Color("#3f7794"))
			else:
				box(-1,-1,3,8,Color("#bc5944"))
				box(-4,2,9,2,Color("#bc5944"))
			box(-5,9,6,1,GOLD if not drink else MINT)
		"wrap":
			box(-14,1,21,10,INK)
			box(-13,2,21,7,Color("#c4935e"))
			for x in [-12,-9,-6]:box(x,3,2,5,IVORY)
			for row in [[11,INK],[9,IVORY],[7,Color("#d8b77f")],[5,IVORY],[3,INK]]:
				draw_circle(Vector2(4,0),row[0],row[1])
			box(-4,-5,2,5,Color.WHITE)
		"cell":
			box(-4,-15,8,3,INK)
			box(-8,-12,16,27,INK)
			box(-6,-10,12,7,GOLD)
			box(-6,-2,12,15,Color("#428780"))
			box(-1,0,2,9,IVORY)
			box(-4,3,8,2,IVORY)
		"coffee":
			box(5,-5,11,12,INK)
			box(6,-3,8,8,IVORY)
			box(8,-1,4,4,INK)
			box(-12,-8,22,20,INK)
			box(-10,-6,18,16,IVORY)
			box(-9,-5,16,4,Color("#74402d"))
			box(-10,4,18,3,Color("#699489"))
		"foot_mark":
			draw_stand(self,Vector2.ZERO,clock)
		"ticket_stub":
			box(-10,-6,20,12,INK)
			box(-9,-5,18,10,IVORY)
			box(-8,-4,4,8,Color("ae5836"))
			for j in 3:box(-3,-4+j*3,1,2,INK)
			box(0,-3,8,2,Color("346469"))
			box(0,1,5,1,INK)
		"fare_change":
			for j in 3:
				var x:=j*7-7
				var y:=3 if j==1 else -2
				draw_circle(Vector2(x,y),6,INK)
				draw_circle(Vector2(x,y),5,Color("9a522e"))
				draw_circle(Vector2(x,y-1),4,GOLD)
				box(x-2,y-4,3,1,IVORY)
				box(x,y-2,1,3,Color("945836"))
		"wheel_rim":
			# A steering wheel salvaged from Sinta's jeep on the boardwalk.
			draw_circle(Vector2(0,3),13,Color("09182688"))
			for j in 3:
				draw_arc(Vector2.ZERO,11-j,0,TAU,24,[INK,Color("af764c"),INK][j],2.)
			for end in [Vector2(-9,-3),Vector2(9,-3),Vector2(0,9)]:
				draw_line(Vector2.ZERO,end,INK,4.)
				draw_line(Vector2.ZERO,end,Color("b0bbb1"),1.5)
			draw_circle(Vector2.ZERO,4,INK)
			draw_circle(Vector2.ZERO,3,Color("a34735"))
			box(-1,-2,2,2,IVORY)
		"guide":
			box(-7,-5,14,5,INK)
			for i in 6:
				box(-6+i,i-1,13-i*2,2,INK)
				box(-5+i,i-2,11-i*2,1,GOLD)
			box(-5,-4,11,2,IVORY)
		"glint":
			var r := 4+int(1.9*sin(clock*4.3))
			draw_circle(Vector2.ZERO,10,Color("#eabe5328"))
			box(-1,-r,2,2*r,GOLD)
			box(-r,-1,2*r,2,GOLD)
			box(-1,-1,2,2,Color.WHITE)
		"shine":
			var a := 0.84+sin(clock*8)*0.06
			draw_colored_polygon(PackedVector2Array([Vector2(-3,-2),Vector2(3,-2),Vector2(-38,28),Vector2(-59,16)]),Color(1,0.84,0.43,0.29*a))
			draw_circle(Vector2.ZERO,8,Color(1,0.9,0.5,0.28*a))
			draw_circle(Vector2.ZERO,3,IVORY)
		"phone":
			box(-10,-16,20,32,INK)
			box(-9,-15,18,30,Color("#688581"))
			box(-8,-14,16,28,INK)
			box(-7,-11,14,21,Color("#26545c"))
			box(-3,-13,6,1,GOLD)
			box(-1,11,2,2,MINT)
			box(-5,-7,10,6,MINT)
			box(-4,-2,2,3,MINT)
			box(-3,-5,6,1,INK)
			box(-4,3,9,1,GOLD)
			box(-4,6,7,1,IVORY)
			if sin(clock*6)>-0.25:
				for d in [-1,1]:
					box(12*d,-6,1,7,GOLD)
					box(15*d,-8,1,11,MINT)
		"envelope":
			draw_letter(self,Vector2.ZERO,1.)
		"pinned_mail":
			box(-6,-3,14,9,Color("1b111799"))
			draw_letter(self,Vector2.ZERO,PROP_SCALE)
			box(-1,-6,2,2,Color("50252a"))
			box(-1,-6,2,1,Color("ffa55b"))
			box(-1,-6,1,1,IVORY)
		"key":
			draw_circle(Vector2(-9,0),7,INK)
			draw_circle(Vector2(-9,0),6,GOLD)
			draw_circle(Vector2(-9,0),3,INK)
			box(-5,-2,21,5,INK)
			box(-5,-1,20,3,GOLD)
			box(7,0,3,5,GOLD)
			box(12,0,3,7,GOLD)
		"school","secret":
			box(-21,-15,42,31,INK)
			box(-20,-14,40,29,IVORY)
			box(-18,-12,36,22,Color("#849493"))
			box(-17,-5,34,14,Color("#d3b985"))
			box(-18,-7,36,3,Color("#5b4b45"))
			for x in [-15,-10,7,12]:
				box(x,-2,4,5,Color("#4f5249"))
				box(x+1,-2,1,5,Color("#978065"))
			box(-5,-6,10,15,Color("#ead7a1"))
			for i in range(7): box(-i,-12+i,i*2+1,1,Color("#754a35"))
			box(-3,0,6,9,Color("#473530"))
			box(-18,7,36,3,Color("#6d735c"))
			box(-5,6,10,1,IVORY)
			for j in range(3):
				box(-12+10*j,2,4,6,Color("#403837"))
				box(-13+10*j,0,6,4,Color("#403837"))
			if kind=="secret": box(7,12,10,1,Color("#a43f35"))
		"id":
			box(-20,-13,40,26,INK)
			box(-19,-12,38,24,IVORY)
			box(-19,-12,38,5,Color("#407c80"))
			box(-16,-5,12,14,Color("#8bb4bc"))
			box(-15,5,10,4,Color("#f7f2da"))
			box(-14,-4,8,9,Color("#363136"))
			box(-13,-1,6,6,Color("#c99267"))
			box(-12,1,1,1,INK)
			box(-9,1,1,1,INK)
			box(-1,-4,16,2,INK)
			for i in range(3): box(-1,1+i*3,13-i*3,1,Color("#736042"))
		"file","letter","receipt","page":
			box(-15,-12,30,27,INK)
			box(-14,-11,28,25,Color("#bd8145"))
			box(-11,-16,23,28,INK)
			box(-10,-15,21,26,IVORY)
			box(-8,-12,12,2,Color("#81533a"))
			for i in range(6): box(-7,-7+i*3,15-(i%3)*2,1,Color("#896e56"))
			if kind=="file":
				box(-15,-1,30,2,Color("#874430"))
				box(-1,-11,2,25,Color("#874430"))
				box(-2,-2,4,4,GOLD)
			elif kind=="page":
				for i in range(5): box(-9+i*4,8+i%3,3,3,Color("#89ada7"))
			else:
				box(5,5,3,3,Color("#b65c46"))
		"crate":
			box(-21,-13,42,26,INK)
			box(-20,-12,40,23,Color("#a8754b"))
			box(-20,-12,40,7,Color("#daa66c"))
			box(-21,-6,41,2,Color("#775435"))
			box(-3,-12,6,22,Color("#e0bb82"))
			box(6,-1,10,8,IVORY)
			box(7,1,7,1,INK)
			box(7,3,5,1,INK)

static func witness(who: String, height: float, pose: Vector2) -> Sprite2D:
	var bogs := who=="Bogs"
	var npc := WALK.new(WALK.Look.PEDESTRIAN if bogs else WALK.Look.BEN,height)
	npc.set_identity(28 if bogs else 29)
	npc.face(pose)
	return npc
