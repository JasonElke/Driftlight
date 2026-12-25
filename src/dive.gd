extends Node2D
const DATA = preload("res://src/levels.json")
const FONT = preload("res://art/bold.ttf")
const MONO = preload("res://art/mono.ttf")
const MINT = Color("63ffe0")
const GOLD = Color("ffce56")
const RED = Color("ff697d")
const WHITE = Color("e9faff")
const FIELD = Rect2(56,132,1168,506)
@onready var sub = $Sub
@onready var w = $World
@onready var ui = $HUD
var locker=preload("res://src/locker.gd").new()
var enemies=[]
var ocean=preload("res://src/ocean.gd").new()
var menu = preload("res://src/menu.gd").new()
var expedition=preload("res://src/expedition.gd").new()
var mode="campaign"
var elapsed=0.
var sonar=0.
var trial_index=0
var current=[]
var level = 0
var shots = 0
var pearls = []
var rocks = []
var mines = []
var gate: Vector2
var state = "ready"
var paused = false
var start: Vector2
var aim: Vector2
var checkpoint: Vector2
var saved = []
var trail = []
var bursts = []
var t = 0.
var muted = false
var profile = ConfigFile.new()
var profile_path="user://log.cfg"
var font = FontVariation.new()

func vec(p):
	return Vector2(p[0],p[1])

func _ready():
	predictor=ClassDB.instantiate("DriftPredictor") if ClassDB.class_exists("DriftPredictor") else preload("res://src/trace.gd").new()
	print("Trajectory engine: ",predictor.get_class())
	add_child(menu)
	font.base_font=FONT
	font.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):700}
	w.draw.connect(paint)
	ui.draw.connect(hud)
	sub.stopped.connect(finish_shot)
	sub.ricochet.connect(func(): tone(183,.08))
	profile.load(profile_path)
	locker.profile=profile
	muted=profile.get_value("audio","mute",false)
	if profile.get_value("video","fullscreen",false):DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	load_dive(clampi(profile.get_value("game","current",0),0,DATA.data.size()-1))
	menu.show_screen("home")

func solid(shape,p):
	var body=StaticBody2D.new()
	var collider=CollisionShape2D.new()
	collider.shape=shape
	body.position=p
	body.add_child(collider)
	w.add_child(body)

func load_dive(i):
	mode="campaign"
	level=i
	enter(DATA.data[i],i)
	profile.set_value("game","current",i)
	profile.save(profile_path)

func begin_run(daily):
	expedition.begin(daily)
	mode="daily" if daily else "endless"
	enter(expedition.room(),expedition.depth)

func perk(id):
	expedition.advance(id)
	enter(expedition.room(),expedition.depth)

func trial(index):
	mode="trial"
	trial_index=index
	enter(DATA.data[index],index)

func retry():
	if mode=="campaign":load_dive(level)
	elif mode=="trial":trial(trial_index)
	elif mode=="custom":enter(current,0)
	else:begin_run(mode=="daily")

func enter(d,i):
	menu.show_screen("")
	current=d
	ocean.setup(d,i)
	$Sea.material.set_shader_parameter("hue",Color(ocean.HUES[ocean.region]))
	$Sea.material.set_shader_parameter("base",Color(ocean.BASES[ocean.region]))
	elapsed=0.
	sonar=0.
	for child in w.get_children():
		w.remove_child(child)
		child.queue_free()
	for rect in [Rect2(0,0,1280,132),Rect2(0,638,1280,100),Rect2(0,0,56,720),Rect2(1224,0,56,720)]:
		var box=RectangleShape2D.new()
		box.size=rect.size
		solid(box,rect.get_center())
	locker.equip()
	if mode in ["daily","trial","custom"]:
		locker.active=0
		locker.bonus=0
		locker.radius=34
		locker.charge=false
	elif mode=="endless":locker.radius+=expedition.pickup
	sub.modulate=Color(locker.COLORS[locker.active])
	shots=int(d[1])+locker.bonus
	saved.clear()
	sub.position=vec(d[2])
	sub.velocity=Vector2.ZERO
	sub.scale_facing=1 if d[2][0]<d[3][0] else -1
	gate=vec(d[3])
	pearls=d[4].map(vec)
	enemies.clear()
	if d.size()>8:
		for spec in d[8]:
			enemies.append(preload("res://src/guardian.gd").new(spec,pearls.size(),ocean.region))
	rocks=d[5]
	mines=d[6].map(vec)
	for rock in rocks:
		var shape=CircleShape2D.new()
		shape.radius=rock[2]
		solid(shape,vec(rock))
	trail.clear()
	bursts.clear()
	paused=false
	state="ready"

func tone(freq,duration):
	if muted:return
	var sound=AudioStreamWAV.new()
	sound.mix_rate=22050
	var bytes=PackedByteArray()
	for i in int(duration*22050):
		var x=i/22050.
		bytes.append(int(28*(sin(TAU*freq*x)+.25*sin(TAU*freq*2.01*x))*minf(1,x*200)*(1.-x/duration)**2)&255)
	sound.data=bytes
	$Sound.stream=sound
	$Sound.play()

func launch(v):
	ocean.warped=false
	checkpoint=sub.position
	saved=pearls.duplicate()
	shots-=1
	state="moving"
	sub.velocity=v
	tone(125,.17)

func finish_shot():
	state="ready" if shots>0 else "lost"

func _physics_process(dt):
	if menu.screen!="" or paused:return
	if state in ["won","lost"]:return
	elapsed+=dt
	sonar=maxf(0.,sonar-dt)
	var caught=false
	for enemy in enemies:
		enemy.update(dt,sub.position,pearls.size())
	if state!="moving":return
	trail.push_front(sub.position)
	if trail.size()>35:trail.pop_back()
	ocean.apply(sub,dt)
	sub.advance(dt)
	var p=sub.position
	for enemy in enemies:
		if enemy.reach>0 and p.distance_to(enemy.pos)<enemy.reach:caught=true
	for m in mines:
		if p.distance_to(m)<36:caught=true
	if caught:
		bursts.append([p,t,RED])
		if mode=="endless" and expedition.shields>0:
			expedition.shields-=1
			shots+=1
		elif locker.active==2 and locker.charge:
			shots+=1
			locker.charge=false
		sub.position=checkpoint
		sub.velocity=Vector2.ZERO
		pearls=saved.duplicate()
		tone(70,.46)
		finish_shot()
		return
	for q in pearls.duplicate():
		if p.distance_to(q)<locker.radius:
			pearls.erase(q)
			bursts.append([q,t,MINT])
			tone(860-pearls.size()*110,.3)
	if pearls.is_empty() and p.distance_to(gate)<40:
		sub.velocity=Vector2.ZERO
		state="won"
		tone(1040,.45)
		if mode!="campaign":
			if mode=="trial":profile.set_value("time",str(trial_index),minf(elapsed,profile.get_value("time",str(trial_index),INF)))
			if mode=="endless":profile.set_value("run","record",maxi(expedition.depth,profile.get_value("run","record",0)))
			if mode=="daily":profile.set_value("daily",expedition.date,maxi(shots,profile.get_value("daily",expedition.date,-1)))
			profile.save(profile_path)
			return
		locker.reward(str(level))
		var best=maxi(shots,profile.get_value("best",str(level),-1))
		profile.set_value("best",str(level),best)
		profile.save(profile_path)

func next():
	if paused:paused=false
	elif mode=="custom":menu.show_screen("workshop")
	elif state=="won" and mode=="endless":menu.show_screen("perk")
	elif state=="won" and mode in ["daily","trial"]:menu.show_screen("home")
	elif state=="won":load_dive((level+1)%DATA.data.size())
	elif state=="lost":retry()

func toggle_pause():
	if state in ["won","lost"]:return
	if state=="aim":state="ready"
	paused=!paused

func _input(e):
	if menu.screen!="":
		menu.handle(e)
		return
	if e is InputEventKey and e.pressed and e.keycode==KEY_H:
		menu.show_screen("home")
		return
	if e.is_action_pressed("ui_cancel"):
		if state in ["won","lost"]:menu.show_screen("home")
		else:toggle_pause()
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_S:
				if sonar==0 and not paused:
					sonar=4.
					tone(720,.35)
			KEY_E:
				if mode=="custom":menu.show_screen("workshop")
			KEY_Z:
				if locker.active==4 and locker.charge and shots<int(current[1]) and state in ["ready","lost"] and not paused:
					sub.position=checkpoint
					pearls=saved.duplicate()
					shots+=1
					locker.charge=false
					state="ready"
			KEY_R:retry()
			KEY_SPACE,KEY_ENTER:next()
			KEY_M:mute()
	if e is InputEventMouseMotion and state=="aim":
		aim=(e.position-start).limit_length(180)
	if e is InputEventMouseButton:
		if e.button_index==2 and state=="aim":state="ready"
		if e.button_index!=1:return
		if e.pressed:
			if e.position.y<110 and e.position.x<332:
				menu.show_screen("home")
			elif e.position.y<110 and e.position.x>=1040:
				if e.position.x<1100:mute()
				elif e.position.x<1162:retry()
				else:toggle_pause()
			elif menu.screen!="" or paused or state in ["won","lost"]:
				if Rect2(490,415,300,62).has_point(e.position):next()
			elif state=="ready":
				start=e.position
				aim=Vector2.ZERO
				state="aim"
		elif state=="aim":
			aim=(e.position-start).limit_length(180)
			if aim.length()<9:state="ready"
			else:launch(aim*5)

func mute():
	muted=!muted
	profile.set_value("audio","mute",muted)
	profile.save(profile_path)

func _process(dt):
	if not paused and menu.screen=="":
		t+=dt
		if state!="moving" and trail.size():trail.pop_back()
		bursts=bursts.filter(func(b): return t-b[1]<.55)
	w.queue_redraw()
	ui.queue_redraw()

func panel(node,r,c,b,rad=18):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.border_color=b
	s.set_border_width_all(1)
	s.set_corner_radius_all(rad)
	node.draw_style_box(s,r)

func glow(p,r,c):
	for i in range(10,0,-1):
		w.draw_circle(p,r*i*.1,Color(c,.035))

func paint():
	panel(w,FIELD,Color("00143211"),Color("5cdee65c"),12)
	ocean.paint(w,t)
	for enemy in enemies:enemy.paint(w)
	for a in rocks:
		var p=vec(a)
		var r=a[2]
		w.draw_circle(p+Vector2(0,8),r,Color("01091c70"))
		w.draw_circle(p,r,Color("102842"))
		w.draw_arc(p,r,0,TAU,80,Color("428197"),2,true)
		for i in 12:
			var u=Vector2.from_angle(i*PI/6)
			var v=Vector2.from_angle((i+1)*PI/6)
			var h=p+Vector2(-.18,.19)*r
			w.draw_colored_polygon(PackedVector2Array([p+u*r,p+v*r,h+(v*.48*r),h+(u*.48*r)]),Color("285975").darkened(.38+.24*u.y+.1*sin(i*4.)))
		w.draw_arc(p,r-2,3.65,5.36,28,Color("70c8cb"),3,true)
		for i in 5:
			var q=p+Vector2.from_angle(i*1.7)*r*.58
			w.draw_circle(q,2,Color("5c96a8"))
	var open=pearls.is_empty()
	var c=GOLD if open else Color("92bbd5")
	glow(gate,86,c)
	w.draw_circle(gate,37,Color("082039"))
	for i in 3:
		var a=t*.55+i*TAU/3
		w.draw_arc(gate,41,a,a+1.76,26,c,4,true)
	w.draw_arc(gate,32,0,TAU,60,c,1,true)
	if open:
		w.draw_polyline(PackedVector2Array([gate+Vector2(-6,-12),gate+Vector2(6,0),gate+Vector2(-6,12)]),c,4,true)
	else:
		w.draw_arc(gate-Vector2(0,3),7,PI,TAU,20,c,3,true)
		w.draw_rect(Rect2(gate-Vector2(10,3),Vector2(20,14)),c)
		w.draw_circle(gate+Vector2(0,3),2,Color("0b2244"))
	for m in mines:
		glow(m,49,RED)
		for i in 8:
			var d=Vector2.from_angle(i*PI/4+t*.35)
			w.draw_line(m,m+d*21,RED,4,true)
		w.draw_circle(m,15,Color("441730"))
		w.draw_circle(m,15,RED,false,2,true)
		w.draw_circle(m,6+sin(t*5),RED)
	for q in pearls:
		var r=22+2*sin(t*3+q.x)
		glow(q,60,MINT)
		w.draw_circle(q,r,Color("77ffdb88"),false,1.3,true)
		w.draw_circle(q,12,MINT)
		w.draw_circle(q+Vector2(-2,-3),8,Color("edfff7"))
		w.draw_circle(q+Vector2(16,-16),3,MINT)
	for i in trail.size():w.draw_circle(trail[i],(35-i)*.17,Color("9fffff66"))
	for b in bursts:
		var f=(t-b[1])/.55
		for j in 14:w.draw_circle(b[0]+Vector2.from_angle(j*TAU/14)*f*64,4*(1-f),b[2])
	if ocean.region==4 and sonar<=2:
		w.draw_rect(FIELD,Color("05082158"))
	if sonar>2:
		w.draw_arc(sub.position,(4-sonar)*650,0,TAU,128,Color("6cffee88"),2,true)
	if state=="aim" and aim.length()>8:
		preview()
	elif state=="ready" and mode=="campaign" and level==0 and shots==5:
		for i in 7:
			w.draw_circle(sub.position+Vector2(.8,-.6)*(36+i*18+fmod(t*22,18)),3,Color(GOLD,.94-.1*i))

var predictor
func preview():
	var path=predictor.trace(sub.position,aim*5,rocks,ocean.zones)
	var last=sub.position
	for point in path:
		if point.distance_to(last)>13:
			w.draw_circle(point,3,GOLD)
			last=point
	w.draw_circle(path[-1],8,GOLD,false,2,true)

func label(x,y,msg,size,c=WHITE,mono=false,span=-1):
	ui.draw_string(MONO if mono else font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_CENTER if span>0 else HORIZONTAL_ALIGNMENT_LEFT,span,size,c)

func hud():
	panel(ui,Rect2(55,24,1170,84),Color("04162cef"),Color("245167"))
	for i in 3:
		ui.draw_arc(Vector2(100,56+i*9),18,.25,PI-.25,24,MINT,4,true)
	label(136,76,"DRIFTLIGHT",29)
	var d=current
	label(363,56,"DIVE  %02d / %02d"%[level+1,DATA.data.size()] if mode=="campaign" else mode.to_upper(),14,MINT,true)
	label(363,85,d[0],23)
	label(628,56,"PEARLS",14,MINT,true)
	for i in d[4].size():
		ui.draw_circle(Vector2(637+i*25,79),8,MINT,i<d[4].size()-pearls.size(),-1.0 if i<d[4].size()-pearls.size() else 2.0,true)
	label(823,56,"BOOSTS   "+locker.ITEMS[locker.active]+(" +" if locker.charge else ""),14,GOLD,true)
	for i in int(d[1])+locker.bonus:
		panel(ui,Rect2(823+i*18,70,15,17),GOLD if i<shots else Color("29364c"),Color.TRANSPARENT,4)
	for i in 3:
		var p=Vector2(1070+i*61,66)
		panel(ui,Rect2(p-Vector2(23,23),Vector2(46,46)),Color("102b43"),Color("244762"),12)
		if i==0:
			ui.draw_colored_polygon(PackedVector2Array([p+Vector2(-11,-4),p+Vector2(-6,-4),p+Vector2(0,-10),p+Vector2(0,10),p+Vector2(-6,4),p+Vector2(-11,4)]),WHITE)
			if muted:ui.draw_line(p+Vector2(-10,-10),p+Vector2(10,10),RED,3,true)
			else:ui.draw_arc(p,10,-1,1,16,WHITE,2,true)
		if i==1:
			ui.draw_arc(p,10,-PI*.85,PI*.99,32,WHITE,2,true)
			ui.draw_colored_polygon(PackedVector2Array([p+Vector2(-11,-2),p+Vector2(-2,-4),p+Vector2(-9,-12)]),WHITE)
		if i==2:
			for dx in [-5,5]:ui.draw_rect(Rect2(p+Vector2(dx-2,-9),Vector2(4,18)),WHITE)
	label(gate.x-70,minf(gate.y+67,648),"EXIT" if pearls.is_empty() else "LOCKED",14,GOLD if pearls.is_empty() else WHITE,true,140)
	var msg="Drag anywhere toward your target  •  Release to boost  •  Collect all pearls"
	if level==1:msg="Bounce off rocks and walls  •  The last circle marks your stop"
	if level>=2:msg="Avoid red mines  •  A hit costs one boost and resets that shot"
	if ocean.zones:msg="Blue currents bend your path   /   Violet rings teleport your sub"
	if enemies:
		msg={"shark":"Sharks chase you near their nest","jelly":"Slip past the patrolling jellyfish","eel":"Launch between the electric pulses","kraken":"Kraken   /   Each pearl breaks one heart. Dodge the red pulse!"}[enemies[0].kind]
	if ocean.region==4:msg="S for sonar   /   Reveal the abyss for two seconds"
	if enemies and enemies[0].kind=="kraken" and ocean.region==4:msg="S for sonar   /   Collect five pearls to defeat the Leviathan"
	if mode=="trial":msg="Time trial   /   Collect every pearl and reach the exit"
	if mode=="custom":msg="Test dive   /   R to retry   /   E to edit"
	if mode=="endless":msg="Depth %d   /   %d shields   /   Collect pearls to earn a perk"%[expedition.depth,expedition.shields]
	if mode=="daily":msg="Daily challenge   /   "+expedition.date+" UTC   /   Standard hull"
	if pearls.is_empty():msg="Exit open  •  Reach the gold ring"
	if mode=="trial":label(60,685,"%.2f s"%elapsed,20,GOLD,true,180)
	if state=="aim":msg="Power  %d%%     •     Right-click to cancel"%roundi(aim.length()/1.8)
	panel(ui,Rect2(250,654,780,48),Color("06182dec"),Color("245167"),24)
	label(250,685,msg,18,WHITE,false,780)
	if not paused and state not in ["won","lost"]:return
	ui.draw_rect(Rect2(0,108,1280,612),Color("020b1cbc"))
	panel(ui,Rect2(390,223,500,284),Color("092339"),Color("38718a"),26)
	label(390,275,"DIVE  %02d"%(level+1) if mode=="campaign" else d[0],16,MINT,true,500)
	var title="Paused" if paused else ("Out of boosts" if state=="lost" else ("Ocean cleared!" if level==DATA.data.size()-1 else "Dive complete"))
	if mode!="campaign" and not paused:title="Dive complete" if state=="won" else "Run over"
	label(390,338,title,40,WHITE,false,500)
	var desc="R to restart   /   H for home" if paused else ("Try a shorter drag for finer control" if state=="lost" else "Boosts left   %d     /     Best   %d"%[shots,profile.get_value("best",str(level),0)])
	if mode!="campaign" and not paused:desc="Boosts left   %d"%shots if state=="won" else "Start a new run"
	if mode=="trial" and state=="won":desc="%.2f s    /    Best %.2f s"%[elapsed,profile.get_value("time",str(trial_index),elapsed)]
	label(390,378,desc,18,WHITE,false,500)
	panel(ui,Rect2(490,415,300,62),MINT,MINT)
	if mode=="custom" and not paused:
		label(490,454,"Edit layout",22,Color("052135"),false,300)
		return
	if mode!="campaign" and state=="won":
		label(490,454,"Choose upgrade" if mode=="endless" else "Home",22,Color("052135"),false,300)
		return
	label(490,454,"Resume" if paused else ("Retry" if state=="lost" else ("Play again" if level==DATA.data.size()-1 else "Next dive")),22,Color("052135"),false,300)
