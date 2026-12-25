extends SceneTree
func _initialize():
	var game=load("res://scenes/dive.tscn").instantiate()
	game.profile_path="user://test.cfg"
	root.add_child.call_deferred(game)
	await process_frame
	game.muted=true
	game.set_physics_process(false)
	var lines=FileAccess.get_file_as_string("res://build/routes.txt").strip_edges().split("\n")
	for i in game.DATA.data.size():
		game.load_dive(i)
		await physics_frame
		var coords=lines[i].split_floats(" ",false)
		for j in range(0,coords.size(),2):
			if game.state!="ready":break
			var d=Vector2(coords[j],coords[j+1])-game.sub.position
			if d.length()>778.84:
				quit(2)
				return
			game.launch(d.normalized()*sqrt(1040*d.length()))
			for tick in 250:
				game._physics_process(1./120)
				if game.state!="moving":break
		print("Dive ",i+1," ",game.state," spare ",game.shots)
		if game.state!="won":
			quit(1)
			return
	quit()
