extends "res://scripts/hardware_shop.gd"
# Aling Nena's store, at the game's normal 688 x 384 resolution.
const Leaf=preload("res://scripts/tubig.gd")
const Furn=preload("res://scripts/gamit.gd")
const DARK="30232c"
const WOOD="7d432d"
const MID="ae6035"
const SUN="efb868"
const PALE="ffdf99"
const INK="272032"
const AQUA="55afa0"
const GOLD="ffcb65"
const GREEN="1b514e"
const PACKS=["b83c33","d98d24","2e8b6c","467e9a","a95267","80913f","683d38","e7bb7b"]
const GLAZE=["ff8560","ffe372","76d6a1","9edbe0","f3a28b","d5d876","d19057","fff3c6"]
const DRINK=["75342b","40754f","bf6926","438b99"]
var part=""
var phase=0
var night=false
static func install(w):
	var items=[]
	# The main counter keeps Nena's existing three standing positions.
	for pair in [["house",-12],["rear",149],["left",245],["counter",222],["rice",223],["bread",303],["cool",300],["moving",224],["lights",389]]:
		var panel=new()
		panel.part=pair[0]
		panel.z_index=pair[1]
		w.add_child(panel)
		items.append(panel)
	for item in [["leaf",133,302,1.05],["orchid",562,302,.83],["snake",375,138,.81]]:
		var plant=Leaf.new("plant",item[0])
		plant.position=Vector2(item[1],item[2])
		plant.z_index=item[2]
		plant.scale=Vector2.ONE*item[3]
		w.add_child(plant)
		items.append(plant)
	Furn.put(w,"mat",344,331,0,0,"265554",.80,-3)
	var shade=ColorRect.new()
	shade.size=Vector2(688,384)
	shade.z_index=488
	shade.name="Oras"
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var paint=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code="""
shader_type canvas_item;
uniform float gabi=0.0;
float lightpatch(vec2 p,vec2 at,vec2 size){
	vec2 d=(p-at)/size;
	return exp(-dot(d,d)*1.9);
}
void fragment(){
	vec2 p=floor(UV*vec2(688.,384.));
	vec2 d=abs(p-vec2(344.,196.));
	float outside=max(d.x-243.,d.y-149.);
	float lamps=lightpatch(p,vec2(254.,72.),vec2(54.,65.))+lightpatch(p,vec2(432.,72.),vec2(54.,65.));
	float bread=lightpatch(p,vec2(229.,264.),vec2(93.,54.));
	float ref=lightpatch(p,vec2(543.,108.),vec2(60.,84.));
	float stalls=lightpatch(p,vec2(246.,176.),vec2(109.,91.))+lightpatch(p,vec2(470.,190.),vec2(118.,77.));
	float opening=lightpatch(p,vec2(344.,315.),vec2(65.,88.));
	float corners=smoothstep(-65.,4.,outside);
	float shade=clamp((.31+.13*corners-.42*lamps-.40*bread-.52*ref-.35*stalls)*gabi+.05*corners-.11*opening,0.,.53);
	COLOR=vec4(vec3(.015,.065,.19),shade*(1.-smoothstep(1.,10.,outside)));
}
"""
	shade.material=paint
	w.add_child(shade)
	return items
func _draw():
	rng.seed=8126
	match part:
		"house":house()
		"rear":rear()
		"counter":cashier()
		"rice":rices()
		"bread":pastries()
		"left":merienda()
		"cool":cold()
		"moving":motion()
		"lights":lights()

func strip(x,y,w,c,lit,shade):
	b(x,y,w,5,DARK);b(x+1,y+1,w-2,3,c);b(x+1,y+1,w-2,1,lit);b(x+2,y+3,w-3,1,shade)
func plank(x,y,w,h):
	trim(x,y,w,h,WOOD,"d78945","542e29")
	for j in range(2,h-2,2):
		for i in range(0,w-6,16):
			var p=rng.randi_range(0,7)+i+2
			if p>=w-3:continue
			b(x+p,j+y,min(rng.randi_range(3,14),w-p-2),1,["d28a4840","381c2444","4b293038"][j%3])
func top(x,y,w,h=10):
	plank(x,y,w,h)
	b(x+1,y+1,w-2,h-4,"c37c46")
	b(x+2,y+1,w-3,1,"f4bd73")
	for n in range(1,w-15,12):
		b(x+n+3,y+rng.randi_range(2,h-4),rng.randi_range(2,10),1,["8a4f3955","f0ba694f"][n%5%2])
	b(x+1,y+h-4,w-2,1,"ffc378");b(x+2,y+h-3,w-4,1,"975331")
func contact(x,y,w,d=10):
	for i in range(d+3,0,-2):
		b(x-floori(i*.45)+floori(i*.8),y-d-i*.18,w+i,d+i*.50,"20172c0b")
	b(x+2,y-5,w-2,7,"24172751");b(x+1,y-2,w-1,3,"231a2a70")
func linep(x,y,u,v,c):
	var a=maxi(1,maxi(abs(x-u),abs(y-v)))
	for j in a+1:b(roundi(lerpf(x,u,float(j)/a)),roundi(lerpf(y,v,float(j)/a)),1,1,c)
func bloom(x,y,rx,ry,c,amount):
	for j in range(9,0,-1):
		var col=Color(c)
		col.a=amount*.16
		oval(x,y,maxi(1,roundi(rx*j*.111)),maxi(1,roundi(ry*j*.111)),col)
func speck(x,y,w,h,n,palette):
	for i in n:b(x+rng.randi_range(0,w-2),y+rng.randi_range(0,h-1),rng.randi_range(1,2),1,palette[rng.randi_range(0,palette.size()-1)])
func house():
	b(0,0,688,384,"0b1826")
	for y in range(0,384,9):
		for x in range(0,688,18):
			var k=x+int(y/9.)%2*9
			if k>103 and k<580 and y>53 and y<345:continue
			linep(k,y,k+9,y+9,"122334");linep(k,y,k-9,y+9,"122334")
	frame(93,40,502,313,"402b2b","0d111f")
	b(99,48,490,77,"203536")
	for i in range(99,589,7):
		b(i,47,6,76,["29605b","2a5b56","315e58","325c56"][rng.randi_range(0,3)])
		b(i+1,48,1,70,"91b28a36")
		b(i+1,rng.randi_range(55,93),1,13,"1b383755")
	strip(99,93,490,"976443","c69859","512c2d")
	for i in range(100,588,9):
		b(i,98,8,22,"654338");b(i+1,98,1,22,"92613f")
	plank(96,116,496,10)
	b(97,124,493,224,"8b715d")
	for j in range(10):
		for i in 22:
			var x=102+22*i
			var y=126+22*j
			var c=["d2b58e","d4b890","d7bb95","cdb18b","d2b48b"][rng.randi_range(0,4)]
			if (i+j)%2==0:c=Color(c).darkened(.05)
			b(x,y,21,21,c)
			b(x+1,y,19,1,"edcea0");b(x,y+1,1,19,"e6c698")
			b(x+1,y+20,19,1,"7e52402d");b(x+20,y+1,1,19,"84594129")
			speck(x+2,y+2,18,16,9,["90684422","fff1b83d","84604116"])
			if (j==9 or i==1 or i==20 or j==0) and not (i in [9,10,11,12] and j==9):
				b(x+2,y+2,17,17,"91623f55");b(x+3,y+3,15,15,c)
				for side in [-1,1]:
					for k in 4:
						b(x+10+side*(k+2),y+9+k%3,1,2,"80584295")
						b(x+9+k%3,y+10+side*(k+2),2,1,"80584295")
				oval(x+10,y+10,2,2,"496860")
				b(x+10,y+10,1,1,"edc582")
			if i%2 and j%2:
				for k in 3:b(x-1-k,y+k-2,1+2*k,1,"9a725c")
				b(x-2,y+1,3,1,"9a725c");b(x-1,y+2,1,1,"9a725c");b(x-1,y,1,1,"d0ac7e")
	for i in 12:
		b(100+i,124+i*2,490-i*2,2,"21172a%02x"%maxi(1,95-9*i))
		for r in [99+i,588-i]:b(r,124,1,221,"452430%02x"%(70-6*i))
	for j in [208,458]:
		for n in 38:
			var x=j+floori(n*.65)
			for q in [0,27]:
				b(x+q,131+n*2,24,2,Color(1.,.83,.49,.085*(1.-n*.026)))
	for p in [[109,148,115],[221,147,73],[400,149,107],[514,150,62],[110,244,50],[179,222,130],[411,224,164],[170,303,120],[407,299,121]]:
		contact(p[0],p[1],p[2],15)
	for x in [95,582]:
		plank(x,43,11,305)
		for y in [49,116,238,337]:
			trim(x-1,y,13,9,"3c464a","8e8e77","252b32")
			dot(x+4,y+3)
	for x in [94,380]:
		plank(x,344,214,8)
		b(x+2,345,210,1,"e5a062")
	trim(308,344,72,9,"87664c","e1b576","573735")
	for x in range(311,378,4):b(x,347,2,4,"583c37")
	plank(94,40,500,8)
	b(102,48,484,4,"130f2180")
	for i in range(9):
		var d=2*i
		b(104,126+d,480,2,Color(.18,.08,.12,.17-i*.017))
		b(104,342-d,480,2,Color(.15,.04,.04,.13-i*.014))
	for x in [221,449]:
		for j in range(8):
			b(x-39+j*2,222+j,109 if x<300 else 166,1,Color(.12,.055,.11,.18-.022*j))
	b(102,52,484,4,"150e222e")
	for x in [110,213,467,569]:plank(x,46,7,76)
	for x in [254,432]:
		b(x-1,45,3,19,INK)
		trim(x-3,61,7,6,"765234","e7be76","402e2f")
		oval(x,70,5,7,DARK)
		oval(x,70,4,6,"ffb94e");oval(x,70,3,4,"fff5b4")
		for k in 6:
			b(x-4-k,64+k,9+2*k,1,DARK)
			b(x-3-k,64+k,7+2*k,1,["83ba95","417c6e","3e7568","2a5755","1f4848","14323a"][k])
		b(x-10,69,21,2,"392832");b(x-9,70,19,1,SUN)
		bloom(x,74,31,32,"ffb640",.34)
		b(x-3,71,7,2,"fff7bd")
	signage()
func signage():
	for x in [285,403]:b(x,47,2,9,INK)
	frame(269,55,150,35,"794c2e")
	trim(267,53,154,35,"86442d",PALE,"4a2526")
	trim(270,55,148,30,"154043","e2aa60","42292a")
	b(273,58,142,23,"1d4a46");b(275,59,138,1,"649175")
	b(275,80,138,1,"9e9059")
	for x in [275,413]:
		for y in [59,80]:dot(x-1,y)
		for p in range(-3,4):b(x-3+abs(p),69+p,7-2*abs(p),1,GOLD)
		b(x-1,68,3,3,"b66138")
	txt(345,65,"ALING NENA","35212a",2)
	txt(344,63,"ALING NENA","f0a04d",2)
	txt(344,62,"ALING NENA","fff0b6",2)
	trim(306,80,76,15,"893929","ffcc74","461c25")
	txt(344,84,"SARI-SARI","fff3bd")
	for x in [313,374]:b(x,87,2,2,GOLD)
func pane(x,y,w):
	plank(x,y,w,48)
	frame(x+3,y+3,w-6,41,"233b3b")
	for j in 3:
		for i in 6:
			var a=x+5+i*10
			var c=y+5+j*12
			b(a,c,9,11,["b3c798","89b69c","71a99a","598d83"][rng.randi_range(j,3)])
			b(a+1,c+1,7,1,"fce6a269");b(a+1,c+2,1,7,"faf0bb48")
			b(a,c+10,8,1,"325c5b96")
	b(x+33,y+2,4,41,WOOD);b(x+34,y+2,1,41,SUN)
	strip(x-3,y+44,w+6,MID,PALE,WOOD)

func tag(x,y,c=0):
	b(x+1,y+1,8,5,"28142091")
	b(x,y,8,5,["ffedae","f6c56f","e8dc9c"][c%3])
	b(x+1,y+1,1,3,"8a4330");b(x+4,y+2,2,1,"974025")
	for j in [3,5]:b(x+j,y+1,1,2+c%2,"503131")
func bottle(x,y,d,h=16):
	var c=DRINK[d]
	var s=["e09757","a9cc79","ffdd73","b2f7ef"][d]
	var a=["e13c30","7fa335","ff9c21","3283af"][d]
	b(x-2,y-h,5,h,"291f2a");b(x-3,y-h+4,7,h-5,DARK)
	b(x-1,y-h+1,3,h-2,c)
	b(x-2,y-h+5,5,h-7,c)
	b(x-2,y-h,5,2,a);b(x-1,y-h,2,1,PALE)
	b(x-1,y-h+2,1,3,s);b(x-2,y-h+5,1,h-7,"ffe19a70")
	b(x-2,y-9,5,5,a)
	b(x+1,y-h+4,1,2,"ffffbc81");b(x+2,y-8,1,5,"54233069");b(x-1,y-7,3,2,"ffeac4")
	b(x-2,y-6,1,1,PALE);b(x-1,y-2,3,1,s)
func tin(x,y,d):
	frame(x,y-10,9,10,PACKS[d])
	b(x+1,y-9,7,1,"e4cf94");b(x+1,y-8,1,6,GLAZE[d]);b(x+7,y-8,1,7,"3924376a")
	b(x+1,y-2,7,1,"d6af75");b(x+3,y-7,3,2,"ffdf98");b(x+2,y-6,5,1,"fff2b6")
	b(x+3,y-4,2,1,GLAZE[d])
	b(x+5,y-8,1,1,GLAZE[d]);b(x+2,y-3,4,1,"66253073")
	b(x+3,y-6,1,1,PACKS[d]);b(x+5,y-5,1,1,"fa9d41")
func packet(x,y,d,w=10,h=13):
	var c=PACKS[d]
	var a=GLAZE[d]
	frame(x,y-h,w,h,c,"47202a")
	b(x+1,y-h+1,w-2,1,a);b(x+2,y-h+2,1,h-5,"ffef9863")
	b(x+1,y-2,w-2,1,a);b(x+w-3,y-h+3,2,h-5,"2d172745")
	b(x+2,y-h+3,w-4,2,"fff2bc")
	b(x+3,y-h+5,w-6,1,"673536")
	b(x+3,y-5,w-6,2,a)
	if w>10:
		b(x+4,y-7,w-7,3,a);b(x+5,y-5,w-7,2,"f5c778")
		b(x+2,y-7,2,2,"baca64")
		b(x+6,y-9,3,3,"de5631");b(x+8,y-8,2,1,"f4e091")
		b(x+3,y-5,2,1,"b8392d");b(x+7,y-4,1,1,WOOD)
		b(x+w-2,y-h+5,1,h-7,"3517306c")
	for k in range(1,w-1,2):b(x+k,y-h+1,1,1,"622a2666")
	b(x+3,y-h+3,1,1,"dd802e");b(x+5,y-h+4,1,1,PACKS[d])
func chain(x,y,shade,num=4):
	b(x+4,y-3,2,num*10+4,WOOD)
	for k in num:
		var a=x+k%2
		packet(a,y+11+k*10,shade,9,11)
		b(a+2,y+4+k*10,1,2,"ffeaac")
	b(x+3,y-2,3,5,"ffcf75");b(x+5,y-2,1,4,WOOD)
func rack_base(x,y,w,h):
	plank(x+1,y+2,w-2,h-2)
	frame(x+4,y+4,w-8,h-10,"422830")
	for n in range(x+6,x+w-6,9):
		b(n,y+5,7,h-12,"673933")
		b(n,y+5,7,7,"24182266")
	for u in [x+1,x+w-6]:
		plank(u,y+2,5,h-2)
		dot(u+1,y+h-6)
	top(x-1,y,w+2,7)
	strip(x+4,y+h-7,w-8,MID,SUN,"4d2626")
func spine(x,y,w,marks):
	strip(x,y,w,"a35b36","fac577","5a2d2b")
	for u in marks:tag(x+u,y+1,u%3)
func pantry():
	rack_base(109,74,110,74)
	for i in 12:bottle(119+i*8,98,[0,0,1,1,2,1][int(i*.5)],16 if i<6 else 14)
	spine(113,98,102,[17,46,78])
	for i in 11:tin(114+i*9,117,[0,0,0,2,2,3,3,3,1,1,1][i])
	spine(113,117,102,[15,47,81])
	for i in 8:packet(115+12*i,141,[1,1,0,0,2,2,3,3][i],12,17-i%2)
	chain(109,81,1,4);chain(117,81,0,5)
func snacks():
	rack_base(401,75,104,74)
	for i in 7:packet(406+i*13,99,[4,4,3,3,5,5,1][i],13,16-i%2)
	spine(405,99,96,[17,43,66])
	for j in 2:
		for i in 6:
			var x=407+i*15
			var y=104+j*8
			var a=[2,2,0,0,1,1][i]
			frame(x,y,15,8,PACKS[a])
			b(x+1,y+1,13,1,GLAZE[a])
			b(x+4,y+3,6,2,PALE);b(x+2,y+2,1,4,GLAZE[a])
			b(x+10,y+5,3,1,"e5b655");b(x+6,y+3,1,1,"d68a2c");b(x+11,y+2,2,3,GLAZE[a]);b(x+2,y+5,5,1,"8a3042")
	spine(405,120,96,[11,42,69])
	for i in 10:tin(407+i*9,142,[3,3,4,4,4,7,7,7,6,6][i])
	chain(485,81,2,4);chain(494,81,1,5)
func icebox():
	var x=511
	trim(x+3,60,62,89,"36565d","c3d9c5","152c3a")
	trim(x,62,65,84,"238480","99dbbb","113646")
	trim(x+2,63,61,14,"214453","c2eee2","14313d")
	txt(543,66,"MALAMIG","dcffe8")
	frame(x+4,78,57,59,"1b4558")
	for i in range(3):
		var y=97+i*18
		b(x+5,y-17,55,14,"32667b");b(x+6,y-17,53,5,"458395")
		for j in 7:bottle(519+j*8,y,[0,1,2,3][(i*2+floori(j/4.))%4],15)
		strip(516,y,55,"79a8a7","bdeedb","334759")
	b(x+5,79,55,56,"78dfff24")
	for i in 51:
		b(x+7+i,130-i,2,1,"c4f6f65c")
		b(x+7+i,135-i,3,1,"c4f6f634")
	b(x+5,79,1,55,"9deee6");b(x+59,79,1,56,"77d0dc")
	b(x+6,79,53,1,"f1ffff");b(x+7,80,51,2,"94f4e8a0")
	b(x+31,78,3,58,"18303c");b(x+31,78,1,58,"70a7ae")
	trim(x+25,99,4,16,"b5d6c1",X,"5c7a89")
	for u in range(521,568,3):b(u,140,2,4,"192938")
	b(516,141,2,2,"abfaad")
	b(518,77,52,1,"9af8f8");b(518,78,52,2,"9df8ff65")
	b(518,126,9,5,"d8e2be");b(519,127,2,3,"ae5430");b(522,127,4,1,"2f5759");b(522,129,3,1,"347386")
	b(573,65,1,73,"98d5d281")
	bloom(543,81,43,20,"7fe3fd",.13)
func rear():
	pane(224,79,69)
	pantry()
	snacks()
	icebox()
	# Tear-off calendar and a small framed family portrait.
	frame(299,97,19,25,"eadcac","3b2426");b(300,98,17,5,"bb3e2c")
	b(303,99,10,1,"fff2ce");b(307,94,2,5,"453233")
	for j in 3:
		for k in 5:b(301+3*k,106+4*j,2,2,"8c4041" if k==0 else "5b5448")
	b(309,106,4,3,"c1583d")
	trim(126,56,23,16,"bd8449","f6d899","883e34");b(128,58,19,12,"b0c294")
	for i in 3:
		var x=131+i*6
		var y=63+i%2*2
		oval(x,y-1,2,3,DARK);b(x-1,y-1,3,3,"f1b66f");b(x-2,y+2,5,70-y-2,["88434b","365656","be8341"][i])
	for i in [178,466]:
		var u=i+3
		trim(u-29,59,58,15,"604031",SUN,WOOD)
		b(u-18,61,36,11,"394c45")
		txt(u,63,"DE LATA" if i<200 else "MERYENDA","ffe9bc")
	for z in [216,503]:
		for j in 4:
			var x=z+j%2*3
			b(x,47+6*j,1,7,"2a3b29")
			oval(x+(2 if j%2==0 else -2),51+6*j,3,2,"203c32")
			oval(x+(2 if j%2==0 else -2),50+6*j,2,2,"678441")
			b(x,49+6*j,2,1,"b4b85d")
func jar(x,y,col):
	oval(x,y,8,2,"2a192956")
	frame(x-7,y-13,15,14,"456365")
	b(x-6,y-12,13,11,"8c9981");b(x-5,y-9,11,8,"834931")
	for a in 3:
		for k in 3:
			var dx=x-4+k*4+(a%2)
			var dy=y-8+a*3
			b(dx-1,dy,3,2,PACKS[col]);b(dx,dy-1,2,2,GLAZE[col])
	b(x-6,y-2,13,1,"d2dbba");b(x-5,y-12,1,8,"f7ffce9d");b(x-4,y-11,1,2,"ffffe9")
	b(x+5,y-11,1,9,"fffcdf59")
	strip(x-6,y-16,13,"ad5134","ffc67a","622d2a")
func merienda():
	rack_base(110,172,51,73)
	for i in 4:packet(115+i*10,196,[2,2,3,3][i],10,15)
	spine(114,196,43,[12,28])
	for i in 4:
		var x=115+i*10
		trim(x,202,10,14,"ecd594" if i<2 else "c88a57","fff8cc","89462d")
		b(x+2,205,5,5,[GREEN,GREEN,R,R][i])
	spine(114,216,43,[10,25])
	for i in 5:tin(114+i*8,238,[1,1,0,2,2][i])
	chain(110,179,6,4);chain(119,179,1,3)
	trim(121,159,31,14,GREEN,SUN,"67332a");txt(136,162,"KAPE","ffeba9")
func cashier():
	plank(175,184,136,37)
	for x in [177,303]:plank(x,188,6,34)
	trim(181,189,124,26,"214244","f6bb6a","673429")
	for i in 9:
		packet(185+i*13,203,[3,1,0,2,7,7,4,6,5][i],12,12)
		var u=185+i*13
		frame(u,204,12,8,PACKS[[1,0,3,4,6,2][i%6]])
		b(u+1,205,10,1,"ffe7bb")
		b(u+2,207,8,2,PALE)
	b(183,191,120,22,"91dad732")
	for x in [185,226,269]:
		for j in 20:b(x+j,212-j,4,1,"ffffe534")
	b(183,203,119,1,"ffde99")
	for i in range(187,298,13):b(i,208,6,1,"ffdc75");b(i+2,207,6,1,"ffeacc")
	for x in [221,262]:plank(x,190,4,25)
	top(172,176,142,16)
	strip(174,215,138,MID,SUN,WOOD)
	for j in 3:jar(185+j*17,185,[4,1,2][j])
	# Open account book, red pen and a shallow change dish.
	frame(231,178,17,10,"7f3030")
	b(232,178,14,8,X);b(238,178,1,8,"bca775")
	for i in [180,182,184]:
		b(233,i,4,1,"878272");b(240,i,5,1,"958574")
	linep(246,176,244,184,R)
	oval(268,183,7,3,DARK);oval(268,182,6,2,"83b4a4");oval(268,182,4,1,"3b6562")
	b(266,181,2,1,PALE);b(270,182,2,2,GOLD)
	# Register and a small receipt roll.
	trim(278,177,27,10,"2e4a50","9cb8aa","152d36")
	trim(282,168,21,13,"45646a","acd0be","213744")
	frame(285,170,15,6,"122b34")
	for i in 4:b(287+i*3,172,2,2,"83ecc3")
	for i in 6:b(284+3*i,178,2,2,"fbdf93" if i==5 else "99b6ac")
	b(281,183,21,1,"0e2329");b(291,183,4,1,PALE)
	b(283,164,7,4,"f9eacb");b(285,165,4,1,"a4866d")
	# Nena's hot drink.
	oval(255,182,6,2,"7a452f");b(258,175,4,5,DARK);b(258,176,3,3,X)
	frame(251,173,9,9,"e2e2be")
	b(252,174,7,1,"613733");b(252,179,7,1,"4d9188")

func bin_rice(x,y,n):
	var cloth=["d9ae78","dfbe8b","c59865"][n]
	var band=["b84d39","317b6d","425f87"][n]
	oval(x+1,y,18,3,"331b2579")
	for j in 22:
		var hw=15+roundi(2*sin(j*.2))
		var u=y-21+j
		b(x-hw,u,hw*2+1,1,"392427")
		b(x-hw+1,u,hw*2-1,1,"96603f")
		b(x-hw+3,u,hw*2-7,1,cloth)
		b(x-hw+4,u,3,1,PALE)
		b(x+hw-6,u,3,1,"8248315f")
		for d in [-1,1]:b(x+d*(hw-6),u,2,1,band)
		if j in [8,14,19]:b(x-hw+2,u,7+j%5,1,"74422b85")
	oval(x,y-21,17,5,"492b27");oval(x,y-22,16,5,cloth)
	oval(x,y-22,15,4,"9b633e")
	oval(x,y-23,14,4,["ffedbe","fae3b2","e9b782"][n])
	oval(x,y-25,10,4,["fff4d4","ffedca","fac794"][n])
	for i in 46:
		var a=rng.randf()*TAU
		var r=sqrt(rng.randf())
		b(x+cos(a)*12*r,y-24+sin(a)*3*r,2,1,["fffcce","c6976375","fff9db"][i%3])
	trim(x-8,y-14,17,10,"f7dda6","fff1c2","c18747")
	b(x-6,y-12,12,2,band);b(x-5,y-9,9,1,"9f7b57")
	for i in [-1,1]:
		for j in range(2,9):
			b(x+i*(8+j),y-18+floori(j*.34),2,1,"fff2ae9d")
			b(x+i*(5+j),y-3-floori(j*.75),2,1,"7a443b8c")
		b(x+i*11,y-7,1,3,"ffdb85")
	b(x-9,y-1,18,1,"925030aa");b(x-7,y-4,14,1,"5a302848")
	b(x-7,y-19,14,1,"ffde8e")
	b(x-2,y-13,3,3,band);b(x-3,y-8,5,1,"ab7139")
	if n==1:
		for j in 3:linep(x+4+j,y-26,x+12+j,y-36,INK if j!=1 else "ccdfd0")
		oval(x+3,y-26,5,3,"4c5355");oval(x+4,y-27,5,3,"d1d8bd");oval(x+4,y-27,4,2,"718992")
func rices():
	plank(404,197,164,25)
	for i in 4:
		var x=409+i*39
		trim(x,201,37,17,"36625a","9aad78","204239")
		b(x+3,204,31,11,"224942")
		b(x+14,205,9,3,WOOD);b(x+15,205,7,1,SUN)
	top(401,189,170,13)
	strip(403,218,166,WOOD,MID,"492830")
	for i in 3:bin_rice(466+i*39,197,i)
	trim(412,193,33,5,"28615b",AQUA,INK)
	for j in 11:b(415+j*.42,193-j,26-j*.84,1,"28625c")
	trim(424,172,9,10,"778779",X,"394b58")
	oval(428,184,11,11,INK);oval(428,184,10,10,"38756a")
	oval(428,184,9,9,"e7ae5f");oval(428,184,8,8,"ffedbc")
	for j in 13:
		var a=PI*(.78+j*.12)
		b(428+roundi(7*cos(a)),184+roundi(7*sin(a)),1,1,DARK)
	b(426,188,5,1,"5a5148")
	for i in 5:b(411+2*i,168+i,35-4*i,1,["273344","a1bab2","54828b","496169","1c3341"][i])
	oval(428,168,17,2,"25303f");oval(428,168,16,1,"bfdbca")
	b(419,168,17,1,"6b8b92")
	# The lower panel carries a single label for the rice section.
	trim(470,203,47,15,"793023","eda55b","562937")
	txt(493,207,"BIGAS","fff0b9")
func loaf(x,y,k):
	var a=9 if k==2 else 6
	oval(x,y,a,4,"6b3328")
	oval(x,y-1,a-1,4,"b65b29")
	oval(x-1,y-2,a-2,3,"e79a41")
	oval(x-1,y-3,a-3,2,"ffce6b");b(x-a+2,y-3,2,2,"fff2a6")
	if k==2:
		for i in [-4,0,4]:linep(x+i,y-5,x+i+2,y-2,"ca7233")
	elif k==1:
		b(x-1,y-4,5,2,"b55529");b(x+1,y-3,3,3,"b34d26");b(x-2,y-1,4,2,"ffdf80")
	else:
		for i in 3:b(x-2+i*2,y-4+i%2,1,1,"fff3ba")
func pastries():
	plank(171,267,116,35)
	for u in [175,278]:plank(u,274,5,30)
	for u in range(184,275,6):
		b(u,277,3,22,"4d29287d");b(u+2,277,1,22,"ffca724f")
	strip(172,297,114,MID,SUN,WOOD)
	# Glazed bread case with sloping corners and aluminium runners.
	frame(171,254,116,30,"56312a")
	frame(175,249,108,7,"733a29")
	b(172,255,114,27,"533429")
	b(176,251,106,8,"84532d")
	for j in 2:
		var y=265+13*j
		b(174,y-9,110,9,"f2984033")
		for i in 8:
			if j==0 and i>=4:continue
			loaf(183+13*i,y-4,j if i<4 else 0)
		if j==0:
			for i in 3:loaf(237+18*i,y-4,2)
		b(173,y,112,2,"efd694");b(173,y+2,112,1,"834532")
	b(172,254,113,27,"a2dece17")
	for a in [177,219,249]:
		for j in 23:b(a+j,279-j,4,1,"fff7bd39")
	for a in [171,227,283]:trim(a,254,4,29,"628887","e4d59a","3e5052")
	strip(171,280,116,"9e6949","ffe5a1","623b30")
	top(173,247,112,8)
	b(177,254,104,1,"fff2a2")
	b(177,255,104,1,"fab35490")
	for m in range(3):
		var y=246+m%2
		var x=212+m*6
		b(x,y,5,4,"ac442c");b(x,y,5,2,"f3df9b");b(x+2,y,2,4,"ffeab2")
		b(x+2,y+2,2,2,"e78951")
	trim(196,284,66,14,"834231","f8bf69","4c2421")
	txt(229,287,"TINAPAY","ffefa2")
	# A woven tray of warm rolls and a pair of tongs.
	for i in 5:loaf(240+8*i,246-(i%2)*3,0)
	for i in 5:b(232+i,245+i,49-2*i,1,[DARK,SUN,"ba8444","8d4c2f",DARK][i])
	for i in range(236,277,4):b(i,247,2,1,"f1b667")
	for j in [0,1]:
		linep(181,251-j,205,251-j*4,"40242d");linep(181,250-j,205,250-j*4,"e7e6bc")
		b(204,249-j*4,4,2,"89a69c")
func jug(x,y):
	oval(x,y,11,2,"17182f55")
	frame(x-5,y-33,11,9,"4777a1")
	trim(x-5,y-34,11,4,"244b8b","7cb1db","243664")
	oval(x,y-24,11,5,"162f49")
	oval(x,y-24,10,5,"69b5cd")
	b(x-11,y-24,23,22,"1d3048")
	b(x-10,y-25,21,22,"3f78a6")
	b(x-9,y-25,16,22,"4897bc")
	b(x-6,y-25,8,22,"87bfd2")
	for j in range(y-24,y,6):
		b(x-10,j,21,2,"2b517a")
		b(x-8,j,15,1,"8acfe0")
	b(x-7,y-26,2,20,"daf3e595");b(x-4,y-27,5,1,"eaf2cf")
	b(x+5,y-21,1,16,"bbf8ff59")
	b(x-8,y-3,17,3,"1d3048");b(x-7,y-4,15,3,"2872a1")
	b(x-6,y-3,11,1,"72b8d4");b(x-4,y-28,7,1,"d9ede3")
	b(x+8,y-24,2,20,"143c6961")
	for j in range(-22,-5,6):
		b(x-8,y+j,2,1,"dbf6e4");b(x+3,y+j+1,1,1,"f4fbd5")
		b(x-9,y+j+1,19,1,"24426e57")
func crate(x,y,col):
	for j in 5:bottle(x+6+j*8,y-6,(col+int(j/3.))%4,17+j%2)
	trim(x,y-15,44,16,PACKS[col],GLAZE[col],"442536")
	for i in 5:
		b(x+3+8*i,y-11,6,6,"282b30")
		b(x+4+8*i,y-10,4,4,DRINK[(col+int(i/3.))%4])
	b(x+1,y-4,42,1,"643738")
	b(x+2,y-3,39,1,GLAZE[col])
	b(x+2,y-13,39,1,"54252b")
	for i in range(2,44,8):
		linep(x+i,y-11,x+i+6,y-5,PACKS[col])
		linep(x+i,y-5,x+i+6,y-11,PACKS[col])
	b(x+15,y-11,14,4,INK);b(x+16,y-10,12,2,"543030");b(x+16,y-7,12,1,GLAZE[col])
func cold():
	plank(403,282,126,16)
	for i in range(408,522,10):plank(i,284,9,10)
	top(402,278,128,9)
	crate(405,282,0);crate(406,263,2)
	for k in [466,493]:jug(k,282)
	b(506,279,19,5,"422d32")
	for i in 2:bottle(511+i*8,281,3,17)
	# Shade under the carrier and the plant.
	strip(402,295,127,WOOD,SUN,"402728")
func fan(x,y):
	b(x-2,y-17,5,8,"18343a")
	strip(x-7,y-18,15,"478a84","bae4b7","1b2835")
	oval(x,y,14,14,DARK);oval(x,y,13,13,"839782")
	oval(x,y,12,12,"27464a")
	for j in 3:
		var a=j*TAU/3+phase*TAU/18
		for i in range(2,11):
			var p=Vector2.from_angle(a+i*.04)*i
			var r=2 if i<5 or i>8 else 3
			oval(x+roundi(p.x),y+roundi(p.y),r,r,"73b9aa")
	for k in 12:
		var ray=Vector2.from_angle(k*TAU/12)*12
		linep(x,y,x+ray.x,y+ray.y,"b0ba956d")
	oval(x,y,4,4,INK);oval(x,y,3,3,"c38349");oval(x,y,2,2,"ffd582")
func motion():
	fan(344,116)
	var angle=-1.9+.65*sin(phase*TAU/12.)
	linep(428,184,428+6*cos(angle),184+6*sin(angle),"ac3025")
	b(427,183,3,3,"632a2b");b(428,184,1,1,SUN)
	for i in 2:
		for k in 6:
			var z=(12-phase%12+2*k+5*i)%12
			var x=253+i*3+roundi(1.5*sin(z*.6+i*2.))
			b(x,172-z,2,2,Color(1.,1.,.81,.57-.044*z))
	bloom(545,69,32,14,"a7fce9",.12+.04*sin(phase*TAU/12))


func lights():
	# Light in shop windows and the amber rim along the shelves.
	bloom(544,114,57,65,"72d8fc",.22 if night else .13)
	if night:
		b(227,82,63,39,"04244db0")
		for x in [254,432]:
			bloom(x,75,65,55,"ffb544",.30)
			bloom(x,74,22,26,"ffd26b",.33)
		bloom(238,190,86,71,"ffb753",.19)
		bloom(226,263,70,23,"ffb23d",.26)
		bloom(545,122,45,55,"9aeefa",.14)
		bloom(466,197,91,49,"ffbd46",.20)
	bloom(542,156,40,20,"84e5f9",.15)
	bloom(242,172,91,69,"ffad42",.09)
	bloom(464,184,80,43,"ffcd72",.09)
	bloom(229,266,68,36,"ffae27",.13)
	if not night:bloom(258,104,38,38,"ffe496",.13)
	for x in [254,432]:bloom(x,70,29,24,"ffce4b",.23)
