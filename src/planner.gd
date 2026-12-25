extends RefCounted
# Visibility graph followed by a shortest tour over pearl subsets.
var nodes=[]
var blockers=[]
var paths={}
var memo={}
var goal=0

func clear(a,b):
	if a.distance_to(b)>769:return false
	for ob in blockers:
		if ob[0].distance_to(Geometry2D.get_closest_point_to_segment(ob[0],a,b))<ob[1]+3:return false
	return true

func solve(d):
	nodes.clear()
	blockers.clear()
	paths.clear()
	memo.clear()
	for p in [d[2]]+d[4]+[d[3]]:nodes.append(Vector2(p[0],p[1]))
	goal=nodes.size()-1
	for a in d[5]+d[6]:
		blockers.append([Vector2(a[0],a[1]),a[2]+16 if a.size()==3 else 36])
	for x in range(96,1200,86):
		for y in range(170,616,72):
			var p=Vector2(x,y)
			if clear(p,p):nodes.append(p)
	var neighbors=[]
	for i in nodes.size():
		neighbors.append([])
		for j in i:
			if clear(nodes[i],nodes[j]):
				neighbors[j].append(i)
				neighbors[i].append(j)
	for source in goal:
		var queue=[source]
		var routes={source:[]}
		while queue:
			var i=queue.pop_front()
			for j in neighbors[i]:
				if not routes.has(j):
					routes[j]=routes[i]+[nodes[j]]
					queue.append(j)
		if not routes.has(goal):return []
		paths[source]=routes
	return [nodes[0]]+tour(0,(1<<(goal-1))-1)

func tour(at,remaining):
	if remaining==0:return paths[at][goal]
	var key=Vector2i(at,remaining)
	if memo.has(key):return memo[key]
	var best=[]
	for j in range(1,goal):
		var bit=1<<(j-1)
		if remaining & bit:
			var route=paths[at][j]+tour(j,remaining^bit)
			if best.is_empty() or route.size()<best.size():best=route
	memo[key]=best
	return best
