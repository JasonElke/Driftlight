extends CharacterBody2D

signal ricochet
signal stopped
const DRAG = 520.0

func advance(dt: float):
	var speed = velocity.length()
	var step = velocity.normalized() * maxf(0., speed * dt - DRAG * dt * dt / 2)
	var hit = move_and_collide(step)
	if hit:
		velocity = velocity.bounce(hit.get_normal())
		move_and_collide(hit.get_remainder().bounce(hit.get_normal()))
		ricochet.emit()
	if abs(velocity.x)>1:
		scale_facing = sign(velocity.x)
	velocity = velocity.move_toward(Vector2.ZERO, DRAG * dt)
	if velocity.is_zero_approx():
		stopped.emit()

var scale_facing = 1
func _process(_delta):
	queue_redraw()

func _draw():
	var y = 1.6*sin(Time.get_ticks_msec()*.003) if velocity==Vector2.ZERO else 0.
	draw_set_transform(Vector2(0,y),0,Vector2(scale_facing,1))
	draw_colored_polygon(PackedVector2Array([Vector2(16,-3),Vector2(124,-29),Vector2(124,29),Vector2(16,3)]),Color("fffca20d"))
	draw_line(Vector2(-5,-12),Vector2(-5,-21),Color("122d47"),4)
	draw_circle(Vector2(-5,-21),3,Color("ff704c"))
	draw_rect(Rect2(-25,-4,12,8),Color("f18e30"))
	draw_rect(Rect2(-27,-9,5,18),Color("80ebdf"))
	draw_circle(Vector2.ZERO,20,Color("062138"))
	draw_circle(Vector2.ZERO,17,Color("ed8422"))
	draw_circle(Vector2(0,-3),15,Color("ffce46"))
	draw_circle(Vector2(5,-2),11,Color("fff1ae"))
	draw_circle(Vector2(5,-2),9,Color("173049"))
	draw_circle(Vector2(6,-3),6,Color("20adc2"))
	draw_circle(Vector2(8,-5),2.8,Color("efffff"))
	draw_line(Vector2(-11,-7),Vector2(-11,3),Color("bc5926"),2)
	draw_circle(Vector2(18,0),3,Color("fffbca"))
