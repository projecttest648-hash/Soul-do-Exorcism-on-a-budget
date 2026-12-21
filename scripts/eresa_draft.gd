extends Node2D
# Window coordinates on the six 688 x 384 room sheets.
const WINDOWS=[
	[[79,46,38,66],[564,46,44,66]],[[316,46,56,78]],
	[[86,46,57,52],[370,42,50,67]],[[307,45,70,62]],
	[[336,47,32,58]],[[102,56,41,51],[206,56,38,51],[444,56,37,51],[546,56,41,51]]
]
const FLAMES=[Vector2(617,180),Vector2(579,219),Vector2(539,95),Vector2(544,182),Vector2(136,270),Vector2(289,83)]
var room=0
var now=0.
var feet=Vector2.ZERO
var wind=0.
var reduced=false
func update_room(t,p,amount,low):
	var dt=1./(9. if low else 18.)
	if absf(now-t)<dt:return
	now=t
	feet=p
	wind=amount
	reduced=low
	queue_redraw()

func rect(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func thread(a,b,c):draw_line(a.round(),b.round(),c,1.)
func window(x,y,w,h,n):
	var wave=sin(now*1.6+n*2.3)*.65+sin(now*2.5+n)*.32
	var color=Color("433449") if room in [0,2,5] else Color("244252")
	var width=mini(11,floori(w*.24))
	rect(x-4,y-2,w+8,2,Color("704f42"))
	for side in [-1,1]:
		var anchor=x if side<0 else x+w
		for row in range(0,h+6,2):
			var u=float(row)/h
			var swing=roundi((wave+wind)*(3.+wind*4.)*u*u+sin(u*6.-now*2.)*u)
			var span=width-roundi(3*sin(PI*u))
			var pos=anchor+swing+(0 if side<0 else -span)
			rect(pos+1,y+row+2,span+2,2,Color("0b112055"))
			rect(pos,y+row,span,2,color)
			rect(pos+2,y+row,2,2,color.lightened(.12))
			rect(pos+span-2,y+row,1,2,color.darkened(.35))
			if row>h-2:rect(pos,y+row,span,1,Color("94734f"))
		var a=Vector2(anchor-3*side,y-4)
		var b=a+Vector2(side*20,1)
		var c=a+Vector2(3*sin(now*.94+n),20)
		for j in 4:
			var end=b.lerp(c,j/3.)
			thread(a,end,Color("b5cfd54d"))
			if j==0:continue
			var prev=b.lerp(c,(j-1)/3.)
			for f in [.32,.63,.91]:
				var dip=a.lerp(end.lerp(prev,.5),f)+Vector2(0,1.4)
				thread(a.lerp(prev,f),dip,Color("bdd7da45"))
				thread(dip,a.lerp(end,f),Color("bdd7da45"))
		thread(c,c+Vector2(sin(now*1.8)*2,7+wave),Color("d9dcda44"))

func debris(at,kind):
	var x=at.x
	var y=at.y
	var wood=Color("60403c")
	var crack=Color("171a2b")
	var edge=Color("ae8051")
	rect(x-3,y+2,29,4,Color("080d1c70"))
	match kind:
		0: # a snapped picture frame
			rect(x,y-9,19,12,wood)
			rect(x+2,y-7,15,8,Color("303140"))
			rect(x+1,y-8,17,1,edge)
			rect(x+5,y-5,3,4,Color("8b7761"))
			thread(at+Vector2(13,-9),at+Vector2(10,3),crack)
			thread(at+Vector2(14,5),at+Vector2(25,-4),edge)
		1: # broken porcelain
			for j in 6:
				var p=at+Vector2(j*4,sin(j*3.6)*4)
				rect(p.x,p.y,4,2,Color("536a7e"))
				rect(p.x,p.y-1,2,1,Color("afb9ad"))
		2: # splintered stool on its side
			rect(x,y-8,6,12,wood)
			rect(x,y-8,2,11,edge)
			for u in [-7,0]:
				rect(x+5,y+u,10,3,wood)
				rect(x+5,y+u,9,1,edge)
			thread(at+Vector2(16,-2),at+Vector2(23,4),edge)
		3: # broken toy cart
			rect(x,y-6,18,6,Color("853d43"))
			rect(x+1,y-5,16,1,edge)
			for j in [3,23]:
				draw_circle(at+Vector2(j,1),3,crack)
				draw_circle(at+Vector2(j,1),1,edge)
		4:
			for j in 3:
				rect(x+j*4,y-4*j,16,4,Color("323b49"))
				rect(x+j*4,y-4*j+1,13,2,Color("94795c"))
			thread(at+Vector2(20,-9),at+Vector2(24,4),crack)
		5:
			rect(x+1,y,19,2,edge)
			rect(x+13,y-6,2,14,wood)
			rect(x+11,y-7,5,2,edge)
			rect(x-6,y-3,5,2,Color("b39c75"))

func _draw():
	# Split plaster and lichen follow each window jamb.
	for window_rect in WINDOWS[room]:
		var start=Vector2(window_rect[0]+window_rect[2]+2,window_rect[1]+6)
		for i in 8:
			var end=start+Vector2((4 if i%2==0 else -2),3+(i+room)%4)
			thread(start,end,Color("080e1beb"))
			thread(start+Vector2(1,0),end+Vector2(1,0),Color("77706055"))
			if i%3==2:thread(end,end+Vector2(6,-2),Color("101622"))
			start=end
		for i in 5:
			var h=5+(room*11+i*7)%17
			var x=window_rect[0]+window_rect[2]-i*3
			rect(x,window_rect[1],1,h,Color("273729"))
			rect(x-1,window_rect[1]+h-3,3,2,Color("485438"))
	for j in WINDOWS[room].size():
		var a=WINDOWS[room][j]
		window(a[0],a[1],a[2],a[3],j)
	debris([Vector2(78,183),Vector2(584,162),Vector2(92,175),Vector2(104,249),Vector2(84,148),Vector2(569,141)][room],room)
	var loc=FLAMES[room]
	var shadow=(feet-loc).normalized()
	for j in 6:
		var shift=shadow*(j*2.3+.55*sin(now*3.2)*j)
		draw_set_transform((feet+shift).round(),0,Vector2(1.,.34))
		draw_circle(Vector2.ZERO,10.-j,Color(.015,.025,.06,.16-.019*j))
	draw_set_transform(Vector2.ZERO)
	for j in (15 if reduced else 38):
		var u=fposmod(j*.376+now*(.03+.005*(j%4)),1.)
		var a=WINDOWS[room][j%WINDOWS[room].size()]
		var xx=a[0]+a[2]*.5+sin(j*12.8)*39+u*(344.-a[0])*.23+sin(now+j)*6
		var yy=77+u*176
		rect(xx,yy,1+j%2,1,Color(.82,.88,.87,.52*sin(u*PI)))
	if room==5:return
	for point in ([loc,Vector2(547,270)] if room==4 else [loc]):
		var q=point+Vector2(roundf(sin(now*9.4)*.84),0)
		rect(q.x-1,q.y-3,3,6,Color("eb9955"))
		rect(q.x,q.y-4+sin(now*8.),1,6,Color("ffedb2"))
