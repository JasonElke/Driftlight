extends RefCounted
var kind:String
var home:Vector2
var pos:Vector2
var clock=0.
var hp=0
var cap=0
var attacking=false
var reach=0.

var region=0
func _init(spec,total,world=0):
	region=world
	kind=spec[0]
	home=Vector2(spec[1],spec[2])
	pos=home
	cap=total
	hp=cap

func update(dt,target,left):
	clock+=dt
	hp=left
	attacking=false
	match kind:
		"jelly":
			pos=home+Vector2(0,sin(clock*2)*30)
			reach=34
		"shark":
			attacking=target.distance_to(home)<160
			var goal=home+(target-home).limit_length(44) if attacking else home+Vector2(cos(clock*2)*42,0)
			pos=pos.move_toward(goal,dt*(145 if attacking else 80))
			reach=35
		"eel":
			attacking=fmod(clock,2.4)>1.45
			reach=76 if attacking else 32
		"kraken":
			var phase=fmod(clock,2.4-(cap-hp)*.26)
			attacking=hp>0 and phase>.85
			reach=(90 if attacking else 49) if hp>0 else 0
			if hp>0 and region>0:
				var d=target-home
				match region:
					1:pos=home+Vector2(sin(clock*2)*23,0)
					2:pos=home+Vector2(0,cos(clock*2)*18)
					3:pos=home+Vector2.from_angle(clock*1.7)*20
					4:pos=pos.move_toward(home+d.limit_length(24),dt*90)
				reach-=pos.distance_to(home)
	return reach>0 and target.distance_to(pos)<reach

func paint(w):
	if kind=="kraken" and hp==0:return
	var c=Color("ff6582") if attacking else Color("f18bac")
	var boss=kind=="kraken"
	var size=29 if boss else 16
	if boss:
		c=[Color("ff86a5"),Color("ffad58"),Color("ff715b"),Color("97f0ff"),Color("df96ff")][region]
		for i in range(-2,3):
			var tip=pos+Vector2(i*10,-33+abs(i)*4)
			w.draw_line(pos,tip,c,6,true)
			w.draw_circle(tip,4,Color("ffdc71"))
	if attacking:
		w.draw_circle(pos,reach-16,Color(c,.23))
		w.draw_circle(pos,reach-16,c,false,2,true)
	if kind=="jelly" or boss:
		for i in 7:
			var points=PackedVector2Array()
			for j in 15:
				var a=PI*i/6+sin(clock*4+j*.44+i)*.18
				points.append(pos+Vector2.from_angle(a)*(size*.7+j*(3.6 if boss and attacking else 1.45)))
			w.draw_polyline(points,c,4,true)
	elif kind=="shark":
		w.draw_colored_polygon(PackedVector2Array([pos+Vector2(-33,-13),pos+Vector2(-33,13),pos]),c)
		w.draw_colored_polygon(PackedVector2Array([pos+Vector2(-9,-25),pos+Vector2(-9,-8),pos+Vector2(12,-8)]),c)
	else:
		for j in 7:w.draw_circle(pos+Vector2(-j*4,8*sin(clock*5+j)),9-j,c)
	w.draw_circle(pos,size,c)
	for i in [-1,1]:
		w.draw_circle(pos+Vector2(i*size*.4,-2),size*.25,Color("18223e"))
		w.draw_circle(pos+Vector2(i*size*.4,-3),2,Color.WHITE)
	if boss:
		for i in cap:w.draw_rect(Rect2(pos.x-cap*9+i*18,pos.y-48,15,6),c if i<hp else Color("1d334a"))
