extends Node2D
## Metal grates under the water, with little jets of foam above it during a surge.
var grates:Array[Vector2]=[]
var foam:Node2D
var depth:=0.
var moment:=0.
var step:=-1

func install(w):
	name="Kanal"
	z_index=-19
	w.add_child(self)
	var curb:=28 if w.design else 23
	for x in [87,233,455,601]:
		for side in [-1,1]:grates.append(Vector2(x,round(w.street_y(x))+curb*side))
	foam=Node2D.new()
	foam.z_index=2
	foam.draw.connect(surge)
	add_child(foam)

func update(seconds:float,rain:float):
	var tick:=int(seconds*16.)
	if tick==step:return
	step=tick
	moment=seconds
	var full:=smoothstep(1.65,2.98,rain)
	if full>0. or depth>0.:foam.queue_redraw()
	depth=full

func _draw():
	for p in grates:
		draw_rect(Rect2(p-Vector2(14,3),Vector2(28,7)),Color("242735"))
		draw_rect(Rect2(p-Vector2(13,2),Vector2(26,5)),Color("67717b"))
		for j in 8:
			draw_rect(Rect2(p+Vector2(j*3-11,-2),Vector2(2,5)),Color("1d2731"))
		draw_line(p-Vector2(13,3),p+Vector2(13,-3),Color("92948a"))
		for d in [-12,12]:draw_rect(Rect2(p+Vector2(d,0),Vector2.ONE),Color("c4b9a2"))

func surge():
	if depth<.01:return
	for i in grates.size():
		var p:=grates[i]
		var side:=1. if i%2==0 else -1.
		var pressure:=depth*(.76+.22*sin(moment*3.6+i*7.))
		for j in 20:
			var u:=fposmod(moment*(1.12+.31*sin(j))+j*.618+i*.36,1.)
			var jet:=Vector2(sin(j*8.3+i)*(9.+u*6.),side*u*10.-sin(u*PI)*(2.+j%6))
			foam.draw_rect(Rect2((p+jet*pressure).round(),Vector2(1+j%3,1)),Color(.79,.91,.89,pressure*(1.-u)))
