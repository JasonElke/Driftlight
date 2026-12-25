extends SceneTree
func _initialize():
	assert(ClassDB.class_exists("DriftPredictor"))
	var native=ClassDB.instantiate("DriftPredictor")
	var fallback=load("res://src/trace.gd").new()
	for i in 15:
		var d=preload("res://src/levels.json").data[i]
		for j in 12:
			var p=Vector2(d[2][0],d[2][1])
			var v=Vector2.from_angle(j*.21-1.2)*800
			var z=d[7] if d.size()>7 else []
			var a=native.trace(p,v,d[5],z)
			var b=fallback.trace(p,v,d[5],z)
			assert(a[-1].distance_to(b[-1])<2)
	print("PASS: 180 native and portable forecasts within 2px")
	quit()
