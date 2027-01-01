extends RefCounted
## Mirrored palm cells. One texel is half a world pixel.
## Outline, reflected shadow, crease, midtone, light, knuckle highlight.
const INK=Color("251c28")
const UPPER=6.3
const LOWER=6.0
const PALMS={
	"loose":[
		"...oooooo...",
		"..osmmmmso..",
		"..omllmmmo..",
		".omplllmmo..",
		"omllmmmlmmo.",
		"olmclllmmmo.",
		"osocllmlcmo.",
		".oomlcmmsmo.",
		"..omlcmcsso.",
		"..oscmosoo..",
		"...oosoo....",
		".....o......"],
	"lap":[
		"......ooo...",
		"...ooomlmo..",
		"..omllmclmo.",
		".omplllmcco.",
		"ompllllmmmo.",
		"omlmmcmmcco.",
		"oscmmllmmmo.",
		".osmccmmco..",
		"..osmmmso...",
		"...oosso....",
		".....oo....."],
	"open":[
		"....oo..oo...",
		"....omo.oloo.",
		"..ooomoomomo.",
		"..omooolmomo.",
		".oolmclmcmso.",
		"omolmlmmcmso.",
		"omcmllllmmso.",
		".ommllmlmccoo",
		".osmlmmcmmlmo",
		"..osmmmllmso.",
		"...osmmmsooo.",
		"....ooooo...."],
	"cash":[
		"....ooooo...",
		"..oomlllmo..",
		".omlllmmsoo.",
		"omplmccmmllo",
		"olmmmlpllmso",
		"omllllmccoo.",
		"ommlmmlllmo.",
		".osmmcccso..",
		"..osmmllmo..",
		"...osssso...",
		"....oooo...."],
	"hold":[
		"...oooooo...",
		".oomlllmso..",
		"omllmlccsso.",
		"olplmlllmmo.",
		"omllmcccssso",
		"omlmmlllmmo.",
		"ommmcssccso.",
		".osmmllmmo..",
		"..oscccsso..",
		"...osmmso...",
		"....oooo...."],
	"pen":[
		"....oooo....",
		"..oomllmoo..",
		".omlpllmlmo.",
		"omllmcclmso.",
		"ommlmllsooo.",
		"omlmmlmcclmo",
		"ommlmmlllmo.",
		".ossmccmco..",
		"..omllmso...",
		"...ossso....",
		"....ooo....."],
	"keys":[
		".....oo.....",
		"..ooommoo...",
		".olmollomo..",
		".olmomlomoo.",
		"omlmclmcmlmo",
		"omcmmmllmcmso",
		"omllppllmso..",
		"omllllmmsoo..",
		".oslllmmclmo.",
		".osmmmmmlmso.",
		"..osmmmssoo..",
		"...oooooo...."],
	"tap":[
		"..oo........",
		".olmooooo...",
		".olmomllmo..",
		".olmollomoo.",
		"omlmclmcmlmo",
		"omcmmmllmcmso",
		"omllppllmso..",
		"omllllmmsoo..",
		".oslllmmclmo.",
		".osmmmmmlmso.",
		"..osmmmssoo..",
		"...oooooo...."],
	"mouse":[
		"...ooo.oo...",
		"..omplolmo..",
		"..olllomlmo.",
		".omlmlclmmo.",
		".ommmlmclmso",
		".omplllmcmso",
		"oomllpplmmso",
		"omlmlmlmmso.",
		"olmlmmmcmso.",
		".osmmmmmsso.",
		"..osssssso..",
		"...oooooo..."],
	"handle":[
		"...oooooo...",
		"..omllllmo..",
		".omlmlllmoo.",
		"omlpllmmclmo",
		"omllmccllmso",
		"omcmmlmlmco.",
		"omolmomomso.",
		".oslmomcso..",
		"..oooosoo...",
		"......o....."]
}
static var atlas={}
static func paint(skin):
	var id=skin.to_rgba32()
	if atlas.has(id):return atlas[id]
	var colors={"o":INK,"s":skin.lerp(Color("542732"),.54),"c":skin.lerp(Color("70332a"),.52),"m":skin,"l":skin.lerp(Color("ffe6b1"),.31),"p":skin.lerp(Color("fff2ce"),.57)}
	var sheet=Image.create(16*PALMS.size(),32,false,Image.FORMAT_RGBA8)
	var index=0
	for key in PALMS:
		var glyph=PALMS[key]
		for y in glyph.size():
			for x in glyph[y].length():
				var px=glyph[y][x]
				if px==".":continue
				sheet.set_pixel(index*16+2+x,2+y,colors[px])
				sheet.set_pixel(index*16+13-x,18+y,colors[px])
		index+=1
	var tex=ImageTexture.create_from_image(sheet)
	atlas[id]=tex
	return tex
static func palm(ctx,at,side,skin,pose):
	var idx=PALMS.keys().find(pose)
	ctx.draw_texture_rect_region(paint(skin),Rect2(at.snapped(Vector2(.5,.5))-Vector2(4,4),Vector2(8,8)),Rect2(idx*16,16 if side<0 else 0,16,16))
# Shoulder, elbow, palm. Project the elbow toward the preferred bend, never stretch either segment.
static func solve(root:Vector2,target:Vector2,bias:Vector2)->PackedVector2Array:
	var v=target-root
	var reach=clampf(v.length(),.35,UPPER+LOWER-.12)
	var along=v.normalized() if v.length_squared()>.0001 else Vector2.DOWN
	var across=Vector2(-along.y,along.x)
	var offset=(reach*reach+UPPER*UPPER-LOWER*LOWER)/(2.*reach)
	var bend=sqrt(maxf(0.,UPPER*UPPER-offset*offset))
	var projected=clampf(across.dot(bias.normalized())*1.22,-1.,1.)
	return PackedVector2Array([root,root+along*offset+across*bend*projected,root+along*reach])
static func link(ctx,a,b,r,c):
	ctx.draw_line(a,b,c,r*2.)
	ctx.draw_circle(a,r,c)
	ctx.draw_circle(b,r,c)
static func arm(ctx,root,target,side,skin,cloth,bias=Vector2.ZERO):
	var points=solve(root,target,Vector2(side*.85,1.) if bias==Vector2.ZERO else bias)
	var a=points[0].snapped(Vector2(.5,.5))
	var b=points[1].snapped(Vector2(.5,.5))
	var c=points[2].snapped(Vector2(.5,.5))
	var hem=a.lerp(b,.62)
	var edge=skin.lerp(Color("652e2c"),.51)
	var shade=cloth.lerp(INK,.36)
	link(ctx,a,b,3.1,INK)
	link(ctx,b,c,2.7,INK)
	link(ctx,a,b,2.25,edge)
	link(ctx,b,c,1.85,edge)
	link(ctx,a,b,1.75,skin)
	link(ctx,b-Vector2(0,.4),c-Vector2(0,.4),1.44,skin)
	link(ctx,b.lerp(c,.24)-Vector2(0,1.),b.lerp(c,.74)-Vector2(0,1.),.52,skin.lerp(Color("ffe0b0"),.46))
	# Sleeve cap and stitched cuff sit on the same upper arm.
	link(ctx,a,hem,3.38,INK)
	link(ctx,a,hem,2.6,shade)
	link(ctx,a-Vector2(0,.5),hem-Vector2(0,.65),1.96,cloth)
	var tangent=(b-a).normalized()
	if tangent==Vector2.ZERO:tangent=Vector2.DOWN
	var cross=Vector2(-tangent.y,tangent.x)*2.1
	ctx.draw_line(hem-cross+tangent,hem+cross+tangent,cloth.lightened(.24),.76)
	return c
static func bill(ctx,p,side):
	var v=p+Vector2(6*side,-2)
	ctx.draw_rect(Rect2(v-Vector2(6,3.5),Vector2(12,7)),INK)
	ctx.draw_rect(Rect2(v-Vector2(5,2.5),Vector2(10,5)),Color("7eb794"))
	ctx.draw_rect(Rect2(v-Vector2(4,2),Vector2(8,3.5)),Color("b6d49c"))
	ctx.draw_circle(v,1.9,Color("336962"))
	ctx.draw_circle(v+Vector2(0,-.45),1.,Color("78b091"))
	ctx.draw_rect(Rect2(v+Vector2(3*side,-2),Vector2(1,4)),Color("5b9578"))
static func coin(ctx,p):
	ctx.draw_circle(p,3.2,INK)
	ctx.draw_circle(p,2.45,Color("bd6733"))
	ctx.draw_circle(p-Vector2(0,.55),1.98,Color("ffcf67"))
	ctx.draw_rect(Rect2(p-Vector2(.5,1.5),Vector2(1,2)),Color("c77c38"))
	ctx.draw_rect(Rect2(p-Vector2(1.5,1.5),Vector2(1,1)),Color("fff2bd"))
static func bag(ctx,p):
	var tan=Color("f1bc76")
	var handle=p+Vector2(0,4)
	for side in [-1,1]:
		var end=handle+Vector2(3*side,0)
		ctx.draw_line(p,end,INK,2.)
		ctx.draw_line(p,end,tan,1.)
	ctx.draw_rect(Rect2(handle-Vector2(6,0),Vector2(12,11)),INK)
	ctx.draw_rect(Rect2(handle-Vector2(5,-1),Vector2(10,9)),Color("955136"))
	ctx.draw_rect(Rect2(handle-Vector2(5,-1),Vector2(8,8)),tan)
	ctx.draw_rect(Rect2(handle-Vector2(5,-1),Vector2(10,1)),Color("ffdb95"))
	ctx.draw_rect(Rect2(handle+Vector2(1,2),Vector2(1,7)),Color("dc9d57"))
	ctx.draw_rect(Rect2(handle+Vector2(-3,4),Vector2(3,2)),Color("a9553e"))

static func reader(ctx,walk,x,y,id,phase):
	var col=Color(walk.SKIN[id])
	var cloth=Color(walk.SHIRTS[id])
	var bagged=id in [14,19]
	var p=int(phase)+id
	var blink=fposmod(p,15.)<1.
	var uv=Vector2((37+4*walk.MOODS[id] if blink else 32)*64,id*64)
	var seat=Vector2(x,y)
	ctx.oval(x,y,14,3,"1b172a50")
	for s in [-1,1]:
		var knee=seat+Vector2(7*s,-10)
		link(ctx,seat+Vector2(3*s,-14),knee,4.5,INK)
		link(ctx,seat+Vector2(3*s,-14),knee,3.5,Color("515170"))
		ctx.draw_rect(Rect2(knee-Vector2(3,0),Vector2(7,9)),INK)
		ctx.draw_rect(Rect2(knee-Vector2(2,-1),Vector2(5,6)),col)
		ctx.draw_rect(Rect2(knee+Vector2(-2,4),Vector2(5,3)),Color("e5e3d7"))
		ctx.draw_rect(Rect2(knee+Vector2(-4,6),Vector2(9,5)),INK)
		ctx.draw_rect(Rect2(knee+Vector2(-3,7),Vector2(7,2)),Color("80584a"))
		ctx.draw_rect(Rect2(knee+Vector2(-3,9),Vector2(7,1)),Color("d9b78c"))
	for r in [Rect2(0,0,64,34),Rect2(25,34,14,9)]:
		ctx.draw_texture_rect_region(walk.ART,Rect2(seat+Vector2(-32,-54)+r.position,r.size),Rect2(uv+r.position,r.size))
	var at=seat+Vector2(0,-18+(1. if bagged else sin(p*.45)*.9)).round()
	var hands=[]
	for s in [-1,1]:
		hands.append(arm(ctx,seat+Vector2(8*s,-24),at+Vector2(s*8.5,1.5),s,col,cloth,Vector2(s,1.)))
	if bagged:
		ctx.trim(x-11,at.y-3,22,11,"855037","df9c60","472929")
		ctx.b(x-10,at.y+1,20,2,"683531")
		ctx.frame(x-2,at.y,5,5,"eac582")
	else:
		ctx.trim(x-9,at.y-6,19,12,"ebdeb5","fff4d2","ae926d")
		for k in [-4,-1,2]:ctx.b(x-6,at.y+k,9 if k==-4 else 12,1,"8b7771")
	for i in 2:palm(ctx,hands[i],1 if i==0 else -1,col,"hold" if not bagged else "lap")
