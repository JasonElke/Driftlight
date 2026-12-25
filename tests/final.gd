extends SceneTree
func _initialize():
	var g=load("res://scenes/dive.tscn").instantiate()
	g.profile_path="user://final-test.cfg"
	root.add_child.call_deferred(g)
	await process_frame
	g.muted=true
	g.set_physics_process(false)
	g.menu.open_map(true)
	g.menu.page=4
	await process_frame
	await process_frame
	g.menu.buttons[10][1].call()
	assert(g.mode=="trial" and g.current[0]=="Leviathan")
	g._physics_process(.25)
	g.toggle_pause()
	g._physics_process(1.)
	assert(g.elapsed==.25)
	g.toggle_pause()
	g.pearls.clear()
	g.sub.position=g.gate
	g.launch(Vector2(20,0))
	g._physics_process(1./120)
	assert(g.state=="won" and g.profile.has_section_key("time","54"))
	g.next()
	assert(g.menu.screen=="home")
	g.menu.show_screen("workshop")
	var editor=g.menu.workshop
	editor.action(2,g)
	editor.action(7,g)
	await physics_frame
	assert(g.mode=="custom")
	for j in range(1,editor.path.size()):
		var delta=editor.path[j]-g.sub.position
		g.launch(delta.normalized()*sqrt(1040*delta.length()))
		for tick in 250:
			g._physics_process(1./120)
			if g.state!="moving":break
	assert(g.state=="won")
	g.next()
	assert(g.menu.screen=="workshop")
	print("PASS: time trial, pause, record, workshop route and return")
	quit()
