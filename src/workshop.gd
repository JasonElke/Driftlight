extends RefCounted
var data=["Workshop",7,[152,371],[1110,371],[[400,238],[800,525]],[[620,364,54]],[]]
var tools=["Start","Exit","Pearl","Reef","Mine","Erase"]
var selected=2
var path=[]
var note="Choose an item and click the field. Right click to erase."
var planner=preload("res://src/planner.gd").new()

func validate(d):
	if not d is Array or d.size()!=7 or d[0]!="Workshop":return false
	if typeof(d[1]) not in [TYPE_INT,TYPE_FLOAT] or d[1]<1 or d[1]>10 or d[1]!=floor(d[1]):return false
	for k in [4,5,6]:
		if not d[k] is Array or d[k].size()>(5 if k==4 else 12):return false
	var used=[]
	for k in range(2,7):
		for a in [d[k]] if k<4 else d[k]:
			if not a is Array or a.size()!=(3 if k==5 else 2):return false
			for v in a:
				if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v):return false
			if k==5 and a[2]!=54:return false
			var r=[0,0,24,42,22,54,21][k]
			var p=Vector2(a[0],a[1])
			if not Rect2(60,136,1160,498).grow(-r).has_point(p):return false
			for other in used:
				if other[0].distance_to(p)<other[1]+r+8:return false
			used.append([p,r])
	return true

func change(p,erase):
	var d=data.duplicate(true)
	var a=[roundi(p.x),roundi(p.y)]
	var k=5 if erase else selected
	if k==5:
		for group in [d[4],d[5],d[6]]:
			for item in group.duplicate():
				if p.distance_to(Vector2(item[0],item[1]))<(54 if item.size()==3 else 24):group.erase(item)
	elif k<2:d[2+k]=a
	else:d[k+2].append(a+[54] if k==3 else a)
	if validate(d):
		data=d
		path=[]
		note="Up to 5 pearls, 12 mines and 12 reefs. Solve to preview a route."
	else:note="Too close, outside the field or item limit reached."

func restore(text):
	var d=JSON.parse_string(text) if text.length()<4096 else null
	if validate(d):
		data=d
		data[1]=int(data[1])
		path=[]
		note="Layout loaded"
	else:note="Invalid layout. Previous layout kept."

func action(id,game):
	match id:
		0,1:data[1]=clampi(data[1]+(-1 if id==0 else 1),1,10)
		2:
			path=planner.solve(data)
			note="No direct route found" if path.is_empty() else "Suggested route uses %d boosts"%[path.size()-1]
		3:
			game.profile.set_value("workshop","slot",JSON.stringify(data))
			note="Saved locally" if game.profile.save(game.profile_path)==OK else "Could not save"
		4:restore(game.profile.get_value("workshop","slot",""))
		5:
			DisplayServer.clipboard_set(JSON.stringify(data))
			note="Map code copied. Share it with another player."
		6:restore(DisplayServer.clipboard_get())
		7:
			if data[4].is_empty():note="Place at least one pearl"
			else:
				game.mode="custom"
				game.enter(data.duplicate(true),0)
		8:game.menu.show_screen("home")

func paint(m):
	for i in tools.size():
		m.add(Rect2(65+i*193,13,181,46),("> " if i==selected else "")+tools[i],select.bind(i))
	var names=["−","+","Solve","Save","Load","Copy","Paste","Play","Home"]
	for i in names.size():
		m.add(Rect2(65+i*129,68,118,46),names[i],action.bind(i,m.game))
	m.game.panel(m,m.game.FIELD,Color("06172c77"),Color("408086"))
	for i in range(1,path.size()):m.draw_dashed_line(path[i-1],path[i],Color.GOLD,2,9)
	for k in range(2,7):
		for a in [data[k]] if k<4 else data[k]:
			var p=Vector2(a[0],a[1])
			var c=[null,null,Color.GOLD,Color.WHITE,m.MINT,Color("46789b"),Color("f9536f")][k]
			m.draw_circle(p,[0,0,22,39,14,54,19][k],c,k!=3,-1 if k!=3 else 4,true)
			if k in [2,3]:m.draw_string(m.game.font,p+Vector2(-45,5),"IN" if k==2 else "EXIT",HORIZONTAL_ALIGNMENT_CENTER,90,15,m.INK if k==2 else c)
	m.line(677,"Boosts %d    /    %s"%[data[1],note],18)

func select(i):
	selected=i
