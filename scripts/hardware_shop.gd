extends Node2D

const I="251e29"
const H="ffe6a7"
const G="e6a850"
const T="1b4246"
const L="6d9992"
const W="96512e"
const W2="cb8145"
const R="bc543a"
const N="364054"
const S="a5b9b4"
const X="ede4c5"
const glyph={
"A":"0e11111f111111","B":"1e11111e11111e","C":"0f10101010100f","D":"1e11111111111e","E":"1f10101e10101f","F":"1f10101e101010",
"G":"0f10101711110f","H":"1111111f111111","I":"0e04040404040e","J":"0702020212120c","K":"11121418141211","L":"1010101010101f",
"M":"111b1515111111","N":"11191513111111","O":"0e11111111110e","P":"1e11111e101010","Q":"0e11111115120d","R":"1e11111e141211",
"S":"0f10100e01011e","T":"1f040404040404","U":"1111111111110e","V":"11111111110a04","W":"1111111515150a","X":"11110a040a1111",
"Y":"11110a04040404","Z":"1f01020408101f","-":"0000000e000000"
}
var cash=false
var rng=RandomNumberGenerator.new()
func b(x,y,w,h,c):
	draw_rect(Rect2(int(x),int(y),int(w),int(h)),Color(c))
func frame(x,y,w,h,c,border=I):
	b(x,y,w,h,border)
	b(x+1,y+1,w-2,h-2,c)
func trim(x,y,w,h,c,hi,lo):
	frame(x,y,w,h,c)
	b(x+1,y+1,w-2,1,hi)
	b(x+1,y+2,1,h-3,hi)
	b(x+2,y+h-2,w-3,1,lo)
	b(x+w-2,y+1,1,h-3,lo)
func txt(cx,y,label,col=X,sz=1):
	var x=int(cx-(label.length()*6-1)*sz*.5)
	for a in label:
		if glyph.has(a):
			for j in 7:
				var n=glyph[a].substr(2*j,2).hex_to_int()
				for k in 5:
					if (n & (16>>k)):b(x+k*sz,y+j*sz,sz,sz,col)
		x+=6*sz
func oval(x,y,rx,ry,c):
	for i in range(-ry,ry+1):
		var r=roundi(rx*sqrt(maxf(0.,1.-float(i*i)/(ry*ry))))
		b(x-r,y+i,2*r+1,1,c)
func halo(x,y,r):
	for i in range(1,r,2):
		draw_circle(Vector2(x,y),i,Color(1,.73,.32,.023))
func dot(x,y):
	b(x,y,2,2,I)
	b(x,y,1,1,H)
func shadow(x,y,w):
	b(x+3,y-12,w+3,15,"38282f44")
	b(x-3,y-7,w+6,9,"2b222e50")
	b(x+1,y-4,w-2,5,"27233477")
	for i in 6:b(x+4+2*i,y-i-1,w,1,"3d2d3021")
func wood(x,y,w,h):
	trim(x,y,w,h,"905033","e3a35d","5d3830")
	for i in range(2,h-2,3):
		var start=rng.randi_range(2,w-6)
		b(x+start,y+i,mini(w-start-2,10),1,"693a2d")
func shelf(x,y,w):
	frame(x,y,w,6,"aa6138")
	b(x+1,y+1,w-2,1,"fdc279")
	b(x+1,y+4,w-2,1,"70402d")
	for j in [x+3,x+w-5]:dot(j,y+2)
func rail(x,y,w,col=T):
	trim(x,y,w,6,col,L,"1e2e35")
	for j in [3,w-5]:dot(x+j,y+2)
func label(cx,y,m,col=T):
	var w=m.length()*6+17
	var x=cx-floori(w*.5)
	trim(x,y,w,15,col,"daa95f","162533")
	dot(x+4,y+7)
	dot(x+w-6,y+7)
	txt(cx,y+4,m)
func room():
	rng.seed=23842
	b(0,38,688,346,"0b1420")
	for v in range(38,384,12):
		for u in range(-6,689,12):
			for k in 6:
				var p=u+int(v/12.)%2*6
				b(p+k,v+k,1,1,"101d29")
				b(p-k,v+k,1,1,"101d29")
				b(p+k,v+12-k,1,1,"101d29")
				b(p-k,v+12-k,1,1,"101d29")
	frame(47,39,594,321,"111421")
	frame(51,42,586,314,"493330")
	b(57,44,574,75,T)
	for x in range(57,630,9):
		b(x,45,8,69,["42645e","476763","42645f"][rng.randi_range(0,2)])
		b(x+1,47,1,63,"5d7970")
	wood(55,106,579,10)
	b(56,116,576,237,"726e61")
	for i in 10:
		for j in 24:
			var x=56+24*j
			var y=116+24*i
			var tint=["b5ad92","b7af95","bab297","bdb598","b6b097"][rng.randi_range(0,4)]
			frame(x,y,25,25,tint,"898475")
			b(x+1,y+1,23,1,"cfc5a8")
			b(x+1,y+2,1,22,"c3b99c")
			b(x+2,y+23,21,1,"a59e89")
			for n in 5:b(x+rng.randi_range(2,20),y+rng.randi_range(2,22),rng.randi_range(1,3),1,"866d5627")
			b(x,y,2,2,"746e5b")
	for i in 9:
		b(56,116+i*2,576,2,Color(0.13,.11,.18,.32-i*.034))
		for u in [56+i*2,630-i*2]:b(u,116,2,240,Color(.18,.11,.17,.26-i*.029))
	for x in [48,628]:
		wood(x,43,12,311)
		for y in [49,110,187,261,334]:
			trim(x-1,y,14,11,"40494b","80918a","32303a")
			dot(x+5,y+4)
	wood(48,40,592,8)
	for x in [48,383]:
		wood(x,350,257,8)
		b(x+2,349,251,1,"e6ae67")
	trim(305,349,78,7,"77766b","e2d0a5","46444a")
	for x in range(310,382,4):b(x,351,1,4,"535655")
	for x in [218,460]:
		wood(x,46,10,69)
		for y in [47,101]:rail(x-1,y,12)
	trim(234,51,220,29,"7d4931","f2c279","442839")
	frame(237,54,214,23,"17383d")
	b(238,55,212,1,"bb8b4c")
	b(238,75,212,1,"bb8b4c")
	txt(344,59,"EDDIE HARDWARE","051c25",2)
	txt(344,58,"EDDIE HARDWARE","ffe4a2",2)
	for cx in [250,438]:
		oval(cx,65,7,7,I)
		oval(cx,65,6,6,G)
		for k in range(-4,4):b(cx+k-1,65-k,3,2,T)
		b(cx+1,61,4,4,T)
		b(cx+3,61,2,2,G)
	for x in [254,434]:
		b(x-1,80,3,10,I)
		b(x,80,1,10,W2)
		trim(x-5,88,11,6,"ad663a",H,"6e4131")
		for i in 6:b(x-5-i,92+i,11+2*i,1,"5c3731" if i>4 else "c77840")
		oval(x,98,9,2,H)
		oval(x,100,4,3,"fff7d6")
		halo(x,99,25)
	for x in [274,377]:
		trim(x,88,37,27,"513a31","ba8654","493038")
		frame(x+3,91,31,21,"273336")
		for k in 3:
			for j in 2:
				trim(x+4+k*10,92+j*10,9,9,["915436","586560"][j],"c0925e","312c35")
				b(x+7+k*10,95+j*10,4,2,X)
	for x in [69,474]:
		shadow(x,138,145)
		frame(x,53,145,84,"593c31")
		for i in range(1,84,7):
			b(x+1,53+i,143,1,"724732")
			for xx in range(x+4,x+140,5):b(xx,55+i,1,1,"362831")
		for a in [x,x+139]:
			trim(a,53,6,85,T,L,"152831")
			for v in [57,94,131]:dot(a+2,v)
		shelf(x-1,52,147)
		shelf(x-1,116,147)
		rail(x-1,131,147)
		for i in range(8,136,22):trim(x+i,122,20,9,"835033","aa6740","52313a")
	for x in [70,478]:
		for y in [164,261]:
			b(x-3,y,145,71,"795a3321")
			for off in [1,72]:
				b(x-3,y+off,144,1,"ead49b")
			for off in [-3,140]:b(x+off,y,1,73,"ead49b")
	shadow(302,341,84)
	frame(302,316,84,25,"874532")
	frame(304,318,80,21,"8a4932","ecbd78")
	frame(306,320,76,17,"784331","d09553")
	for x in range(310,382,7):
		for s in range(-2,3):
			b(x+abs(s),328+s,1,1,"d39650")
			b(x-abs(s),328+s,1,1,"d39650")
	for x in [63,617]:
		for y in [170,262]:
			for i in range(7):
				b(x,y+8*i,8,8,"4c3b34")
				for j in 4:b(x+j,y+i*8+j*2,4,2,"d6ab5d")
	for x in [258,430]:
		for s in range(12):
			b(x-17+s*3,185,1,2,"8d866d")
	for j in 6:
		b(308+j*13,186,9,2,"d9ac5f")
		b(308+j*13,188,9,1,"9b7950")
func peg_wall():
	# Hand tools, laid out in pairs with custom silhouettes.
	for a in [0,1]:
		var x=84+a*19
		var y=69+a*4
		b(x-3,y+3,8,39,"34242b88")
		trim(x-2,y,5,38,W2,"fbc57e",W)
		trim(x-3,y+23,7,15,R,"f48a54","6b3533")
		trim(x-8,y+2,17,7,"8da0a2",X,N)
		frame(x-10,y+1,5,9,"9da9a5")
		b(x-9,y+2,3,2,X)
		for i in 5:b(x+6+i,y+i+3,3,2,S)
		b(x+1,y-1,2,3,N)
	for j in 2:
		var x=123+16*j
		var y=68+j*7
		trim(x-3,y+8,6,27,"84979b",X,N)
		oval(x,y+5,7,7,I)
		oval(x,y+5,6,6,S)
		b(x-2,y-2,5,9,"583c30")
		oval(x,y+35,5,5,I)
		oval(x,y+35,4,4,S)
		oval(x,y+35,2,2,"583c30")
		b(x-1,y+12,1,16,X)
	for i in 8:
		for side in [-1,1]:
			b(158+side*floori(i*.48)-2,76-i,4,3,S)
			b(158+side*(2+floori(i*.7))-2,80+3*i,5,5,I)
			b(158+side*(2+floori(i*.7))-1,80+3*i,3,4,"ed603c")
	oval(158,78,4,4,N)
	oval(158,78,2,2,X)
	for j in 3:
		var x=176+11*j
		trim(x-3,68,7,19,[R,"d59629","49867d"][j],H,"5c3836")
		b(x-1,71,1,11,H)
		b(x-2,87,4,21,I)
		b(x-1,87,2,20,S)
		b(x-2,104,4,5,N)
	for x in [488,499,510,521,533,544]:
		var h=rng.randi_range(35,53)
		var c=S if x>510 else "d2ccb2"
		trim(x,115-h,10,h,c,"f9e8c8","818584")
		oval(x+5,115-h,5,2,I)
		oval(x+5,115-h,4,1,"787a71")
		b(x+3,117-h,1,h-4,X)
		b(x+6,120-h,1,h-8,"251e2925")
	rail(486,94,71)
	for t in [494,536]: b(t,96,10,2,"f0cd7a")
	for x in [564,588]:
		for y in [72,99]:
			trim(x,y-4,11,20,S,X,"797c7e")
			trim(x+5,y+5,13,11,S,X,"797c7e")
			b(x+3,y+5,5,9,S)
			b(x+4,y+1,1,10,X)
			trim(x-2,y-6,15,6,"89918d",X,N)
			trim(x+15,y+3,6,15,"89918d",X,N)
	label(141,121,"KASANGKAPAN")
	label(546,121,"TUBO AT PVC")
func rack(x,y):
	shadow(x,y+66,134)
	frame(x,y,134,66,"382a2d")
	for side in [x,x+128]:
		trim(side,y-1,6,67,T,L,"0d2f39")
		for i in [3,30,61]:dot(side+2,y+i)
	for a in [y-2,y+25,y+51]:
		shelf(x-2,a,138)
	for j in range(x+6,x+125,12):
		b(j,y+57,11,7,W)
		b(j,y+57,1,7,W2)
	rail(x,y+61,134)
func paint(x,y,c):
	oval(x+2,y-1,10,2,"140f1988")
	frame(x-9,y-17,19,17,c)
	b(x-8,y-15,2,12,"fde5ae70")
	b(x+5,y-15,3,13,"50242666")
	b(x-8,y-11,16,6,X)
	b(x-2,y-10,4,4,c)
	b(x-7,y-16,1,7,S)
	b(x+6,y-16,1,7,S)
	frame(x-10,y-18,21,4,S)
	b(x-8,y-17,17,1,X)
	b(x-8,y-2,17,1,"8d9794")
	oval(x,y-16,9,2,I)
	oval(x,y-16,8,1,"d6d2b9")
	b(x-5,y-16,11,1,S)
	b(x-9,y-4,2,3,I)
	b(x+8,y-4,2,3,I)
	b(x-7,y-9,2,2,S)
	b(x+5,y-9,2,2,S)
	b(x-5,y-7,10,1,I)
	b(x-5,y-8,10,1,"8d806c")
	b(x-1,y-12,2,3,c)
	b(x-2,y-11,4,2,c)
	b(x-7,y-14,1,8,"ffffff6e")
func paint_shop():
	rack(76,167)
	var dyes=["d6922e","ab4933","3f7c74","4f7597","917281","5a719f","49816d","ae5237","ce8238","e3c75a"]
	for j in 10:paint(95+(j%5)*24,192+26*floori(j/5.),dyes[j])
	label(143,219,"PINTURA")
func coil(x,y,r,c,lit):
	oval(x,y+2,r+1,r,I)
	oval(x,y,r,r,I)
	for i in range(r-1,3,-4):
		oval(x,y,i,i,lit)
		oval(x,y+1,i-1,i-1,c)
		oval(x,y+1,i-3,i-3,"302a30")
	oval(x,y,3,3,"684633")
	oval(x,y,2,2,I)
	b(x-2,y-r,4,r-3,"513329")
	b(x-1,y-r,2,r-3,H)
	b(x-2,y+5,4,r-3,"513329")
	b(x-1,y+6,2,r-4,"d9b177")
func cable_shop():
	rack(478,167)
	b(485,171,120,47,"3a2a2b")
	for k in range(486,605,9):b(k,171,1,45,"4f3631")
	for i in 3:
		var x=505+40*i
		coil(x,189,17,["b34726","29524c","335171"][i],["f99444","65a18a","638ea9"][i])
		b(x+13,197,3,16,I)
		b(x+14,197,1,14,["e17c32","57a897","7ca7c1"][i])
		b(x+12,210,5,5,"afa896")
		b(x+13,215,1,2,I)
		b(x+15,215,1,2,I)
	b(476,192,2,6,"afa788")
	b(478,192,6,6,T)
	b(479,192,1,6,L)
	b(612,192,2,6,"afa788")
	b(606,192,6,6,T)
	b(607,192,1,6,L)
	shelf(476,217,138)
	label(545,219,"KABLE AT HOSE")
func sack(x,y,name_tag):
	oval(x+2,y,22,3,"17152277")
	trim(x-19,y-12,38,13,"b49e78","f5daa0","685146")
	b(x-17,y-11,33,8,"d8c399")
	for i in [x-14,x+10]:
		b(i,y-11,4,10,R)
		b(i+1,y-11,1,10,"ff9062")
	b(x-8,y-10,16,5,"54706b")
	b(x-6,y-8,12,1,X)
	if name_tag:b(x-4,y-6,9,2,"937958")
	for side in [-1,1]:
		for i in range(3):
			b(x+side*(16+i),y-12+i,1,1,"806449")
			b(x+side*(16+i),y-2-i,1,1,"987956")
		b(x+19*side,y-10,1,7,"d2bb93")
		b(x+20*side,y-9,1,5,I)
		b(x+14*side,y-5,2,1,"906e48")
		b(x+15*side,y-6,2,1,"ae9469")
	b(x-2,y-11,11,1,"ffe3a3")
	b(x-6,y-4,8,1,"977657")
	b(x-2,y-8,2,2,"d5e5c1")
	b(x-2,y-7,6,1,"e9c278")
func building():
	shadow(76,323,135)
	frame(77,305,133,19,"42302d")
	for j in range(78,209,10):b(j,306,8,9,W2)
	shelf(76,312,135)
	for i in [80,133,194]:wood(i,317,13,7)
	for j in range(3):
		for i in range(3 if j<2 else 2):sack(101+41*i+20*int(j==2),311-12*j,j==2)
	label(143,310,"SEMENTO")
func electricity():
	rack(478,254)
	for j in 5:
		var x=496+24*j
		var c=[G,H,X,"abcde4","ccdfd9"][j]
		oval(x,265,7,7,I)
		oval(x,265,6,6,c)
		b(x-4,268,9,4,c)
		b(x-3,261,3,3,"fffae0")
		frame(x-4,272,9,7,S)
		b(x-3,275,7,1,N)
		b(x-4,261,2,4,"ffffffcc")
		b(x-2,260,3,1,"ffffffcc")
		b(x-3,267,2,2,"986d4f")
		b(x+2,267,2,2,"986d4f")
		b(x-1,269,3,3,"986d4f")
		b(x+4,266,2,2,"7553314d")
		if j<=1:halo(x,265,17)
	for j in 12:
		var x=489+9*j
		var y=289 if j<7 else 291
		frame(x+1,y-2,5,3,S)
		frame(x,y,8,304-y,N if j<7 else R)
		b(x+1,y+1,6,4,W2 if j<7 else G)
		b(x+2,y+6,2,6,"ffffff4b")
		b(x+1,y+5,6,1,H)
		b(x+1,302,6,1,S)
	label(545,306,"ILAW AT BATERYA")
func counter():
	shadow(233,168,222)
	frame(233,128,222,39,"183336")
	for i in range(236,450,7):
		b(i,133,6,32,"2e5c5c")
		b(i,134,1,30,"527c70")
	rail(232,161,224)
	for x in [236,301,380,445]:
		trim(x,136,7,26,W,W2,"563139")
		dot(x+3,139)
		dot(x+3,157)
	trim(248,140,49,18,"203139",L,"132731")
	for k in 5:
		var x=250+9*k
		trim(x,143,8,11,"704639",W2,"422834")
		b(x+2,144,4,4,S)
		b(x+4,149,1,4,N)
	trim(388,140,52,18,"203139",L,"132731")
	for k in 4:
		var x=390+12*k
		oval(x+6,150,5,5,I)
		oval(x+6,149,5,5,["a34633","ddaa3a","39755e","446a7c"][k])
		oval(x+6,149,2,2,H)
		oval(x+6,149,1,1,"755443")
	trim(230,123,228,13,"c9874f","ffe295","945332")
	b(232,127,224,1,"e6aa66")
	b(231,132,226,2,"8b492d")
	label(344,141,"BAYARAN","7f422a")
	# Cash register with customer display, keypad and receipt.
	trim(249,119,41,11,N,S,"242531")
	frame(251,113,33,10,"526368")
	for j in 3:
		for k in 6:b(254+k*4,115+j*2,3,1,S if k!=5 else G)
	trim(250,98,35,17,N,"7c8a88","102533")
	frame(253,101,29,11,T)
	for j in range(258,279,5):
		b(j,104,3,5,"80d3b1")
		b(j+1,105,1,3,T)
	b(265,125,10,1,X)
	frame(303,119,22,10,"cbaa74")
	b(304,118,18,9,X)
	for j in [120,122,124]:b(306,j,11,1,"8c6b50")
	b(321,118,2,10,R)
	# small parts in open compartments
	for j in 3:
		var x=391+17*j
		frame(x,117,17,13,W)
		b(x+1,118,15,5,"56342f")
		for n in 8:
			b(x+rng.randi_range(2,13),rng.randi_range(117,122),2,2,[S,H,"c58c61"][j])
		b(x+1,124,15,1,W2)
		b(x+5,125,7,3,X)
	trim(365,116,12,11,"7a9e96",X,N)
	b(367,114,2,6,G)
	b(370,111,2,9,"df6036")
	b(374,113,1,8,I)
	# light and a slim service queue marker
	for x in [249,438]:halo(x,105,24)
func _draw():
	rng.seed=23842
	if cash:
		counter()
		return
	room()
	peg_wall()
	paint_shop()
	cable_shop()
	building()
	electricity()
