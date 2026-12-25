extends Node2D
## Native Godot implementation using the approved 480x270 raster artwork.
@export var developer := false
const ROOT = "res://assets/blue_lake/"
const SIZE = Vector2(480, 270)
const INK = Color("#24363b")
const DEEP = Color("#28273b")
const CREAM = Color("#f3e3ad")
const GOLD = Color("#e5ce78")
const GREEN = Color("#55784e")
const LIME = Color("#b9d674")
const PINK = Color("#e58db4")
const BLUE = Color("#7ad7db")
const RED = Color("#dc7565")
const ACCENTS = [Color("#d8df8e"),Color("#a8d5cf"),Color("#d9df8e"),Color("#f0b7c3"),Color("#b7d2da")]
const NAMES = ["GOLDEN WOODS","MARSH","FIREFLY VALLEY","SPRING GARDEN","RAIN BRIDGE"]
const BOSS_NAMES = ["GIANT EAGLE","GIANT RAT","GIANT VIPER","GIANT BEETLE","GIANT HERON"]
# Extracted from BLUE_LAKE_TALES.html (approved iconography/HUD, no replacement artwork).
const UI_GLYPHS = {"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[15,16,16,16,16,16,15],"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],"F":[31,16,16,30,16,16,16],"G":[14,17,16,23,17,17,15],"H":[17,17,17,31,17,17,17],"I":[14,4,4,4,4,4,14],"J":[7,2,2,2,18,18,12],"K":[17,18,20,24,20,18,17],"L":[16,16,16,16,16,16,31],"M":[17,27,21,21,17,17,17],"N":[17,25,21,19,17,17,17],"O":[14,17,17,17,17,17,14],"P":[30,17,17,30,16,16,16],"Q":[14,17,17,17,21,18,13],"R":[30,17,17,30,20,18,17],"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],"U":[17,17,17,17,17,17,14],"V":[17,17,17,17,17,10,4],"W":[17,17,17,21,21,27,17],"X":[17,17,10,4,10,17,17],"Y":[17,17,10,4,4,4,4],"Z":[31,1,2,4,8,16,31],"0":[14,17,19,21,25,17,14],"1":[4,12,4,4,4,4,14],"2":[14,17,1,2,4,8,31],"3":[30,1,1,14,1,1,30],"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],"6":[14,16,16,30,17,17,14],"7":[31,1,2,4,8,8,8],"8":[14,17,17,14,17,17,14],"9":[14,17,17,15,1,1,14],"/":[1,1,2,4,8,16,16],"-":[0,0,0,31,0,0,0],":":[0,4,4,0,4,4,0],".":[0,0,0,0,0,6,6],"!":[4,4,4,4,4,0,4],"?":[14,17,1,2,4,0,4],"×":[0,0,17,10,4,10,17],"·":[0,0,0,4,0,0,0],"‹":[2,4,8,16,8,4,2],"›":[8,4,2,1,2,4,8],"↓":[4,4,4,4,21,14,4],"%":[25,26,2,4,8,11,19],"+":[0,4,4,31,4,4,0]}
const UI_ICONS = {"heart":[".##...##.","####.####","#########","#########",".#######.","..#####..","...###...","....#...."],"venom":["....#....","...###...","...###...","..#####..",".#######.","##.##.###","###..####",".#######.","..#####..","...###..."],"skull":["..#####..",".#######.","#########","##..#..##","##..#..##","#########",".###.###.","..#####..","..#.#.#.."],"check":[".......##","......###",".....###.","##..###..","######...",".####....","..##....."],"cross":["##.....##","###...###",".###.###.","..#####..","...###...","..#####..",".###.###.","###...###","##.....##"],"arrow":["....#....","....##...","....###..","########.","#########","########.","....###..","....##...","....#...."],"bolt":["....###..","...###...","..###....",".######..","..####...","...###...","..###....",".##......",".#......."],"danger":["....#....","...###...","...#.#...","..##.##..","..#...#..",".##.#.##.",".##...##.","#########"],"star":["....#....","...###...","...###...","#########",".#######.","..#####..","..##.##..","..#...#.."],"eagle":["#.........#","##.......##","###.....###",".###...###.","..#######..","...#####...","....###....",".....####..","....###....","...##.##..."],"rat":["..##.##....","..#####....",".#######...","..######...","...#######.","..#########","..#########","..#######..","...##..##..","..##.....##"],"snake":[".....####..","....######.","....##.###.","....######.",".....###...","......##...",".#####.##..","#########..","##.......##",".#########."],"beetle":["..#.....#..","...#...#...","...#####...","..#######..",".###.#.###.","###..#..###","..########.","###..#..###","..#######..",".##..#..##."],"heron":[".....####..","....######.","...########",".....##....","....##.....","...##......","..###......",".######....","########...","..#..#.....","..#..#....."],"frog":[".##.....##.","####...####","###########","###.###.###","###########",".#########.","...#####...","..##...##.."],"leaf":[".......###.",".....#####.","...#######.","..#######..",".#######...","#######....","######.....","..####.....",".##........","##........."]}
const UI_PALETTES = [{"ink":"#2c2337","deep":"#3c374e","shadow":"#394d56","green":"#60845b","leaf":"#aaba54","lit":"#e6d677","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#252631","deep":"#353943","shadow":"#3f5054","green":"#63776b","leaf":"#98a47f","lit":"#c9ca9d","cream":"#f8eed1","honey":"#ecc17d","rusLit":"#d68e60","rose":"#c77870","muted":"#a5b083"},{"ink":"#10132b","deep":"#202141","shadow":"#173250","green":"#246263","leaf":"#569778","lit":"#98d3a1","cream":"#fff1c5","honey":"#ffce69","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#322739","deep":"#3c374e","shadow":"#394d56","green":"#4d884c","leaf":"#9bc94f","lit":"#e0e875","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#2c2337","deep":"#3c374e","shadow":"#394d56","green":"#60845b","leaf":"#aaba54","lit":"#e6d677","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"}]
const UI_POISON_BLUE = Color("#b2e6ed")
const UI_POISON_PINK = Color("#ef83b2")
const SPEEDS = [.88,1.02,1.14,1.26,1.39]
const RESPAWN = [1.65,1.75,1.68,1.72,1.80]
const INVINCIBLE = [1.75,1.55,1.35,1.15,.95]
const FX_LENGTH = {"stage":2.42,"checkpoint":1.85,"bossIntro":3.1,"bossDeath":3.35,"victory":3.05,"defeat":2.7,"final":8.8,"damage":0.48,"enemyDeath":0.88,"bossHit":0.75,"venom":1.1}
const ARENA_SLOTS = [Vector2(110,340),Vector2(225,240),Vector2(350,340),Vector2(465,186),Vector2(590,340),Vector2(745,235),Vector2(845,340),Vector2(292,325),Vector2(680,325)]
const SAVE = "user://blue_lake_v1.cfg"
var campaign: Array
var data: Dictionary
var stage := 0
var map_atlas: Texture2D
var map_regions: Dictionary
var art: Texture2D
var ground_atlas: Texture2D
var gate_atlas: Texture2D
var font: Font = preload("res://assets/blue_lake/text.ttf")
var title_font: Font = preload("res://assets/blue_lake/title.ttf")
var config := ConfigFile.new()
var completed: Array = []
var ranking: Array = []
var music_enabled := true
var sound_enabled := true
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_cursor := 0
var sounds := {}
var track := -2
var terrain: Array[Rect2] = []
var pools: Array[Rect2] = []
var flies: Array = []
var enemies: Array = []
var particles: Array = []
var player := Vector2(105,398)
var velocity := Vector2.ZERO
var camera := Vector2.ZERO
var checkpoint := Vector2(105,398)
var face := 1
var grounded := false
var swimming := false
var jumps := 0
var coyote := 0.0
var jump_buffer := 0.0
var jump_request := false
var last_touch_ms := -1000
var lick_request := false
var cooldown := 0.0
var tongue := 0.0
var tongue_angle := 0.0
var tongue_tip := Vector2.ZERO
var tongue_hit := false
var caught_at:=Vector2.ZERO
var reel:=0.0
var ripple:=0.0
var splash_at:=Vector2.ZERO
var air_ring:=0.0
var jump_at:=Vector2.ZERO
var invuln := 0.0
var knock := 0.0
var land := 0.0
var pose := 0.0
var stretch := Vector2.ONE
var hp := 3
var score := 0
var arena_score := 0
var kills := 0
var venom := 0
var transform_time := 0.0
var clock := 0.0
var elapsed := 0.0
var shake := 0.0
var freeze := 0.0
var flash := 0.0
var mode := "menu":
	set(value):
		mode=value
		# Keep the full title illustration at screen resolution only on the menu.
		if is_inside_tree():
			get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if mode=="menu" else Window.CONTENT_SCALE_MODE_VIEWPORT
var effect := ""
var effect_t := 0.0
var effect_pos := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var touch_points := {}
var arena_start := 0.0
var arena_end := 0.0
var arena_active := false
var arena_won := false
var boss_only := false
var boss: Dictionary = {}
var map_nodes: Array[Vector2] = []
var map_paths: Array = []
var map_current := 0
var map_target := 0
var map_pos := Vector2.ZERO
var map_dir := 1
var map_leg := PackedVector2Array()
var map_distance := 0.0
var map_next := 0
var map_depart := 0.0
var map_queued := false
var menu_clock := 0.0
var qa := false
var qa_axis := 0.0
var qa_traversal := false
var rank_position := 0

func _ready():
	rng.seed = 2718
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"campaign.json"))
	campaign = parsed
	map_regions = campaign[0].map
	map_atlas = load(ROOT+"map.png")
	for node in campaign[0].mapNodes:
		map_nodes.append(Vector2(node.x,node.y))
	for route in campaign[0].mapTrails:
		var path := PackedVector2Array()
		for p in route: path.append(Vector2(p[0],p[1]))
		map_paths.append(path)
	config.load("user://blue_lake_dev.cfg" if developer else SAVE)
	completed = config.get_value("progress","completed",[])
	music_enabled = config.get_value("audio","music",true)
	sound_enabled = config.get_value("audio","sound",true)
	music_player = AudioStreamPlayer.new()
	# Both music and effects must use the native stream mixer on Web.
	# Separate buses and independent voices prevent a new sound replacing music
	# or cutting an earlier effect when the stream property changes.
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus_name)
	music_player.bus = "Music"
	music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	music_player.volume_db = -15.0
	add_child(music_player)
	for i in range(12):
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		voice.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		voice.volume_db = -5.0
		add_child(voice)
		sfx_players.append(voice)
	for spec in [["hop",220,380,.09],["jump",210,570,.16],["lick",780,160,.12],["eat",520,980,.15],["hurt",150,65,.25],["splash",260,75,.20],["win",440,880,.36],["poison",95,720,.33],["boss",410,105,.55],["death",85,40,.72]]:
		sounds[spec[0]] = make_sound(spec[1],spec[2],spec[3])
	# Original short, layered cues corresponding to the HTML game-juice design.
	sounds["impact"] = make_cue([[75.,36.,0.,.26,.68],[190.,65.,0.,.16,.32],[950.,370.,.015,.12,.20]])
	sounds["entrance"] = make_cue([[330.,550.,0.,.36,.36],[523.,740.,.23,.44,.32],[784.,880.,.41,.48,.24]])
	sounds["encounter"] = make_cue([[65.,39.,0.,.75,.53],[110.,110.,.4,.60,.23],[147.,147.,.5,.60,.21],[165.,165.,.6,.60,.19],[70.,38.,1.12,.48,.35]])
	sounds["boss_clear"] = make_cue([[80.,35.,0.,.30,.66],[262.,262.,.18,.48,.25],[330.,330.,.32,.48,.24],[392.,392.,.46,.48,.24],[523.,523.,.60,.55,.25],[659.,659.,.74,.55,.23],[784.,784.,.88,.65,.24],[523.,523.,1.15,.68,.22],[659.,659.,1.15,.68,.22],[784.,784.,1.15,.68,.22]])
	sounds["stage_clear"] = make_cue([[392.,392.,0.,.35,.34],[523.,523.,.14,.40,.32],[659.,659.,.28,.45,.32],[784.,784.,.42,.55,.29],[1047.,1047.,.56,.80,.30],[523.,523.,.76,.76,.20],[784.,784.,.76,.76,.20]])
	sounds["final_clear"] = make_cue([[262.,262.,0.,.60,.30],[392.,392.,.18,.65,.26],[523.,523.,.36,.70,.30],[659.,659.,.54,.75,.28],[784.,784.,.72,.80,.28],[1047.,1047.,.9,1.2,.30],[523.,523.,1.2,1.55,.23],[659.,659.,1.2,1.55,.23],[784.,784.,1.2,1.55,.23]])
	qa = "--qa" in OS.get_cmdline_user_args()
	load_stage(0)
	mode = "menu"
	effect = ""
	if qa:
		run_qa.call_deferred()
	else:
		update_music()

func _exit_tree():
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.stream=null
	for voice in sfx_players:
		voice.stop()
		voice.stream=null
	sounds.clear()

func make_sound(start: float, end: float, duration: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var count := int(duration*22050)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var phase := 0.0
	for i in range(count):
		var u := float(i)/count
		phase += TAU*lerpf(start,end,u)/22050
		var level := (sin(phase)*.8+sin(phase*2.01)*.14)*sin(PI*pow(u,.55))*pow(1-u,1.2)
		bytes.encode_s16(i*2,int(level*11000))
	stream.data = bytes
	return stream

func make_cue(notes: Array) -> AudioStreamWAV:
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	var duration:=0.0
	for n in notes: duration=maxf(duration,n[2]+n[3])
	var count:=ceili(duration*22050)
	var pcm:=PackedByteArray()
	pcm.resize(count*2)
	for i in range(count):
		var sample:=0.0
		var time:=float(i)/22050.0
		for n in notes:
			var age:float=time-n[2]
			if age<0 or age>=n[3]: continue
			var u:float=age/n[3]
			var phase:float=TAU*(n[0]*age+(n[1]-n[0])*age*age/(2*n[3]))
			var env:=minf(1,age/.012)*pow(1-u,1.6)
			sample+=(sin(phase)*.78+sin(phase*2)*.16+sin(phase*3)*.06)*env*n[4]
		pcm.encode_s16(i*2,roundi(clampf(sample,-.96,.96)*30000))
	stream.data=pcm
	return stream

func sfx(name: String):
	if not sound_enabled or qa or not sounds.has(name): return
	var voice:AudioStreamPlayer=null
	for candidate in sfx_players:
		if not candidate.playing:
			voice=candidate
			break
	if voice==null:
		voice=sfx_players[sfx_cursor]
		sfx_cursor=(sfx_cursor+1)%sfx_players.size()
		voice.stop()
	voice.stream=sounds[name]
	voice.play()

func update_music():
	var selected := 0
	if mode == "game": selected = 6 if arena_active and not arena_won else stage+1
	elif mode == "win": selected = 7
	elif mode == "lose" or mode == "pause": selected = -1
	if effect == "victory" or effect == "final": selected = 7
	if not music_enabled: selected = -1
	if selected == track: return
	track = selected
	music_player.stop()
	if track < 0 or qa: return
	var stream: AudioStreamOggVorbis = load(ROOT+"music%d.ogg"%track)
	stream.loop = track != 7
	music_player.stream = stream
	music_player.play()

func save_progress():
	if not qa: config.save("user://blue_lake_dev.cfg" if developer else SAVE)

func newest_stage() -> int:
	for i in range(5):
		if not i in completed: return i
	return 4

func open_map(index: int = -1, destination: int = -1):
	mode = "map"
	effect = ""
	var limit := 4 if developer else newest_stage()
	map_current = clampi(stage if index < 0 else index,0,limit)
	map_target = map_current if destination < 0 else clampi(destination,0,limit)
	map_pos = map_nodes[map_current]
	map_leg.clear()
	map_depart = 0
	map_queued = false
	touch_points.clear()
	update_music()

func map_go(target: int):
	if map_depart > 0: return
	map_target = clampi(target,0,4 if developer else newest_stage())
	map_queued = false

func map_play():
	if map_depart > 0: return
	if not map_leg.is_empty() or map_current != map_target:
		map_queued = true
		return
	map_depart = .001
	sfx("entrance")

func update_map(dt: float):
	if map_depart > 0:
		map_depart += dt
		if map_depart > .48: load_stage(map_current)
		return
	if map_leg.is_empty() and map_target != map_current:
		map_next = map_current + (1 if map_target > map_current else -1)
		map_leg = map_paths[mini(map_current,map_next)].duplicate()
		if map_next < map_current: map_leg.reverse()
		map_distance = 0
		sfx("hop")
	if not map_leg.is_empty():
		map_distance += 110*dt
		var dist := map_distance
		for i in range(1,map_leg.size()):
			var a := map_leg[i-1]
			var b := map_leg[i]
			var l := a.distance_to(b)
			if dist <= l:
				map_pos = a.lerp(b,dist/maxf(l,.001))
				if absf(b.x-a.x)>2: map_dir = 1 if b.x>a.x else -1
				return
			dist -= l
		map_current = map_next
		map_pos = map_nodes[map_current]
		map_leg.clear()
		sfx("hop")
		if map_queued and map_current == map_target: map_play()

var trail = preload("res://scripts/trail.gd").new()
var grove = preload("res://scripts/groves.gd").new()

func load_stage(index: int, only_boss := false):
	stage = clampi(index,0,4)
	reel=0
	ripple=0
	air_ring=0
	grove = preload("res://scripts/groves.gd").new()
	effect = ""
	data = campaign[stage]
	art = load(ROOT+"art%d.png"%stage)
	ground_atlas = load(ROOT+"ground%d.png"%stage)
	gate_atlas = load(ROOT+"gate%d.png"%stage)
	terrain.clear()
	pools.clear()
	flies.clear()
	enemies.clear()
	particles.clear()
	for r in data.world.terrain: terrain.append(Rect2(r[0],r[1],r[2],r[3]))
	for r in data.world.pools: pools.append(Rect2(r[0],r[1],r[2],r[3]))
	for i in range(data.world.fly_positions.size()):
		# Thin out the bridge route only. Arena respawns stay independent.
		if stage==4 and i%5==4: continue
		var p = data.world.fly_positions[i]
		var position := Vector2(p[0],p[1])
		flies.append({"base":position,"pos":position,"p":i*1.91,"alive":true,"arena":false,"respawn":0.0,"slot":-1})
	# Cover long gaps between aerial patrols, with more pressure near the exit.
	var patrols: Array=data.world.enemies.duplicate()
	var guards: Array=[[],[12800],[4060,12900,17180],[6500,12040,13020,18430],[2050,3130,5850,6770,7440,10430,12680,13450,18420]]
	for x in guards[stage]:
		patrols.append([["hawk","hawk","owl","wasp","crow"][stage],x,x-90,x+90,175])
	for e in patrols:
		enemies.append({"kind":e[0],"pos":Vector2(e[1],e[4]),"home":float(e[4]),"lo":float(e[2]),"hi":float(e[3]),"dir":-1,"phase":0,"t":0.0,"dead":false,"target":Vector2.ZERO})
	build_canopy()
	build_crossings()
	trail=preload("res://scripts/trail.gd").new()
	var original:=terrain.size()
	trail.build(self)
	grove.stride=6380+trail.extra
	for i in range(original): terrain[i].position.x=trail.shift(terrain[i].position.x)
	for i in range(pools.size()): pools[i].position.x=trail.shift(pools[i].position.x)
	for i in range(briars.size()):
		var prev:=briars[i].position.x
		briars[i].position.x=trail.shift(prev)
		if prev>12760 and prev<13000: briars[i].position.x-=trail.extra
	for i in range(blooms.size()): blooms[i].x=trail.shift(blooms[i].x)
	for item in canopy: item.x=trail.shift(item.x)
	for b in flies:
		b.base.x=trail.shift(b.base.x)
		b.pos=b.base
	for e in enemies:
		var dx:float=trail.shift(e.pos.x)-e.pos.x
		e.pos.x+=dx
		e.lo+=dx
		e.hi+=dx
	arena_start = trail.shift(data.arenaStart)
	arena_end = trail.shift(data.arenaRight)
	player = Vector2(105,398)
	velocity = Vector2.ZERO
	camera = Vector2.ZERO
	checkpoint = player
	face = 1
	grounded = false
	swimming = false
	jumps = 0
	coyote = 0
	jump_buffer = 0
	jump_request = false
	lick_request = false
	cooldown = 0
	tongue = 0
	invuln = 0
	knock = 0
	land = 0
	pose = 0
	stretch = Vector2.ONE
	hp = 3
	score = 0
	arena_score = 0
	kills = 0
	venom = 0
	transform_time = 0
	clock = 0
	elapsed = 0
	shake = 0
	freeze = 0
	flash = 0
	arena_active = false
	arena_won = false
	boss.clear()
	boss_only = only_boss
	rank_position = 0
	ranking = config.get_value("ranking",rank_key(),[])
	mode = "game"
	touch_points.clear()
	if only_boss: init_boss(true)
	else:
		var saved: Dictionary = config.get_value("checkpoint_v2",str(stage),{})
		if not saved.is_empty() and not qa:
			score = int(saved.get("score",0))
			kills = int(saved.get("kills",0))
			elapsed = float(saved.get("elapsed",0))
			venom = clampi(int(saved.get("venom",0)),0,10)
			init_boss(false,true)
		else: start_fx("stage",player)
	update_music()

func rank_key() -> String:
	return "trail2_%d_%s"%[stage,"boss" if boss_only else "campaign"]

func start_fx(which: String, at: Vector2):
	var priority = {"damage":1,"venom":1,"enemyDeath":2,"bossHit":2,"stage":4,"checkpoint":5,"bossIntro":5,"victory":6,"bossDeath":7,"defeat":8,"final":9}
	if effect != "" and priority.get(effect,0)>priority.get(which,0) and effect_t<float(FX_LENGTH[effect])*.85: return
	effect = which
	effect_t = 0
	effect_pos = (at-camera)*.5
	if which in ["stage","checkpoint","bossIntro","bossDeath","victory","defeat","final"]:
		touch_points.clear()
		jump_request = false
		lick_request = false
	match which:
		"stage": sfx("entrance")
		"checkpoint": sfx("stage_clear")
		"bossIntro": sfx("encounter")
		"bossDeath": sfx("boss_clear")
		"victory": sfx("stage_clear")
		"final": sfx("final_clear")
		"enemyDeath","bossHit","venom":
			sfx("poison")
			if which!="venom": sfx("impact")

func locked() -> bool:
	return effect in ["stage","checkpoint","bossIntro","bossDeath","victory","defeat","final"]

func _physics_process(dt):
	if qa: return
	menu_clock += dt
	if mode == "map":
		update_map(dt)
	elif mode == "game":
		process_game(dt)
	update_music()
	queue_redraw()

func process_game(dt: float):
	# Count real simulation time before hit-stop and slow motion. Exclude
	# paused menus and the results screen. Finish and ranking freeze together.
	if effect not in ["victory","final","defeat"]:
		elapsed+=dt
		if grove.travel!="": trail.curtains+=dt
		elif arena_active: trail.combat+=dt
		elif grove.active: trail.inside+=dt
		else: trail.outside+=dt
	trail.tick(dt)
	reel=maxf(0,reel-dt)
	ripple=maxf(0,ripple-dt)
	air_ring=maxf(0,air_ring-dt)
	trail.pulse=maxf(0,trail.pulse-dt)
	trail.ring=maxf(0,trail.ring-dt)
	if grove.travel!="":
		grove.advance(self,dt)
		return
	grove.returned=maxf(0,grove.returned-dt)
	if effect != "":
		effect_t += dt
		if effect_t >= FX_LENGTH[effect]:
			var finished := effect
			effect = ""
			if finished == "checkpoint":
				init_boss()
				return
			if finished == "bossIntro":
				boss_patrol()
			if finished == "bossDeath":
				freeze = 0
				knock = 0
				velocity = Vector2.ZERO
			if finished == "victory" or finished == "final":
				mode = "win"
				return
			if finished == "defeat":
				mode = "lose"
				return
	if effect in ["stage","checkpoint","victory","final","defeat"]: return
	if effect == "bossIntro":
		if effect_t-dt < 1.82 and effect_t >= 1.82: sfx("impact")
		return
	if effect == "bossDeath":
		# Freeze the actual simulation, then release into a short slow-motion
		# recoil. Cinematic drawing uses effect_t, not the frozen clock.
		if effect_t < .18: return
		dt *= .24 if effect_t < .85 else 1.0
		update_boss(dt)
		update_particles(dt)
		return
	elif effect in ["bossHit","enemyDeath"]:
		if effect_t < .10: return
		if effect_t < .24: dt *= .28
	clock += dt
	shake = move_toward(shake,0,dt*32)
	flash = move_toward(flash,0,dt*3.5)
	if freeze>0:
		freeze -= dt
		return
	transform_time = maxf(0,transform_time-dt)
	land = maxf(0,land-dt)
	pose = maxf(0,pose-dt)
	knock = maxf(0,knock-dt)
	invuln = maxf(0,invuln-dt)
	cooldown = maxf(0,cooldown-dt)
	var a := axis() if not locked() else 0.0
	if a != 0 and tongue<=0: face = int(sign(a))
	if jump_request and not locked() and (grounded or jumps<2 or swimming): jump_buffer = .10
	jump_request = false
	jump_buffer = maxf(0,jump_buffer-dt)
	if grounded:
		coyote = .09
		jumps = 0
	else: coyote = maxf(0,coyote-dt)
	var pond := Rect2() if grove.active else water_at(player)
	var swim := pond.size != Vector2.ZERO
	if swim != swimming:
		if stage==0:
			ripple=.52
			splash_at=Vector2(player.x,pond.position.y if swim else splash_at.y)
		burst(player,16,BLUE,130)
		sfx("splash")
	swimming = swim
	if swim:
		jumps = 0
		if knock<=0:
			var dive := Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) or touch_action("down")
			velocity.y = move_toward(velocity.y,120 if dive else -35,dt*450)
			if not dive and velocity.y>=-35 and velocity.y<=0 and player.y+velocity.y*dt<=pond.position.y-2:
				player.y = pond.position.y-2
				velocity.y = 0
			velocity.x = a*255
	else:
		velocity.y = minf(1050,velocity.y+1900*dt)
		if knock<=0: velocity.x = grove.motion(self,a,dt) if grove.active else a*350
	if knock<=0 and jump_buffer>0 and (grounded or coyote>0 or jumps<2 or swim):
		var second := not grounded and coyote<=0 and not swim and jumps>=1
		if second and stage==0:
			jump_at=player+Vector2(0,15)
			air_ring=.2
		velocity.y = -635 if second else -680
		grounded=false
		land = 0
		pose = .085
		jumps = 2 if second else 1
		coyote = 0
		jump_buffer = 0
		stretch = Vector2(.67,1.48)
		burst(player+Vector2(0,14),9,LIME,135)
		sfx("jump")
	if not grounded and coyote<=0 and jumps==0 and not swim: jumps=1
	if grove.active:
		grove.step(self,dt)
		return
	if not arena_active: step_canopy(dt)
	if not arena_active: trail.nearby(self)
	var prior_x:=player.x
	move_frog(dt)
	grove.block_path(self,prior_x)
	trail.constrain(self,prior_x)
	update_food(dt)
	update_tongue(dt)
	if not arena_active: update_enemies(dt)
	update_particles(dt)
	update_checkpoint()
	if player.y>740 and hp>0:
		invuln = 0
		harm(player.x-1)
		player = checkpoint
		velocity = Vector2.ZERO
		knock = 0
		swimming = false
		grounded = true
	if hp<=0: return
	update_boss(dt)
	var target := Vector2(arena_start if arena_active else clampf(player.x-460+face*60,0,arena_start),0 if arena_active else clampf(player.y-315,-340,120))
	camera = camera.lerp(target,1-exp(-dt*8.5))

func water_at(p: Vector2) -> Rect2:
	for r in pools:
		if p.x>=r.position.x and p.x<r.end.x and p.y+5>=r.position.y-(3 if swimming else 0) and p.y+5<=r.end.y:
			return r
	return Rect2()

# Distances between landing centers. The low route remains playable after a miss.
const CANOPY_GAPS = [
	[[208,236],[224,262,208],[245,326,222,268]],
	[[212,256],[245,310,230],[315,228,344,238]],
	[[230,320],[330,245,360],[354,232,378,250]],
	[[285,336],[358,258,382],[360,284,386,322]],
	[[312,356],[370,310,398],[386,338,405,362]]
]
const CANOPY_STARTS = [[470,8760,15725],[3134,8930,15310],[2912,8634,15672],[2995,9082,15755],[3460,9139,15519]]
var canopy: Array[Dictionary]=[]
var perch := -1
var chain_start := -1
var chain_last := -1

# Thorn beds sit on the flat section exits. A normal jump clears the bed
# under the brambles. Later crossings need another takeoff after landing.
var briars: Array[Rect2]=[]
var blooms: Array[Vector2]=[]
var flower_lock := -1

func build_crossings():
	briars.clear()
	blooms.clear()
	flower_lock=-1
	for section in range(3):
		var seam: float=6380*(section+1)
		var width:=48+stage*10+section*8
		var height:=32+stage*4
		briars.append(Rect2(seam-150-width*.5,402-height,width,height))
		if section>=1:
			var clearance:=202-stage*5-section*4
			briars.append(Rect2(seam-222,402-clearance-40,144,40))
		if section==1 and stage>=2:
			briars.append(Rect2(seam+130-width*.5,418-height,width,height))
		if stage==3:
			blooms.append(Vector2(section*6380+2450,302))

func safe_checkpoint() -> bool:
	for bed in briars:
		if bed.grow(54).has_point(player): return false
	for flower in blooms:
		if player.distance_to(flower)<65: return false
	return true

func check_crossings(was_grounded: bool):
	if arena_active: return
	for bed in briars:
		if absf(bed.get_center().x-player.x)>110: continue
		# Inset the hit area so grazing a thorn tip is forgiven.
		if bed.grow(-6).intersects(Rect2(player-Vector2(10,13),Vector2(20,26))):
			harm(bed.get_center().x)
			return
	for i in range(blooms.size()):
		var flower:=blooms[i]
		var offset:=absf(player.x-flower.x)
		if offset>40:
			if flower_lock==i: flower_lock=-1
			continue
		if flower_lock==i or was_grounded or not grounded or knock>0: continue
		if absf(player.y+17-flower.y)>1: continue
		flower_lock=i
		grounded=false
		velocity.y=-1030
		jumps=1
		jump_buffer=0
		coyote=0
		land=0
		pose=.095
		stretch=Vector2(.72,1.42)
		burst(player,12,PINK,155)
		sfx("jump")
		return

func draw_crossings():
	for bed in briars:
		if bed.end.x<camera.x or bed.position.x>camera.x+960: continue
		var hanging:=bed.position.y<300
		var p:=screen_pos(Vector2(bed.position.x,bed.position.y if hanging else bed.end.y))
		var w:=roundi(bed.size.x*.5)
		var h:=roundi(bed.size.y*.5)
		if hanging:
			for anchor in [4,w-6]:
				pixel(Vector2(p.x+anchor,0),Vector2(3,maxf(0,p.y)),INK)
				pixel(Vector2(p.x+anchor+1,0),Vector2(1,maxf(0,p.y)),Color("738653"))
		pixel(p+Vector2(0,0 if hanging else -5),Vector2(w,5),INK)
		pixel(p+Vector2(1,1 if hanging else -4),Vector2(w-2,2),Color("945248"))
		var count:=maxi(2,roundi(w/10.0))
		for j in range(count):
			var x:=roundi((j+.5)*w/count)
			for row in range(4,h,2):
				var span:=maxi(1,ceili(5.0*(h-row)/(h-4)))
				var q:=p+Vector2(x-span,row if hanging else -row-2)
				pixel(q,Vector2(2*span,2),INK)
				if span>1:
					pixel(q+Vector2.RIGHT,Vector2(2*span-2,2),Color("da535b"))
					pixel(q+Vector2.RIGHT,Vector2(1,2),Color("ffd39a"))
	for i in range(blooms.size()):
		var p:=screen_pos(blooms[i])
		if p.x< -30 or p.x>510: continue
		pixel(p-Vector2(22,3),Vector2(44,5),INK)
		pixel(p-Vector2(20,1),Vector2(40,3),Color("609352"))
		for x in range(-18,19,9):
			var petal:=p+Vector2(x,0 if flower_lock==i else -3)
			pixel(petal-Vector2(5,4),Vector2(10,6),INK)
			pixel(petal-Vector2(4,5),Vector2(8,6),Color("bb497c"))
			pixel(petal-Vector2(3,5),Vector2(6,3),PINK)
			pixel(petal-Vector2(2,5),Vector2(3,1),CREAM)
		pixel(p-Vector2(9,4),Vector2(18,4),GOLD)
		for j in range(5):
			for side in [-1,1]:
				pixel(p+Vector2(side*j-1,-17+j),Vector2(2,2),GOLD)

func build_canopy():
	canopy.clear()
	perch=-1
	chain_start=-1
	chain_last=-1
	for section in range(3):
		var x: float=CANOPY_STARTS[stage][section]
		var gaps: Array=CANOPY_GAPS[stage][section]
		for j in range(gaps.size()+1):
			if j>0: x+=gaps[j-1]
			var y: float=[[118,84,128],[126,80,114,74],[120,78,132,92,126]][section][j]
			var width:=128-stage*14-section*10
			var edge:=j==0 or j==gaps.size()
			canopy.append({"x":x,"y":y,"base":y,"width":112 if edge else width,
				"first":j==0,"last":j==gaps.size(),"age":-1.0,"gone":false,"paid":false,
				"kind":0 if edge else stage,"phase":float(section+j)*1.7})

func step_canopy(dt: float):
	for i in range(canopy.size()):
		var ledge:=canopy[i]
		if absf(player.x-ledge.x)>1150 and ledge.age<0: continue
		var prior: float=ledge.y
		if ledge.age>=0:
			ledge.age+=dt
			if ledge.age>=2.4:
				ledge.age=-1.0
				ledge.gone=false
				ledge.y=ledge.base
		match ledge.kind:
			1:
				if ledge.age>=0:
					ledge.y=ledge.base+maxf(0,ledge.age-.28)*94
					ledge.gone=ledge.age>.93
			3: ledge.y=ledge.base+sin(clock*2.65+ledge.phase)*23
			4: ledge.gone=ledge.age>.46
		if perch==i and grounded:
			if ledge.gone:
				grounded=false
				perch=-1
			else: player.y+=ledge.y-prior

func land_canopy(old: Vector2):
	perch=-1
	if velocity.y<0 or arena_active or player.y>210: return
	for i in range(canopy.size()):
		var ledge:=canopy[i]
		if ledge.gone or absf(player.x-ledge.x)>=ledge.width*.5+10: continue
		if old.y+17>ledge.y+1 or player.y+17<ledge.y: continue
		player.y=ledge.y-17
		velocity.y=0
		grounded=true
		perch=i
		if ledge.kind in [1,4] and ledge.age<0: ledge.age=0.0
		if ledge.first: chain_start=i
		elif i!=chain_last and i!=chain_last+1: chain_start=-1
		chain_last=i
		if ledge.last and chain_start>=0 and not ledge.paid:
			ledge.paid=true
			burst(player,14,GOLD,130)
			for j in range(3):
				var pos:=player+Vector2(44+j*42,-37-22*(j%2))
				flies.append({"base":pos,"pos":pos,"p":j*2.1,"alive":true,"arena":false,"respawn":0.0,"slot":-1})
		return

func draw_canopy():
	for i in range(canopy.size()):
		var ledge:=canopy[i]
		if ledge.x<camera.x-80 or ledge.x>camera.x+1040: continue
		var p:=screen_pos(Vector2(ledge.x,ledge.y))
		var half:=int(ledge.width/4)
		var rim: Color=[Color("a4d562"),Color("95b975"),Color("93ccbb"),Color("f7afaf"),Color("dfb879")][stage]
		if ledge.age>=0: rim=Color("ff915e")
		for side in [-1,1]:
			var x: float=p.x+side*(half-4)
			pixel(Vector2(x-1,0),Vector2(3,maxf(0,p.y)),INK)
			pixel(Vector2(x,0),Vector2(1,maxf(0,p.y)),Color("92714d") if stage==4 else Color("628556"))
			if stage!=4:
				for y in range(13,int(p.y),37):
					var leaf:=Vector2(x,y)
					pixel(leaf-Vector2(3,0),Vector2(4,2),rim)
					pixel(leaf+Vector2(1,-3),Vector2(3,2),Color("638e59"))
		if ledge.gone: continue
		var branch:Rect2=grove.BRANCH[stage]
		for side in [0,1]:
			var src:=Rect2(branch.position+Vector2(side*(branch.size.x-half),0),Vector2(half,branch.size.y))
			grove.terrain_piece(self,src,p+Vector2((side-1)*half,0))
			var knot:=p+Vector2((side*2-1)*(half-4),0)
			pixel(knot-Vector2(2,1),Vector2(5,5),INK)
			pixel(knot-Vector2(1,0),Vector2(3,3),rim)
		if ledge.age>=0: pixel(p-Vector2(half,1),Vector2(half*2,2),rim)
		if ledge.first:
			# Mark the double-jump entry, including from the lower path.
			for rise in [10,16]:
				for n in range(4):
					for side in [-1,1]:
						pixel(p+Vector2(side*n-1,rise+n),Vector2(2,2),GOLD)
		if stage==2:
			for side in [-1,1]:
				var light:=p+Vector2(side*(half-4),-4)
				draw_circle(light,5,Color(1,.83,.32,.14))
				pixel(light-Vector2.ONE,Vector2(2,2),GOLD)
		if ledge.kind==1:
			for side in [-1,1]:
				pixel(p+Vector2(side*(half-4)-3,-2),Vector2(6,2),rim)
			pixel(p+Vector2(-1,0),Vector2(3,2),INK)
		if ledge.kind==3:
			for x in range(3-half,half-2,7):
				pixel(p+Vector2(x,-2),Vector2(4,2),rim)
				pixel(p+Vector2(x+1,-3),Vector2(2,2),GOLD)
		if ledge.kind==4:
			for j in range(3): pixel(p+Vector2(j%2*2,j*2),Vector2(2,2),INK)
		if ledge.last and not ledge.paid:
			for j in range(3): pixel(p+Vector2(j*6-7,-7),Vector2(3,3),GOLD)
		elif chain_start>=0 and i>=chain_start and i<=chain_last:
			pixel(p+Vector2(-2,2),Vector2(4,2),GOLD)

func move_frog(dt: float):
	var old := player
	var was := grounded
	var vy := velocity.y
	player.x += velocity.x*dt
	for r in terrain:
		if stage==4 and r.size.y<40: continue
		if player.x+14>r.position.x and player.x-14<r.end.x and player.y+16>r.position.y+.1 and player.y-16<r.end.y:
			if old.x+14<=r.position.x: player.x=r.position.x-14
			elif old.x-14>=r.end.x: player.x=r.end.x+14
			else: continue
			velocity.x=0
	player.y += velocity.y*dt
	grounded=false
	for r in terrain:
		if player.x+13<=r.position.x or player.x-13>=r.end.x: continue
		if velocity.y>=0 and old.y+17<=r.position.y+1 and player.y+17>=r.position.y:
			player.y=r.position.y-17
			velocity.y=0
			grounded=true
		elif not (stage==4 and r.size.y<40) and velocity.y<0 and old.y-17>=r.end.y-1 and player.y-17<=r.end.y:
			player.y=r.end.y+17
			velocity.y=0
	trail.land(self,old)
	land_canopy(old)
	if (grounded and perch<0) or swimming:
		chain_start=-1
		chain_last=-1
	if grounded and not was and vy>90:
		land=.047
		pose=.047
		stretch=Vector2.ONE.lerp(Vector2(1.46,.60),clampf(vy/660,.25,1))
		if stage==0 and trail.pad_index>0: burst(player+Vector2(0,14),5,ui_color("leaf"),115)
		burst(player+Vector2(0,16),8,CREAM,minf(vy*.32,170))
		shake=maxf(shake,clampf(vy/190,.8,3.1))
	check_crossings(was)
	player.x = clampf(player.x,20,arena_end-20)
	var air := 0.0 if grounded else clampf(absf(velocity.y)/750,0,.36)
	var target := Vector2(1-air*.65,1+air)
	if land>0 and grounded: target=Vector2(1.38,.67)
	if pose<=0: stretch=stretch.lerp(target,1-exp(-dt*22))

func update_checkpoint():
	# Each repeated section receives safe checkpoints on actually reached surfaces.
	if arena_active: return
	if grounded and perch<0 and player.x>checkpoint.x+2150 and not swimming:
		if (stage==4 or player.y<465) and safe_checkpoint():
			checkpoint=player
			trail.flash_at(self,player,"Checkpoint",LIME)

func update_food(dt: float):
	for b in flies:
		if not b.arena and absf(b.base.x-player.x)>1300: continue
		if not b.alive:
			if b.has("refill"):
				b.respawn-=dt
				b.alive=b.respawn<=0 and b.run==trail.done
			elif b.arena:
				b.respawn-=dt
				if b.respawn<=0:
					var occupied := []
					for v in flies:
						if v.arena and v.alive: occupied.append(v.slot)
					var free := []
					for j in range(ARENA_SLOTS.size()):
						if not j in occupied and j!=b.slot and absf(arena_start+ARENA_SLOTS[j].x-player.x)>120: free.append(j)
					if free.is_empty():
						for j in range(ARENA_SLOTS.size()):
							if not j in occupied: free.append(j)
					b.slot=free[rng.randi_range(0,free.size()-1)]
					b.base=ARENA_SLOTS[b.slot]+Vector2(arena_start,0)
					b.alive=true
			if not b.alive: continue
		b.pos=b.base+Vector2(sin(clock*2.4+b.p)*15,cos(clock*3.1+b.p)*10+(sin(clock*5.6+b.p)*5 if stage==3 else 0))

func poisonous() -> bool:
	return venom>=5

func update_tongue(dt: float):
	if lick_request and cooldown<=0 and not locked():
		tongue=.18
		cooldown=.23
		tongue_hit=false
		tongue_angle=-.12 if face>0 else PI+.12
		var mx=player+Vector2(face*18,-2)
		var best:=190.0
		var bud:bool=not grove.active and not arena_active and trail.aim(self,mx)
		if grove.active: grove.aim(self,mx)
		for b in flies:
			if grove.active or bud: break
			var v: Vector2=b.pos-mx
			var d:=v.length()
			if b.alive and d<best and (b.pos.x-player.x)*face>-22 and absf(v.y)<140:
				best=d
				tongue_angle=v.angle()
		sfx("lick")
		stretch=Vector2(1.13,.91)
	lick_request=false
	if tongue<=0: return
	tongue=maxf(0,tongue-dt)
	var u:=1-tongue/.18
	var length:=175*(minf(u/.30,1) if u<.30 else clampf((1-u)/.64,0,1))
	var origin:=player+Vector2(face*18,-2)
	tongue_tip=origin+Vector2.from_angle(tongue_angle)*length
	if tongue_hit or u>=.75: return
	if grove.active:
		grove.hit(self,origin)
		return
	if not arena_active and trail.lick(self,origin):
		tongue_hit=true
		return
	for b in flies:
		if b.alive and Geometry2D.get_closest_point_to_segment(b.pos,origin,tongue_tip).distance_to(b.pos)<17:
			b.alive=false
			if b.has("refill"):
				b.respawn=1.15
			elif b.arena:
				arena_score+=1
				b.respawn=RESPAWN[stage]
			else:
				score+=1
				trail.eaten(self,b)
			var before:=venom
			venom=mini(10,venom+1)
			if venom!=before and venom in [5,10]:
				transform_time=.65
				start_fx("venom",player)
			tongue_hit=true
			if stage==0:
				caught_at=b.pos
				reel=.12
			burst(b.pos,9,GOLD,145)
			shake=maxf(shake,2.4 if venom!=before and venom in [5,10] else .65)
			freeze=.025
			sfx("eat")
			break

func harm(x: float):
	if invuln>0 or hp<=0 or mode!="game" or effect=="bossDeath" or arena_won: return
	hp-=1
	invuln=INVINCIBLE[stage]+(.48 if arena_active and stage>=2 else 0.0)
	knock=.105
	grounded=false
	coyote=0
	land=0
	velocity=Vector2(320 if player.x>=x else -320,-340)
	shake=6.5
	freeze=.07
	flash=.5
	burst(player,18,RED,210)
	sfx("hurt")
	start_fx("defeat" if hp<=0 else "damage",player)

func predator_contact(e: Dictionary):
	if e.dead or hp<=0: return
	if poisonous():
		venom-=5
		transform_time=0
		e.dead=true
		kills+=1
		invuln=maxf(invuln,1.15)
		shake=5.5
		freeze=.05
		burst(e.pos,28,PINK,170)
		start_fx("enemyDeath",e.pos)
	else: harm(e.pos.x)

func update_enemies(dt: float):
	var scale: float=SPEEDS[stage]
	for e in enemies:
		if e.dead or absf(player.x-e.pos.x)>1050: continue
		var delta: Vector2=player-e.pos
		var k: String=e.kind
		e.t+=dt*scale
		if k in ["hawk","eagle","owl","crow","wasp"]:
			if e.phase==0:
				e.pos.x+=e.dir*dt*scale*(137 if k=="wasp" else 100 if k=="hawk" else 85)
				e.pos.y=e.home+sin(clock*1.7*scale+e.lo)*17
				if e.pos.x<e.lo or e.pos.x>e.hi:
					e.pos.x=clampf(e.pos.x,e.lo,e.hi)
					e.dir*=-1
				if absf(delta.x)<275 and not swimming and e.t>1.4:
					e.phase=1
					e.t=0
					e.target=player+Vector2(velocity.x*(.46 if k=="crow" else .20+.095*stage),0)
					e.dir=1 if e.target.x>=e.pos.x else -1
			elif e.phase==1 and e.t>.62:
				e.phase=2
				e.t=0
			elif e.phase==2:
				e.pos=e.pos.move_toward(e.target,dt*scale*(485 if k=="wasp" else 560 if k=="hawk" else 435))
				if e.pos.distance_to(player)<39 and not swimming: predator_contact(e)
				if e.pos.distance_to(e.target)<10 or e.t>1.2:
					e.phase=3
					e.t=0
			elif e.phase==3:
				e.pos.y=move_toward(e.pos.y,e.home,dt*280*scale)
				e.pos.x=move_toward(e.pos.x,clampf(e.pos.x,e.lo,e.hi),dt*280*scale)
				if absf(e.pos.y-e.home)<8:
					e.phase=0
					e.t=0
		elif k=="pike":
			# Guard the full water column, but leave the jump route open.
			if swimming and absf(delta.x)<235:
				e.phase=0
				e.t=0
				e.pos.y=move_toward(e.pos.y,player.y,dt*410)
			elif e.phase==0 and absf(delta.x)<280:
				e.pos.y=move_toward(e.pos.y,e.home,dt*410)
				if e.pos.y!=e.home: continue
				e.phase=1
				e.t=0
			elif e.phase==1 and e.t>.55:
				e.phase=2
				e.t=0
			elif e.phase==2:
				var u:=clampf(e.t/.95,0,1)
				e.pos.y=e.home-4*u*(1-u)*229
				if u>=1:
					e.phase=3
					e.t=0
			elif e.phase==3 and e.t>1.45:
				e.phase=0
				e.t=0
			if absf(delta.x)<30 and absf(player.y-e.pos.y)<29: predator_contact(e)
		elif k=="fox":
			var chase:=absf(delta.x)<265 and absf(delta.y)<85 and not swimming
			if chase: e.dir=1 if delta.x>=0 else -1
			e.pos.x+=e.dir*dt*scale*(315 if chase else 76)
			if absf(delta.x)<49 and absf(delta.y)<37: predator_contact(e)
		else:
			if e.phase==0:
				e.pos.x+=e.dir*dt*scale*(90 if k=="rat" else 62)
				if absf(delta.x)<205 and absf(delta.y)<55:
					e.phase=1
					e.t=0
					e.dir=1 if delta.x>=0 else -1
			elif e.phase==1 and e.t>.48:
				e.phase=2
				e.t=0
			elif e.phase==2:
				e.pos.x+=e.dir*dt*scale*(318 if k=="rat" else 385)
				if e.t>.48:
					e.phase=3
					e.t=0
			elif e.phase==3 and e.t>1.1:
				e.phase=0
				e.t=0
			if absf(delta.x)<36 and absf(delta.y)<27: predator_contact(e)
		if k not in ["hawk","eagle","owl","crow","wasp","pike"] and (e.pos.x<e.lo or e.pos.x>e.hi):
			e.pos.x=clampf(e.pos.x,e.lo,e.hi)
			e.dir=1 if e.pos.x==e.lo else -1
		if not e.dead and poisonous() and e.pos.distance_to(player)<36: predator_contact(e)

func burst(at: Vector2, amount: int, color: Color, speed: float):
	for i in range(amount):
		var direction:=rng.randf_range(-PI,0)
		particles.append({"pos":at,"v":Vector2.from_angle(direction)*rng.randf_range(speed*.3,speed),"t":rng.randf_range(.18,.56),"col":color})
	if particles.size()>350: particles=particles.slice(particles.size()-350)

func update_particles(dt: float):
	for i in range(particles.size()-1,-1,-1):
		var p: Dictionary=particles[i]
		p.t-=dt
		p.v.y+=340*dt
		p.pos+=p.v*dt
		if p.t<=0: particles.remove_at(i)

func init_boss(direct := false, retry := false):
	if arena_active: return
	arena_active=true
	arena_won=false
	var kind: String=data.bossPlan.kind
	boss={"kind":kind,"pos":Vector2(arena_start+720,200 if kind=="eagle" else 238 if kind=="heron" else 353),"dir":-1,"phase":"entry","t":0.0,"hits":0,"flash":0.0,"origin":Vector2.ZERO,"target":Vector2.ZERO,"shadow":402.0,"aim":.8,"duration":.6,"attack_no":0,"chain":0}
	checkpoint=Vector2(arena_start+62,385)
	player=checkpoint
	camera=Vector2(arena_start,0)
	grounded=true
	swimming=false
	velocity=Vector2.ZERO
	knock=0
	invuln=0
	hp=3
	transform_time=0
	tongue=0
	if not boss_only and not direct:
		if not retry:
			config.set_value("checkpoint_v2",str(stage),{"score":score,"kills":kills,"elapsed":elapsed,"venom":venom})
			save_progress()
	for i in ([0,3,5,8,6] if stage>=2 else [0,3,5,8]):
		var p: Vector2=ARENA_SLOTS[i]+Vector2(arena_start,0)
		flies.append({"base":p,"pos":p,"p":float(i)*1.91,"alive":true,"arena":true,"slot":i,"respawn":0.0})
	start_fx("bossIntro",boss.pos)

func boss_floor(x: float,y: float) -> float:
	var top:=402.0
	for r in terrain:
		if r.position.x<arena_start or r.size.y>=40 or x<r.position.x+15 or x>r.end.x-15: continue
		if r.position.y<top and y+17<=r.position.y+25 and y+17>=r.position.y-100: top=r.position.y
	return top

func boss_patrol():
	boss.phase="patrol"
	boss.t=0.0
	boss.origin=boss.pos

func boss_target():
	var pattern: int=boss.attack_no%3
	boss.attack_no+=1
	var direction:=signf(velocity.x) if absf(velocity.x)>25 else float(face)
	var off:=velocity.x*.12 if pattern==0 else direction*105 if pattern==1 else -direction*105
	var x:=clampf(player.x+off,arena_start+94,arena_end-94)
	boss.shadow=boss_floor(x,player.y)
	var y: float=boss.shadow-50 if stage==0 else boss.shadow-44 if stage==3 else 353.0
	boss.target=Vector2(x,y)
	boss.dir=1 if x>=boss.pos.x else -1
	boss.origin=boss.pos
	boss.phase="aim"
	boss.t=0.0
	# Later stages have less warning time and more aggressive recovery.
	boss.aim=maxf(.35,(.88 if stage==0 else .85 if stage==1 else .92 if stage==2 else .87)-boss.hits*.035)
	sfx("boss")

func damage_boss():
	if not poisonous() or boss.phase in ["entry","recoil","dead"]: return
	venom-=5
	transform_time=0
	boss.hits+=1
	boss.flash=.55
	boss.t=0.0
	invuln=maxf(invuln,1.15)
	knock=.15
	grounded=false
	coyote=0
	velocity=Vector2(-270 if player.x<boss.pos.x else 270,-250)
	shake=9
	freeze=.07
	burst(boss.pos,42,PINK,225)
	if boss.hits>=int(data.bossPlan.hp):
		boss.phase="dead"
		start_fx("bossDeath",boss.pos)
		return
	boss.phase="recoil"
	boss.origin=boss.pos
	boss.target=Vector2(clampf(boss.pos.x+(85 if player.x<boss.pos.x else -85),arena_start+90,arena_end-90),boss.pos.y)
	start_fx("bossHit",boss.pos)

func boss_touch() -> bool:
	var dx: float=(player.x-boss.pos.x)*boss.dir
	var dy: float=player.y-boss.pos.y
	if stage==0: return pow((dx+9)/69,2)+pow((dy-6)/54,2)<=1 or pow((dx-37)/42,2)+pow((dy+17)/36,2)<=1
	if stage==2: return (dx>-111 and dx<41 and absf(dy-34)<31) or (dx>-12 and dx<76 and absf(dy+(28 if boss.phase=="aim" else 4))<34)
	if stage==4:
		dy=-dy
		return (dy>=-17 and dy<=126 and absf(dx+.36*dy)<21+maxf(0,dy)*.125) or pow((dx+55)/65,2)+pow((dy-149)/55,2)<1
	return absf(dx)<(57 if stage==3 else 59) and absf(dy)<44

func update_boss(dt: float):
	if not arena_active:
		if player.x>=arena_start+34: start_fx("checkpoint",player)
		return
	player.x=clampf(player.x,arena_start+22,arena_end-20)
	boss.t+=dt
	boss.flash=maxf(0,boss.flash-dt)
	var base_y:=205.0 if stage==0 else 238.0 if stage==4 else 353.0
	if boss.phase=="entry":
		if boss.t>=1.15: boss_patrol()
		return
	if boss.phase=="dead":
		if stage==4: boss.pos.y=move_toward(boss.pos.y,-180,dt*510)
		elif stage==0: boss.pos.y=move_toward(boss.pos.y,352,dt*180)
		if boss.t>=1.35: arena_won=true
		if arena_won and player.x>=arena_end-44 and effect!="bossDeath": finish_stage()
		return
	if boss.phase=="recoil":
		var u:=clampf(boss.t/.48,0,1)
		boss.pos=Vector2(boss.origin.x,boss.origin.y).lerp(Vector2(boss.target.x,base_y),u)
		if u>=1: boss_patrol()
		return
	if stage==4:
		update_heron(dt)
	else:
		match boss.phase:
			"patrol":
				if stage in [1,2]: boss.dir=1 if player.x>=boss.pos.x else -1
				if absf(boss.pos.x-player.x)>90 or stage in [0,3]:
					boss.pos.x+=boss.dir*dt*(240 if stage==1 else 140 if stage==2 else 170)*SPEEDS[stage]
				if boss.pos.x<arena_start+92 or boss.pos.x>arena_end-92:
					boss.pos.x=clampf(boss.pos.x,arena_start+92,arena_end-92)
					boss.dir*=-1
				boss.pos.y=base_y+(sin(clock*5)*11 if stage==0 else 0)
				if boss.t>=maxf(.35,1.02-boss.hits*.08-stage*.06): boss_target()
			"aim":
				if boss.t>=boss.aim:
					boss.phase="dive"
					boss.t=0.0
					boss.origin=boss.pos
					boss.duration=maxf(.43,.90-boss.hits*.055) if stage==3 else maxf(.20,boss.pos.distance_to(boss.target)/(float(data.bossPlan.speed)+45*boss.hits))
			"dive":
				var u:=clampf(boss.t/boss.duration,0,1)
				boss.pos=boss.origin.lerp(boss.target,u*u*(3-2*u))
				if stage==3: boss.pos.y-=4*u*(1-u)*155
				if u>=1:
					boss.phase="rest"
					boss.t=0.0
					shake=7 if stage==3 else 3
					burst(Vector2(boss.pos.x,boss.shadow-5),12,CREAM,140)
			"rest":
				if boss.t>=maxf(.40,1.15-boss.hits*.08-stage*.045):
					boss.phase="return"
					boss.t=0.0
					boss.origin=boss.pos
					boss.target=Vector2(clampf(boss.pos.x+(170 if boss.pos.x<arena_start+480 else -170),arena_start+90,arena_end-90),base_y)
					boss.dir=1 if boss.target.x>boss.pos.x else -1
			"return":
				var u:=clampf(boss.t/.55,0,1)
				boss.pos=boss.origin.lerp(boss.target,u)
				if u>=1: boss_patrol()
	if boss_touch():
		if poisonous(): damage_boss()
		else: harm(boss.pos.x)

func update_heron(dt: float):
	# A fast final predator. The locked-on warning remains visible and the peck always has a recovery.
	match boss.phase:
		"patrol":
			boss.pos.x=move_toward(boss.pos.x,clampf(player.x,arena_start+25,arena_end-25),dt*610)
			boss.pos.y=238+7*sin(clock*5)
			if boss.t>maxf(.34,.82-boss.hits*.055):
				boss.phase="aim"
				boss.t=0.0
				boss.attack_no+=1
				boss.target=Vector2(clampf(player.x+velocity.x*[.08,.27,.15][boss.attack_no%3],arena_start+25,arena_end-25),clampf(player.y+35,246,508))
				boss.dir=1 if boss.target.x>arena_start+480 else -1
				boss.origin=boss.pos
				boss.aim=maxf(.38,(.59 if boss.chain else .77)-boss.hits*.026)
				sfx("boss")
		"aim":
			var u:=clampf(boss.t/boss.aim,0,1)
			boss.pos.x=lerpf(boss.origin.x,boss.target.x,minf(1,u*1.6))
			boss.pos.y=lerpf(boss.origin.y,208,u)
			if u>=1:
				boss.phase="dive"
				boss.t=0.0
		"dive":
			var u:=clampf(boss.t/maxf(.11,.163-.008*boss.hits),0,1)
			boss.pos.y=lerpf(208,boss.target.y,u*u)
			if u>=1:
				boss.phase="rest"
				boss.t=0.0
				shake=5
				burst(boss.target,12,CREAM,170)
		"rest":
			if boss.t>maxf(.16,.24-boss.hits*.012):
				boss.phase="return"
				boss.t=0.0
				boss.origin=boss.pos
		"return":
			var u:=clampf(boss.t/.245,0,1)
			boss.pos.y=lerpf(boss.origin.y,238,u)
			if u>=1:
				boss.chain=(1+int(boss.chain))%(3 if boss.hits>=4 else 2)
				boss_patrol()
				if boss.chain: boss.t=1

func finish_stage():
	if mode!="game" or not arena_won or effect in ["victory","final"]: return
	if not boss_only and not stage in completed:
		completed.append(stage)
		config.set_value("progress","completed",completed)
	var entry={"time":int(elapsed*100+.5),"flies":score+arena_score,"kills":kills+1}
	if not boss_only:
		if config.has_section_key("checkpoint_v2",str(stage)): config.erase_section_key("checkpoint_v2",str(stage))
		save_progress()
	if not developer and not boss_only:
		ranking.append(entry)
		ranking.sort_custom(func(a,b): return a.time<b.time or (a.time==b.time and (a.flies>b.flies or (a.flies==b.flies and a.kills>b.kills))))
		rank_position=ranking.find(entry)+1
		ranking=ranking.slice(0,3)
		config.set_value("ranking",rank_key(),ranking)
		save_progress()
	start_fx("final" if stage==4 else "victory",player)
	update_music()

func axis() -> float:
	if qa_traversal: return qa_axis
	var right:=Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D) or touch_action("right")
	var left:=Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A) or touch_action("left")
	return float(int(right)-int(left))

# Exact positions from the approved mobile controls.
const PADS = [[32,"left"],[88,"right"],[144,"down"],[372,"lick"],[440,"jump"]]
const GAME_PAUSE = Rect2(251,7,23,20)
const GAME_MUSIC = Rect2(280,7,23,20)
const GAME_FULL = Rect2(309,7,23,20)
const MENU_MUSIC = Rect2(420,4,26,23)
const MENU_FULL = Rect2(450,4,26,23)
func control_at(p: Vector2) -> String:
	if p.y<205 or p.y>261: return ""
	for pad in PADS:
		if absf(p.x-float(pad[0]))<=27: return pad[1]
	return ""

func touch_action(name: String) -> bool:
	for p in touch_points.values():
		if control_at(p)==name: return true
	return false

func fullscreen():
	if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func toggle_music():
	music_enabled=not music_enabled
	config.set_value("audio","music",music_enabled)
	save_progress()
	update_music()

func clear_controls():
	touch_points.clear()
	jump_request=false
	lick_request=false
	jump_buffer=0.0

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and is_node_ready():
		clear_controls()
		if mode=="game" and not locked() and grove.travel=="": pause_game()

func pause_game():
	if mode=="game" and effect not in ["victory","final","defeat","bossDeath"]:
		mode="pause"
		clear_controls()
	elif mode=="pause": mode="game"
	update_music()

func _input(event):
	if event is InputEventMouseButton and event.pressed and (event.device==InputEvent.DEVICE_ID_EMULATION or Time.get_ticks_msec()-last_touch_ms<450): return
	if event is InputEventScreenTouch:
		last_touch_ms=Time.get_ticks_msec()
		if event.pressed and touch_points.has(event.index): return
	if mode=="game" and grove.travel!="": return
	if event is InputEventKey and event.pressed and not event.echo:
		var k=event.physical_keycode
		if k==KEY_F: fullscreen();return
		if k==KEY_M: toggle_music();return
		if developer:
			if k>=KEY_1 and k<=KEY_5: load_stage(k-KEY_1,true);return
			if k==KEY_F2: open_map();return
			if k==KEY_F3: load_stage(stage);return
			if k==KEY_F4 and mode=="game": player=Vector2(arena_start+42,385);init_boss(true);return
			if k==KEY_F5 and arena_active: venom=5;return
			if k==KEY_F6: load_stage(stage);start_fx("final",player);return
		if mode=="menu":
			var count:=3 if developer else 2
			if k in [KEY_UP,KEY_W]: menu_choice=posmod(menu_choice-1,count)
			elif k in [KEY_DOWN,KEY_S]: menu_choice=(menu_choice+1)%count
			elif k in [KEY_ENTER,KEY_SPACE]: choose_menu(menu_choice)
			return
		if mode=="map":
			if k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W]: map_go(map_target-1)
			elif k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]: map_go(map_target+1)
			elif k in [KEY_ENTER,KEY_SPACE,KEY_Z]: map_play()
			elif k==KEY_ESCAPE: mode="menu";update_music()
			return
		if k==KEY_ESCAPE:
			pause_game()
			return
		if mode in ["win","lose"]:
			if k in [KEY_ENTER,KEY_SPACE,KEY_R]: result_primary()
			return
		if mode!="game" or locked(): return
		if k in [KEY_DOWN,KEY_S]: grove.request_entry(self)
		elif k in [KEY_SPACE,KEY_Z,KEY_W,KEY_UP]: jump_request=true
		elif k in [KEY_X,KEY_J,KEY_K]: lick_request=true
	if event is InputEventScreenTouch:
		if event.pressed: click(event.position,event.index)
		else: touch_points.erase(event.index)
	elif event is InputEventScreenDrag:
		slide_control(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed: click(event.position,-1)
		else: touch_points.erase(-1)
	elif event is InputEventMouseMotion and touch_points.has(-1): slide_control(-1,event.position)

func slide_control(index:int,p:Vector2):
	if not touch_points.has(index) or mode!="game" or locked(): return
	var action:=control_at(p)
	var changed:=action!=control_at(touch_points[index]) and not touch_action(action)
	touch_points[index]=p
	if not changed: return
	if action=="jump": jump_request=true
	if action=="lick": lick_request=true
	if action=="down": grove.request_entry(self)

func result_primary():
	if mode=="win":
		open_map(stage,mini(4,stage+1))
	elif not arena_active and (grove.gate>0 or checkpoint.x>105):
		# Retry keeps completed groves, collected insects and the running clock.
		mode="game"
		hp=3
		player=checkpoint
		camera=Vector2(clampf(player.x-400,0,arena_start),clampf(player.y-315,-340,120))
		velocity=Vector2.ZERO
		grounded=true
		swimming=false
		perch=-1
		invuln=2
		knock=0
		tongue=0
		jump_buffer=0
		jump_request=false
		lick_request=false
		particles.clear()
		touch_points.clear()
	else:
		var spent:=elapsed
		load_stage(stage,boss_only)
		if not boss_only: elapsed=maxf(spent,elapsed)

func click(p: Vector2,index: int):
	var in_game:=mode in ["game","pause"]
	if in_game and locked(): return
	if (GAME_FULL if in_game else MENU_FULL).has_point(p):
		fullscreen()
		return
	if (GAME_MUSIC if in_game else MENU_MUSIC).has_point(p):
		toggle_music()
		return
	if mode=="menu":
		for i in range(3 if developer else 2):
			if menu_rect(i).has_point(p): choose_menu(i); break
		return
	if mode=="map":
		if map_depart>0: return
		if p.y>=240:
			if p.x>=398: map_play()
			elif p.x<=55: mode="menu";update_music()
			elif p.x>=162 and p.x<=215: map_go(map_target-1)
			elif p.x>=265 and p.x<=318: map_go(map_target+1)
			return
		for i in range(5):
			if p.distance_to(map_nodes[i]-Vector2(0,7))<19:
				if i==map_current and map_target==i and map_leg.is_empty(): map_play()
				else: map_go(i)
				return
	if mode=="pause":
		if GAME_PAUSE.has_point(p): pause_game()
		elif Rect2(160,155,160,20).has_point(p): pause_game()
		elif Rect2(160,182,160,20).has_point(p): open_map(stage)
		return
	if mode in ["win","lose"]:
		if Rect2(160,155,160,20).has_point(p): result_primary()
		elif Rect2(160,182,160,20).has_point(p): mode="menu";update_music()
		return
	if mode!="game" or locked(): return
	if GAME_PAUSE.has_point(p): pause_game();return
	var action:=control_at(p)
	var held:=touch_action(action)
	touch_points[index]=p
	if held: return
	if action=="down": grove.request_entry(self)
	if action=="jump": jump_request=true
	if action=="lick": lick_request=true

# Drawing uses native Godot CanvasItem calls at 480x270 and nearest sampling.
func region(raw: Variant) -> Rect2:
	return Rect2(raw[0],raw[1],raw[2],raw[3])

func atlas_stamp(tex: Texture2D, table: Dictionary, name: String, at: Vector2, scale := Vector2.ONE, flip := false, tint := Color.WHITE):
	if not table.has(name): return
	var r:=region(table[name])
	if flip:
		draw_set_transform(at.round()+Vector2(r.size.x*scale.x,0),0,Vector2(-scale.x,scale.y))
		draw_texture_rect_region(tex,Rect2(Vector2.ZERO,r.size),r,tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(tex,Rect2(at.round(),r.size*scale),r,tint)

func center_stamp(tex: Texture2D,table: Dictionary,name: String,at: Vector2,scale:=Vector2.ONE,flip:=false,tint:=Color.WHITE):
	if table.has(name):
		atlas_stamp(tex,table,name,at-region(table[name]).size*scale*.5,scale,flip,tint)

func stage_stamp(name: String,at: Vector2,scale:=Vector2.ONE,flip:=false,tint:=Color.WHITE):
	atlas_stamp(art,data.art,name,at,scale,flip,tint)

func pixel(p: Vector2,size: Vector2,col: Color):
	draw_rect(Rect2(p.round(),size.round()),col)

func line_label(value: Variant, at: Vector2, size: int=10, color:=CREAM, align:=0, display:=false):
	var face_font:=title_font if display else font
	var wording:=str(value)
	var width:=face_font.get_string_size(wording,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var x:=at.x-width*.5 if align==1 else at.x-width if align==2 else at.x
	if display and color.a>0: draw_string(face_font,Vector2(roundf(x+1),roundf(at.y+2)),wording,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(INK,color.a))
	draw_string(face_font,Vector2(roundf(x),roundf(at.y)),wording,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func ui_color(key: String) -> Color:
	return Color(UI_PALETTES[stage][key])

# Native equivalent of the approved HTML uiPanel: stepped corners, thin top/left
# highlight and bottom/right lowlight. No drop shadow or invented border.
func panel(r: Rect2, edge:=Color.TRANSPARENT, color:=Color.TRANSPARENT, alpha:=1.0):
	var p:=r.position
	var w:=r.size.x
	var h:=r.size.y
	var bg:=ui_color("ink") if color==Color.TRANSPARENT else color
	var border:=ui_color("leaf") if edge==Color.TRANSPARENT else edge
	var deep:=ui_color("deep")
	# Preserve the original overlapping alpha layers, including the pad opacity.
	pixel(p+Vector2(2,0),Vector2(w-4,h),Color(bg,alpha))
	pixel(p+Vector2(0,2),Vector2(w,h-4),Color(bg,alpha))
	pixel(p+Vector2(2,0),Vector2(w-4,1),Color(border,alpha))
	pixel(p+Vector2(0,2),Vector2(1,h-4),Color(border,alpha))
	pixel(p+Vector2(w-1,2),Vector2(1,h-4),Color(deep,alpha))
	pixel(p+Vector2(2,h-1),Vector2(w-4,1),Color(deep,alpha))

func ui_text(value: Variant, at: Vector2, size:=1, color:=Color.TRANSPARENT, align:=0):
	var wording:=str(value).to_upper()
	var col:=ui_color("cream") if color==Color.TRANSPARENT else color
	var width:=0
	for ch in wording: width+=(4 if ch==" " else 6)*size
	width-=size
	var x:=roundf(at.x-width*.5 if align==1 else at.x-width if align==2 else at.x)
	var y:=roundf(at.y-7*size)
	for ch in wording:
		if UI_GLYPHS.has(ch):
			for r in range(7):
				for j in range(5):
					if int(UI_GLYPHS[ch][r]) & (16>>j):
						pixel(Vector2(x+j*size,y+r*size),Vector2(size,size),col)
		x+=(4 if ch==" " else 6)*size

func ui_icon(name: String, at: Vector2, size:=1, color:=Color.TRANSPARENT, shadow:=true):
	if not UI_ICONS.has(name): return
	var rows:Array=UI_ICONS[name]
	var col:=ui_color("cream") if color==Color.TRANSPARENT else color
	var origin:=(at-Vector2(rows[0].length(),rows.size())*size*.5).round()
	if shadow:
		for r in range(rows.size()):
			for j in range(rows[r].length()):
				if rows[r][j]=="#":
					pixel(origin+Vector2(j*size-1,r*size-1),Vector2(size+2,size+2),ui_color("ink"))
	for r in range(rows.size()):
		for j in range(rows[r].length()):
			if rows[r][j]=="#":
				pixel(origin+Vector2(j*size,r*size),Vector2(size,size),col)

func ui_disk(at: Vector2,r: int,col: Color):
	for i in range(-r,r+1):
		var w:=floori(sqrt(maxf(0,r*r-i*i)))
		pixel(at+Vector2(-w,i),Vector2(w*2+1,1),col)

func ui_bar(r: Rect2,progress: float,colors: Array):
	pixel(r.position,r.size,ui_color("deep"))
	var count:=roundi((r.size.x-2)*clampf(progress,0,1))
	for i in range(count):
		var j:=mini(colors.size()-1,floori(i/(r.size.x-2)*colors.size()))
		pixel(r.position+Vector2(1+i,1),Vector2(1,r.size.y-2),colors[j])
	if count>0: pixel(r.position+Vector2(1,1),Vector2(count,1),Color("#ffffff40"))

func button(r: Rect2,text: String,primary:=false):
	panel(r,ui_color("lit") if primary else ui_color("leaf"))
	if primary:
		pixel(r.position+Vector2(2,2),r.size-Vector2(4,4),ui_color("green"))
		pixel(r.position+Vector2(2,r.size.y-3),Vector2(r.size.x-4,1),ui_color("shadow"))
	if not text.is_empty(): ui_text(text,r.get_center()+Vector2(0,3),1,Color.TRANSPARENT,1)

func arrow(at: Vector2,direction:=1,col:=CREAM):
	for j in range(7):
		pixel(at+Vector2((j-3)*direction,-6+j),Vector2(2,13-j*2),col)

func note_icon(at: Vector2):
	var col:=ui_color("cream") if music_enabled else ui_color("rusLit")
	pixel(at+Vector2(2,-7),Vector2(2,11),col)
	pixel(at+Vector2(3,-7),Vector2(6,2),col)
	pixel(at+Vector2(-3,2),Vector2(6,4),col)
	if not music_enabled: draw_line(at-Vector2(7,-7),at+Vector2(8,-8),ui_color("rusLit"),2)

func top_buttons():
	# The approved HUD owns the upper right. Utility actions go in the empty
	# empty upper-center gap during play; the five original pads remain alone.
	var in_game:=mode in ["game","pause"]
	if in_game and locked(): return
	var music_rect:=GAME_MUSIC if in_game else MENU_MUSIC
	var full_rect:=GAME_FULL if in_game else MENU_FULL
	panel(music_rect,ui_color("leaf"),Color.TRANSPARENT,.85)
	note_icon(music_rect.get_center().round())
	panel(full_rect,ui_color("leaf"),Color.TRANSPARENT,.85)
	for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		var p: Vector2=full_rect.get_center().round()+corner*6
		pixel(p-Vector2(3 if corner.x>0 else 0,0),Vector2(4,2),ui_color("cream"))
		pixel(p-Vector2(0,3 if corner.y>0 else 0),Vector2(2,4),ui_color("cream"))
	if in_game:
		panel(GAME_PAUSE,ui_color("leaf"),Color.TRANSPARENT,.85)
		var p:=GAME_PAUSE.get_center().round()
		pixel(p-Vector2(4,5),Vector2(3,11),ui_color("cream"))
		pixel(p+Vector2(2,-5),Vector2(3,11),ui_color("cream"))

func _draw():
	if campaign.is_empty() or art==null: return
	if mode=="map":
		draw_map()
	else:
		if mode!="menu": draw_landscape()
		if mode=="menu": draw_menu()
		elif mode=="pause": draw_pause()
		elif mode in ["win","lose"]: draw_results()
		else:
			if not locked():
				draw_hud()
				trail.hud(self)
				draw_pads()
			draw_effect()
			grove.overlay(self)
		if developer:
			line_label("DEV  1-5 BOSS  F2 MAP  F3 RETRY  F4 ARENA  F5 VENOM",Vector2(7,267),8,CREAM)
	top_buttons()

func cinematic_tremor() -> Vector2:
	var strength:=shake
	var time:=clock
	if effect=="bossIntro":
		time=effect_t
		strength=14*maxf(0,1-absf(effect_t-1.82)/.30) if effect_t>=1.82 else 0.0
	if effect in ["damage","enemyDeath","bossHit","bossDeath","victory","final"]:
		time=effect_t
		var peak:=24.0 if effect=="bossDeath" else 16.0 if effect in ["victory","final"] else 13.0
		strength=maxf(strength*maxf(0,1-effect_t*4),peak*pow(maxf(0,1-effect_t/.52),2))
	return Vector2(sin(time*95+1.1)*strength,cos(time*77)*strength*.55)*.5

func screen_pos(p: Vector2) -> Vector2:
	return ((p-camera)*.5+cinematic_tremor()).round()

# Centers of trunks crossing the top edge, in native atlas pixels.
# Draw independently of the terrain tiles, including the split trunk at 1925.
const CROWNS=preload("res://assets/blue_lake/cedar_crowns.png")
const CEDARS=[206,686,1158,1698,1765,1925,2051,2618,3687,4218,4651,4956,5112,5552,6769,7067,7216,7811,8081,8142,8624,9139,9843]

func draw_treetops():
	if stage>1: return
	var origin:=screen_pos(Vector2.ZERO)
	if origin.y < -62: return
	var centers:Array=CEDARS if stage==0 else [7415]
	for x in centers:
		var cx:float=origin.x+trail.shift(x*2)*.5
		if cx < -76 or cx>556: continue
		var variant:int=(x%2 if stage==0 else 2)
		var dest:=Rect2(cx-76,origin.y-(79 if stage==1 else 63),152,124)
		draw_texture_rect_region(CROWNS,dest,Rect2(152*variant,0,152,124))

func draw_landscape():
	stage_stamp("sky",Vector2.ZERO)
	var tremor:=cinematic_tremor()
	for i in range(3):
		var n:="layer%d"%i
		var r:=region(data.art[n])
		var x:=fposmod(roundf(camera.x*.5*[.10,.24,.42][i]),r.size.x)
		var y:=roundf(camera.y*.5*[.055,.13,.25][i])
		# These two forests include background trunks extending past the atlas.
		if stage<2: y=maxf(0,y)
		stage_stamp(n,Vector2(-x,-y)+tremor*.3)
		stage_stamp(n,Vector2(r.size.x-x,-y)+tremor*.3)
	if stage==4 and arena_active and not arena_won:
		for side in [-1,1]:
			var x: float=screen_pos(Vector2(arena_start+480,0)).x+side*63
			for y in range(223):
				var xx: float=x+side*(y*.23+maxf(0,y-132)*(-.39))
				var w:=6+maxf(0,82-y)*.05
				pixel(Vector2(xx-w,y),Vector2(2*w,1),Color("#496273"))
				pixel(Vector2(xx-w+1,y),Vector2(3,1),Color("#819097"))
	if stage==0 and not grove.active and not arena_active:
		var distance:=arena_start-player.x
		if distance<1500 and distance>420:
			var u:=clampf((1500-distance)/1080,0,1)
			center_stamp(art,data.art,"enemy_eagle_%d"%(int(clock*9)%6),Vector2(550-620*u,97-24*sin(PI*u)),Vector2.ONE,false,Color(.18,.14,.24,.55))
	if grove.active:
		grove.draw(self)
	else:
		trail.draw_shore(self)
		trail.draw(self)
		draw_treetops()
		for r in pools:
			if r.end.x<camera.x-30 or r.position.x>camera.x+1000: continue
			for k in range(0,int(r.size.x/2),40):
				var q:=screen_pos(Vector2(r.position.x+k*2+12,r.position.y+4))
				pixel(q+Vector2(roundf(sin(clock*1.4+k)*3),0),Vector2(10,1),Color("#81a6a0"))
		if not arena_active:
			draw_canopy()
			draw_crossings()
			grove.marker(self)
		# The arena limits remain collision boundaries; no generic wooden posts.
		# Signal the locked exit with the biome's own glow and boss emblem.
		if arena_active and not arena_won:
			var p:=screen_pos(Vector2(arena_end-36,402))
			var accent:=ui_color("rusLit")
			for j in range(8):
				var y:=p.y-9-j*8
				var alpha:=.25+.23*sin(clock*4+j)
				pixel(Vector2(p.x-1,y),Vector2(2,5),Color(accent,alpha))
			ui_icon("danger",p-Vector2(0,50),1,accent)
		if arena_won:
			draw_exit_marker(screen_pos(Vector2(arena_end-40,402)))
		for b in flies:
			if not b.alive or b.pos.x<camera.x-50 or b.pos.x>camera.x+1010: continue
			var p:=screen_pos(b.pos)
			if stage==2:
				draw_circle(p+Vector2(0,1),8,Color(1,.84,.28,.13))
				draw_circle(p+Vector2(0,1),4,Color(1,.84,.28,.20))
			center_stamp(art,data.art,"bug%d"%(int(clock*14+b.p)%2),p)
		if not arena_active:
			for e in enemies:
				if e.dead or e.pos.x<camera.x-160 or e.pos.x>camera.x+1120: continue
				var p:=screen_pos(e.pos)
				if e.kind=="pike" and swimming and absf(player.x-e.pos.x)<235:
					line_label("!",p-Vector2(0,19),13,GOLD,1,true)
				elif e.phase==1:
					aim_marker(screen_pos(e.target if e.kind in ["hawk","eagle","owl","crow","wasp"] else e.pos+Vector2(e.dir*65,0)),7)
					line_label("!",p-Vector2(0,19),13,GOLD,1,true)
				center_stamp(art,data.art,"enemy_%s_%d"%[e.kind,int(clock*12)%6],p,Vector2.ONE,e.dir<0)
		else: draw_boss()
	if stage==0 and not grove.active:
		if ripple>0:
			for side in [-1,1]:
				var w:=1-ripple/.52
				var at:=screen_pos(splash_at)+Vector2(side*(7+26*w),1)
				pixel(at-Vector2(6,0),Vector2(12,1),Color(CREAM,ripple/.52))
				pixel(at-Vector2(3,-2),Vector2(6,1),Color(BLUE,ripple/.52))
		if air_ring>0: fx_ring(screen_pos(jump_at),5+(.2-air_ring)*82,LIME,air_ring*4)
		if grounded and not swimming:
			pixel(screen_pos(player)+Vector2(-9,8+trail.bend()),Vector2(18,2),Color(INK,.48))
	for p in particles:
		pixel(screen_pos(p.pos),Vector2(2 if p.t>.25 else 1,1),p.col)
	if tongue>0:
		var a:=screen_pos(player+Vector2(face*18,-2))
		var b:=screen_pos(tongue_tip)
		if reel>0:
			b=a.lerp(screen_pos(caught_at),pow(reel/.12,1.6))
			center_stamp(art,data.art,"bug0",b)
		draw_line(a,b,Color("#983c6c"),3)
		draw_line(a-Vector2(0,1),b-Vector2(0,1),PINK,1)
	if invuln<=0 or poisonous() or int(clock*15)%2==0 or mode!="game":
		var pose_index:=3 if swimming else 2 if land>0 else 0 if grounded else 1
		var name:="frog%d"%(pose_index+(4 if poisonous() else 0))
		var p:=screen_pos(player)
		if grounded and absf(velocity.x)>30 and not swimming and not grove.active:
			p.y-=roundf(4*absf(sin(clock*12)))
		if stage==0 and not grove.active and grounded:
			p.y+=trail.bend()
			if absf(velocity.x)<1 and tongue<=0 and not locked():
				p.y-=roundf(.5+.49*sin(clock*3))
		p.y+=grove.offset()
		if grove.travel=="enter": p.x+=roundf((grove.entrance()-player.x)*.5*minf(1,grove.travel_time/(.35*grove.pace())))
		if effect in ["victory","final","checkpoint"]:
			var hop:=absf(sin(effect_t*PI*2))*12
			center_stamp(art,data.art,"frog1" if hop>3 else "frog0",p-Vector2(0,hop),Vector2.ONE,face<0)
		else: center_stamp(art,data.art,name,p,stretch,face<0,Color("70dfff") if venom==10 else Color.WHITE)
		if stage==0 and pose_index==0 and not poisonous() and not locked() and absf(velocity.x)<1 and fmod(clock,3.7)>3.59:
			pixel(p+Vector2(2 if face>0 else -5,-6),Vector2(3,3),Color("a9bb51"))
			pixel(p+Vector2(2 if face>0 else -5,-5),Vector2(3,1),INK)
		draw_local_venom(p,pose_index)
	if stage==4:
		for n in range(105):
			var x:=fposmod(n*137-clock*83-camera.x*.16,500.)-10
			var y:=fposmod(n*73+clock*(135+n%2*60),290.)-10
			draw_line(Vector2(x,y).round(),Vector2(x-2,y+6).round(),Color("#a9c6cd"),1)
	elif stage==3 or stage==0 or stage==1:
		for i in range(22):
			var x:=fposmod(i*137+clock*(9 if stage==3 else 4)-camera.x*.12,500.)
			var y:=fposmod(i*69+sin(clock+i)*5,200.)
			pixel(Vector2(x,y),Vector2(2,1) if stage==3 else Vector2.ONE,Color("#e9bfc7") if stage==3 else CREAM)

# Original HTML's local charge indicator (visual only; uses existing state).
func draw_local_venom(p: Vector2, pose_index: int):
	if poisonous():
		if not grounded and absf(velocity.x)>80 and not locked():
			for j in range(3):
				var t:=fposmod(clock*4+j/3.,1.)
				var tail:=p-Vector2(signf(velocity.x)*(8+14*t),velocity.y*.02*t+3*sin(j*2+t*3))
				pixel(tail.round(),Vector2.ONE*(2 if t<.45 else 1),Color(UI_POISON_BLUE if venom==10 else UI_POISON_PINK,1-t))
		if transform_time>0:
			var radius:=7+roundi((1-transform_time/.65)*15)
			for j in range(7):
				var angle:=j*TAU/7+clock*1.8
				pixel(p+Vector2(roundf(cos(angle)*radius),-3+roundf(sin(angle)*radius)),Vector2(2,2),UI_POISON_BLUE if j%2 else UI_POISON_PINK)
	elif venom>0:
		var im:=region(data.art["frog%d"%(pose_index+4)])
		var top:=p.y-im.size.y*.5-5
		for j in range(5):
			var at:=Vector2(p.x-12+j*5,top)
			pixel(at,Vector2(4,4),ui_color("ink"))
			if j<venom: pixel(at+Vector2(1,1),Vector2(2,2),UI_POISON_PINK)

func aim_marker(p: Vector2,r: float):
	for side in [-1,1]:
		pixel(p+Vector2(side*r,-4),Vector2(2,9),GOLD)
		pixel(p+Vector2(side*r-(5 if side>0 else 0),-4),Vector2(6,1),GOLD)
	pixel(p-Vector2(2,0),Vector2(5,1),CREAM)

func draw_boss():
	if boss.is_empty(): return
	var p:=screen_pos(boss.pos)
	if effect=="checkpoint": return
	if effect=="bossIntro":
		var u:=clampf((effect_t-.55)/1.27,0,1)
		var remain:=1-u*u*(3-2*u)
		var offsets: Array[Vector2]=[Vector2(190,-215),Vector2(245,0),Vector2(245,0),Vector2(120,-250),Vector2(0,-245)]
		p+=offsets[stage]*remain
		if stage==3: p.y-=sin(u*PI)*55
	var state: String=boss.phase
	if state=="aim" or state=="dive":
		aim_marker(screen_pos(Vector2(boss.target.x,boss.target.y if stage==4 else boss.shadow-3)),15+10*clampf(boss.t/maxf(.2,boss.aim),0,1))
	if stage==4:
		if arena_won: return
		# Extend the heron's S-neck beyond the viewport, keeping the beak anchored to its real hitbox.
		for j in range(int(p.y)+10):
			var z:=float(j)
			var mid:=-54-roundf(29*sin(.019*z)+.115*z)
			var r:=12+roundf(6*exp(-z/17)+2*pow(sin(z*.017),2))
			var xx: float=p.x+mid*boss.dir
			pixel(Vector2(xx-r,p.y-86-z),Vector2(2*r+1,1),INK)
			pixel(Vector2(xx-r+2,p.y-86-z),Vector2(2*r-3,1),Color("#97a6ac"))
			pixel(Vector2(xx-r+3,p.y-86-z),Vector2(2*r-9,1),Color("#e5e2cf") if boss.flash<=0 else PINK)
	var pose_name: String=state if state in ["patrol","aim","dive","recoil","dead"] else "patrol"
	var anim_time:=effect_t if effect=="bossIntro" or effect=="bossDeath" else clock
	var frame_index:=int(anim_time*12)%6 if pose_name=="patrol" else int(anim_time*8)%2
	var name:="boss_%s_%d"%[pose_name,frame_index]
	var r:=region(data.art[name])
	var tint:=Color.WHITE if boss.flash<=0 else Color(1.15,.73,1.0)
	atlas_stamp(art,data.art,name,p-Vector2(r.size.x*.5,170),Vector2.ONE,boss.dir<0,tint)

func draw_hud():
	# Same coordinates, original pixel symbols, biome palette and bars as the
	# final approved HTML. Counters and charges use live Godot gameplay state.
	panel(Rect2(7,7,102,27))
	ui_icon("heart",Vector2(16,15),1,ui_color("rusLit"))
	ui_bar(Rect2(25,11,78,8),hp/3.0,[Color("#db6e59"),Color("#e1b760"),Color("#b3cb68"),Color("#72b568")])
	stage_stamp("bug0",Vector2(12,22))
	ui_text("%02d/%d"%[score,data.world.fly_positions.size()+trail.insects],Vector2(29,31))
	panel(Rect2(116,7,89,20),UI_POISON_BLUE if poisonous() else ui_color("leaf"))
	ui_icon("venom",Vector2(126,16),1,UI_POISON_BLUE if poisonous() else ui_color("cream"))
	for i in range(5):
		var p:=Vector2(137+i*13,12)
		for row in range(2):
			var filled:=venom>=row*5+i+1
			var color:=UI_POISON_PINK if row==0 else UI_POISON_BLUE
			pixel(p+Vector2(0,row*5),Vector2(10,4),color if filled else ui_color("deep"))
	if arena_active:
		var max_hp:=int(data.bossPlan.hp)
		var heron:=stage==4
		var p:=Vector2(7,38) if heron else Vector2(159,32)
		var w:=120 if heron else 162
		panel(Rect2(p,Vector2(w,20)),ui_color("rusLit"))
		ui_icon(str(data.bossPlan.kind),p+Vector2(12,10))
		var seg:=floori((w-25)/float(max_hp))
		for i in range(max_hp):
			var at:=p+Vector2(23+i*seg,6)
			pixel(at,Vector2(seg-2,8),ui_color("rusLit") if i<max_hp-boss.hits else ui_color("deep"))
			if i<max_hp-boss.hits: pixel(at,Vector2(seg-2,1),ui_color("honey"))
	else:
		panel(Rect2(374,7,99,20))
		for i in range(5):
			var at:=Vector2(385+i*15,16)
			ui_disk(at,5,ui_color("leaf") if i<stage else ui_color("honey") if i==stage else ui_color("deep"))
			if i<stage: ui_icon("check",at,1,ui_color("ink"),false)
		ui_bar(Rect2(380,23,86,3),clampf((grove.saved.player.x if grove.active else player.x)/arena_end,0,1),[ui_color("leaf")])

func heart(at: Vector2,color: Color,scale: float):
	var shape:=PackedVector2Array([Vector2(-6,-3),Vector2(-3,-6),Vector2(0,-3),Vector2(3,-6),Vector2(6,-3),Vector2(6,0),Vector2(0,6),Vector2(-6,0)])
	for i in range(shape.size()): shape[i]=at+shape[i]*scale
	draw_colored_polygon(shape,color)

func draw_pads():
	# Always visible in gameplay (Web/mobile touchscreen detection is unreliable).
	# The actual hitboxes use PADS too, so the artwork and multi-touch agree.
	for pad in PADS:
		var x: float=pad[0]
		var action: String=pad[1]
		var active:=touch_action(action)
		panel(Rect2(x-23,212,46,40),ui_color("lit") if active else ui_color("leaf"),Color.TRANSPARENT,1.0 if active else .72)
		var col:=ui_color("lit") if active else ui_color("cream")
		var y:=228
		match action:
			"left": arrow(Vector2(x,y),-1,col)
			"right": arrow(Vector2(x,y),1,col)
			"jump":
				for i in range(6): pixel(Vector2(x-i,y-6+i),Vector2(2*i+1,1),col)
				pixel(Vector2(x-2,y),Vector2(5,6),col)
			"down":
				pixel(Vector2(x-2,y-6),Vector2(5,6),col)
				for i in range(6): pixel(Vector2(x-5+i,y+i),Vector2(11-i*2,1),col)
			"lick":
				pixel(Vector2(x-10,y+3),Vector2(5,3),col)
				pixel(Vector2(x-5,y),Vector2(7,3),ui_color("rose"))
				pixel(Vector2(x+2,y-4),Vector2(8,4),ui_color("rose"))
				pixel(Vector2(x+9,y-7),Vector2(3,3),ui_color("honey"))

const MENU_ART = preload("res://assets/blue_lake/menu_lake.webp")
const MENU_ITEMS = ["PLAY", "SELECT STAGE", "BOSS TEST"]
var menu_choice := 0

func menu_rect(i: int) -> Rect2:
	return Rect2(180,124+25*i,120,21)

func choose_menu(i: int):
	if i==2 and developer: load_stage(0,true)
	else: open_map(newest_stage() if i==0 else 0)
	menu_choice=0

func draw_menu():
	draw_texture_rect(MENU_ART,Rect2(0,0,480,270),false)
	# Daytime flies: dark bodies, pale beating wings, no glow.
	for i in range(16):
		var t:=menu_clock*(1.2+.13*(i%5))+i*7.1
		var p:=Vector2(14+(i*47)%111,71+(i*37)%106)
		if i%2: p.x=480-p.x
		p+=Vector2(9*sin(t)+3*sin(t*2.3),6*cos(t*.83))
		var wing_y:=-2 if int(menu_clock*18+i)%2==0 else -1
		var wing:=Color("#c2cdd0")
		pixel(p+Vector2(-2,wing_y),Vector2(2,1),wing)
		pixel(p+Vector2(1,wing_y),Vector2(2,1),wing)
		pixel(p+Vector2(-1,-1),Vector2(2,3),Color("#242c33"))
		pixel(p+Vector2(0,-1),Vector2.ONE,Color("#60666b"))
	for i in range(14):
		var t:=menu_clock*1.7+i*2.4
		var p:=Vector2(253+i*31%100+sin(t)*3,182+i*17%62)
		pixel(p,Vector2(2+i%5,1),Color(.77,.98,1,.48*pow(maxf(0,sin(t)),4)))
	for i in range(3 if developer else 2):
		var r:=menu_rect(i)
		var active:=i==menu_choice
		var edge:=Color("#91e7fc") if active else Color("#779ab0")
		var fill:=Color("#285075") if active else Color("#23324c")
		var p:=r.position
		pixel(p+Vector2(2,0),Vector2(116,22),Color("#172037"))
		pixel(p+Vector2(0,2),Vector2(120,18),Color("#172037"))
		pixel(p+Vector2(2,1),Vector2(116,18),edge)
		pixel(p+Vector2(1,2),Vector2(118,16),edge)
		pixel(p+Vector2(2,2),Vector2(116,16),fill)
		if active:
			pixel(p+Vector2(3,17),Vector2(114,1),Color("#dc6ba6"))
			for j in range(4):
				pixel(p+Vector2(9+j,6+j),Vector2(1,7-2*j),Color("#ff94bd"))
		ui_text(MENU_ITEMS[i],r.get_center()+Vector2(0,3),1,Color("#fff5d5"),1)
	if not developer:
		for offset in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(0,2)]:
			ui_text("A/D · SPACE · X",Vector2(240,184)+offset,1,Color("#18283f"),1)
		ui_text("A/D · SPACE · X",Vector2(240,184),1,Color("#fff5d5"),1)


func draw_map():
	atlas_stamp(map_atlas,map_regions,"map",Vector2.ZERO)
	for i in range(5):
		var p:=map_nodes[i]-Vector2(0,7)
		var selected:=i==map_target
		var r:=13.0 if selected else 11.0
		draw_circle(p+Vector2(0,2),r+2,INK)
		draw_circle(p,r+1,GOLD if selected else Color("#99a17e"))
		draw_circle(p,r-1,INK)
		draw_circle(p,r-3,GREEN)
		center_stamp(map_atlas,map_regions,"icon%d"%i,p)
		if not developer and i>newest_stage():
			ui_icon("cross",p,1,ui_color("muted"))
		if i in completed:
			draw_line(p+Vector2(4,7),p+Vector2(7,10),LIME,2)
			draw_line(p+Vector2(7,10),p+Vector2(13,3),LIME,2)
		for j in range(7 if selected else 5):
			var phase:=fposmod(menu_clock*(.34 if i==1 or i==4 else .2)+j*.173+i*.25,1)
			var x:=p.x+sin(j*17.8)*16+sin(menu_clock*1.5+j)*3
			var y:=p.y-r-4-phase*14
			var color: Color=ACCENTS[i]
			color.a=sin(phase*PI)*.8
			if i!=4: pixel(Vector2(x,y),Vector2(1,3) if i==1 else Vector2(2,1),color)
		if selected:
			for j in range(4):
				var angle:=PI/4+j*PI/2
				pixel(p+Vector2.from_angle(angle)*(r+4)-Vector2.ONE,Vector2(2,2),GOLD)
	var cloud:=map_nodes[4]-Vector2(0,38)
	for offset in [Vector2(8,-6),Vector2(-6,0)]:
		var center: Vector2=cloud+offset
		draw_circle(center-Vector2(7,1),5,Color("#78929b"))
		draw_circle(center,7,Color("#8da3a8"))
		draw_circle(center+Vector2(8,1),5,Color("#78929b"))
		pixel(center-Vector2(10,-3),Vector2(21,2),Color("#4f6c7a"))
	for i in range(16):
		var phase:=fposmod(menu_clock*.85+i*.137,1)
		pixel(cloud+Vector2(sin(i*12.2)*20-phase*3,8+phase*22),Vector2(1,3),Color("#bed9df"))
	for i in range(4):
		pixel(Vector2(85+i*15+sin(menu_clock*.7+i)*4,48+i%2*8),Vector2(13,1),Color(.76,.82,.70,.42))
	var hop: float=absf(sin(menu_clock*(12 if not map_leg.is_empty() else 2.8)))*(5 if not map_leg.is_empty() else 1.2)
	var at:=map_pos+Vector2(0,5-hop)
	if map_leg.is_empty(): at+=Vector2(map_dir*12,7)
	center_stamp(art,data.art,"frog1" if hop>2 else "frog0",at,Vector2.ONE,map_dir<0)
	panel(Rect2(7,7,146,23),Color("#80966c"),INK)
	center_stamp(map_atlas,map_regions,"title",Vector2(80,18),Vector2(.30,.30))
	button(Rect2(7,240,47,23),"")
	arrow(Vector2(30,251),-1)
	button(Rect2(162,240,53,23),"")
	arrow(Vector2(188,251),-1,GOLD if map_target>0 else Color("#788b83"))
	button(Rect2(265,240,53,23),"")
	arrow(Vector2(291,251),1,GOLD if map_target<(4 if developer else newest_stage()) else Color("#788b83"))
	line_label("%02d/05"%(map_target+1),Vector2(240,257),10,CREAM,1)
	button(Rect2(398,240,75,23),"PLAY",true)
	if map_depart>0: draw_gate(1-clampf(map_depart/.48,0,1))

func draw_pause():
	draw_rect(Rect2(Vector2.ZERO,SIZE),Color(0,0,0,.47))
	panel(Rect2(113,52,254,166))
	line_label("PAUSED",Vector2(240,87),25,GOLD,1,true)
	ui_text(NAMES[stage],Vector2(240,101),1,Color.TRANSPARENT,1)
	ui_text("A/D · SPACE · X",Vector2(240,124),1,Color.TRANSPARENT,1)
	button(Rect2(160,155,160,20),"RESUME",true)
	button(Rect2(160,182,160,20),"WORLD MAP")

func stamp_time(centis: int) -> String:
	return "%02d:%02d.%02d"%[centis/6000,(centis/100)%60,centis%100]

func result_row(y: float,values: Array,col:=CREAM):
	for i in range(4):
		ui_text(values[i],Vector2([144,201,253,320][i],y),1,col,1)

func draw_results():
	draw_rect(Rect2(Vector2.ZERO,SIZE),Color(0,0,0,.46))
	panel(Rect2(109,23,262,196))
	line_label("THE END" if mode=="win" and stage==4 else "STAGE CLEAR" if mode=="win" else "GAME OVER",Vector2(240,51),22,GOLD if mode=="win" else RED,1,true)
	ui_text(NAMES[stage],Vector2(240,65),1,Color.TRANSPARENT,1)
	result_row(80,["RANK","FLIES","KILLS","TIME"],LIME)
	result_row(94,[rank_position if rank_position>0 else "-",score+arena_score,kills+int(arena_won),stamp_time(int(elapsed*100))],GOLD)
	pixel(Vector2(123,99),Vector2(234,1),Color("#475057"))
	ui_text("LOCAL TOP 3",Vector2(240,111),1,ui_color("leaf"),1)
	for i in range(3):
		if i<ranking.size():
			var v:Dictionary=ranking[i]
			result_row(123+11*i,[i+1,v.flies,v.kills,stamp_time(v.time)],LIME if rank_position==i+1 else CREAM)
		else: result_row(123+11*i,[i+1,"-","-","--:--.--"])
	button(Rect2(160,155,160,20),"WORLD MAP" if mode=="win" and stage==4 else "NEXT STAGE" if mode=="win" else "RETRY",true)
	button(Rect2(160,182,160,20),"MENU")

func draw_gate(p: float):
	if p>=1: return
	for i in range(4):
		var side:=i%2
		var u:=clampf((p-(.12 if i<2 else 0)-side*.035)/(.84 if i<2 else .81),0,1)
		var shift:=roundf(400*u*u*(3-2*u))
		var name:="gate%d"%i
		var r:=region(data.gate[name])
		atlas_stamp(gate_atlas,data.gate,name,Vector2(480-r.size.x+shift if side else -shift,-20+sin(u*PI)*(13 if side else -13)),Vector2.ONE,side==1)

func stage_crest(at:Vector2, i:int, radius:float, lit:bool, checked:bool):
	var edge:=ui_color("honey") if lit else ui_color("shadow")
	draw_circle(at+Vector2(0,2),radius+2,ui_color("ink"))
	draw_circle(at,radius,edge)
	draw_circle(at,radius-2,ui_color("ink"))
	center_stamp(map_atlas,map_regions,"icon%d"%i,at,Vector2.ONE*radius/13.0,false,Color.WHITE if lit else Color(.65,.65,.65))
	if checked:
		ui_disk(at+Vector2(radius*.65,radius*.65),5,ui_color("leaf"))
		ui_icon("check",at+Vector2(radius*.65,radius*.65),1,ui_color("ink"),false)

func draw_journey(at:Vector2, active:int, cleared:bool, scale:=1.0):
	var spacing:=54.*scale
	var r:=12.*scale
	for i in range(4):
		var a:=at+Vector2((i-2)*spacing,0)
		pixel(a+Vector2(r,-1),Vector2(spacing-2*r,2),ui_color("leaf") if i<active else ui_color("shadow"))
	for i in range(5):
		var p:=at+Vector2((i-2)*spacing,0)
		stage_crest(p,i,r,i<=active,i<active or (cleared and i==active))
		if i==active: ui_icon("arrow",p+Vector2(0,22*scale),1,ui_color("honey"),false)

func draw_exit_marker(p:Vector2):
	var accent:=ui_color("honey")
	var lift:=sin(clock*5)*3
	var at:=p-Vector2(0,23)
	for j in range(18):
		var a:=TAU*j/18+clock*.9
		var q:=at+Vector2(cos(a)*(17+sin(clock*2)*2),sin(a)*22)
		pixel(q,Vector2(2,2),Color(accent,.55+.35*sin(clock*4+j)))
	center_stamp(art,data.art,"portal",at)
	var x:=clampf(p.x-48,6,378)
	panel(Rect2(x,p.y-78,96,20),accent,Color.TRANSPARENT,.92)
	ui_text("EXIT OPEN",Vector2(x+48,p.y-65),1,accent,1)
	ui_icon("arrow",p-Vector2(0,42+lift),2,accent)
	
func impact_burst(center:Vector2,t:float,count:int,power:float,life:float,colors:Array):
	for j in range(count):
		var angle:=fposmod(j*2.399963,TAU)
		var age:=t-fposmod(j*13.0,17.0)*.007
		if age<0 or age>life: continue
		var speed:=power*(.35+fposmod(j*71.0,97.0)/150.)
		var v:=Vector2.from_angle(angle)
		var p:=center+v*speed*age+Vector2(0,32*age*age)
		var alpha:=1-age/life
		pixel(p,Vector2(2+j%3,1+j%2),Color(colors[j%colors.size()],alpha))
		if j%5==0: pixel(p-v*7*alpha,Vector2(2,1),Color(colors[j%colors.size()],alpha*.65))

func cinematic_frame(t:float,life:float,accent:Color):
	var a:=clampf(1-t/life,0,1)
	for j in range(5):
		var inset:=j*6
		var c:=Color(accent,.23*a*(1-j/5.0))
		pixel(Vector2(inset,inset),Vector2(480-inset*2,3),c)
		pixel(Vector2(inset,267-inset),Vector2(480-inset*2,3),c)
		pixel(Vector2(inset,inset),Vector2(3,270-inset*2),c)
		pixel(Vector2(477-inset,inset),Vector2(3,270-inset*2),c)

func cinematic_banner(headline:String,sub:String,at:Vector2,accent:Color,alpha:float):
	draw_rect(Rect2(0,at.y-26,480,52),Color(ui_color("ink"),.86*alpha))
	pixel(Vector2(0,at.y-26),Vector2(480,1),Color(accent,alpha))
	pixel(Vector2(0,at.y+25),Vector2(480,1),Color(accent,alpha))
	line_label(headline,at+Vector2(0,0),26,Color(accent,alpha),1,true)
	ui_text(sub,at+Vector2(0,15),1,Color(ui_color("cream"),alpha),1)

func fx_ring(center: Vector2,r: float,col: Color,alpha: float):
	var tint:=Color(col,alpha)
	for j in range(36):
		var a:=TAU*j/36
		pixel(center+Vector2.from_angle(a)*r,Vector2(2,2),tint)

func confetti(count: int,t: float):
	for i in range(count):
		var x:=fposmod(i*137+sin(t*1.8+i)*18,500)-10
		var y:=fposmod(i*69+t*(30+i%9*5),275)
		pixel(Vector2(x,y),Vector2(2,3),[GOLD,LIME,PINK,CREAM][i%4])

func draw_effect():
	if effect=="": return
	var t:=effect_t
	var d:float=FX_LENGTH[effect]
	var fade:=clampf(1-t/d,0,1)
	match effect:
		"stage":
			draw_gate(t/1.54)
			var q:=clampf((t-1.02)/.35,0,1)*clampf((d-t)/.4,0,1)
			if q>0:
				draw_rect(Rect2(0,0,480,56),Color(ui_color("ink"),.80*q))
				ui_icon("leaf",Vector2(22,27),2,Color(ui_color("leaf"),q))
				ui_text("%02d"%(stage+1),Vector2(40,24),2,Color(ui_color("honey"),q))
				line_label(NAMES[stage],Vector2(42,46),19,Color(ui_color("cream"),q),0,true)
				draw_journey(Vector2(381,25),stage,false,.52)
		"checkpoint":
			var q:=clampf(t/.25,0,1)*clampf((1.65-t)/.25,0,1)
			fx_ring(effect_pos,12+t*45,GOLD,maxf(0,1-t/1.4))
			impact_burst(effect_pos,t,60,106,1.45,[GOLD,LIME,CREAM])
			cinematic_banner("FIM DA TRILHA","ARENA  /  "+BOSS_NAMES[stage],Vector2(240,100),GOLD,q)
			if t>1.35: draw_gate(1-clampf((t-1.35)/.5,0,1))
		"bossIntro":
			var h:=roundi(17*minf(1,minf(t*5,(d-t)*4)))
			pixel(Vector2.ZERO,Vector2(480,h),ui_color("ink"))
			pixel(Vector2(0,270-h),Vector2(480,h),ui_color("ink"))
			cinematic_frame(t,3.1,ui_color("rusLit"))
			var q:=clampf((t-1.5)/.85,0,1)
			var boss_marker:=screen_pos(boss.pos)
			aim_marker(Vector2(clampf(boss_marker.x,50,430),clampf(boss_marker.y-40,72,176)),18)
			stage_crest(Vector2(144,37),stage,13,true,false)
			var count:=int(data.bossPlan.hp)
			for i in range(count):
				var w:=floori(160./count)
				ui_bar(Rect2(162+i*w,32,w-2,9),clampf(q*count-i,0,1),[ui_color("rusLit")])
			ui_text(BOSS_NAMES[stage],Vector2(240,54),1,ui_color("cream"),1)
			if t>=1.82:
				impact_burst(boss_marker,t-1.82,54,110,1.1,[ACCENTS[stage],GOLD,CREAM])
			draw_gate(clampf(t/.55,0,1))
		"bossDeath":
			cinematic_frame(t,1.7,UI_POISON_PINK)
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(.94,.84,.95,.28*maxf(0,1-t/.13)))
			fx_ring(effect_pos,16+t*110,UI_POISON_BLUE,maxf(0,1-t/1.4))
			fx_ring(effect_pos,8+t*145,UI_POISON_PINK,maxf(0,1-t/1.3))
			impact_burst(effect_pos,t,104,180,1.65,[UI_POISON_BLUE,UI_POISON_PINK,ui_color("cream"),ui_color("leaf")])
			if t>.58:
				var q:=clampf((t-.58)/.28,0,1)
				stage_crest(Vector2(240,82),stage,25*maxf(.45,q),true,true)
				cinematic_banner("BOSS DEFEATED",BOSS_NAMES[stage],Vector2(240,144),ui_color("honey"),q)
				if t>1.22:
					ui_text("EXIT OPEN",Vector2(406,197),1,ui_color("honey"),1)
					ui_icon("arrow",Vector2(436,178+sin(t*6)*4),3,ui_color("honey"))
		"damage":
			cinematic_frame(t,.48,RED)
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(.8,.13,.13,.16*maxf(0,1-t/.1)))
			fx_ring(effect_pos,12+t*55,RED,fade)
			impact_burst(effect_pos,t,24,95,.42,[RED,GOLD,CREAM])
		"venom","enemyDeath","bossHit":
			fx_ring(effect_pos,6+t*68,UI_POISON_BLUE,fade)
			fx_ring(effect_pos,8+t*110,UI_POISON_PINK,fade)
			impact_burst(effect_pos,t,65 if effect=="bossHit" else 38,175 if effect=="bossHit" else 105,.76,[UI_POISON_BLUE,UI_POISON_PINK,CREAM])
			if effect=="bossHit":
				draw_rect(Rect2(Vector2.ZERO,SIZE),Color(1,1,1,.18*maxf(0,1-t/.10)))
				ui_icon("bolt",effect_pos-Vector2(0,28+t*15),2,Color(UI_POISON_BLUE,fade))
		"defeat":
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(0,0,0,.44))
			draw_circle(Vector2(240,115),34,INK)
			heart(Vector2(240,115),RED,4.0)
			draw_line(Vector2(240,94),Vector2(235,113),INK,3)
			draw_line(Vector2(235,113),Vector2(245,124),INK,3)
			line_label("GAME OVER",Vector2(240,179),28,CREAM,1,true)
		"victory":
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(ui_color("ink"),.32))
			cinematic_frame(t,1.3,ui_color("honey"))
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(1,.9,.65,.22*maxf(0,1-t/.15)))
			confetti(74,t)
			impact_burst(Vector2(240,92),t,76,125,1.45,[ui_color("honey"),ui_color("lit"),ui_color("leaf"),CREAM])
			var q:=clampf((t-.12)/.24,0,1)
			stage_crest(Vector2(240,83),stage,28*maxf(.45,q),true,true)
			cinematic_banner("STAGE CLEAR","%02d  /  %s"%[stage+1,NAMES[stage]],Vector2(240,143),ui_color("honey"),q)
			if t>.64: draw_journey(Vector2(240,211),stage,true,.90)
		"final":
			draw_rect(Rect2(Vector2.ZERO,SIZE),Color(INK,.55))
			confetti(150,t)
			for j in range(9):
				var tt:=fposmod(t-j*.48,1.5)
				fx_ring(Vector2(60+fposmod(j*113,360),30+fposmod(j*73,110)),tt*85,[GOLD,LIME,BLUE,PINK][j%4],1-tt/1.5)
			if t>=2.1:
				var center:=Vector2(240,100)
				draw_circle(center,47,INK)
				draw_circle(center,44,GOLD)
				draw_circle(center,41,DEEP)
				center_stamp(art,data.art,"frog0",center,Vector2(3,3))
				for i in range(5):
					if t>=3+i*.34:
						var p:=Vector2(132+i*54,180)
						draw_circle(p,18,GOLD)
						draw_circle(p,16,INK)
						center_stamp(map_atlas,map_regions,"icon%d"%i,p,Vector2(1.3,1.3))
				if t>=5.65:
					line_label("THE END",Vector2(240,232),26,GOLD,1,true)

func test_canopy():
	for k in range(5):
		load_stage(k)
		effect=""
		qa_traversal=true
		enemies.clear()
		var before:=flies.size()
		for i in range(canopy.size()):
			var l:=canopy[i]
			if l.first:
				var floor_y:=500.0
				for r in terrain:
					if r.position.x<=l.x and r.end.x>=l.x: floor_y=minf(floor_y,r.position.y)
				player=Vector2(l.x,floor_y-17)
				grounded=true
				velocity=Vector2.ZERO
				perch=-1
			var dx: float=l.x-player.x
			for t in range(205):
				qa_axis=1 if player.x<l.x-2 else 0
				jump_request=t==0 or (t==43 and (dx>210 or l.first))
				process_game(1.0/120)
				if grounded: break
			assert(perch==i)
			if l.last: assert(l.paid)
		assert(flies.size()==before+9)
		if k in [1,4]:
			var pad:=canopy[1]
			pad.age=0.0
			for tick in range(120): step_canopy(1.0/120)
			assert(pad.gone)
			for tick in range(180): step_canopy(1.0/120)
			assert(not pad.gone and pad.y==pad.base)
	qa_traversal=false
	qa_axis=0
	print("PASS canopy: 15 routes, 60 landings, rewards and platform recovery")

func test_crossings():
	qa_traversal=true
	qa_axis=1
	for k in range(5):
		for section in range(3):
			load_stage(k)
			effect=""
			var seam:int=6380*(section+1)+section*trail.extra
			player=Vector2(seam-275,385)
			grounded=true
			for tick in range(185):
				jump_request=tick==0 or (section==1 and k>=2 and tick==96)
				process_game(1.0/120)
				if player.x>=seam+(215 if section==1 and k>=2 else 0): break
			assert(hp==3 and player.x>=seam+(215 if section==1 and k>=2 else 0))
			# Auto-hop cannot clear the bed. A premature double hits the canopy.
			load_stage(k)
			effect=""
			player=Vector2(seam-275,385)
			grounded=true
			for tick in range(100):
				jump_request=section>0 and tick in [0,36]
				process_game(1.0/120)
				if hp<3: break
			assert(hp==2)
	for i in range(3):
		load_stage(3)
		effect=""
		player=blooms[i]-Vector2(0,28)
		velocity.y=310
		grounded=false
		var target: float=canopy[[0,3,7][i]].x
		for t in range(220):
			qa_axis=1 if player.x<target-2 else 0
			jump_request=t==86
			process_game(1.0/120)
			if grounded: break
		assert(perch==[0,3,7][i] and hp==3)
	qa_traversal=false
	qa_axis=0
	print("PASS crossings: 15 clean jumps, 15 hazard contacts, 3 flower launches")

# Drive the same controls as a player, including auto-aim and slippery takeoffs.
func qa_grove():
	if grove.solved() and grove.foot==6:
		grove.request_entry(self)
		return
	var current:int=grove.room
	var target_pad:=6
	if not grove.solved():
		if grove.rule in [grove.LINKS,grove.MATCH]:
			# Search the 5-bit switch space independently of level generation.
			for mask in range(1,32):
				var result:int=grove.lights
				var first:=-1
				for i in range(5):
					if mask & (1<<i):
						result^=[3,7,14,28,24][i]
						if first<0: first=i+1
				if result==grove.goal:
					target_pad=first
					break
		else: target_pad=grove.path[grove.progress]
	var step_index:=clampi(target_pad,grove.foot-1,grove.foot+1)
	var dest:float=grove.pads[step_index].x
	if step_index==grove.foot:
		qa_axis=0
		lick_request=true
		for tick in range(30): process_game(1.0/120)
		return
	for tick in range(180):
		qa_axis=signf(dest-player.x) if absf(dest-player.x)>2 else 0.0
		jump_request=tick==0 or tick==36
		process_game(1.0/120)
		if grove.travel!="" or not grove.active or current!=grove.room or grounded: return

func test_grove_recovery():
	load_stage(2)
	effect=""
	player.x=grove.entrance()
	grounded=true
	grove.request_entry(self)
	while grove.travel!="": process_game(1.0/120)
	grove.gate=2
	grove.room=0
	grove.setup(self)
	assert(grove.rule==grove.RELAY)
	grove.progress=1
	grove.timer=.01
	grove.step(self,.02)
	while grove.travel!="": process_game(1.0/120)
	assert(grove.retries==1 and grove.timer==0 and grove.foot==0 and grove.progress==0)
	player.y=458
	grove.step(self,.01)
	while grove.travel!="": process_game(1.0/120)
	assert(grove.retries==2 and hp==3 and grove.room==0)
	grove.pads[1].kind=grove.MUD
	grove.foot=1
	velocity.x=350
	assert(grove.motion(self,0,1.0/120)>340)
	grove.reset(self)
	var pad:Dictionary=grove.pads[2]
	pad.kind=grove.CRACK
	player=Vector2(pad.x,pad.y-17)
	for i in range(180):
		velocity.y+=1900.0/120
		grove.step(self,1.0/120)
		if pad.gone: break
	assert(pad.gone and not grounded)
	player=Vector2(60,381)
	velocity=Vector2.ZERO
	for i in range(90): grove.step(self,1.0/120)
	assert(not pad.gone and pad.age<0)
	grove.active=false
	mode="lose"
	hp=0
	result_primary()
	assert(mode=="game" and hp==3 and player==checkpoint and grove.gate==2)
	print("PASS groves: mud, timer, spikes, collapse, recovery, retry")

func test_jump_input():
	for inside in [false,true]:
		load_stage(0)
		enemies.clear()
		effect=""
		grounded=true
		qa_traversal=true
		qa_axis=0
		player=Vector2(105,401)
		if inside:
			player=Vector2(grove.entrance(),385)
			# Walking through the threshold cannot change scenes.
			qa_axis=1
			for n in range(30): process_game(1.0/120)
			assert(not grove.active and grove.travel=="" and player.x<=grove.entrance()+34)
			qa_axis=0
			grove.request_entry(self)
			assert(grove.travel=="enter" and not grove.active)
			while grove.travel!="": process_game(1.0/120)
			assert(grove.active and grove.room==0)
			grove.request_entry(self)
			assert(grove.travel=="")
		var tap:=InputEventScreenTouch.new()
		tap.index=5
		tap.position=Vector2(440,228)
		tap.pressed=true
		_input(tap)
		process_game(1.0/120)
		assert(jumps==1 and velocity.y==-680)
		var mouse:=InputEventMouseButton.new()
		mouse.position=tap.position
		mouse.button_index=MOUSE_BUTTON_LEFT
		mouse.pressed=true
		_input(mouse)
		_input(tap)
		for n in range(30): process_game(1.0/120)
		assert(jumps==1 and velocity.y> -300)
		tap.pressed=false
		_input(tap)
		tap.pressed=true
		_input(tap)
		process_game(1.0/120)
		assert(jumps==2 and velocity.y==-635)
		for n in range(140):
			if not grounded and velocity.y>0:
				tap.pressed=false
				_input(tap)
				tap.pressed=true
				_input(tap)
			process_game(1.0/120)
			if grounded: break
		assert(grounded and jump_buffer==0)
		tap.pressed=false
		_input(tap)
		for n in range(20): process_game(1.0/120)
		assert(grounded and jumps==0)
		qa_traversal=false
	print("PASS touch, duplicate mouse, double jump, no queued third jump, deliberate entry")

func test_sequence_recovery():
	load_stage(0)
	effect=""
	grove.active=true
	qa_traversal=true
	for fall in [false,true]:
		grove.setup(self)
		var first:Dictionary=grove.pads[1]
		first.kind=grove.CRACK
		qa_grove()
		assert(grove.progress==1 and grove.foot==1)
		qa_axis=0
		for tick in range(190):
			process_game(1.0/120)
			if first.gone: break
		assert(first.gone and grove.progress==1)
		if fall:
			for tick in range(170): process_game(1.0/120)
			assert(grove.foot==1 and grove.progress==1 and not first.gone)
			assert(grove.instruction()=="Pouse na base 2")
		# Press jump directly after collapse, or after returning from spikes.
		for tick in range(130):
			qa_axis=1 if player.x<338 else 0
			jump_request=tick==0
			process_game(1.0/120)
			if grounded: break
		assert(grove.foot==2 and grove.progress==2 and grove.instruction()=="Pouse na base 3")
	qa_axis=0
	qa_traversal=false
	print("PASS 1 -> 2 after collapse and after spike recovery")

var qa_via:=Vector2.INF
func qa_trail(t:int):
	var r:Dictionary=trail.current()
	qa_axis=1.0
	var dest:=Vector2(INF,400)
	if not r.is_empty() and player.x>=r.left-100:
		if r.kind==trail.GUARD and not poisonous():
			for b in r.food:
				if b.alive and b.pos.x>=player.x-360 and b.pos.distance_to(player)<dest.distance_to(player): dest=b.pos
			if dest.x==INF: dest=Vector2(r.end-185,390)
		elif r.kind==trail.HUNT:
			for b in r.food:
				if b.alive and b.pos.distance_to(player)<dest.distance_to(player): dest=b.pos
		else:
			dest=r.targets[r.got]
		if r.kind in [trail.STEP,trail.RIDGE,trail.WEAVE] and not trail.needs_lick(r): dest.y+=43
	if dest.x!=INF:
		# Climb via an intermediate branch when the target is above double-jump height.
		if grounded: qa_via=Vector2.INF
		if grounded and player.y-dest.y>218 and absf(player.x-dest.x)<365 and r.kind in [trail.RIDGE,trail.STEP,trail.WEAVE]:
			for p in r.pads:
				if p.y<=365 and p.y>265 and absf(p.x-player.x)<385 and absf(p.x-dest.x)<365 and absf(p.x-dest.x)>10:
					qa_via=Vector2(p.x,p.y-17)
					break
		if qa_via!=Vector2.INF: dest=qa_via
		qa_axis=signf(dest.x-player.x) if absf(dest.x-player.x)>3 else 0.0
		if (r.kind in [trail.HUNT,trail.GUARD] or trail.needs_lick(r)) and player.distance_to(dest)<143 and cooldown<=0: lick_request=true
		if grounded and (absf(dest.x-player.x)>8 or player.y>dest.y+36): jump_request=true
		elif jumps==1 and velocity.y> -40 and velocity.y<30: jump_request=true
	else:
		if t%42==0 or (swimming and t%25==0): jump_request=true
		if cooldown<=0: lick_request=true

func test_woods():
	load_stage(0)
	effect=""
	qa_traversal=true
	qa_axis=0
	var tap:=InputEventScreenTouch.new()
	tap.index=3
	tap.position=Vector2(440,228)
	for n in range(1000):
		player=Vector2(105,401)
		velocity=Vector2.ZERO
		grounded=true
		jumps=0
		tap.pressed=true
		_input(tap)
		_input(tap)
		process_game(1.0/120)
		assert(jumps==1)
		tap.pressed=false
		_input(tap)
		process_game(1.0/120)
		assert(jumps==1 and not jump_request)
	qa_traversal=false
	for charge in [0,4,5,7,10]:
		trail.done=6
		var r:Dictionary=trail.current()
		r.got=0
		venom=charge
		player=Vector2(r.end-111,385)
		grounded=true
		trail.constrain(self,r.end-114)
		assert(trail.done==(7 if charge>=5 else 6))
		assert(venom==(charge-5 if charge>=5 else charge))
		if charge<5: assert(player.x==r.end-112)
	print("PASS 1000 touch inputs, locked exit, 5/7/10 venom consumption")

func run_qa():
	test_woods()
	test_sequence_recovery()
	test_jump_input()
	test_grove_recovery()
	test_crossings()
	test_canopy()
	print("BLUE LAKE TALES QA")
	var previous_completed:=completed.duplicate()
	completed=[]
	load_stage(4)
	effect=""
	swimming=true
	for depth in [498,570,625]:
		var fish: Dictionary=enemies[0].duplicate()
		enemies.clear()
		enemies.append(fish)
		fish.dead=false
		hp=3
		invuln=0
		venom=0
		for tick in range(111):
			player=Vector2(fish.pos.x-230+tick*2.125,depth)
			update_enemies(1.0/120)
		assert(hp==2)
	for amount in [5,7,10]:
		venom=amount
		enemies[0].dead=false
		predator_contact(enemies[0])
		assert(venom==amount-5 and enemies[0].dead)
	print("PASS water interception and charge consumption")
	load_stage(0)
	effect=""
	for pad in PADS:
		assert(control_at(Vector2(pad[0],232))==pad[1])
		assert(control_at(Vector2(pad[0]-23,212))==pad[1])
		assert(control_at(Vector2(pad[0]+22,251))==pad[1])
	for utility in [GAME_PAUSE,GAME_MUSIC,GAME_FULL]:
		assert(control_at(utility.get_center())=="")
	click(Vector2(88,228),0)
	click(Vector2(440,228),1)
	assert(axis()==1 and jump_request and touch_action("jump"))
	touch_points.erase(1)
	click(Vector2(372,228),2)
	assert(axis()==1 and lick_request and touch_action("lick"))
	touch_points.clear()
	click(GAME_PAUSE.get_center(),0)
	assert(mode=="pause" and touch_points.is_empty() and not jump_request and not lick_request)
	click(GAME_PAUSE.get_center(),0)
	assert(mode=="game")
	click(Vector2(88,228),1)
	slide_control(1,Vector2(440,228))
	assert(jump_request)
	jump_request=false
	slide_control(1,Vector2(444,227))
	assert(not jump_request)
	slide_control(1,Vector2(372,228))
	assert(lick_request)
	_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(mode=="pause" and touch_points.is_empty() and not lick_request)
	pause_game()
	print("PASS HUD: five hitboxes, simultaneous inputs, jump/tongue, pause, non-overlapping utilities")
	for i in range(5):
		load_stage(i)
		effect=""
		assert(terrain.size()>10 and flies.size()>=80 and enemies.size()>10)
		for j in range(240): process_game(1.0/120)
		assert(player.y<740 and hp==3)
		# Real movement/jump and tongue path in deterministic positions.
		jump_request=true
		process_game(1.0/120)
		assert(velocity.y<0)
		var bug:Dictionary=flies[0]
		player=bug.pos-Vector2(60,0)
		velocity=Vector2.ZERO
		face=1
		lick_request=true
		for j in range(24): process_game(1.0/120)
		assert(score>=1)
		# Route availability: traverse the complete 3x geometry with actual collision and jump logic.
		load_stage(i)
		effect=""
		qa_traversal=true
		qa_axis=1.0
		var max_x:=player.x
		var stuck:=0
		var moves:=0
		for j in range(170000):
			if grove.travel!="":
				while grove.travel!="": process_game(1.0/120)
				continue
			if grove.active:
				if grove.age==0:
					queue_redraw()
					await get_tree().process_frame
				moves+=1
				if moves>800: break
				qa_grove()
				continue
			qa_axis=1.0
			# No combat damage during this separate geometry test.
			invuln=5
			if grove.ready(self):
				click(Vector2(144,228),3)
				touch_points.erase(3)
			else: qa_trail(j)
			process_game(1.0/120)
			if arena_active: break
			if player.x>max_x+4:
				max_x=player.x
				stuck=0
			else: stuck+=1
			if stuck>2200:
				print("BLOCK ",stage," ",j," ",player," ",trail.done," ",grove.gate," ",grounded)
				if not trail.current().is_empty(): print(trail.current().got," ",trail.current().kind," ",trail.current().targets)
				break
		qa_traversal=false
		qa_axis=0
		queue_redraw()
		await get_tree().process_frame
		print("  route stage ",i+1,": ",int(max_x),"/",int(arena_start)," arena=",arena_active," seconds=",elapsed," moves=",moves)
		print("TIMING ",[trail.outside,trail.inside,trail.curtains])
		assert(effect=="bossIntro" and trail.curtains>20 and arena_active and grove.gate==3 and trail.done==trail.runs.size())
		# Continue in campaign mode so victory actually unlocks the next stage.
		venom=0
		effect=""
		boss_patrol()
		for hit in range(int(data.bossPlan.hp)):
			effect=""
			boss.phase="rest"
			# Exercise the real tongue collision and respawn path with a double charge, then single charges.
			for j in range(10 if hit==0 else 0 if hit==1 else 5):
				var available: Dictionary={}
				for item in flies:
					if item.arena and item.alive:
						available=item
						break
				if available.is_empty():
					for item in flies:
						if item.arena: item.respawn=0.0
					update_food(.01)
					for item in flies:
						if item.arena and item.alive:
							available=item
							break
				assert(not available.is_empty())
				var old_score:=arena_score
				player=available.pos-Vector2(60,0)
				face=1
				cooldown=0
				lick_request=true
				for tick in range(24): update_tongue(1.0/120)
				assert(arena_score==old_score+1)
			assert(poisonous())
			player=boss.pos+Vector2(0,0)
			assert(boss_touch())
			damage_boss()
			assert(boss.hits==hit+1)
			assert(venom==(5 if hit==0 else 0))
		assert(boss.phase=="dead")
		effect=""
		player=Vector2(arena_end-35,385)
		boss.t=2
		update_boss(.02)
		assert(arena_won)
		assert(effect=="victory" if i<4 else effect=="final")
		effect_t=FX_LENGTH[effect]-.01
		process_game(.02)
		assert(mode=="win")
		queue_redraw()
		await get_tree().process_frame
		open_map(i,mini(i+1,4))
		for j in range(600): update_map(1.0/120)
		assert(map_current==mini(i+1,4))
		queue_redraw()
		await get_tree().process_frame
		print("PASS stage ",i+1," ",NAMES[i]," boss hits=",data.bossPlan.hp," map, physics, tongue, victory")
	completed=previous_completed
	print("QA COMPLETE")
	get_tree().quit()
