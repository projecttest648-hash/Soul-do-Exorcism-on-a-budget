extends RefCounted
## Map pixels, with clearance measured at the feet rather than at the head.
const UNIT:=Vector2(6.88,3.84)
const PERSON:=Vector2(6,4)
const DOG:=Vector2(15,4)
const CAT:=Vector2(12,4)
const GRID:=4.

static func fits(w,p:Vector2,pad:Vector2)->bool:
	for offset in [Vector2.ZERO,pad,-pad,Vector2(pad.x,-pad.y),Vector2(-pad.x,pad.y)]:
		if not w.free_at((p+offset)/UNIT):return false
	return true

# Parametric intersection with the two slabs of an expanded footprint.
static func crosses(r:Rect2,a:Vector2,b:Vector2)->bool:
	var enter:=0.
	var leave:=1.
	for axis in 2:
		var span:=b[axis]-a[axis]
		if is_zero_approx(span):
			if a[axis]<r.position[axis] or a[axis]>=r.end[axis]:return false
		else:
			var lo:=(r.position[axis]-a[axis])/span
			var hi:=(r.end[axis]-a[axis])/span
			enter=maxf(enter,minf(lo,hi))
			leave=minf(leave,maxf(lo,hi))
			if enter>leave:return false
	return leave>0. and enter<1.

static func clear(w,a:Vector2,b:Vector2,pad:Vector2)->bool:
	if not fits(w,b,pad):return false
	# Sweep the whole step. A diagonal or a slow frame must not skip a corner.
	var sweep:=Rect2(a,Vector2.ZERO).expand(b).grow_individual(pad.x,pad.y,pad.x,pad.y)
	for r:Rect2 in w.solids:
		if sweep.intersects(r,true) and crosses(r.grow_individual(pad.x,pad.y,pad.x,pad.y),a,b):
			return false
	if w.wild or not w.water_bounds.is_empty():
		var count:=ceili(a.distance_to(b)/2.)
		for j in range(1,count):
			if not fits(w,a.lerp(b,float(j)/count),pad):return false
	return true

static func nearest(w,p:Vector2,pad:Vector2)->Vector2:
	if fits(w,p,pad):return p
	for radius in range(3,46,3):
		for j in 16:
			var test:=p+(Vector2.from_angle(j*TAU/16.)*radius).round()
			if fits(w,test,pad):return test
	return Vector2.INF

# Build only for an obstructed leg. Mark rectangles in bulk, then smooth the
# grid path using the same swept footprint that will guard the actual steps.
static func path(w,a:Vector2,b:Vector2,pad:Vector2)->PackedVector2Array:
	if clear(w,a,b,pad):return PackedVector2Array([b])
	var route:=PackedVector2Array()
	if not fits(w,a,pad) or not fits(w,b,pad):return route
	var bounds:Rect2=w.room_bounds if w.is_indoor() else w.OUTDOOR_BOUNDS
	if w.home_plan:bounds=Rect2(112,115,464,226)
	if w.kind in ["court","title"]:bounds=Rect2(64,126,560,232)
	var grid:=AStarGrid2D.new()
	var lo:=Vector2i(((bounds.position+pad)/GRID).ceil())
	var hi:=Vector2i(((bounds.end-pad)/GRID).ceil())
	grid.region=Rect2i(lo,hi-lo)
	grid.cell_size=Vector2.ONE*GRID
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for rect:Rect2 in w.solids:
		var first:=Vector2i(((rect.position-pad)/GRID).ceil())
		var end:=Vector2i(((rect.end+pad)/GRID).floor())+Vector2i.ONE
		var blocked:=grid.region.intersection(Rect2i(first,end-first))
		if blocked.has_area():grid.fill_solid_region(blocked,true)
	var ends:Array[Vector2i]=[]
	for point:Vector2 in [a,b]:
		var start:=Vector2i((point/GRID).round())
		var best:=INF
		var cell:=start
		for x in range(start.x-1,start.x+2):
			for y in range(start.y-1,start.y+2):
				var test:=Vector2i(x,y)
				if not grid.region.has_point(test) or grid.is_point_solid(test):continue
				var cost:=point.distance_squared_to(Vector2(test)*GRID)
				if cost<best and clear(w,point,Vector2(test)*GRID,pad):
					best=cost
					cell=test
		if best==INF:return route
		ends.append(cell)
	var points:=grid.get_point_path(ends[0],ends[1])
	if points.is_empty():return route
	points.append(b)
	var i:=0
	var at:=a
	while i<points.size():
		var j:=i
		if not clear(w,at,points[j],pad):return PackedVector2Array()
		while j+1<points.size() and clear(w,at,points[j+1],pad):j+=1
		if not at.is_equal_approx(points[j]):route.append(points[j])
		at=points[j]
		i=j+1
	return route
