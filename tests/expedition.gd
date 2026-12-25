extends SceneTree
func _initialize():
	var game=load("res://scenes/dive.tscn").instantiate()
	game.profile_path="user://expedition-test.cfg"
	root.add_child.call_deferred(game)
	await process_frame
	game.set_physics_process(false)
	game.muted=true
	game.begin_run(true)
	var original=game.current
	game.retry()
	assert(original==game.current)
	game.begin_run(false)
	for depth in 36:
		await physics_frame
		var d=game.current
		for point in d[4]+[d[3]]:
			var delta=game.vec(point)-game.sub.position
			game.launch(delta.normalized()*sqrt(1040*delta.length()))
			for tick in 250:
				game._physics_process(1./120)
				if game.state!="moving":break
		assert(game.state=="won" and game.shots>=0)
		game.next()
		game.perk(game.expedition.perks[0])
	game.retry()
	assert(game.expedition.depth==1 and game.expedition.shields==0)
	print("PASS: daily repeatability and 36 sequential expedition wins")
	quit()
