extends RefCounted
var zones=[]
var warped=false
const WORLDS=["Coral Gardens","The Current","Volcanic Rift","Frozen Abyss","The Deep Unknown"]
const HUES=["00a39f","197ad4","e95338","62d9e5","8962e5"]
const BASES=["041728","091332","320e25","0e3059","0c0525"]
var region=0

func setup(d,index):
	zones=d[7] if d.size()>7 else []
	region=clampi(index/11,0,4)
	warped=false

func apply(ship,dt):
	var inside=false
	for z in zones:
		var offset=Vector2(z[1],z[2])-ship.position
		if offset.length()>=z[3]:continue
		if z[0]=="portal":
			inside=true
			if not warped:
				ship.position=Vector2(z[4],z[5])
				warped=true
			break
		var flow=Vector2(z[4],z[5]) if z[0]=="jet" else offset.normalized().rotated(-.93)*800
		ship.velocity=(ship.velocity+flow*dt).normalized()*ship.velocity.length()
	if not inside:warped=false

func paint(w,t):
	for z in zones:
		var p=Vector2(z[1],z[2])
		var r=z[3]
		var c=Color("bd96ff") if z[0]=="portal" else Color("5edcff")
		w.draw_circle(p,r,Color(c,.12))
		w.draw_circle(p,r,c,false,1.6,true)
		if z[0]=="jet":
			var dir=Vector2(z[4],z[5]).normalized()
			for j in range(-1,2):
				var a=p+dir.orthogonal()*j*18+dir*(fmod(t*45,40)-20)
				w.draw_polyline(PackedVector2Array([a-dir.rotated(.7)*10,a,a-dir.rotated(-.7)*10]),c,3,true)
		else:
			for j in 4:
				var a=t*2+j*PI*.5
				w.draw_arc(p,r*(.3+j*.17),a,a+2.7,32,c,3,true)
