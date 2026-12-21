extends Node2D
## Render and collision share the same sampled shoreline.
const WATER=preload("res://scripts/agusan.gdshader")
const Art=preload("res://scripts/daungan.gd")
var shader:ShaderMaterial
var region:String
var a=PackedVector2Array()
var b=PackedVector2Array()
var seconds=0.
var tick=-1

static func install(w,area,surface=null):
	var zone=new()
	zone.region=area
	zone.z_index=-17
	w.add_child(zone)
	zone.shader=ShaderMaterial.new()
	zone.shader.shader=WATER
	w.water_surfaces.append(zone.shader)
	if surface:
		zone.shader.set_shader_parameter("pond",true)
		surface.material=zone.shader
	else:zone.build(w)

func _process(dt):
	seconds+=dt
	var step=floori(seconds*12.)
	if tick==step:return
	tick=step
	shader.set_shader_parameter("clock_s",step/12.)

func glints(xs,y):
	shader.set_shader_parameter("lamps",xs)
	shader.set_shader_parameter("lamp_y",float(y))

func build(w):
	var across=region in ["hilaga","timog"]
	shader.set_shader_parameter("river",across or region=="ilalim")
	shader.set_shader_parameter("bridge",across)
	shader.set_shader_parameter("beach",region in ["isla","palengke"])
	match region:
		"hilaga","timog":
			var north=region=="hilaga"
			glints(Vector4(270,308,380,418),141 if north else 276)
			for y in range(-4 if north else 238,169 if north else 390,2):
				var spread=79.+sin(y*.025)*5.+(0. if north else (y-238)*.12)
				var center=342.+sin(y*.024+.2)*6.
				a.append(Vector2(roundf(center-spread+sin(y*.11)*2),y))
				b.append(Vector2(roundf(center+spread+sin(y*.137)*1.5),y))
		"ilalim":
			glints(Vector4(119,262,426,570),94)
			for x in range(-4,694,2):
				a.append(Vector2(x,101))
				b.append(Vector2(x,-6))
		"daungan","muelle":
			var north=region=="daungan"
			glints(Vector4(212,317,371,476),91 if north else 305)
			for x in range(160,529,2):
				var cut=maxf(0.,absf(x-344.)-144.)
				a.append(Vector2(x,roundf(109.-cut*.65) if north else 270.))
				b.append(Vector2(x,-6 if north else 392))
		"palengke","isla":
			glints(Vector4(94,316,372,594),135)
			for x in range(-6,697,2):
				var y=158.+6.*sin(.018*x)+3.*sin(.036*x)+1.4*sin(x*.12)
				if region=="palengke":y=117.+6.*sin(.021*x)+3.*sin(.08*x)
				a.append(Vector2(x,roundf(y)))
				b.append(Vector2(x,-6))
	var vertices=PackedVector2Array()
	var distances=PackedVector2Array()
	var indices=PackedInt32Array()
	for i in a.size():
		var width=a[i].distance_to(b[i])
		vertices.append(a[i])
		vertices.append(b[i])
		distances.append(Vector2(0,width if across else 512.))
		distances.append(Vector2(width,0 if across else 512.))
		if i>0:
			var k=2*i
			indices.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=distances
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var water=MeshInstance2D.new()
	water.mesh=mesh
	water.material=shader
	add_child(water)
	var boundary=a.duplicate()
	var opposite=b.duplicate()
	opposite.reverse()
	boundary.append_array(opposite)
	w.water_bounds.append(boundary)
	var edge=Art.place(w,"edge",0,0,-15)
	edge.section=region
	edge.shoreline=a
	edge.far_shore=b
	edge.queue_redraw()
