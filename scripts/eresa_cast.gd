extends RefCounted
## Original indexed pixel sprites. One atlas per game, shared by portraits, rooms and memories.
const PALETTE={
	"k":"101324","d":"201d34","h":"302944","l":"4e4260","r":"906473",
	"m":"355662","u":"6c9b9a","v":"acd3bf","w":"ffefd2","b":"4498c2","s":"9ee9ee",
	"g":"ffc470","o":"a15b37","a":"ff9561","R":"793447","x":"672b37","c":"c85642",
	"f":"f8ce9b","e":"d38969","t":"965458","p":"eab07e","y":"fff9dc"
}
var colors={}
var cache={}
var canvas:Image
func _init():
	for c in PALETTE:colors[c]=Color(PALETTE[c])

func bar(x,y,w,h,c):
	canvas.fill_rect(Rect2i(x+24,y,w,h),colors[c])
func band(y,half,c,h=1):
	bar(-half,y,half*2,h,c)
func edge(side,x,y,w,h,c):
	bar(x if side>0 else -x-w,y,w,h,c)
func line(x0,y0,x1,y1,c):
	var n=maxi(absi(x1-x0),absi(y1-y0))
	for j in n+1:
		var u=float(j)/maxi(1,n)
		bar(roundi(lerpf(x0,x1,u)),roundi(lerpf(y0,y1,u)),1,1,c)

func frame(who,t,voice=false,calm=false,pose="idle"):
	var blink=fposmod(t+.33*who.length(),3.67)<.13
	var lip=voice and sin(t*23.)+.36*cos(t*8.)>.08
	var step=floori(t*5.)%6
	var id=who+str(step)+str(blink)+str(lip)+str(calm)+pose
	if cache.has(id):return cache[id]
	canvas=Image.create(48,60,false,Image.FORMAT_RGBA8)
	var breeze=[0,1,2,1,0,-1][step]
	if who=="Maniningil":
		collector(breeze,pose,lip)
	else:
		human(who,breeze,blink,lip,calm,pose)
	var tex=ImageTexture.create_from_image(canvas)
	cache[id]=tex
	return tex

func human(who,breeze,blink,lip,calm,pose):
	var little=who=="Luz"
	var man=who=="Tomas"
	var hair="l" if man else "d"
	var shine="v" if man else "l"
	var cloth="b" if little else ("r" if man else "m")
	var light="s" if little else ("p" if man else "u")
	var leg=absi(breeze) if pose=="walk" else 0
	for side in [-1,1]:
		edge(side,2,44,5,13,"k")
		edge(side,3,46,3,8+leg,"h" if man else "p")
		edge(side,2,55-leg,6,3,"k")
		edge(side,3,55-leg,4,1,"o")
	if not man:
		for j in range(13,32 if little else 41):
			var offset=roundi((j-13)*breeze*.06)
			bar(-11+offset,j,22,1,"k")
			bar(-9+offset,j,18,1,hair)
			bar(7+offset,j,1,1,"h")
	for j in range(25,52):
		var w=7 if man else (6+floori(maxi(j-34,0)*.4))
		var dx=0 if man else roundi((j-25)*breeze*.037)
		bar(-w+dx,j,2*w,1,"k")
		bar(-w+1+dx,j,2*w-2,1,cloth if j<49 else light)
		bar(-w+2+dx,j,maxi(1,w-5),1,light)
		if j>34:
			bar(dx-2,j,2,1,"w" if little else light)
			bar(dx+3,j,2,1,"h" if not little else "m")
	band(51,11 if not man else 7,"k")
	band(32,7,"k",3)
	band(33,6,"o")
	band(33,2,"g",2)
	band(20,3,"t",7)
	band(24,2,"p",4)
	for side in [-1,1]:
		var rise=2 if side<0 and breeze>0 else 0
		edge(side,5,24,5,8,"k")
		edge(side,6,25,3,6,"w" if not man else "p")
		edge(side,7,29,4,9-rise,"k")
		edge(side,8,30,2,6-rise,light)
		edge(side,7,37-rise,3,4,"k")
		edge(side,8,37-rise,2,3,"p")
		for j in 7:edge(side,6-j,24+floori(j*.7),2,2,"w")
		if not little and not man:
			edge(side,9,25,3,6,"v")
			edge(side,10,26,2,3,"w")
	# Hairline, jaw, ears, brows and eye whites.
	band(4,5,"k");band(5,8,"k",2);band(7,10,"k",4);band(10,11,"k",8)
	band(5,5,shine);band(6,7,hair,14);band(8,9,hair,11)
	band(11,8,"t",8);band(18,6,"t",4);band(21,4,"t",2)
	band(11,7,"p",8);band(14,6,"f",6);band(20,4,"f",2);band(22,2,"e")
	for side in [-1,1]:
		edge(side,8,14,1,4,"e")
		edge(side,6,10,2,4,hair)
		edge(side,4,12 if calm else 13,2,1,"t")
		edge(side,2,12,2,1,"h")
		edge(side,2,15,4,1,"k")
		if not blink:
			edge(side,2,15,3,3,"k")
			edge(side,3,15,1,1,"y")
			edge(side,2,17,2,1,"m")
			if not calm and not man:edge(side,4,18,1,2,"s")
		edge(side,5,18,2,1,"e")
		if who=="Isabel":edge(side,8,18,1,3,"g")
		edge(side,7,8,1,3,shine)
	bar(-1,18,1,1,"e")
	band(20,2,"t" if calm else "x",2 if lip else 1)
	if lip:band(20,1,"w")
	elif calm:band(21,1,"t")
	else:bar(-2,21,1,1,"t");bar(1,21,1,1,"t")
	if man:
		band(19,4,"l");band(20,3,"h")
		bar(-5,9,8,1,shine)
		bar(6,11,2,4,shine)
		bar(1,25,1,6,"o")
	elif little:
		band(9,8,hair,3)
		for j in [-6,-2,2,5]:bar(j,11,2,2,"h")
		bar(-7,7,5,1,"l")
		bar(3,4,4,5,"b");bar(9,3,4,6,"b")
		bar(4,4,2,2,"s");bar(10,4,3,1,"s")
		bar(6,6,4,3,"m");bar(7,6,2,2,"s")
		line(10,8,12+breeze,14,"b")
	else:
		bar(-8,2,10,4,"k");bar(-7,3,8,2,"h")
		line(-6,4,4,2,"o");bar(3,1,2,2,"g")
		for j in 6:
			bar(-8+j,13-j,4,2,hair)
			bar(2+j,8+j,2,2,hair)
		line(-7,10,-3,6,shine)
		line(2,7,6,10,"h")
		bar(-2,29,4,2,"g");bar(-1,30,2,2,"o")

func collector(wind,pose,lip):
	var attack=pose in ["warn","dash"]
	var lift=8 if attack else (4 if pose=="chant" else 0)
	for j in range(3,57):
		var w=mini(11,3+floori((j-3)*.8)) if j<23 else 12+floori((j-23)*.15)
		var dx=roundi(wind*j/56.)
		if j>48:w-=floori((j-48)*.9)
		bar(-w+dx,j,2*w,1,"k")
		bar(-w+1+dx,j,3,1,"l")
		bar(-w+3+dx,j,2*w-6,1,"h" if j<24 else "d")
		if j>37:
			for i in [-9,-3,5]:bar(i+dx,j,2,1,"k")
	for side in [-1,1]:
		for j in 10:
			edge(side,2+j,6+j,2,2,"r")
			edge(side,2+j,7+j,1,1,"o")
			edge(side,1+j,32-j,2,2,"R")
			edge(side,1+j,31-j,1,1,"g")
		edge(side,12,25-lift,5,13,"k")
		edge(side,13,26-lift,3,8,"R")
		edge(side,13,33-lift,3,2,"g")
		edge(side,14,35-lift,2,4,"p")
		for j in 4:edge(side,3+j*3,51-j%2,2,5+wind+j%3,"k")
	band(12,8,"k",9);band(10,4,"k",3);band(20,5,"k",4)
	for side in [-1,1]:
		edge(side,2,14,5,1,"o")
		edge(side,2,15,4,2,"c" if attack else "g")
		edge(side,3,15,2,1,"y")
		edge(side,4,18,1,3,"r")
		edge(side,1,23,4,1,"o")
	band(19,1,"p",2)
	if lip:band(22,2,"g")
	band(32,3,"o",4);band(33,2,"g",4);band(34,1,"c",2)
	# Collector's lantern, tassels and receipt.
	bar(-17,34-lift,1,9,"o");bar(-21,40-lift,9,2,"o")
	bar(-20,42-lift,7,7,"R");bar(-19,42-lift,5,6,"a")
	bar(-18,43-lift,3,4,"y");bar(-21,49-lift,9,1,"g")
	bar(15,37-lift,5,10,"p")
	for j in 3:bar(16,38-lift+2*j,3,1,"t")

func paint(node,who,feet,t,height,fade=0.,pose="idle",calm=false,ghost=false):
	var tex=frame(who,t,false,calm,pose)
	var scale_factor=height/60.
	var origin=(feet-Vector2(24,59)*scale_factor).round()
	if fade<=0. and not ghost:
		node.draw_texture_rect(tex,Rect2(origin,Vector2(48,60)*scale_factor),false)
		return
	for y in range(0,60,3):
		var f=smoothstep(.0,.49,fade*.49+fade-.94*(1.-y/60.))
		if f<1.:
			var ink=Color(.67,1.24,1.46,(.93-.64*smoothstep(32.,59.,y))*(1.-f)) if ghost else Color(1,1,1,1.-f)
			node.draw_texture_rect_region(tex,Rect2(origin+Vector2(0,y)*scale_factor,Vector2(48,3)*scale_factor),Rect2(0,y,48,3),ink)
	for j in 46:
		var q=clampf((fade-fposmod(.618*j,1.)*.48)*2.,0.,1.)
		if q<=0. or q>=1.:continue
		var a=Vector2(sin(4.1*j)*(7+21*q)+q*6,-height*fposmod(j*.31,1.)-24*q)
		var ink=Color("a66986" if who=="Maniningil" else "a2e3da")
		ink.a=.22*sin(q*PI)
		node.draw_circle((feet+a).floor(),2+6*q,ink)
		ink.a*=2.
		node.draw_rect(Rect2((feet+a).floor(),Vector2(3,2)),ink)
