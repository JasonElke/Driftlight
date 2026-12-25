extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/dive.tscn")
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://preview.png")
	quit()
