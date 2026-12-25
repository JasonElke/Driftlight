extends Node2D
var rng = RandomNumberGenerator.new()
var t = 0.
func _process(dt):
	t += dt
	queue_redraw()

func branch(p: Vector2,a: float,l: float,c: Color):
	var q = p+Vector2.from_angle(a)*l
	draw_line(p,q,c,l*.22,true)
	draw_circle(q,l*.11,c)
	if l>7:
		branch(q,a+.42,l*.68,c)
		branch(q,a-.55,l*.71,c)

func _draw():
	rng.seed=876
	for layer in range(3):
		var pts = PackedVector2Array([Vector2(0,760)])
		for x in range(0,1320,30):
			pts.append(Vector2(x,530+layer*61-52*sin(x*.011+layer*2)-rng.randf_range(0,60)-abs(x-640)*.10))
		pts.append(Vector2(1320,760))
		draw_colored_polygon(pts,[Color("05213b40"),Color("04183166"),Color("05132c99")][layer])
	for i in 29:
		var p = Vector2(fposmod(i*41+t*13,1460)-80,230+sin(i*11)*55+sin(i+t)*4+i*7)
		draw_set_transform(p,.12*cos(i+t),Vector2.ONE*rng.randf_range(.5,1.4))
		draw_colored_polygon(PackedVector2Array([Vector2(-12,-5),Vector2(-5,-1),Vector2(3,-4),Vector2(12,0),Vector2(3,4),Vector2(-5,1),Vector2(-12,5),Vector2(-9,0)]),Color("03172c55"))
	draw_set_transform(Vector2.ZERO)
	for i in 170:
		var p=Vector2(rng.randf()*1280+sin(t+i)*3,fposmod(rng.randf()*720-t*(4+i%16),720))
		draw_circle(p,rng.randf_range(.6,2.1),Color("8bf4ff50"),i%5!=0, -1.0 if i%5!=0 else .8,true)
	for i in 110:
		var x = rng.randf()*1280
		var h = rng.randf_range(16,74)
		var p = Vector2(x,716)
		for j in 9:
			var q = p+Vector2(sin(j*.7+i+t)*2,-h/9.)
			draw_line(p,q,Color("0c4654"),9-j,true)
			p=q
	for x in [43,124,264,970,1145,1237]:
		branch(Vector2(x,717),-1.6,rng.randf_range(26,40),Color("176174") if x%2==0 else Color("ae5572"))
	for side in [0,1]:
		draw_set_transform(Vector2(1280*side,0),0,Vector2(1-2*side,1))
		for i in 23:
			var y=i*33
			draw_colored_polygon(PackedVector2Array([Vector2(0,y-56),Vector2(rng.randf_range(12,53),y),Vector2(0,y+92)]),Color("06152d"))
	draw_set_transform(Vector2.ZERO)
