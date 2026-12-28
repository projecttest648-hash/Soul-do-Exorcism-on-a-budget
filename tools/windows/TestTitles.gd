extends SceneTree
func _initialize():
	var names=["Ang Ilaw sa Court","Ang Huling Pasahero","Ang Huling Bell ng Paaralan","Ang Unang Hanay"]
	for row in preload("res://scripts/after_hours.gd").TITLES:names.append(row[0])
	for row in preload("res://scripts/salina_data.gd").FILES:names.append(row[3])
	for row in preload("res://scripts/lihim_data.gd").CASES:names.append(row[1])
	for row in preload("res://scripts/gunita_data.gd").CASES:names.append(row[1])
	for row in preload("res://scripts/salaysay.gd").TITLES:names.append(row.get_slice("|",0))
	for row in preload("res://scripts/eresa_data.gd").TITLES:names.append(row.get_slice("|",0))
	for row in preload("res://scripts/eresa_tide.gd").FILES:names.append(row[1].get_slice("|",0))
	for row in preload("res://scripts/radyo.gd").TAPES:names.append(row[2].get_slice("|",0))
	for row in preload("res://scripts/uling.gd").CASES:names.append(row[2].get_slice("|",0))
	for row in preload("res://scripts/finale.gd").FILES:names.append(row[2].get_slice("|",0))
	var args=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].replace("\\","/").get_file().begins_with("soul-do-check-") or names.size()!=100:
		quit(1)
		return
	var f=FileAccess.open(args[0]+"/quests.txt",FileAccess.WRITE)
	if not f:
		quit(1)
		return
	for i in names.size():f.store_line("%03d   "%(i+1)+names[i])
	f.close()
	print("Quests ",names.size())
	quit()
