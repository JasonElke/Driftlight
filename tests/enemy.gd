extends SceneTree
func _initialize():
	for kind in ["shark","jelly","eel","kraken"]:
		var g=load("res://src/guardian.gd").new([kind,0,0],3)
		assert(g.update(.05,Vector2.ZERO,3))
		if kind=="kraken":
			assert(g.update(1.,Vector2(75,0),2))
			assert(not g.update(.1,Vector2.ZERO,0))
		if kind=="eel":assert(g.update(1.6,Vector2(60,0),2))
		if kind=="shark":assert(g.update(.5,Vector2(50,0),3) and g.pos.x==44)
	print("PASS: four guardians and boss defeat")
	quit()
