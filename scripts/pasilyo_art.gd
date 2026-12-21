extends "res://scripts/campo_santo.gd"
## The gate, lamps, flowers, paving and candle animation reuse the courtyard art.
static func add_part(parent,part:String,depth:int,at:=Vector2.ZERO):
	var node=new()
	node.name=part+str(depth)+"_"+str(int(at.x))
	node.kind=part
	node.position=at
	node.z_index=depth
	node.set_process(part=="Votive")
	parent.add_child(node)
	return node

func _draw():
	match kind:
		"Paths":paths()
		"North":north_gate()
		"South":
			for x in [93,390]:fence(x,205)
		"Votive":
			for i in wicks.size():fire(wicks[i],i)
		"Lamp":standard(Vector2.ZERO)
		"Ladder":ladder()
		"Hedges":
			for x in [37,651]:
				for j in 12:oval(x,370,118-7*j,560,"08233907")

func paths():
	# The three cross walks stop short of the trees. Paving is continuous at junctions.
	for y in [205,405,605]:
		pavers(116,y+10,24,3)
		for x in [178,510]:
			r(x-91,y-2,182,7,"373b2d61")
			r(x-90,y+5,180,2,"18281133")
			for i in 31:
				var dx=x-87+(i*37)%174
				grass(dx,y+9-i%3,i+y)
			for j in 20:
				grass(x-85+(j*43)%173,y+62+(j*7)%9,j+y)
		for x in [284,404]:
			for j in 11:grass(x-9+(j*13)%16,y-111+(j*19)%85,j+y)
			bush(x,y-18,8)
			for j in 4:
				bloom(x-5+j*3,y-20-(j*5)%7,["fff4bc","fad170","f5e6ce"][j%3])
	for y in [279,476]:
		for side in [-1,1]:
			for i in 5:
				var x=344+side*(92+i*31)
				var k=i+side+y
				bush(x,y+k%3*2,8+k%5)
				if i%2==1 or k%5==2:
					var petal=["f4af65","f6efd8","d96486","ffd581"][k%4]
					bloom(x-3,y-6,petal)
					bloom(x+2,y-9,"f9ebc9")
					bloom(x+5,y-5,petal)
	pavers(297,52,5,48)
	for x in [297,391]:
		r(x,54,1,658,"dac69a")
		for y in [215,415,615]:r(x,y-2,1,43,"baa987")
	for x in [292,394]:
		for i in 73:
			var y=122+(i*31)%519
			if (y-15)%200>44:grass(x-2,y,i)

func north_gate():
	for x in [93,390]:
		for dx in range(2,204,7):
			r(x+dx,56,3,27,"1a2a30")
			r(x+dx+1,56,1,24,"596766")
			r(x+dx-1,55,5,2,"4b5351")
			r(x+dx+1,53,1,3,"ab9e74")
		for dy in [61,73]:frame(x,dy,205,4,"4a5552")
		frame(x,79,205,9,"998b79")
		r(x+1,80,203,2,"ded1ae")
		for dx in [9,103,196]:
			frame(x+dx-5,51,12,37,"aa9e87")
			frame(x+dx-7,48,16,6,"d9d2b5")
	for i in range(298,393,5):
		oval(i,49+i%4,5,4,GREEN[i%3])
		r(i-2,46+i%4,4,2,GREEN[2])
		if i%3==0:bloom(i,48+i%4,PAPER)
	frame(292,52,105,5,"795639")
	frame(304,48,81,16,"785a3d")
	plaque("CAMPO SANTO",306,49,77)

func ladder():
	# Folded galvanized steps lean against the left plinth.
	oval(0,0,21,4,"25261d70")
	for side in [-1,1]:
		for i in 47:
			var x=roundi(lerpf(16,10,i/46.))*side
			r(x-1,-i,4,1,"364045")
			r(x,-i,2,1,"a1adab")
			r(x,-i,1,1,"dce0cf")
		r(side*16-2,-2,6,3,"343637")
	for i in 6:
		var half=15-i
		var y=-6-7*i
		r(-half,y,half*2+1,4,"354043")
		r(1-half,y,half*2-1,2,"a2aba6")
		r(1-half,y,half*2-1,1,"f0e8d3")
	frame(-13,-48,27,5,"828d88")
	r(-11,-47,23,1,"e1dfc9")
