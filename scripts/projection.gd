extends Control
## Silent, looping projection. One drifting rescue boat crosses the river at first light.
var t=0.
var picture
func _ready():
	custom_minimum_size=Vector2(704,304)
	clip_contents=true
	picture=Node2D.new()
	add_child(picture)
	picture.scale=Vector2.ONE*2.
	picture.draw.connect(screen)
func _process(dt):
	t=fposmod(t+dt,14.)
	picture.queue_redraw()
func r(x,y,w,h,c):picture.draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func screen():
	var span=roundi(size.x*.5)
	var dawn=smoothstep(3.,11.,t)
	for i in 20:
		var band=Color("11213b").lerp(Color("8a8398"),i*.05)
		r(0,5*i,span,5,band.lerp(Color("f7b77a"),dawn*(.3+i*.032)))
	picture.draw_circle(Vector2(239,88-47*dawn),18,Color("ffdf9d"))
	for i in 19:
		var x=i*24-12
		var y=75-(i*29)%25
		r(x,y,23,26,"233449")
		r(x-2,y-3,26,3,"172639")
		for j in 3:r(x+3+j*6,y+4,4,6,"e5aa68" if i%3 else "638a94")
	r(0,88,span,63,"234857")
	for i in 58:
		var x=posmod(i*37,span)
		r(x+sin(t*2+i)*4,90+(i*17)%56,7+(i%7),1,"f1c488" if abs(x-231)<24 else "628493")
	var bx=roundf(lerpf(-95.,span+5.,t/14.))
	var by=109+roundf(2*sin(2*t))
	for j in 18:r(bx-25+j*4,by+7+(j%3),8,1,"7fafa8")
	for j in 3:
		var x=bx+18+j*18
		r(x-4,by-15,10,16,"142839")
		picture.draw_circle(Vector2(x,by-18),5,Color("132135"))
		r(x,by-19,5,5,"d39a6a")
		r(x+1,by-18,2,1,"332534")
		r(x-5,by-12,11,5,["cf814b","829e80","d6b778"][j])
	var pivot=Vector2(bx+34,by-8)
	picture.draw_line(pivot,pivot+Vector2(18*sin(t*3),22),Color("c5945a"),2)
	for i in 8:r(bx+i,by-2+i,76-2*i,1,"b47c4c" if i<2 else "162737")
	for j in 2:
		var y=j*145
		r(0,y,span,7,"131d27")
		for k in 34:r(k*13+posmod(int(t*14),13),y+1,6,4,"ac9877")
	r(0,0,span,152,Color(0.,.03,.06,1.-smoothstep(0.,1.,minf(t,14.-t))))
