extends RefCounted
## Hand-pixelled cast. Each pose is generated once, including the two changes of form.
const NAMES=["Rosa","Pilo","Dado","Selya","Paz","Mando","Nita","Igo","Ramon","Ang Tagalunod","Luz","Ramon","Luz","Luz","Belen","Ang Tagalunod","Ang Tagalunod"]
const LINES=[
	"Ibilang mo ako. Walo kami sa bangka. Bakit pito lang ang nasa talaan?|Count me too. There were eight of us on the boat. Why does the list stop at seven?",
	"Dalawampu't apat ang tatak sa resibo. Timbangin mo ang sako. May gumagalaw sa loob.|The receipt says twenty-four. Weigh the sack. Something is moving inside.",
	"Tatlong hudyat. Kapag pumula ang mga ilaw, takbo sa tarangkahan!|Three blasts. When the lights turn red, run for the gate!",
	"Kapit sa tubo. May hangin sa ilalim ng mga bula. Huwag kang lilingon.|Hold on to the pipe. There's air under the bubbles. Don't look back.",
	"Walo ang plato. Bawat sindi ng kandila, may isang uuwi.|Eight plates. Each time you light a candle, someone comes home.",
	"Ako ang nagbantay sa pantalan. Hindi ako ang pumirma sa pahina disisiyete.|I stood watch on the pier. That's not my signature on page seventeen.",
	"Unahin ang bilang ng pasahero. Isunod ang huling pahina ng salaysay.|Count the passengers first. Then look at the last page of the statement.",
	"Mababa, mataas, saka gitna. Iyan ang tunay na tawag ng saklolo.|Low, high, then middle. That's the real call for help.",
	"Umakyat ka sa parola. Sundan mo ang ilaw hanggang makita mo ang bangka ko.|Climb the lighthouse. Follow the beam until you see my boat.",
	"Burahin mo ang mga pangalan, at makakauwi kang mag-isa.|Erase their names, and I'll let you go home alone.",
	"Tay, naririnig mo ba ako? May tao pa sa ilalim ng bangka!|Papa, can you hear me? Someone is still under the boat!",
	"Hindi kita iniwan, anak. Hinanap kita hanggang sa huling alon.|I never left you, my child. I looked for you until the very last wave.",
	"Narinig mo, Tay? Walong pangalan. Kasama na ako.|Did you hear that, Papa? Eight names. They remembered me.",
	"May tiket na tayo, Tay. Sabay na tayong umuwi.|We have our tickets now, Papa. Let's go home together.",
	"Tingnan mo ang pirma sa talaan ng parola. Kapag umilaw ulit, pakinggan mo ang radyo.|Check the signature in the lighthouse log. When the light comes back on, listen to the radio.",
	"Kaya mo bang pigilan ang dagat?|Can you hold back the sea?",
	"Kahit ikaw, kakaladkarin ko pababa.|I'll drag you down with them."
]
const LORE=[
	"Tagasingil sa pantalan. Tinutumbasan ng isang ilaw ang bawat pasaherong kinalimutan.|The pier clerk lights a lantern for each forgotten passenger.",
	"Tagapasan ng kargamento. Huwag tumigil kapag tumama sa 24 ang timbangan.|A porter pinned under the freight. Keep moving once the scale reads 24.",
	"Mekaniko. Nakakulong ang sigaw niya sa mga ngipin ng makina.|The mechanic's scream is trapped in the teeth of the gears.",
	"Anak na naghahanap ng singsing. Sundan ang mga bulang iniiwan niya.|She still searches for her ring. Swim through the bubbles she leaves.",
	"Tagapagluto sa baryo. Kabisa pa niya ang ayos ng mga plato.|The village cook remembers where everyone sat at her table.",
	"Bantay sa pantalan. May ibang gumamit ng kanyang pirma sa ulat.|The dock guard's name was forged on the report.",
	"Kahera sa munisipyo. Itinago niya ang huling pahina sa likod ng resibo.|A treasury clerk who hid the last page behind a receipt.",
	"Tagatunog ng kampana. Tatlong nota ang babala niya sa laot.|The bell ringer sent a three-note warning out to sea.",
	"Bangkero at ama ni Luz. Bawat ikot ng ilaw, hinahanap pa rin niya ang anak.|Boatman and father of Luz. He searches every sweep of light for his child.",
	"Nabuo sa mga pangalang binura. Iwasan ang salpok, alon at ulan ng kawit.|Born of erased names. Watch for the rush, the wave and the rain of hooks."
]
const COATS=["e48d67","b89b63","e9ba51","5cb9da","d07ba5","6c91cc","58bd98","baa0dc","5ad5c1","ce557b"]
var cache={}

func frame(i,t,phase=0):
	var beat=int(t*6)%6
	var key=i*100+phase*10+beat
	if not cache.has(key):cache[key]=weave(i,beat,phase)
	return cache[key]

func weave(i,b,phase):
	var img=Image.create(36,42,false,Image.FORMAT_RGBA8)
	var coat=Color(COATS[i])
	var ink=Color("0b1426")
	var sea=Color("6cbcbf")
	var pearl=Color("d8fff0")
	var trim=Color("ffdf99")
	var shade=coat.darkened(.58)
	var lift=[0,1,2,2,1,0][b]
	var r=func(x,y,w,h,col):img.fill_rect(Rect2i(x,y,w,h),col)
	# Torn hems, sleeves and the pale fringe of surf under the coat.
	for j in 7:
		var h=5+(j*5+b+i)%6
		r.call(8+j*3,29,2,h,Color(sea,.44))
		r.call(8+j*3,26,3,h,shade)
		r.call(8+j*3,25,1,h,coat)
	r.call(9,18,18,13,ink)
	r.call(11,18,14,12,shade)
	r.call(13,18,9,11,coat)
	r.call(17,18,2,13,shade)
	for j in 3:r.call(19,21+j*3,1,1,trim)
	for side in [-1,1]:
		var arm=18+side*10
		r.call(arm-2,19,5,9-lift,ink)
		r.call(arm-1,19,3,7-lift,coat)
		r.call(arm-1,26-lift,2,4,sea)
		r.call(arm-1,26-lift,1,2,pearl)
	# Sailcloth seams and the iridescent undersides of wet sleeves.
	for side in [-1,1]:
		var x=18+side*10
		r.call(x-1,20,2,1,coat.lightened(.32))
		r.call(x-1,24-lift,3,1,shade)
		r.call(x,28-lift,2,2,sea.darkened(.3))
		r.call(x-1,28-lift,1,1,pearl)
		r.call(17+side*5,21,1,8,coat.darkened(.24))
		for j in 4:r.call(17+side*(j+1),21-j,2,1,trim)
	var hair=11 if i in [0,3,4,6,9] else 5
	r.call(10,6,16,6+hair,ink)
	r.call(12,4,12,16,ink)
	r.call(11,9,14,7,sea)
	r.call(13,10,10,8,pearl)
	r.call(15,17,6,2,sea)
	for j in [13,20]:
		r.call(j,11,3,4 if b!=4 else 1,ink)
		if b!=4:r.call(j+1,12,1,2,trim if i==9 else sea)
	r.call(17,16,2,1,ink)
	var dark=Color("24354a")
	# Cheek shadows, ears, lids and salt streaks.
	r.call(11,6,14,2,dark)
	r.call(14,4,7,1,coat.darkened(.66))
	for side in [-1,1]:
		var x=17+side*7
		r.call(x,12,2,3,sea.darkened(.28))
		r.call(x,12,1,2,sea)
		r.call(17+side*6,9,2,3,dark)
		r.call(17+side*5,15,2,2,sea)
		r.call(17+side*3,10,2,1,sea.darkened(.31))
		r.call(17+side*5,11,2,1,ink)
		if b!=4:
			r.call(17+side*4,12,1,1,pearl)
			r.call(17+side*4,14,1,1,dark)
			if i in [0,3,4]:r.call(17+side*4,15,1,3,Color("70ddea"))
		if hair>6:
			for j in 6:
				r.call(17+side*(7+j%3),12+j*2,1,2+lift,dark)
	r.call(17,14,1,1,sea)
	r.call(16,17,1,1,sea.darkened(.3))
	r.call(19,17,1,1,sea.darkened(.3))
	match i:
		0: # straw hat and ticket sash
			r.call(5,7,26,3,shade)
			r.call(7,7,22,1,trim)
			r.call(12,3,12,4,coat)
			for j in 10:r.call(22-j,20+j,2,1,trim)
		1:
			r.call(9,6,18,4,coat)
			r.call(9,8,18,1,trim)
			r.call(6,9,5,2,shade)
			for j in [13,21]:r.call(j,19,2,11,ink)
		2:
			r.call(10,4,16,6,coat)
			r.call(8,8,20,2,trim)
			r.call(16,3,4,6,shade)
			r.call(17,5,2,3,pearl)
			r.call(10,24,16,2,trim)
		3:
			for j in [8,24]:
				r.call(j,10,4,16-lift,ink)
				r.call(j,12,1,11-lift,sea)
			r.call(7,26-lift,3,2,trim)
		4:
			r.call(14,1,8,5,ink)
			r.call(11,6,14,2,coat)
			r.call(13,22,10,9,pearl)
			r.call(15,24,6,3,sea)
		5:
			r.call(8,3,20,4,coat)
			r.call(10,7,16,3,shade)
			r.call(17,4,3,3,trim)
			r.call(20,21,3,3,trim)
		6:
			r.call(9,5,6,4,coat)
			r.call(15,6,3,2,trim)
			r.call(12,11,12,1,shade)
			r.call(12,15,12,1,shade)
			r.call(15,19,6,4,pearl)
		7:
			r.call(8,5,4,13,shade)
			r.call(24,5,4,13,shade)
			r.call(11,3,14,5,shade)
			r.call(14,1,8,3,coat)
			r.call(17,21,2,7,trim)
			r.call(15,23,6,2,trim)
		8:
			r.call(10,4,16,4,coat)
			r.call(9,7,15,3,shade)
			r.call(13,16,10,2,dark)
			r.call(15,18,6,2,ink)
			r.call(16,17,4,1,sea)
			r.call(12,14,1,3,dark)
			r.call(23,14,1,3,dark)
			r.call(15,5,5,1,pearl)
			r.call(17,4,1,3,trim)
			for j in [22,26,30]:r.call(12,j,12,1,pearl)
		9:
			r.call(9,7,18,3,coat)
			r.call(12,15,12,5,ink)
			for j in 4:r.call(14+j*2,15,1,2+lift,pearl)
			for side in [-1,1]:
				for j in range(2+phase*2):
					r.call(17+side*(8+j),8-j,2,3,trim)
					r.call(16+side*(10+j),21-j+lift,3,5+j,shade)
					r.call(17+side*(10+j),20-j+lift,1,4,coat)
			for j in 5:
				for side in [-1,1]:
					r.call(17+side*(5-j),9+j,2,2,ink)
					r.call(17+side*(5-j),8+j,2,1,trim)
					r.call(17+side*(5-j),19+j,2,2,Color("6f2244"))
					r.call(17+side*(4+j),23+j,2,1,trim)
			r.call(13,12,3,1,Color("ff6951"))
			r.call(20,12,3,1,Color("ff6951"))
			if phase==3:
				r.call(16,5,4,4,trim)
				r.call(17,6,2,2,ink)
	return ImageTexture.create_from_image(img)

func paint(c,i,p,t,h,phase=0):
	var at=(p-Vector2(0,round(2*sin(t*2.6+i)))).round()
	var hue=Color(COATS[i])
	for j in 4:c.draw_circle(at-Vector2(0,h*.54),h*(.36+j*.077),Color(hue,.044))
	c.draw_texture_rect(frame(i,t,phase),Rect2(at.x-round(h*.43),at.y-h,round(h*.86),h),false)
