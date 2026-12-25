extends SceneTree
func _initialize():
	var game=load("res://scenes/dive.tscn").instantiate()
	game.profile_path="user://menu-test.cfg"
	root.add_child.call_deferred(game)
	await process_frame
	await process_frame
	assert(game.menu.screen=="home")
	game.muted=true
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ENTER
	game._input(key)
	assert(game.menu.screen=="")
	key.keycode=KEY_H
	game._input(key)
	assert(game.menu.screen=="home")
	game.muted=true
	game.menu.show_screen("map")
	await process_frame
	await process_frame
	game.menu.buttons[1][1].call()
	assert(game.level==1)
	print("PASS: menu and level select")
	quit()
