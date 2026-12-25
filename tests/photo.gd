extends SceneTree
# Capture real frames without reading or writing a player's profile.
func _initialize():
	var game=load("res://scenes/dive.tscn").instantiate()
	game.profile_path="user://photo-test.cfg"
	root.add_child.call_deferred(game)
	await process_frame
	game.muted=true
	game.set_physics_process(false)
	game.load_dive(0)
	for page in ["home","map","hangar","workshop",0,18,32,43,54]:
		if page is int:
			game.load_dive(page)
			await physics_frame
			for j in 144:game._physics_process(1./120)
			if page==0:
				game.state="aim"
				game.aim=Vector2(154,-78)
			if page==18:
				game.state="aim"
				game.aim=Vector2(137,68)
			if page==54:game.sonar=3.48
		else:
			game.menu.show_screen(page)
			if page=="workshop":
				var editor=game.menu.workshop
				editor.change(Vector2(302,502),false)
				editor.selected=4
				editor.change(Vector2(930,310),false)
				editor.change(Vector2(468,433),false)
				editor.action(2,game)
		await process_frame
		await RenderingServer.frame_post_draw
		var target="res://preview.png" if str(page)=="home" else "res://build/%s.png"%page
		root.get_texture().get_image().save_png(target)
	quit()
