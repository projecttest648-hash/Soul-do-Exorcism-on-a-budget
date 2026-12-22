extends Control
var book
var index
var zoom=1
var focus=Vector2(.5,.5)
var image
var note
func start(file,i):
	book=file
	index=i
	size=Vector2(1376,768)
	var p=book.photo_path(index)
	if book.x.photos&(1<<i) and FileAccess.file_exists(p):
		var shot=Image.load_from_file(p)
		if shot and not shot.is_empty():image=ImageTexture.create_from_image(shot)
	note=book.g.text(self,"",19,book.g.PAPER)
	note.position=Vector2(130,611)
	note.size=Vector2(1116,115)
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	render()
func render():
	note.text=book.book.p(book.FILES[index][3])+"\n"+str(zoom)+"×     "+book.v.hint(5)+" / A   Zoom      "+book.movement_hint()+" / D-pad    "+book.book.t("Galaw","Pan")+"     Esc / B   "+book.book.t("Bumalik","Back")
	if not image:note.text=book.book.t("Walang larawang nakaimbak sa slot. Nasa ibaba ang tala.","No picture in this slot. The note is preserved.")+"\n"+note.text
	queue_redraw()
func handle(e):
	var pad=e is InputEventJoypadButton and e.pressed
	var key=e is InputEventKey and e.pressed and not e.echo
	if not pad and not key:return true
	var code=e.button_index if pad else e.keycode
	if code in ([JOY_BUTTON_B] if pad else [KEY_ESCAPE]):
		if index==book.x.coast:book.desk()
		else:book.replay(index)
		return true
	if code in ([JOY_BUTTON_A] if pad else [KEY_ENTER,book.g.ext.input.bindings[5]]):zoom=zoom*2 if zoom<4 else 1
	var k=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT].find(code) if pad else book.g.ext.input.bindings.slice(0,4).find(code)
	if key and k<0:k=[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT].find(code)
	if k>=0:focus+=[Vector2.UP,Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT][k]*.1
	var edge=Vector2.ONE*.5/zoom
	focus=focus.clamp(edge,Vector2.ONE-edge)
	render()
	return true
func _draw():
	draw_rect(Rect2(0,0,1376,768),Color("061221ed"))
	draw_string(ThemeDB.fallback_font,Vector2(128,134),book.title(index),HORIZONTAL_ALIGNMENT_CENTER,1120,25,Color("ffd783"))
	if image:
		var area=Vector2(image.get_size())/zoom
		draw_texture_rect_region(image,Rect2(128,166,1120,412),Rect2(image.get_size()*focus-area*.5,area))
		draw_rect(Rect2(128,166,1120,412),Color("f4cd83"),false,2)
