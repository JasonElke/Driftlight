extends SceneTree
func _initialize():
	var ocean=load("res://src/ocean.gd").new()
	var body=CharacterBody2D.new()
	for kind in ["jet","vortex","portal"]:
		body.position=Vector2(15,0)
		body.velocity=Vector2(300,0)
		ocean.zones=[[kind,0,0,30,50,600],["portal",50,600,30,0,0]]
		ocean.apply(body,.1)
		if kind=="portal":
			ocean.apply(body,.1)
			assert(body.position==Vector2(50,600))
		else:assert(body.velocity.y>0 and is_equal_approx(body.velocity.length(),300))
	body.free()
	print("PASS: current, whirlpool, portal cooldown")
	quit()
