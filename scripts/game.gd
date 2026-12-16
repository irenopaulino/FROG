extends Node2D

# Coordinates in world pixels. Ground and ledges are real solid colliders.
const W = 960.0
const H = 540.0
const END_X = 6140.0
const GRAV = 1900.0
const INK = Color("183b35")
const MOSS = Color("5b8954")
const LIME = Color("9cd864")
const CREAM = Color("e1edaa")
const GOLD = Color("ffdb83")
const WATER = Color("287e88")
var terrain: Array[Rect2] = [Rect2(0,418,870,420),Rect2(870,495,660,343),Rect2(1530,418,620,420),Rect2(2150,348,420,490),Rect2(2570,418,580,420),Rect2(3150,540,760,298),Rect2(3910,430,510,408),Rect2(4420,364,480,474),Rect2(4900,418,520,420),Rect2(5420,468,310,370),Rect2(5730,402,650,436),Rect2(390,332,160,20),Rect2(645,267,145,20),Rect2(980,368,145,18),Rect2(1240,315,150,18),Rect2(1650,324,155,22),Rect2(1900,254,170,22),Rect2(2290,226,180,22),Rect2(2700,310,175,20),Rect2(2900,238,130,20),Rect2(3250,375,165,18),Rect2(3510,303,160,18),Rect2(3740,355,125,18),Rect2(4080,308,160,20),Rect2(4350,249,150,20),Rect2(4700,214,145,20),Rect2(5070,301,180,20),Rect2(5500,327,130,18)]
var pools: Array[Rect2] = [Rect2(870,398,660,97),Rect2(3150,395,760,145)]
var fly_positions: Array[Vector2] = [Vector2(200,354),Vector2(455,283),Vector2(710,213),Vector2(940,350),Vector2(1060,320),Vector2(1310,265),Vector2(1430,450),Vector2(1630,360),Vector2(1740,270),Vector2(1980,200),Vector2(2220,292),Vector2(2370,172),Vector2(2620,355),Vector2(2780,257),Vector2(2970,184),Vector2(3240,452),Vector2(3330,320),Vector2(3590,250),Vector2(3800,300),Vector2(3860,475),Vector2(4120,255),Vector2(4405,200),Vector2(4780,160),Vector2(5000,360),Vector2(5160,245),Vector2(5540,278),Vector2(5840,345),Vector2(6100,335)]
var enemies: Array[Dictionary] = []
var flies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var decor: Array[Dictionary] = []
var frog: CharacterBody2D
var cam := Vector2.ZERO
var t := 0.0
var face := 1.0
var squash := Vector2.ONE
var landing_time := 0.0
var pose_time := 0.0
var jumps := 0
var coyote := 0.0
var buffer := 0.0
var tongue := 0.0
var tongue_dir := Vector2.RIGHT
var tongue_length := 0.0
var tongue_hit := false
var tongue_tip := Vector2.ZERO
var cooldown := 0.0
var was_floor := false
var swimming := false
var hp := 3
var score := 0
var checkpoint := Vector2(105,398)
var checkpoint_x := 0.0
var invuln := 0.0
var shake := 0.0
var hitstop := 0.0
var flash := 0.0
var message := ""
var message_time := 0.0
var game_state := 0 # 0 playing, 1 lost, 2 escaped
var touch_points: Dictionary = {}
var jump_request := false
var tongue_request := false
var controls_visible := false
var rng := RandomNumberGenerator.new()
var audio: AudioStreamPlayer
var sounds: Dictionary = {}

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("16353e"))
	rng.seed = 217
	for i in range(135):
		decor.append({"x":rng.randf_range(0,6350),"h":rng.randf_range(12,53),"w":rng.randf_range(8,22),"v":rng.randf()})
	for r in terrain:
		var body := StaticBody2D.new()
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		body.position = r.get_center()
		body.add_child(col)
		add_child(body)
	frog = CharacterBody2D.new()
	frog.floor_snap_length = 0.0
	var collider := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 15.0
	capsule.height = 34.0
	collider.shape = capsule
	frog.add_child(collider)
	add_child(frog)
	controls_visible = DisplayServer.is_touchscreen_available()
	audio = AudioStreamPlayer.new()
	add_child(audio)
	for spec in [["hop",220.0,380.0,0.09],["jump",210.0,570.0,0.16],["lick",780.0,160.0,0.12],["eat",520.0,980.0,0.15],["hurt",150.0,65.0,0.25],["splash",260.0,75.0,0.2],["win",440.0,880.0,0.36]]:
		sounds[spec[0]] = make_sound(spec[1],spec[2],spec[3])
	reset_game()

func make_sound(start: float, finish: float, duration: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var count := int(duration*22050)
	var data := PackedByteArray()
	data.resize(count*2)
	var phase := 0.0
	for i in range(count):
		var u := float(i)/float(count)
		phase += TAU*lerpf(start,finish,u)/22050.0
		var amp := sin(phase)*0.75 + sin(phase*2.01)*0.16
		var sample := int(amp*sin(PI*pow(u,0.7))*pow(1.0-u,1.3)*11000.0)
		data.encode_s16(i*2,sample)
	stream.data = data
	return stream

func sfx(which: String) -> void:
	if sounds.has(which):
		audio.stream = sounds[which]
		audio.play()

func reset_game() -> void:
	frog.position = Vector2(105,398)
	frog.velocity = Vector2.ZERO
	cam = Vector2.ZERO
	hp = 3
	score = 0
	jumps = 0
	coyote = 0.0
	buffer = 0.0
	cooldown = 0.0
	tongue = 0.0
	invuln = 0.0
	swimming = false
	was_floor = false
	game_state = 0
	hitstop = 0.0
	shake = 0.0
	flash = 0.0
	squash = Vector2.ONE
	landing_time = 0.0
	pose_time = 0.0
	jump_request = false
	tongue_request = false
	checkpoint = frog.position
	checkpoint_x = 0.0
	particles.clear()
	flies.clear()
	for i in range(fly_positions.size()):
		flies.append({"base":fly_positions[i],"pos":fly_positions[i],"alive":true,"phase":i*1.91})
	enemies.clear()
	add_enemy("fox", 1810, 1585, 2090, 394)
	add_enemy("hawk", 1190, 900, 1510, 120)
	add_enemy("eagle", 2430, 2170, 2840, 95)
	add_enemy("fox", 2920, 2610, 3100, 394)
	add_enemy("hawk", 3490, 3190, 3900, 105)
	add_enemy("fox", 4150, 3930, 4380, 406)
	add_enemy("eagle", 4780, 4450, 5200, 105)
	add_enemy("fox", 5160, 4925, 5390, 394)
	add_enemy("hawk", 5740, 5460, 6000, 110)
	show_message("O BREJO AO AMANHECER",3.0)

func add_enemy(kind: String, x: float, low: float, high: float, y: float) -> void:
	enemies.append({"kind":kind,"pos":Vector2(x,y),"home":Vector2(x,y),"lo":low,"hi":high,"dir":-1.0,"state":0,"clock":0.0,"target":Vector2.ZERO})

func show_message(value: String, seconds: float) -> void:
	message = value
	message_time = seconds

func toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not controls_visible:
		if Rect2(905,8,47,49).has_point(event.position):
			toggle_fullscreen()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			toggle_fullscreen()
		if event.keycode in [KEY_SPACE, KEY_Z, KEY_UP, KEY_W]:
			jump_request = true
		if event.keycode in [KEY_X,KEY_K,KEY_J]:
			tongue_request = true
		if event.keycode == KEY_R and game_state != 0:
			reset_game()
	if event is InputEventScreenTouch:
		controls_visible = true
		if event.pressed:
			var p: Vector2 = event.position
			if Rect2(905,8,47,49).has_point(p):
				toggle_fullscreen()
				return
			touch_points[event.index] = p
			if game_state != 0:
				reset_game()
			elif p.x > 670 and p.y > 350:
				if p.x > 805:
					jump_request = true
				else:
					tongue_request = true
		else:
			touch_points.erase(event.index)
	if event is InputEventScreenDrag:
		touch_points[event.index] = event.position

func axis() -> float:
	var result := (1.0 if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D) else 0.0)-(1.0 if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A) else 0.0)
	for p in touch_points.values():
		if p.y > 350 and p.x < 285:
			result = -1.0 if p.x < 120 else 1.0
	return result

func in_water(p: Vector2) -> bool:
	for r in pools:
		if r.grow(4).has_point(p):
			return true
	return false

func _physics_process(delta: float) -> void:
	var dt := minf(delta,0.04)
	t += dt
	message_time = maxf(0.0,message_time-dt)
	flash = maxf(0.0,flash-dt*3.5)
	shake = move_toward(shake,0.0,dt*32.0)
	if game_state != 0:
		queue_redraw()
		return
	if hitstop > 0.0:
		hitstop -= dt
		queue_redraw()
		return
	var move := axis()
	landing_time = maxf(0.0,landing_time-dt)
	pose_time = maxf(0.0,pose_time-dt)
	if move != 0.0:
		face = move
	if jump_request:
		buffer = 0.13
	jump_request = false
	buffer = maxf(0.0,buffer-dt)
	cooldown = maxf(0.0,cooldown-dt)
	invuln = maxf(0.0,invuln-dt)
	var ground := frog.is_on_floor()
	if ground:
		coyote = 0.11
		jumps = 0
	else:
		coyote = maxf(0.0,coyote-dt)
	var now_water := in_water(frog.position+Vector2(0,5))
	if now_water != swimming:
		burst(frog.position,16,Color("8cdbd2"),160.0)
		sfx("splash")
	swimming = now_water
	if swimming:
		jumps = 0
		var vertical := 1.0 if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) else 0.0
		frog.velocity.y = move_toward(frog.velocity.y,120.0 if vertical > 0.0 else -35.0,dt*450.0)
		frog.velocity.x = move*255.0
	else:
		frog.velocity.y = minf(frog.velocity.y+GRAV*dt,1050.0)
		frog.velocity.x = move*350.0
	if buffer > 0.0 and (ground or coyote > 0.0 or jumps < 2 or swimming):
		var second := not ground and coyote <= 0.0 and not swimming and jumps >= 1
		frog.velocity.y = -635.0 if second else -680.0
		landing_time = 0.0
		pose_time = 0.085
		jumps = 2 if second else 1
		coyote = 0.0
		buffer = 0.0
		squash = Vector2(0.67,1.48)
		burst(frog.position+Vector2(0,14),13 if second else 8,Color("b7d694"),135.0)
		sfx("jump")
	elif ground and move != 0.0 and landing_time <= 0.0:
		frog.velocity.y = -218.0
		coyote = 0.26
		pose_time = 0.055
		squash = Vector2(0.78,1.31)
		burst(frog.position+Vector2(0,15),4,Color("b0b884"),75.0)
		sfx("hop")
	# Walking off a ledge consumes the first jump after coyote time.
	if not ground and coyote <= 0.0 and jumps == 0 and not swimming:
		jumps = 1
	var vy := frog.velocity.y
	frog.move_and_slide()
	frog.position.x = clampf(frog.position.x,20.0,END_X+70.0)
	if frog.is_on_floor() and not was_floor and vy > 90.0:
		landing_time = 0.047
		pose_time = 0.047
		squash = Vector2(1.46,0.60)
		burst(frog.position+Vector2(0,16),8,Color("c1c58a"),minf(vy*0.32,170.0))
		shake = maxf(shake,clampf(vy/190.0,0.8,3.1))
	was_floor = frog.is_on_floor()
	var stretch := 0.0 if frog.is_on_floor() else clampf(absf(frog.velocity.y)/750.0,0.0,0.36)
	var target_squash := Vector2(1.0-stretch*0.65,1.0+stretch)
	if landing_time > 0.0 and frog.is_on_floor():
		target_squash = Vector2(1.38,0.67)
	if pose_time <= 0.0:
		squash = squash.lerp(target_squash,1.0-exp(-dt*22.0))
	update_tongue(dt)
	update_enemies(dt)
	update_particles(dt)
	if frog.position.y > 740.0:
		damage(Vector2.ZERO,true)
	if frog.position.x > 1600 and checkpoint_x < 1600:
		checkpoint = Vector2(1580,397)
		checkpoint_x = 1600
		show_message("MARGEM DAS RAPOSAS",2.0)
	if frog.position.x > 3940 and checkpoint_x < 3940:
		checkpoint = Vector2(3940,410)
		checkpoint_x = 3940
		show_message("BOSQUE DAS ÁGUIAS",2.0)
	if frog.position.x >= END_X and game_state == 0:
		game_state = 2
		sfx("win")
	var desired := Vector2(clampf(frog.position.x-460.0+face*60.0,0.0,5400.0),clampf(frog.position.y-315.0,-140.0,120.0))
	cam.x = lerpf(cam.x,desired.x,1.0-exp(-dt*9.0))
	cam.y = lerpf(cam.y,desired.y,1.0-exp(-dt*7.0))
	queue_redraw()

func update_tongue(dt: float) -> void:
	for f in flies:
		var base: Vector2 = f.base
		f.pos = base + Vector2(sin(t*2.4+f.phase)*15.0,cos(t*3.1+f.phase)*10.0)
	if tongue_request and cooldown <= 0.0:
		tongue = 0.18
		cooldown = 0.23
		tongue_hit = false
		tongue_dir = Vector2(face,-0.12).normalized()
		var best := 190.0
		for f in flies:
			if not f.alive:
				continue
			var d: Vector2 = f.pos-frog.position
			if d.length() < best and d.x*face > -22.0 and absf(d.y) < 140.0:
				best = d.length()
				tongue_dir = d.normalized()
		sfx("lick")
		squash = Vector2(1.13,0.91)
	tongue_request = false
	if tongue <= 0.0:
		return
	tongue = maxf(0.0,tongue-dt)
	var u := 1.0-tongue/0.18
	tongue_length = 175.0*(minf(u/0.30,1.0) if u < 0.30 else maxf(0.0,(1.0-u)/0.70))
	var mouth := frog.position+Vector2(face*20.0,1.0)
	tongue_tip = mouth+tongue_dir*tongue_length
	if not tongue_hit and u < 0.75:
		for f in flies:
			if f.alive and Geometry2D.get_closest_point_to_segment(f.pos,mouth,tongue_tip).distance_to(f.pos) < 17.0:
				f.alive = false
				score += 1
				tongue_hit = true
				burst(f.pos,14,GOLD,170.0)
				shake = 2.8
				hitstop = 0.025
				sfx("eat")
				break

func update_enemies(dt: float) -> void:
	for e in enemies:
		var p: Vector2 = e.pos
		var target: Vector2 = frog.position-p
		var kind: String = e.kind
		if absf(target.x) > 1050.0:
			continue
		if kind == "fox":
			var danger := absf(target.x)<265.0 and absf(target.y)<85.0 and not swimming
			if danger:
				e.dir = 1.0 if target.x >= 0.0 else -1.0
			p.x += e.dir*dt*(315.0 if danger else 76.0)
			if p.x < e.lo or p.x > e.hi:
				p.x = clampf(p.x,e.lo,e.hi)
				e.dir = -e.dir
			if absf(target.x)<49.0 and absf(target.y)<37.0:
				damage(p)
		else:
			var home: Vector2 = e.home
			e.clock += dt
			match int(e.state):
				0:
					p.x += e.dir*dt*(100.0 if kind=="hawk" else 77.0)
					p.y = home.y+sin(t*1.7+home.x)*17.0
					if p.x < e.lo or p.x > e.hi:
						p.x = clampf(p.x,e.lo,e.hi)
						e.dir = -e.dir
					if absf(target.x)<275.0 and not swimming and e.clock>1.4:
						e.state = 1
						e.clock = 0.0
						e.target = frog.position+Vector2(frog.velocity.x*0.2,0)
				1:
					if e.clock > 0.62:
						e.state = 2
						e.clock = 0.0
				2:
					var dest: Vector2 = e.target
					p = p.move_toward(dest,dt*(560.0 if kind=="hawk" else 435.0))
					if p.distance_to(frog.position)<39.0 and not swimming:
						damage(p)
					if p.distance_to(dest)<10.0 or e.clock>1.2:
						e.state = 3
						e.clock = 0.0
				3:
					p = p.move_toward(Vector2(clampf(p.x,e.lo,e.hi),home.y),dt*280.0)
					if absf(p.y-home.y)<8.0:
						e.state = 0
						e.clock = 0.0
		e.pos = p

func damage(origin: Vector2, fall: bool = false) -> void:
	if invuln > 0.0 and not fall:
		return
	hp -= 1
	invuln = 1.5
	shake = 12.0
	flash = 0.6
	hitstop = 0.075
	sfx("hurt")
	burst(frog.position,18,Color("f6a17d"),210.0)
	if hp <= 0:
		game_state = 1
	elif fall:
		frog.position = checkpoint
		frog.velocity = Vector2.ZERO
	else:
		frog.velocity = Vector2(signf(frog.position.x-origin.x)*320.0,-340.0)
		show_message("FUJA DOS PREDADORES!",1.0)

func burst(p: Vector2, count: int, color: Color, speed: float) -> void:
	for i in range(count):
		var a := rng.randf_range(-PI,0.0)
		particles.append({"p":p,"v":Vector2(cos(a),sin(a))*rng.randf_range(speed*0.3,speed),"life":rng.randf_range(0.18,0.48),"c":color,"r":rng.randf_range(1.5,4.5)})
	while particles.size()>230:
		particles.pop_front()

func update_particles(dt: float) -> void:
	for i in range(particles.size()-1,-1,-1):
		var p := particles[i]
		p.life -= dt
		if p.life <= 0.0:
			particles.remove_at(i)
			continue
		p.v += Vector2(0,340)*dt
		p.p += p.v*dt

func ellipse(p: Vector2, radii: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU*i/24.0
		pts.append(p+Vector2(cos(a)*radii.x,sin(a)*radii.y))
	draw_colored_polygon(pts,color)

func poly(pts: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts),color)

func label_at(p: Vector2, txt: String, size: int, color: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font,p,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	if not is_instance_valid(frog):
		return
	# Far sky, haze, forest layers; each uses a different XY parallax factor.
	for i in range(12):
		var y := float(i)*45.0
		draw_rect(Rect2(0,y,W,46),Color("244d58").lerp(Color("94b5a0"),i/11.0))
	draw_circle(Vector2(760-cam.x*0.035,118-cam.y*0.07),67,Color("e4d9a4"))
	draw_circle(Vector2(760-cam.x*0.035,118-cam.y*0.07),82,Color(0.9,0.87,0.68,0.08))
	for layer in range(3):
		var factor := 0.12+layer*0.13
		var base_y := 330.0+layer*42.0-cam.y*factor
		var color: Color = [Color("6d9390"),Color("4b7773"),Color("365d56")][layer]
		var pts := PackedVector2Array([Vector2(-40,560)])
		for i in range(27):
			var x := i*48.0-48.0
			var q := x+cam.x*factor
			pts.append(Vector2(x,base_y+sin(q*0.009+layer*4)*34+cos(q*0.023)*13))
		pts.append(Vector2(1040,560))
		draw_colored_polygon(pts,color)
		for j in range(-1,13):
			var k := floori(cam.x*factor/112.0)+j
			var x := k*112.0-cam.x*factor
			var h := 100.0+sin(k*17.7+layer)*50.0+layer*32.0
			var bottom := base_y+30
			var top := bottom-h
			draw_line(Vector2(x,bottom),Vector2(x+sin(k)*14,top),color,9+layer*4,true)
			for b in range(3):
				var yy := top+b*25.0
				poly([Vector2(x-55+b*4,yy+49),Vector2(x+sin(k)*14,yy-39),Vector2(x+55-b*4,yy+49)],color)
	var offset := -cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55)
	draw_set_transform(offset)
	for r in terrain:
		if r.end.x<cam.x-70 or r.position.x>cam.x+1030:
			continue
		draw_rect(r,Color("233f3d"))
		draw_rect(Rect2(r.position,Vector2(r.size.x,minf(r.size.y,12))),Color("709554"))
		draw_line(r.position,r.position+Vector2(r.size.x,0),Color("b0c579"),3,true)
		if r.size.y>50:
			for j in range(int(r.size.x/36.0)):
				var x := r.position.x+j*36.0+15
				var y := r.position.y+24+sin(x*0.15)*8
				ellipse(Vector2(x,y),Vector2(9,4),Color("39584a"))
				draw_line(Vector2(x+5,y+18),Vector2(x-4,y+29),Color("304b43"),2,true)
		else:
			draw_line(r.position+Vector2(5,r.size.y-4),r.end-Vector2(5,4),Color("182e2c"),3,true)
	for d in decor:
		var x: float = d.x
		if x<cam.x-40 or x>cam.x+1000:
			continue
		for r in terrain:
			if r.size.y<50 or x<r.position.x+9 or x>r.end.x-9:
				continue
			var y := r.position.y
			if in_water(Vector2(x,y-15)):
				break
			for k in range(3):
				var bend: float = (k-1)*d.w*0.7+sin(t*1.5+x)*2.0
				draw_line(Vector2(x+(k-1)*3,y),Vector2(x+bend,y-d.h*(0.65+0.15*k)),Color("537b4e"),2,true)
				if d.v>0.83:
					ellipse(Vector2(x+bend,y-d.h*(0.65+0.15*k)),Vector2(4,3),Color("e0b986"))
			break
	for r in pools:
		draw_rect(r,Color(0.14,0.47,0.51,0.55))
		for i in range(int(r.size.x/23.0)):
			var x := r.position.x+i*23.0
			var y := r.position.y+sin(x*0.06+t*3.0)*2.8
			draw_line(Vector2(x,y),Vector2(x+23,r.position.y+sin((x+23)*0.06+t*3.0)*2.8),Color("9bd9c4"),2,true)
			if i%3==0:
				draw_line(Vector2(x+sin(t+i)*7,r.position.y+20+i%4*17),Vector2(x+16+sin(t+i)*7,r.position.y+20+i%4*17),Color(0.63,0.9,0.8,0.24),2,true)
	# Exit marker.
	var ex := Vector2(END_X,402)
	draw_line(ex,ex-Vector2(0,102),Color("d1bc8b"),5,true)
	poly([ex-Vector2(0,98),ex+Vector2(55,-86),ex+Vector2(0,-70)],GOLD)
	label_at(ex+Vector2(-32,-112),"REFÚGIO",16,CREAM)
	for f in flies:
		if not f.alive:
			continue
		var p: Vector2 = f.pos
		if p.x<cam.x-40 or p.x>cam.x+1000:
			continue
		draw_circle(p,15,Color(1,0.86,0.42,0.10))
		var wing := 3.0+absf(sin(t*50+f.phase))*7.0
		ellipse(p+Vector2(-5,-5),Vector2(6,wing),Color("d2e3dc"))
		ellipse(p+Vector2(5,-5),Vector2(6,wing),Color("d2e3dc"))
		ellipse(p,Vector2(7,5),INK)
		draw_circle(p+Vector2(3,-1),3,GOLD)
	for e in enemies:
		var p: Vector2 = e.pos
		if p.x<cam.x-140 or p.x>cam.x+1100:
			continue
		if e.kind=="fox":
			draw_fox(p,e.dir,absf(frog.position.x-p.x)<265)
		else:
			if e.state==1:
				var q: Vector2 = e.target
				draw_arc(q,25+sin(t*19)*4,0,TAU,24,Color("ffad76"),2,true)
				draw_line(p,q,Color(1,0.6,0.35,0.38),1,true)
				label_at(p+Vector2(-5,-36),"!",29,GOLD)
			draw_bird(p,e.kind,e.state,e.dir)
	for p in particles:
		var c: Color = p.c
		c.a = clampf(p.life*3.0,0,1)
		draw_circle(p.p,p.r,c)
	if invuln<=0 or int(t*15)%2==0:
		draw_frog(frog.position)
	if swimming:
		draw_arc(frog.position+Vector2(0,6),24+sin(t*8)*5,0,PI,16,Color(0.65,0.91,0.82,0.55),2,true)
	draw_set_transform(Vector2.ZERO)
	draw_hud()

func draw_frog(p: Vector2) -> void:
	var base := p+Vector2(0,17-14*squash.y)
	if frog.is_on_floor():
		ellipse(p+Vector2(0,18),Vector2(29,5),Color(0.04,0.12,0.11,0.40))
	draw_set_transform(base-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55),0,Vector2(face*squash.x,squash.y))
	var leg := clampf(frog.velocity.y/600.0,-0.8,0.8)
	ellipse(Vector2(-15,9+leg*5),Vector2(18,11),INK)
	ellipse(Vector2(-16,8+leg*5),Vector2(15,8),MOSS)
	poly([Vector2(-21,10),Vector2(-28,19+leg*7),Vector2(-10,16+leg*6),Vector2(-5,9)],LIME)
	ellipse(Vector2(-3,1),Vector2(24,15),INK)
	ellipse(Vector2(-3,0),Vector2(22,13),MOSS)
	ellipse(Vector2(6,6),Vector2(16,9),CREAM)
	ellipse(Vector2(10,-7),Vector2(19,14),INK)
	ellipse(Vector2(10,-7),Vector2(17,12),LIME)
	for x in [3.0,17.0]:
		draw_circle(Vector2(x,-19),9,INK)
		draw_circle(Vector2(x,-19),7,LIME)
		draw_circle(Vector2(x+1,-20),5,CREAM)
		draw_circle(Vector2(x+3,-20),2.6,INK)
		draw_circle(Vector2(x+2,-22),1.1,Color.WHITE)
	draw_arc(Vector2(15,-3),10,0.05,1.8,14,INK,1.8,true)
	for i in range(3):
		draw_circle(Vector2(-14+i*6,-8-sin(i)*3),2,Color("40744d"))
	draw_line(Vector2(9,7),Vector2(15,15+leg*5),INK,6,true)
	draw_line(Vector2(9,7),Vector2(15,15+leg*5),LIME,3,true)
	draw_line(Vector2(13,16+leg*5),Vector2(22,16+leg*5),INK,3,true)
	draw_set_transform(-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55))
	if tongue>0:
		var mouth := p+Vector2(face*20,1)
		var mid := (mouth+tongue_tip)*0.5+Vector2(0,sin(t*50)*4)
		draw_polyline(PackedVector2Array([mouth,mid,tongue_tip]),Color("793d50"),9,true)
		draw_polyline(PackedVector2Array([mouth,mid,tongue_tip]),Color("f194a0"),5,true)
		draw_circle(tongue_tip,6,Color("f194a0"))

func draw_fox(p: Vector2, direction: float, chase: bool) -> void:
	draw_set_transform(p-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55),0,Vector2(direction,1))
	var gait := t*(19.0 if chase else 8.0)
	ellipse(Vector2(0,24),Vector2(55,7),Color(0.04,0.12,0.11,0.36))
	poly([Vector2(-33,0),Vector2(-65,-18+sin(t*4)*7),Vector2(-92,-8),Vector2(-77,9),Vector2(-39,12)],INK)
	poly([Vector2(-34,1),Vector2(-65,-14+sin(t*4)*7),Vector2(-87,-8),Vector2(-75,6),Vector2(-38,9)],Color("b96b49"))
	poly([Vector2(-70,-13),Vector2(-87,-8),Vector2(-75,6),Vector2(-66,3)],CREAM)
	for i in range(4):
		var x := -28.0+i*18.0
		var foot := Vector2(x+sin(gait+i*PI)*12,23)
		draw_line(Vector2(x,5),foot,INK,8,true)
		draw_line(Vector2(x,5),foot,Color("9c583e"),4,true)
	ellipse(Vector2(-5,-4),Vector2(39,18),INK)
	ellipse(Vector2(-5,-5),Vector2(36,15),Color("c67a4b"))
	ellipse(Vector2(19,1),Vector2(18,10),CREAM)
	poly([Vector2(22,-15),Vector2(21,-43),Vector2(39,-24),Vector2(50,-40),Vector2(53,-17),Vector2(73,-3),Vector2(48,10),Vector2(26,3)],INK)
	poly([Vector2(25,-15),Vector2(24,-35),Vector2(39,-21),Vector2(48,-33),Vector2(50,-15),Vector2(67,-3),Vector2(47,6),Vector2(28,0)],Color("d48a52"))
	poly([Vector2(39,-4),Vector2(67,-3),Vector2(47,6),Vector2(28,0)],CREAM)
	draw_circle(Vector2(47,-13),3.7,INK)
	draw_circle(Vector2(48,-14),1.5,GOLD)
	draw_circle(Vector2(68,-3),4,INK)
	draw_set_transform(-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55))

func draw_bird(p: Vector2, kind: String, state: int, direction: float) -> void:
	var s := 1.23 if kind=="eagle" else 0.91
	draw_set_transform(p-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55),0,Vector2(s*direction,s))
	var flap := sin(t*10)*25.0 if state!=2 else 7.0
	var feather := Color("896e55") if kind=="eagle" else Color("ad8b61")
	for d in [-1.0,1.0]:
		poly([Vector2(0,0),Vector2(d*26,-17),Vector2(d*65,flap-17),Vector2(d*58,flap+7),Vector2(d*44,flap+4),Vector2(d*37,flap+15),Vector2(d*22,10)],INK)
		poly([Vector2(0,0),Vector2(d*26,-13),Vector2(d*60,flap-14),Vector2(d*49,flap+3),Vector2(d*38,flap+3),Vector2(d*24,7)],feather)
		for j in range(3):
			draw_line(Vector2(d*(26+j*9),-6),Vector2(d*(35+j*9),flap+2),INK,1.4,true)
	poly([Vector2(-16,3),Vector2(-31,25),Vector2(-5,18),Vector2(7,5)],INK)
	ellipse(Vector2(0,0),Vector2(23,14),INK)
	ellipse(Vector2(0,-2),Vector2(20,11),feather)
	ellipse(Vector2(18,-5),Vector2(12,10),INK)
	ellipse(Vector2(18,-6),Vector2(10,8),CREAM if kind=="eagle" else feather)
	poly([Vector2(25,-8),Vector2(37,-4),Vector2(26,2)],GOLD)
	draw_circle(Vector2(21,-8),2.7,INK)
	draw_set_transform(-cam+Vector2(sin(t*95)*shake,cos(t*77)*shake*0.55))

func draw_hud() -> void:
	draw_rect(Rect2(0,0,960,73),Color(0.045,0.10,0.10,0.67))
	label_at(Vector2(23,25),"F R O G",23,CREAM)
	for i in range(3):
		var c := Color("a8d875") if i<hp else Color("3e5750")
		draw_circle(Vector2(32+i*26,47),8,c)
		draw_circle(Vector2(30+i*26,45),2,Color(1,1,1,0.25))
	draw_circle(Vector2(160,36),9,GOLD)
	label_at(Vector2(177,43),"%02d / %02d" % [score,flies.size()],22,Color.WHITE)
	label_at(Vector2(335,27),"TRAVESSIA DO BREJO",15,CREAM)
	draw_rect(Rect2(335,38,292,6),Color("344b47"))
	draw_rect(Rect2(335,38,292*clampf(frog.position.x/END_X,0,1),6),LIME)
	label_at(Vector2(650,32),"FUJA  •  COMA  •  SALTE",15,CREAM)
	if not controls_visible:
		label_at(Vector2(640,54),"A/D mover   ESPAÇO pulo   X língua",12,Color("b8cfc3"))
	draw_rect(Rect2(905,8,47,49),Color(0.04,0.10,0.11,0.9))
	draw_rect(Rect2(905,8,47,49),CREAM,false,1.0)
	for corner in [Vector2(916,19),Vector2(941,19),Vector2(916,46),Vector2(941,46)]:
		var dx := 7.0 if corner.x < 930 else -7.0
		var dy := 7.0 if corner.y < 30 else -7.0
		draw_line(corner,corner+Vector2(dx,0),CREAM,2.0,true)
		draw_line(corner,corner+Vector2(0,dy),CREAM,2.0,true)
	if controls_visible:
		for p in [Vector2(65,462),Vector2(177,462),Vector2(744,462),Vector2(879,462)]:
			draw_circle(p,47,Color(0.04,0.10,0.11,0.45))
			draw_arc(p,47,0,TAU,40,Color(0.85,0.94,0.78,0.45),2,true)
		label_at(Vector2(52,474),"‹",39,CREAM)
		label_at(Vector2(164,474),"›",39,CREAM)
		label_at(Vector2(711,467),"LÍNGUA",15,CREAM)
		label_at(Vector2(856,467),"PULO",16,CREAM)
	if message_time>0:
		var a := minf(message_time,1.0)
		var size := ThemeDB.fallback_font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,23)
		draw_rect(Rect2(480-size.x/2-20,89,size.x+40,42),Color(0.05,0.13,0.13,a*0.7))
		label_at(Vector2(480-size.x/2,117),message,23,Color(CREAM,a))
	if flash>0:
		draw_rect(Rect2(0,0,W,H),Color(1,0.28,0.18,flash*0.20))
	if game_state!=0:
		draw_rect(Rect2(0,0,W,H),Color(0.035,0.09,0.10,0.82))
		var title := "REFÚGIO ALCANÇADO!" if game_state==2 else "O BREJO NÃO PERDOA"
		var size := ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,36)
		label_at(Vector2(480-size.x/2,220),title,36,CREAM)
		label_at(Vector2(371,268),"Moscas comidas: %d / %d" % [score,flies.size()],22,GOLD)
		label_at(Vector2(350,316),"R ou toque para recomeçar",21,Color.WHITE)
