extends SceneTree
## Only launched by the installer's isolated TestReinstall run.
func _initialize():
	call_deferred("run")

func run():
	var home:=OS.get_environment("APPDATA").replace("\\","/").simplify_path()
	var actual:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	var args:=OS.get_cmdline_user_args()
	if home.get_file()!="Soul-do-Setup-qa" or not actual.begins_with(home+"/") or args.size()!=1 or args[0] not in ["write","read"]:
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.show_menu()
	await create_timer(.55).timeout
	if args[0]=="write":
		if g.saves.any_save():
			quit(4)
			return
		g.saves.activate("new",1)
		g.start_intro()
		g.life.prologue(0)
		await process_frame
		g.modal.finish()
		await create_timer(1.1).timeout
		g.mission.heard=true
		g.show_world(true)
		g.set_process(false)
		g.district.arrive("avenida",Vector2(344,197))
		await process_frame
		g.coins=247
		if not g.save_progress(true):
			quit(5)
			return
	else:
		g.saves.slot=1
		if not g.load_progress():
			quit(6)
			return
		g.set_process(false)
		await process_frame
	if g.coins!=247 or g.world.kind!="avenida" or g.saves.read_slot(1).get("coins")!=247:
		quit(7)
		return
	print("PASS test slot ",args[0]," Avenida 247")
	g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
