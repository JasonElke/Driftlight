extends SceneTree
func mouse(game,p,down):
	var e=InputEventMouseButton.new()
	e.position=p
	e.button_index=1
	e.pressed=down
	game._input(e)

func _initialize():
	var game=load("res://scenes/dive.tscn").instantiate()
	game.profile_path="user://input-test.cfg"
	root.add_child.call_deferred(game)
	await process_frame
	game.load_dive(0)
	await physics_frame
	mouse(game,Vector2(300,300),true)
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(420,210)
	game._input(motion)
	await process_frame
	mouse(game,motion.position,false)
	game.toggle_pause()
	var p=game.sub.position
	await physics_frame
	await physics_frame
	assert(game.sub.position==p and game.shots==4)
	game.toggle_pause()
	for tick in 200:
		await physics_frame
		if game.state=="ready":break
	assert(game.pearls.size()==2)
	game.load_dive(2)
	await physics_frame
	game.sub.position=Vector2(600,300)
	game.launch(Vector2(300,0))
	for tick in 50:
		await physics_frame
		if game.state=="ready":break
	assert(game.shots==5 and game.sub.position==Vector2(600,300))
	var file=ConfigFile.new()
	assert(file.load(game.profile_path)==OK and file.get_value("game","current")==2)
	game.shots=1
	game.launch(Vector2(-60,0))
	for tick in 30:await physics_frame
	assert(game.state=="lost")
	game.next()
	assert(game.shots==6 and game.state=="ready")
	print("PASS: drag, pause, pickup, mine, save, loss, retry")
	quit()
