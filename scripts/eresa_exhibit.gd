extends Control
## Small, unfiltered evidence studies at 2x. Characters and controls use the game's own theme.
const PAPER=Color("e5cf9e")
const BRASS=Color("e6b363")
const BLUE=Color("619bc4")
const INK=Color("101e29")
const MINT=Color("86e3c7")
const SHADE=Color("91694e")
const PEARL=Color("fff2d4")
const WOOD=Color("563840")
var case_id=0
var sequence=[]
const NOTES=["Do","Re","Mi","Fa","Sol","La","Si"]
const BLACK=[0,1,3,4,5]
const BASS=[0,2,4,5,7,9,11]
const HANDS_ON=[0,1,2,3,4,5,6,7,8,9]
const COUNTS=[1,4,7,4,3,12,7,4,4,4]
var cursor=0
var pad=false
var menu=false
var drag_item=-1
var hand=Vector2.ZERO
var book
var answer
var hint
var down=false
var grab=Vector2.ZERO
var time=0.
var onset=0.
var hour=12
var spin=0.
var target=0.
var inclination=0.
var pushed=-1
var wait=0.
var solved=false
var torn=false

func begin(owner,number):
	book=owner
	case_id=number
	name="Evidence"
	custom_minimum_size.y=160 if case_id in HANDS_ON else 124
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if case_id in HANDS_ON else Control.CURSOR_ARROW
	texture_filter=TEXTURE_FILTER_NEAREST
	set_process(case_id in HANDS_ON)

func instructions():
	match case_id:
		0:return book.t("Pindutin ang kampana. Hawakan nang kalahating segundo para sa mahabang tunog.","Tap the bell. Hold half a second for a long ring.")
		1:return book.t("Piliin ang bakas. Hilahin ang tamang tali sa gitna o pindutin ito.","Choose the track. Pull the right ribbon to the middle or tap it.")
		3:return book.t("Pindutin ang mga titik sa salamin sa tamang ayos.","Touch the letters on the glass in the correct order.")
		7:return book.t("Tukuyin ang may hawak ng susi at ang tinakpan ng tinta.","Find the key holder, then the part hidden by ink.")
		9:return book.t("Gamitin ang mga bagay sa altar sa tamang pagkakasunod.","Use the objects on the altar in the correct order.")
		2:return book.t("Tugtugin sa piyano o gamitin ang mga numerong 1 hanggang 7.","Play the keys or use the numbers 1 to 7.")
		4:return book.t("Pindutin ang mga resibo ayon sa oras.","Select the receipts in time order.")
		5:return book.t("Igalaw ang kamay ng orasan, saka bitawan. Puwede rin ang kaliwa, kanan at Enter.","Drag the hour hand and release. Or use Left, Right and Enter.")
		6:return book.t("Pindutin ang dalawang lapida na kulang sa ukit.","Select the two graves missing from the carving.")
		8:return book.t("I-drag ang globo sa bawat direksiyon o gamitin ang mga arrow key.","Drag the globe once per direction or use the arrow keys.")
	return ""

func repaint():
	var data=book.D.LOCKS[case_id]
	var words=[]
	for j in data[2].size():
		if j>=sequence.size():words.append("   ?   ")
		elif sequence[j]>=data[1].size():words.append("×")
		else:words.append(book.p(data[1][sequence[j]]))
	answer.text="     /     ".join(words)
	queue_redraw()

func _process(delta):
	time+=delta
	if wait>0.:
		wait-=delta
		if wait<=0.:queue_redraw()
		if wait<=0.:
			pushed=-1
			if solved:
				set_process(false)
				book.unlock(case_id)
				return
	var before=spin
	spin=lerpf(spin,target,minf(1.,delta*10.))
	inclination=move_toward(inclination,0.,delta*11.)
	if case_id in [0,8] or down or wait>0 or absf(spin-before)>.01:queue_redraw()

func play(j):
	if solved or not book.ready() or case_id!=book.x.n:return
	if j<0:return
	var fx=book.g.mission.sounds
	if case_id==2:
		var semis=BASS[j] if j<7 else BASS[BLACK[j-7]]+1
		fx.play("eresa_piano",-3,pow(2.,semis/12.))
	elif case_id==0:fx.play("bell145",-3,1.34 if j==0 else .8)
	elif case_id==4:fx.play("paper",-5)
	else:fx.play("knock",-8,1.18)
	if case_id==8:
		target+=[0,1,-1,0][j]*1.55
		if j==0 or j==3:inclination=6 if j==0 else -6
	pushed=j
	wait=.23
	if torn:
		torn=false
		hint.text=instructions()
		hint.add_theme_color_override("font_color",book.g.MINT)
	sequence.append(j)
	var goal=book.D.LOCKS[case_id][2]
	if sequence.size()==goal.size():
		if sequence==goal:
			solved=true
			wait=.44
			hint.text=book.t("Tama. May sumasagot…","Something answers…")
		else:
			torn=true
			sequence=[]
			hint.text=book.t("May mali. Balikan ang pahiwatig at subukan ulit.","Something is off. Check the clue and try again.")
			hint.add_theme_color_override("font_color",Color("ffad86"))
	repaint()

func select_object(n):
	match case_id:
		6:grave(n)
		5:submit_clock()
		_:play(n)

func pad_event(e):
	if e.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]:return false
	book.g.ext.input.device=e.device
	var b=e.button_index
	if b==JOY_BUTTON_Y and e.pressed:
		menu=not menu
		down=false
		if not menu:book.g.get_viewport().gui_release_focus()
		elif get_parent().get_child(-1).get_child_count()>0:get_parent().get_child(-1).get_child(0).grab_focus()
	elif menu:return false
	pad=not menu
	if solved:return true
	if not torn:
		hint.text=book.t("D-pad  Galaw    A  Gamitin    Y  Menu    B  Isara","D-pad  Move    A  Use    Y  Menu    B  Close") if pad else book.t("Y  Bumalik sa palaisipan","Y  Back to puzzle")
		if pad and case_id==0:hint.text=book.t("A  Pindutin o hawakan nang 0.5s    Y  Menu    B  Isara","A  Tap or hold for 0.5s    Y  Menu    B  Close")
	var dirs=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN]
	if e.pressed and b in dirs:
		var d=-1 if b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP] else 1
		if case_id==2:
			var order=[0,7,1,8,2,3,9,4,10,5,11,6]
			cursor=order[posmod(order.find(cursor)+d,12)]
		elif case_id==8:cursor=dirs.find(b)
		elif case_id==5:hour=posmod(hour-1+d,12)+1
		else:cursor=posmod(cursor+d,COUNTS[case_id])
	if b==JOY_BUTTON_A:
		if case_id==0:
			if e.pressed:
				down=true
				onset=time
			elif down:
				down=false
				play(1 if time-onset>=.5 else 0)
		elif e.pressed:select_object(cursor)
	queue_redraw()
	return true

func keyboard(e):
	if e is InputEventJoypadButton:return pad_event(e)
	if not case_id in HANDS_ON or not e is InputEventKey:return false
	if e.echo:return false
	if pad and not torn:hint.text=instructions()
	pad=false
	menu=false
	if case_id==0 and e.keycode==KEY_SPACE:
		if e.pressed:
			down=true
			onset=time
		elif down:
			down=false
			play(1 if time-onset>=.5 else 0)
		return true
	if not e.pressed:return false
	var arrows=[KEY_UP,KEY_RIGHT,KEY_LEFT,KEY_DOWN]
	if case_id==8 and e.keycode in arrows:play(arrows.find(e.keycode));return true
	if case_id==5:
		if e.keycode in arrows:
			hour=posmod(hour-1+(1 if e.keycode in [KEY_UP,KEY_RIGHT] else -1),12)+1
			queue_redraw()
			return true
		if e.keycode==KEY_ENTER:submit_clock();return true
	var n=e.keycode-KEY_1
	if n>=0 and n<7 and case_id not in [5,8]:
		if case_id==6:grave(n)
		elif n<book.D.LOCKS[case_id][1].size():play(n)
		return true
	return false

func grave(n):
	var j=book.D.LOCKS[6][1].find("ACIMPRS"[n])
	play(j if j>=0 else 5)

func wind_clock(pt):
	if pt.length()<4:return
	hour=posmod(roundi(atan2(pt.x,-pt.y)*6./PI)-1,12)+1
	queue_redraw()

func submit_clock():
	var k=[4,6,8,12].find(hour)
	play(k if k>=0 else 4)

func _gui_input(e):
	if solved or case_id not in HANDS_ON:return
	if e is InputEventMouseMotion:
		if down:
			hand=(e.position-size*.5)/2.
			if drag_item>=0:queue_redraw()
			var p=(e.position-size*.5)/2.
			if case_id==5:wind_clock(p)
			if case_id==8:
				spin=target+(p.x-grab.x)*.04
				inclination=clampf((p.y-grab.y)*.3,-7,7)
				queue_redraw()
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	accept_event()
	if pad or menu:
		menu=false
		pad=false
		if not torn:hint.text=instructions()
	var p=(e.position-size*.5)/2.
	if e.pressed:
		if p.length()>36. and case_id in [0,5,8]:return
		grab=p
		onset=time
		down=true
		match case_id:
			1,3,7,9:
				var j=floori((p.x+136)/68.)
				if j>=0 and j<4 and absf(p.y)<=33 and absf(p.x-68*j+102)<31:
					hand=p
					drag_item=j
					queue_redraw()
			2:
				var key=floori((p.x+105.)/30.)
				if key<0 or key>=7 or absf(p.y)>30:return
				if p.y<5:
					for j in 5:
						if absf(p.x+75-30*BLACK[j])<8:play(7+j);return
				play(key)
			4:
				var j=roundi(p.x/80.)
				if absi(j)<=1 and absf(p.x-j*80)<33 and absf(p.y)<31:play(j+1)
			5:wind_clock(p)
			6:
				var j=roundi(p.x/38.)
				if absi(j)<=3 and absf(p.x-38*j)<16 and absf(p.y)<24:grave(j+3)
	elif down:
		down=false
		match case_id:
			1,3,7,9:
				if drag_item>=0 and (grab.distance_to(p)<18 or p.length()<34):play(drag_item)
				drag_item=-1
				queue_redraw()
			0:play(1 if time-onset>=.5 else 0)
			5:
				wind_clock(p)
				submit_clock()
			8:
				var d=p-grab
				if d.length()>=9:
					if absf(d.x)>absf(d.y):play(1 if d.x>0 else 2)
					else:play(0 if d.y<0 else 3)

func piano():
	box(-113,-36,226,73,WOOD)
	box(-110,-33,220,66,INK)
	box(-110,-36,220,2,BRASS)
	for j in 7:
		var x=-105+j*30
		var off=3 if pushed==j else 0
		box(x,-30+off,29,60,BRASS if off else PAPER)
		box(x+1,-26+off,26,51,MINT if off else PEARL)
		box(x+1,27+off,27,2,SHADE)
		label(x+14,21+off,NOTES[j])
	for j in 5:
		var x=-83+BLACK[j]*30
		box(x,-30,16,36,INK)
		box(x+2,-28,12,29,Color("364450") if pushed!=7+j else MINT)
		box(x+2,1,12,2,BLUE)
		box(x+1,-28,1,26,Color("576772"))

func clock_face():
	draw_circle(Vector2.ZERO,39,WOOD)
	draw_circle(Vector2.ZERO,37,BRASS)
	draw_circle(Vector2.ZERO,35,SHADE)
	draw_circle(Vector2.ZERO,32,PAPER)
	draw_arc(Vector2.ZERO,20,0,TAU,48,SHADE)
	for j in 12:
		var pos=Vector2.UP.rotated(TAU*j/12)
		draw_line(pos*30,pos*32,INK)
		label(roundi(pos.x*25),roundi(pos.y*25+3),str(12 if j==0 else j))
	var hand=Vector2.UP.rotated(hour*TAU/12.)
	draw_line(Vector2.ZERO,Vector2(0,-20),SHADE,2)
	draw_line(-hand*5,hand*19,INK,3.)
	draw_circle(hand*18,2,WOOD)
	draw_circle(Vector2.ZERO,4,INK)
	draw_circle(Vector2.ZERO,2,BRASS)
	for side in [-1,1]:
		for j in 7:
			box((52+j*8)*side-4,14-j*3,8,13+j*3,WOOD)
			box((52+j*8)*side-4,12-j*3,8,2,SHADE)
			box((52+j*8)*side-4,12-j*3,7,1,BRASS)

func globe():
	draw_arc(Vector2(0,-4),31,-2.3,1.72,36,BRASS,2.)
	box(-4,26,8,8,BRASS);box(-19,34,38,3,SHADE);box(-14,32,28,2,BRASS)
	var rotation=spin+.06*sin(time)
	for j in range(-13,14):
		for i in range(-13,14):
			var r=(i*i+j*j)/178.
			if r>1.:continue
			var z=sqrt(1.-r)
			var lat=j-inclination
			var lon=atan2(float(i)/13.,z)+rotation
			var land=sin(lon*4.+lat*.31)+.77*cos(lat*.63-lon*2.)+.73*sin(lon*7.+lat*.13)
			var ink=Color("8bb682") if land>.33 else Color("356d95")
			if absf(lat)>11:ink=PEARL
			elif absf(sin(lon*4))<.13 or posmod(roundi(lat),6)==0:ink=ink.lightened(.15)
			box(i*2-1,j*2-5,2,2,ink.darkened(clampf(.32-.38*z+i*.025,0.,.62)))
	draw_arc(Vector2(0,-4),27,0,TAU,60,BRASS)
	label(-55,0,book.t("K","W"),PAPER);label(55,0,book.t("S","E"),PAPER)

func desk_item():
	match case_id:
		0:
			var tilt=sin(time*8.)*(.25 if down else .035)
			draw_set_transform(size*.5,tilt,Vector2(2,2))
			draw_circle(Vector2(0,-23),8,SHADE)
			draw_circle(Vector2(0,-23),4,INK)
			draw_circle(Vector2(0,16),6,BRASS)
			for j in 34:
				var w=13+roundi(10.*pow(j/33.,3))
				box(-w,j-20,2*w,1,SHADE)
				box(-w+3,j-20,w+3,1,BRASS)
				box(-w+6,j-20,3,1,PEARL)
			for i in [-16,-12,9,13]:box(-20 if i>0 else -15,i,40 if i>0 else 30,2,BRASS)
			box(-24,14,48,3,PAPER)
			box(-32,31,64,3,WOOD)
			if down:box(-32,31,64*minf((time-onset)*2.,1.),3,MINT)
		2:piano()
		4:
			for j in 3:
				var x=(j-1)*80
				paper(x-30,-29,60,58)
				for k in 5:box(x-24+10*k,-30,4,2,INK)
				label(x,-3,["21:00","20:00","17:10"][j])
				label(x,14,book.p(book.D.LOCKS[4][1][j]))
				box(x-23,18,32,1,SHADE)
				draw_circle(Vector2(x+21,21),5,Color("9f4541"))
				if j in sequence:label(x+21,24,str(sequence.find(j)+1),PEARL)
		5:clock_face()
		6:
			for j in 7:
				var x=-114+j*38
				var selected=book.D.LOCKS[6][1].find("ACIMPRS"[j]) in sequence
				box(x-15,-13,30,36,INK)
				draw_circle(Vector2(x,-11),14,INK)
				draw_circle(Vector2(x,-11),12,MINT if selected else PAPER)
				box(x-12,-12,24,33,MINT if selected else PAPER)
				box(x-9,-8,18,24,WOOD)
				box(x-14,19,28,3,SHADE)
				box(x-17,22,34,3,INK)
				label(x,7,"ACIMPRS"[j],PEARL)
				box(x-1,-19,2,9,SHADE);box(x-4,-16,8,2,SHADE)
				box(x+7,17,3,5,BRASS)
				box(x+8,15,1,3,PEARL)
		8:globe()


func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func label(x,y,content,color=INK):
	draw_string(ThemeDB.fallback_font,Vector2(x-33,y),content,HORIZONTAL_ALIGNMENT_CENTER,66,9,color)

func paper(x,y,w,h):
	box(x+2,y+2,w,h,WOOD)
	box(x,y,w,h,PAPER)
	box(x,y,w,1,PEARL)
	box(x+w-5,y,5,4,BRASS)
	for i in 3:box(x+4,y+6+4*i,w-10-3*(i%2),1,SHADE)

func _draw():
	draw_set_transform(size*.5,0,Vector2(2,2))
	box(-169,-40,338,80,INK)
	box(-167,-39,334,78,Color("122936"))
	for side in [-1,1]:
		for j in 6:
			box(side*(159-3*j),-1-j,1,3+2*j,Color("31535b"))
	if case_id in [1,3,7,9]:
		for j in 4:
			var at=Vector2(j*68-102,0)
			if j in sequence:draw_circle(at,27,Color("24444a"))
			if j==drag_item:at=hand.clamp(Vector2(-138,-8),Vector2(138,8))
			item(j,at.round())
			if j in sequence:label(j*68-102,36,str(sequence.find(j)+1),MINT)
	else:desk_item()
	if pad:
		draw_set_transform(size*.5,0,Vector2(2,2))
		var dx=[0,68,30,68,80,0,38,68,0,68][case_id]
		var x=(cursor-(COUNTS[case_id]-1)*.5)*dx
		if case_id==2 and cursor>=7:
			draw_rect(Rect2(-84+30*BLACK[cursor-7],-31,18,38),Color("ffda83"),false,2)
		elif case_id==8:
			label(86,4,book.p(book.D.LOCKS[8][1][cursor]),MINT)
		else:
			var span=mini(29,dx*.46) if dx else 43
			draw_rect(Rect2(x-span,-34,2*span,69),Color("ffda83"),false,2)
			box(x-3,31,6,3,MINT)

func item(j,at):
	var x=at.x
	var y=at.y
	if j==pushed or j==drag_item:draw_circle(at,26,Color("7f5c3a"))
	match case_id:
		1:
			if j<2:
				for side in [-1,1]:
					var u=x+side*7
					var h=y+side*6
					draw_circle(Vector2(u,h-5),6,WOOD if j==0 else SHADE)
					box(u-4,h-3,8,11,WOOD if j==0 else SHADE)
					box(u-5,h+8,10,4,INK)
					if j==1:
						for q in 4:draw_circle(Vector2(u+side*(q*3-4),h-13+q),2 if q==0 else 1,PAPER)
					else:
						for q in 3:box(u-4,h-5+q*3,8,1,PAPER)
			else:
				for k in 22:
					var h=y-5+roundf(sin(k*.4)*4)
					box(x-22+k*2,h,2,11,BLUE if j==2 else INK)
					box(x-22+k*2,h,2,2,MINT if j==2 else WOOD)
				if j==2:label(x,y+2,"LUZ",PEARL)
		3:
			for r in [24,22,20,18]:draw_circle(at,r,[WOOD,BRASS,INK,Color("416274")][int((24-r)*.5)])
			for q in 8:box(x-13+q,y-q,2,1,MINT)
			draw_string(ThemeDB.fallback_font,at+Vector2(-11,7),"ZLUS"[j],HORIZONTAL_ALIGNMENT_CENTER,22,19,PEARL)
			draw_line(at+Vector2(9,-17),at+Vector2(5,-7),SHADE)
		7,9:
			if case_id==9 and j==3:
				draw_circle(at+Vector2(0,-8),9,BRASS)
				draw_circle(at+Vector2(0,-8),5,INK)
				box(x-2,y,5,20,BRASS);box(x+2,y+12,7,4,BRASS);box(x+2,y+18,5,3,PAPER)
			elif case_id==7 and j>=2:
				paper(x-19,y-20,38,40)
				label(x,y+6,"17/8" if j==2 else "Luz",WOOD)
				for q in 10:box(x-14+3*q,y+7+sin(q)*2,4,4,INK)
			else:
				var who=["Tomas","Isabel"][j] if case_id==7 else ["Isabel","Maniningil","Luz"][j]
				var tex=book.cast.frame(who,time)
				draw_texture_rect_region(tex,Rect2(x-15,y-22,30,32),Rect2(9,0,30,32))
				label(x,y+21,book.p(book.D.LOCKS[case_id][1][j]),PAPER)
