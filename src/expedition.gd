extends RefCounted
var depth=1
var run_seed=0
var extra=0
var pickup=0
var shields=0
var perks=[]
var daily=false
var date=""
var rng=RandomNumberGenerator.new()

func begin(is_daily):
	daily=is_daily
	date=Time.get_date_string_from_system(true)
	run_seed=date.hash() if daily else randi()
	depth=1
	extra=0
	pickup=0
	shields=0

func advance(id):
	match id:
		0:extra=mini(2,extra+1)
		1:pickup=mini(48,pickup+12)
		2:shields+=1
		3:shields+=2
	depth+=1

# Keep a clear chain of short segments through the generated room.
func room():
	rng.seed=run_seed+depth*127
	var n=mini(5,3+depth/4)
	var route=[]
	for i in n+2:
		route.append([120+1040*i/(n+1),rng.randi_range(195,568)])
	var obstacles=[]
	var reefs=[]
	var mines=[]
	for attempt in 150:
		if obstacles.size()>=mini(16,depth+5):break
		var p=Vector2(rng.randi_range(135,1145),rng.randi_range(214,555))
		var radius=rng.randi_range(32,61) if obstacles.size()%3!=2 else 20
		var ok=true
		for j in route.size()-1:
			var a=Vector2(route[j][0],route[j][1])
			var b=Vector2(route[j+1][0],route[j+1][1])
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<radius+39:ok=false
		for o in obstacles:
			if p.distance_to(o[0])<o[1]+radius+24:ok=false
		if ok:
			obstacles.append([p,radius])
			if radius==20:mines.append([p.x,p.y])
			else:reefs.append([p.x,p.y,radius])
	perks=[2,3]
	if pickup<48:perks.append(1)
	if extra<2:perks.append(0)
	if perks.size()>2:perks.remove_at(rng.randi_range(0,perks.size()-1))
	return ["Daily dive" if daily else "Depth %d"%depth,n+1+maxi(0,2-depth/3)+extra,route.front(),route.back(),route.slice(1,-1),reefs,mines]
