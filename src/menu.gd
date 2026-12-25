extends Control
var game
var screen=""
var buttons=[]
var focus=0
var page=0
var timed=false
const SHIP=preload("res://art/pilot.svg")
var workshop=preload("res://src/workshop.gd").new()
const MINT=Color("63ffe0")
const INK=Color("071c31")

func _ready():
	game=get_parent()
	mouse_filter=MOUSE_FILTER_IGNORE
	draw.connect(paint)

func show_screen(name):
	screen=name
	if name=="home":
		game.get_node("Sea").material.set_shader_parameter("hue",Color("00a39f"))
		game.get_node("Sea").material.set_shader_parameter("base",Color("041728"))
	game.sub.visible=name==""
	game.w.visible=name==""
	game.ui.visible=name==""
	focus=0
	buttons.clear()
	queue_redraw()

func add(rect,title,action):
	var i=buttons.size()
	buttons.append([rect,action])
	var on=i==focus
	game.panel(self,rect,MINT if on else Color("0b2942ed"),MINT if on else Color("346680"),14)
	draw_string(game.font,rect.position+Vector2(0,rect.size.y*.5+7),title,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,20,INK if on else Color.WHITE)

func line(y,text,size,c=Color.WHITE):
	draw_string(game.font,Vector2(0,y),text,HORIZONTAL_ALIGNMENT_CENTER,1280,size,c)

func column(items):
	for i in items.size():
		add(Rect2(440,254+i*56,400,50),items[i][0],items[i][1])

func paint():
	if screen=="":return
	buttons.clear()
	draw_rect(Rect2(0,0,1280,720),Color("02172c44"))
	if screen=="workshop":
		workshop.paint(self)
		return
	if screen!="home":line(85,"D R I F T L I G H T      /      D I V E   C O N T R O L",16,MINT)
	match screen:
		"home":
			hero()
			var items=[["Continue   /   %02d"%(game.level+1),func():game.load_dive(game.level)],
				["Campaign",open_map.bind(false)],
				["Expeditions",func():show_screen("runs")],
				["Hangar",func():show_screen("hangar")],
				["Workshop",func():show_screen("workshop")],
				["Settings",func():show_screen("settings")],
				["Quit",func():get_tree().quit()]]
			for i in items.size():add(Rect2(780,140+i*64,368,52),items[i][0],items[i][1])
		"runs":
			line(182,"Expeditions",58)
			line(225,"One life per run. Restarting resets your depth and perks.",18,MINT)
			var best=game.profile.get_value("daily",Time.get_date_string_from_system(true),-1)
			column([["Endless    /    Record %d"%game.profile.get_value("run","record",0),game.begin_run.bind(false)],
				["Time trial",open_map.bind(true)],
				["Daily    /    "+("Unplayed" if best<0 else "%d left"%best),game.begin_run.bind(true)],
				["Back",show_screen.bind("home")]])
		"perk":
			line(180,"Choose a dive upgrade",45)
			line(225,"Active until the expedition ends",20,MINT)
			var items=[]
			for id in game.expedition.perks:
				items.append([["+1 boost per dive","+12 pickup radius","+1 impact shield","+2 impact shields"][id],game.perk.bind(id)])
			column(items)
		"hangar":
			line(155,"Hangar",50)
			var kit=game.locker
			line(197,"%d credits    /    Earn 2 per first clear    /    Select to buy or equip"%kit.credits(),19,MINT)
			for i in kit.ITEMS.size():
				var status="Equipped" if i==game.profile.get_value("locker","selected",0) else ("Equip" if kit.inventory() & (1<<i) else "%d cr"%i)
				add(Rect2(320,233+i*65,640,52),"%s     /     %s     /     %s"%[kit.ITEMS[i],kit.INFO[i],status],equip.bind(i))
			add(Rect2(490,575,300,50),"Back",show_screen.bind("home"))
		"settings":
			line(182,"Settings",58)
			column([["Sound    "+("Off" if game.muted else "On"),game.mute],
				["Windowed" if DisplayServer.window_get_mode()==3 else "Fullscreen",fullscreen],
				["Back",func():show_screen("home")]])
			line(551,"Drag to boost    /    Right click to cancel    /    R to retry",18)
			line(581,"Esc to pause    /    H for home    /    M for sound",18)
		"map":
			line(153,game.ocean.WORLDS[page],46)
			line(188,("TIME TRIAL" if timed else "CAMPAIGN")+"     /     %02d of 05"%(page+1),16,MINT)
			for j in 11:
				var i=page*11+j
				var score=game.profile.get_value("best",str(i),-1)
				var suffix="   +" if score>=0 else ""
				if timed:
					var best=game.profile.get_value("time",str(i),0.)
					suffix="  %.1fs"%best if best>0 else ""
				add(Rect2(136+(j%3)*340,222+(j/3)*74,328,60),"%02d    %s%s"%[i+1,game.DATA.data[i][0],suffix],game.trial.bind(i) if timed else game.load_dive.bind(i))
			add(Rect2(136,548,328,52),"Previous region",turn.bind(-1))
			add(Rect2(476,548,328,52),"Home",show_screen.bind("home"))
			add(Rect2(816,548,328,52),"Next region",turn.bind(1))
	line(678,"Arrow keys to navigate     /     Enter to select",16,Color("9cbecf"))

func fullscreen():
	var mode=DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==3 else DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(mode)
	game.profile.set_value("video","fullscreen",mode==3)
	game.profile.save(game.profile_path)

func handle(e):
	if buttons.is_empty():return
	if screen=="workshop" and e is InputEventMouseButton and e.pressed and e.button_index in [1,2] and game.FIELD.has_point(e.position):
		workshop.change(e.position,e.button_index==2)
		queue_redraw()
		return
	var activate=false
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		for i in buttons.size():
			if buttons[i][0].has_point(e.position):
				focus=i
				activate=e is InputEventMouseButton and e.pressed and e.button_index==1
				break
	if e is InputEventKey and e.pressed and not e.echo:
		var step=3 if screen=="map" else 1
		match e.keycode:
			KEY_ESCAPE:show_screen("home")
			KEY_UP:focus=posmod(focus-step,buttons.size())
			KEY_DOWN:focus=posmod(focus+step,buttons.size())
			KEY_LEFT:focus=posmod(focus-1,buttons.size())
			KEY_RIGHT,KEY_TAB:focus=posmod(focus+1,buttons.size())
			KEY_SPACE,KEY_ENTER:activate=true
	if activate:
		var action=buttons[focus][1]
		game.tone(490,.09)
		action.call()
	queue_redraw()

func equip(i):
	if game.locker.select(i):
		game.profile.save(game.profile_path)
	else:game.tone(74,.25)

func open_map(use_timer):
	timed=use_timer
	page=game.level/11
	show_screen("map")

func turn(diff):
	page=posmod(page+diff,5)
	buttons.clear()
	focus=0
	queue_redraw()

func _process(_dt):
	if screen=="home":queue_redraw()

func hero():
	var t=Time.get_ticks_msec()*.001
	var p=Vector2(393,432+9*sin(t*1.7))
	for i in 3:
		var a=t*(.18+i*.04)+i*2
		draw_arc(p,156+i*14,a,a+4.3,100,Color("63ffe04c"),1.6,true)
		draw_circle(p+Vector2.from_angle(a)*(156+i*14),4,MINT)
	for i in 19:
		draw_circle(Vector2(225-fmod(i*27+t*31,148),425+sin(i*7+t)*32),2+i%5,Color("b6f7ff88"),false,1.5,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(126,-13),p+Vector2(350,-108),p+Vector2(350,101),p+Vector2(126,13)]),Color("fff5940d"))
	draw_texture_rect(SHIP,Rect2(p-Vector2(151,151),Vector2(302,302)),false)
	draw_string(game.font,Vector2(70,161),"DRIFTLIGHT",HORIZONTAL_ALIGNMENT_CENTER,650,85,Color.WHITE)
	draw_string(game.MONO,Vector2(70,205),"I N T O   T H E   A B Y S S",HORIZONTAL_ALIGNMENT_CENTER,650,20,MINT)
	draw_string(game.font,Vector2(780,105),"DIVE CONTROL     /     2.0",HORIZONTAL_ALIGNMENT_CENTER,368,17,MINT)
