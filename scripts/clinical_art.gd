extends Node2D
# Pixel props drawn at the floor contact. A standard door clears a 52 px adult.
const Ink="223646"
const Pale="e8efe6"
const Steel="78969d"
const Teal="387779"
const Brass="efc17b"
var kind=""
var variant=0
var clock=0.
var open=0.
var lit=true

func r(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func box(x,y,w,h,c):
	r(x,y,w,h,Ink)
	r(x+1,y+1,w-2,h-2,c)
	r(x+2,y+1,w-4,1,Color(c).lightened(.29))
	r(x+1,y+h-3,w-2,2,"17273833")
func dot(x,y,radius,c):
	draw_circle(Vector2(x,y),radius,Color(c))
func label(s,y,w=60):
	box(-w*.5,y,w,15,"245960")
	draw_string(ThemeDB.fallback_font,Vector2(-w*.5,y+11),s,HORIZONTAL_ALIGNMENT_CENTER,w,9,Color("fff2ce"))
func _draw():
	match kind:
		"door":
			box(-26,-62,52,62,Steel)
			box(-22,-59,44,57,"cad8d3")
			r(-21,-20,42,12,Teal)
			box(-14,-47,28,21,"7ca9b6")
			for i in 4:r(-13,-43+i*4,26,1,"d8e6db")
			r(9,-26,10,3,Ink)
			r(10,-26,9,1,Brass)
			label(["CR","SERVICES","STAIRS","POLICE"][variant],-72)
		"curtain":
			r(-3,-132,5,132,Ink)
			r(-2,-130,2,128,Pale)
			var h=roundi(19+111*open)
			for i in range(0,h,4):
				var dx=roundi(sin(i*.13+open*3.))
				r(-9+dx,-h+i,18,5,"254b5b")
				r(-8+dx,-h+i,15,4,Teal)
				r(-6+dx,-h+i,4,4,"8fcac1")
				r(-1+dx,-h+i,4,4,"58a59d")
			box(-10,-6,21,6,Steel)
			r(8,-7,3,12,Brass)
		"cabinet":
			box(-29,-47,58,47,"92b2ad")
			for x in [-26,1]:
				box(x,-44,25,29,"416170")
				for j in 2:
					for i in 4:
						var y=-39+j*13
						var px=x+3+i*5
						r(px,y,4,8,Pale)
						r(px,y-1,4,2,["a44a49","6cc1bb",Brass][(i+j)%3])
						r(px,y+3,4,2,"5b8691")
					r(x+1,-31+j*13,23,2,"bfcabd")
				draw_line(Vector2(x+4,-22),Vector2(x+17,-43),Color("dffffc44"),3)
				box(x,-14,25,11,Pale)
				r(x+8,-11,9,2,Ink)
		"vase":
			for i in 5:
				var px=4*i-8
				var py=-21-((variant+i*7)%6)
				draw_line(Vector2(0,-9),Vector2(px,py),Color("3d743d"),1)
				r(px-2,py+6,4,2,"568c44")
				for p in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
					draw_circle(Vector2(px,py)+p*2,2,Color(["ffefc0","ca5370","f79b74","a794d3"][variant%4]))
				dot(px,py,1,Brass)
			box(-4,-12,9,12,"9ccbd3")
			r(-2,-11,2,7,Pale)
			r(-5,-13,11,2,Ink)
		"token":
			var c=["9dbccd","cf787a",Brass,"80bca4"][variant%4]
			match variant%6:
				0,1:
					box(-9,-13,18,13,"734d3b")
					r(-7,-11,14,9,c)
					dot(-2,-8,3,"725446")
					r(-4,-7,5,4,"f8dfba")
					if variant%6==1:dot(4,-6,3,Teal)
				2:
					box(-8,-5,18,5,c)
					r(-6,-3,14,2,Pale)
					box(-10,-9,17,5,Teal)
					r(3,-10,2,6,Brass)
				3:
					box(-5,-17,10,17,c)
					r(-3,-19,6,3,Ink)
					r(-3,-13,2,9,Pale)
				4:
					for x in [-5,5]:dot(x,-12,4,"a86b42")
					dot(0,-8,8,"b67a50")
					dot(0,-5,4,"eacb97")
					for x in [-3,3]:dot(x,-9,1,Ink)
				5:
					box(-10,-12,20,12,"814635")
					box(-8,-10,9,8,Ink)
					for i in 3:r(-7,-9+2*i,6,1,Steel)
					dot(5,-6,3,Brass)
					r(-6,-20,1,8,Pale)
		"scope":
			r(-10,-39,20,11,"123339")
			var k=int(clock*18)%20
			for j in 20:
				var v=([0,0,-2,2,-4,1,0,0,0,0][j%10] if lit else 0)
				if posmod(k-j,20)<16:r(j-10,-33+v,1,1,"adffb3" if lit else "d77b6b")
			r(7,-26,3,2,"87faad" if lit else "ee5743")
		"sink":
			box(-22,-67,44,36,Steel)
			box(-19,-64,38,30,"abd3d9")
			for i in 14:r(-16+i,-38-i,2,3,Pale)
			box(-16,-29,32,28,Teal)
			box(-24,-33,48,11,Pale)
			box(-14,-32,28,8,"8bb2ba")
			r(-2,-41,4,13,Ink)
			r(0,-41,7,3,Steel)
			box(15,-40,6,10,"e29582")
		"toilet":
			box(-16,-38,32,20,Pale)
			box(-10,-22,20,22,"a4b9bc")
			r(7,-35,6,3,Steel)
			box(-17,-24,34,14,Pale)
			box(-12,-22,24,9,"91b1b8")
			r(-7,-19,14,4,"678e9a")
		"tank":
			for x in [-35,30]:box(x,-40,6,40,Steel)
			for i in 7:
				box(-46+i*2,-32-i*10,92-i*4,14,"417999")
				r(-32+i*2,-30-i*10,6,9,"86b4c4")
			box(-15,-99,30,9,Steel)
			box(-50,-104,8,98,Steel)
			r(-48,-100,26,5,"8fa3a3")
			label("H₂O",-64,37)
		"generator":
			box(-57,-55,114,50,"487f73")
			box(-53,-52,61,42,Ink)
			for i in 7:r(-50,-49+i*5,55,2,Steel)
			box(14,-48,36,27,"38515c")
			for i in 3:dot(21+10*i,-41,4,Pale)
			for i in 4:r(20+i*7,-33,4,4,Brass if i==1 else "86edab")
			box(-61,-10,122,10,"596a69")
			r(-48,-70,11,15,Ink)
			r(-47,-70,6,15,Steel)
		"cold":
			for x in [-53,1]:
				for j in 3:
					var y=-74+j*24
					box(x,y,53,24,"96a8a8")
					box(x+4,y+5,45,14,Steel)
					r(x+18,y+9,19,4,Ink)
					r(x+18,y+9,19,1,Pale)
					r(x+37,y+14,7,8,"f4dbb8")
		"machine":
			box(-10,-71,20,71,Steel)
			box(-29,-64,58,45,Pale)
			box(-24,-59,48,34,"446673")
			for i in 7:r(-21,-55+i*4,42,1,"6695a6")
			box(-14,-48,28,16,Steel)
			dot(0,-40,7,Ink)
			dot(0,-41,4,"68c0c1")
			r(-28,-7,56,7,Steel)
		"lamp":
			r(-2,-85,4,54,Steel)
			for side in [-1,1]:
				draw_line(Vector2(0,-70),Vector2(23*side,-48),Color(Ink),5)
				dot(23*side,-48,17,Ink)
				dot(23*side,-48,15,Steel)
				for i in 6:
					draw_circle(Vector2(23*side,-48)+Vector2.from_angle(i*TAU/6.)*9,4,Color("fff6c8"))
		"wheel":
			for x in [-11,11]:
				dot(x,-10,11,Ink)
				dot(x,-10,9,Steel)
				dot(x,-10,7,"18242f")
				for i in 5:
					draw_line(Vector2(x,-10),Vector2(x,-10)+Vector2.from_angle(clock*3+i*TAU/5)*8,Color(Steel),1)
			box(-13,-33,24,18,Teal)
			for x in [-12,10]:r(x,-38,3,16,Ink)
			box(-13,-20,27,8,"659594")
			r(6,-8,18,3,Steel)
		"lab":
			box(-45,-25,90,25,Teal)
			box(-48,-30,96,7,Pale)
			for i in 6:
				var x=-38+i*6
				box(x,-46,5,16,"bee3e5")
				r(x+1,-39,3,8,"dc8476" if i%2 else "69abb6")
			r(-41,-37,41,3,Brass)
			box(7,-54,32,24,Pale)
			box(10,-51,25,13,"28556a")
			for j in 5:r(12+4*j,-41-j,2,2+j,"85e0bd")
		"crates":
			for i in 3:
				var x=-35+(i%2)*36+11*int(i==2)
				var y=-24-23*int(i==2)
				box(x,y,35,24,"bb8e5f")
				r(x+14,y+1,6,22,"e7c18e")
				r(x+4,y+9,8,7,"f4e2c4")
