extends RefCounted

# Each grove pauses the overworld. The same jump integrator and input buffer
# drive both spaces. Only contact rules, camera and tongue targets change.
const GATES = [1840,4780,5610]
const STEPS = 4
const ORDER = 0
const LICK = 1
const RELAY = 2
const LINKS = 3
const RETURN = 4
const RUSH = 5
const MIX = 6
const MATCH = 7
const MEMORY = 8
const FINALES = [MIX,MEMORY,MIX,MATCH,MEMORY,MATCH,MIX,MEMORY,MATCH]
const PLAN = [
	[ORDER,ORDER,LICK], [LICK,ORDER,RETURN], [ORDER,RELAY,LICK],
	[LINKS,RETURN,RELAY], [LICK,RUSH,ORDER], [RELAY,LINKS,RETURN],
	[RUSH,ORDER,LINKS], [RETURN,RELAY,RUSH], [LINKS,RUSH,RELAY]
]
const PATHS = [[1,2,3,4,5],[1,3,2,4,5],[2,1,3,5,4],[1,4,2,3,5],[3,1,4,2,5],[2,4,1,5,3]]
const HEIGHTS = [
	[384,322,262,318,380], [300,380,288,364,286],
	[370,282,358,272,368], [350,264,306,388,312],
	[280,338,394,336,276], [320,386,304,246,342]
]
const HINTS = ["Pouse na ordem", "Use a língua na ordem", "Pouse antes que o tempo acabe",
	"Língua troca a luz e as vizinhas. Acenda todas", "Pouse na ordem e volte ao início", "Use a língua antes que o tempo acabe",
	"Alterne pouso e língua nas flores", "Copie as luzes acima. A língua troca três",
	"Memorize e pouse. Volte ao início para rever"]
const DRY = 0
const MUD = 1
const CRACK = 2
const FLOAT = 3
var gate := 0
var room := 0
var active := false
var saved := {}
var pads: Array[Dictionary] = []
var path: Array = []
var rule := 0
var progress := 0
var lights := 0
var goal := 31
var reveal := 0.0
var timer := 0.0
var limit := 0.0
var foot := -1
var slip := 0.0
var age := 0.0
var fade := 0.0
var crumble := 0.0
var retries := 0

func entrance() -> int:
	return 6380*floori(gate/3.0)+GATES[gate%3]

func enter_if_needed(g):
	if gate>=9 or g.arena_active or g.hp<=0 or g.player.x<entrance(): return
	saved={"player":g.player,"velocity":g.velocity,"camera":g.camera,"ground":g.grounded,
		"swim":g.swimming,"jumps":g.jumps,"coyote":g.coyote,"face":g.face}
	active=true
	room=0
	retries=0
	g.particles.clear()
	setup(g)

func setup(g):
	var difficulty:int=g.stage
	var seed_id:int=gate*STEPS+room
	rule=FINALES[gate] if room==3 else PLAN[gate][room]
	var shape:int=(seed_id+difficulty*2+room*gate)%HEIGHTS.size()
	path=PATHS[(seed_id+difficulty+gate*room)%6].duplicate()
	if room==3: path.reverse()
	goal=[21,10,19,25,13][(gate+difficulty)%5] if rule==MATCH else 31
	if seed_id==0: path=PATHS[0].duplicate()
	if rule==RETURN: path.append(0)
	var distance:=0
	for i in range(1,path.size()): distance+=absi(path[i]-path[i-1])
	limit=distance*1.25+7.0-difficulty*1.05
	crumble=.94-.10*difficulty-.025*gate
	pads.clear()
	for i in range(7):
		var edge:=i==0 or i==6
		var y:float=398 if edge else HEIGHTS[shape][i-1]
		var kind:=DRY
		if not edge and seed_id>0:
			if (i+seed_id+difficulty)%3==0: kind=MUD
			elif seed_id>=2 and (i+seed_id)%2==0: kind=CRACK
			elif gate>=2 and (i+difficulty)%2==1: kind=FLOAT
		# Logic switches always have a stable central observation point.
		if rule in [LINKS,MATCH] and i==3: kind=DRY
		var shift:int=0 if edge or seed_id==0 else ((seed_id*7+i*11+difficulty*5)%5-2)*9
		pads.append({"x":60+i*140+shift,"y":y,"base":y,"kind":kind,"age":-1.0,
			"width":120 if edge else 116-difficulty*10-gate*2,"gone":false})
	reset(g)

func toggle(i:int):
	lights^=(7<<(i-1))>>1 & 31

func reset(g):
	age=0
	reveal=3.0
	fade=.22
	timer=0
	progress=0
	lights=0
	if rule in [LINKS,MATCH]:
		lights=goal
		for j in range(2+mini(2,g.stage)):
			toggle(path[j])
	for pad in pads:
		pad.age=-1.0
		pad.gone=false
		pad.y=pad.base
	foot=0
	slip=0
	g.camera=Vector2.ZERO
	g.player=Vector2(60,381)
	g.velocity=Vector2.ZERO
	g.grounded=true
	g.swimming=false
	g.face=1
	g.jumps=0
	g.coyote=0
	g.knock=0
	g.land=0
	g.tongue=0
	g.cooldown=0
	g.jump_buffer=0
	g.lick_request=false
	g.particles.clear()

func solved() -> bool:
	return lights==goal if rule in [LINKS,MATCH] else progress>=path.size()

func uses_tongue() -> bool:
	return rule in [LICK,LINKS,RUSH,MATCH] or (rule==MIX and progress%2==1)

func activate(g,i:int):
	if solved(): return
	if rule in [LINKS,MATCH]:
		toggle(i)
	elif path[progress]==i:
		progress+=1
		if progress==1 and rule in [RELAY,RUSH]: timer=limit
	else: return
	g.burst(Vector2(pads[i].x,pads[i].y-18),10,g.GOLD,120)
	g.sfx("eat")
	if solved():
		timer=0
		g.burst(Vector2(900,340),24,g.LIME,175)

func target(i:int) -> Vector2:
	return Vector2(pads[i].x,pads[i].y-78)

func aim(g,origin:Vector2):
	if not uses_tongue() or solved(): return
	var best:=188.0
	for i in range(1,6):
		if rule not in [LINKS,MATCH] and i!=path[progress]: continue
		var p:=target(i)
		var d:=origin.distance_to(p)
		if (p.x-g.player.x)*g.face>=-48 and d<best:
			best=d
			g.tongue_angle=(p-origin).angle()

func hit(g,origin:Vector2):
	if not uses_tongue() or solved(): return
	for i in range(1,6):
		if rule not in [LINKS,MATCH] and i!=path[progress]: continue
		var p:=target(i)
		if Geometry2D.get_closest_point_to_segment(p,origin,g.tongue_tip).distance_to(p)<16:
			g.tongue_hit=true
			activate(g,i)
			return

func motion(g,a:float,dt:float) -> float:
	if foot>=0 and pads[foot].kind==MUD:
		slip=.19
	elif slip>0: slip-=dt
	if slip>0:
		return move_toward(g.velocity.x,a*350,dt*(420 if a==0 else 1080))
	return a*350

func step(g,dt:float):
	age+=dt
	if rule==MEMORY:
		reveal=3.0 if foot==0 else maxf(0,reveal-dt)
	fade=maxf(0,fade-dt)
	if timer>0:
		timer-=dt
		if timer<=0:
			retries+=1
			reset(g)
			return
	var old:Vector2=g.player
	g.player.x=clampf(g.player.x+g.velocity.x*dt,16,944)
	g.player.y+=g.velocity.y*dt
	var previous:=foot
	foot=-1
	g.grounded=false
	for i in range(7):
		var pad:=pads[i]
		var prior:float=pad.y
		if pad.kind==FLOAT: pad.y=pad.base+sin(age*2.6+i)*20
		if pad.age>=0:
			pad.age+=dt
			pad.gone=pad.age>crumble
			if pad.age>crumble+.62:
				pad.age=-1.0
				pad.gone=false
		if foot>=0 or pad.gone or g.velocity.y<0 or absf(g.player.x-pad.x)>pad.width*.5+9: continue
		if old.y+17>prior+1 or (g.player.y+17<pad.y and previous!=i): continue
		g.player.y=pad.y-17
		g.velocity.y=0
		g.grounded=true
		foot=i
		if pad.kind==CRACK and pad.age<0: pad.age=0
		if previous!=i:
			g.land=.047
			g.stretch=Vector2(1.38,.64)
			g.burst(g.player+Vector2(0,16),6,g.CREAM,90)
			if not uses_tongue():
				if rule==MEMORY and i>0 and not solved() and i!=path[progress] and i not in path.slice(0,progress):
					reveal=1.0
				activate(g,i)
	g.stretch=g.stretch.lerp(Vector2.ONE,1-exp(-dt*18))
	if g.player.y>450:
		retries+=1
		g.sfx("hurt")
		reset(g)
		return
	g.update_tongue(dt)
	g.update_particles(dt)
	if solved() and foot==6:
		room+=1
		if room<STEPS: setup(g)
		else:
			gate+=1
			active=false
			g.player=saved.player
			g.velocity=saved.velocity
			g.camera=saved.camera
			g.grounded=saved.ground
			g.swimming=saved.swim
			g.jumps=saved.jumps
			g.coyote=saved.coyote
			g.face=saved.face
			g.tongue=0
			g.jump_buffer=0
			g.particles.clear()
			g.invuln=maxf(g.invuln,1.25)
			g.burst(g.player,18,g.GOLD,130)

func portal(g,p:Vector2,opened:bool):
	var tint:Color=g.LIME if opened else g.GOLD
	for side in [-1,1]:
		for row in range(8):
			var q:=p+Vector2(side*(20-maxi(0,row-4)*3),-row*6)
			g.pixel(q-Vector2(3,5),Vector2(7,8),g.INK)
			g.pixel(q-Vector2(2,4),Vector2(4,7),Color("79543c"))
			g.pixel(q-Vector2(2,4),Vector2(1,5),Color("c38951"))
			if row%2:
				g.pixel(q+Vector2(side*4-3,-4),Vector2(7,3),g.ui_color("leaf"))
				g.pixel(q+Vector2(side*6-2,-5),Vector2(4,2),tint)
	g.pixel(p-Vector2(11,50),Vector2(23,6),g.INK)
	g.ui_disk(p-Vector2(0,48),5,tint)
	if opened:
		for j in range(6):
			for side in [-1,1]:
				g.pixel(p+Vector2(4-j,side*j-24),Vector2(3,3),tint)
	else:
		for j in [-10,0,10]:
			g.pixel(p+Vector2(j,-44),Vector2(2,44),Color("573b37"))

func marker(g):
	if gate>=9: return
	var x:=entrance()
	if absf(g.player.x-x)>980: return
	var y:=480.0
	for r in g.terrain:
		if x>=r.position.x and x<r.end.x: y=minf(y,r.position.y)
	portal(g,g.screen_pos(Vector2(x,y)),true)

func draw(g):
	g.pixel(Vector2.ZERO,Vector2(480,270),Color(0.04,.08,.13,.33))
	for x in range(0,480,12):
		for row in range(0,20,2):
			var w:=1+row/4
			g.pixel(Vector2(x+6-w,231+row),Vector2(2*w,3),g.INK)
			g.pixel(Vector2(x+6-w,232+row),Vector2(w,2),g.PINK if row<7 else Color("99475a"))
	g.pixel(Vector2(0,250),Vector2(480,20),g.INK)
	portal(g,Vector2(450,199),solved())
	for i in range(7):
		var pad:=pads[i]
		var p:=(Vector2(pad.x,pad.y)*.5).round()
		var half:=floori(pad.width*.25)
		var top:Color=[g.ui_color("leaf"),Color("cb8044"),Color("f3bc79"),Color("6fcede")][pad.kind]
		if pad.kind==FLOAT:
			for j in range(0,32,4): g.pixel(Vector2(p.x-1,p.y+12+j),Vector2(2,2),top)
		else:
			for k in [-1,1]:
				var post:=p+Vector2(k*(half-6)-3,8)
				g.pixel(post,Vector2(7,250-post.y),g.INK)
				g.pixel(post+Vector2(1,0),Vector2(3,250-post.y),Color("684441"))
		if not pad.gone:
			if pad.age>=0: p.x+=roundf(sin(pad.age*65)*pad.age/crumble*2)
			g.pixel(p-Vector2(half,0),Vector2(half*2,10),g.INK)
			g.pixel(p+Vector2(1-half,2),Vector2(half*2-2,6),Color("76483a"))
			g.pixel(p+Vector2(1-half,0),Vector2(half*2-2,3),top)
			for j in range(3-half,half-3,7):
				g.pixel(p+Vector2(j,4),Vector2(4,1),Color("b9794f"))
				if pad.kind==MUD:
					g.pixel(p+Vector2(j,0),Vector2(4,1),Color("ffdb8c"))
					g.pixel(p+Vector2(j+1,2),Vector2(2,5),top)
			if pad.kind==CRACK:
				for j in range(5): g.pixel(p+Vector2((j%2)*3-2,j*2),Vector2(4,2),g.INK)
				if pad.age>=0: g.pixel(p-Vector2(half,3),Vector2(half*2*(1-pad.age/crumble),2),g.RED)
		if i==6 or (i==0 and rule!=RETURN): continue
		var lit:bool=(lights & (1<<(i-1)))!=0 if rule in [LINKS,MATCH] else path.find(i)<progress
		var hidden:bool=rule==MEMORY and reveal<=0
		var next:bool=not hidden and not solved() and rule not in [LINKS,MATCH] and path[progress]==i
		var q:Vector2=target(i)*.5
		var col:Color=g.LIME if lit else g.GOLD if next else g.CREAM
		if next or lit: g.draw_circle(q,14+sin(age*5),Color(col,.2))
		if (rule==MIX and path.find(i)%2==1) or (rule!=MIX and uses_tongue()):
			for side in [-1,1]:
				g.ui_disk(q+Vector2(8*side,0),4,col)
				g.ui_disk(q+Vector2(0,8*side),4,col)
		g.ui_disk(q,9,g.INK)
		if rule in [LINKS,MATCH]:
			if rule==MATCH: g.ui_disk(q-Vector2(0,19),4,g.LIME if goal & (1<<(i-1)) else g.INK)
			g.ui_disk(q,6,g.LIME if lit else Color("76465e"))
		else:
			g.line_label("+" if lit else "?" if hidden else str(path.find(i)+1),q+Vector2(0,4),11,col,1)
		if next:
			for j in range(4): g.pixel(q+Vector2(j-4,-20+j),Vector2(9-2*j,1),g.GOLD)
	if gate==0 and room in [1,2] and age<5:
		g.line_label("Barro desliza. Freie antes da borda" if room==1 else "Madeira rachada cai. Pule rápido",Vector2(240,74),10,g.CREAM,1,true)
	g.panel(Rect2(55,36,370,22))
	g.line_label("%02d/09  •  %d/4    "%[gate+1,room+1]+("Saída aberta  >>" if solved() else HINTS[rule]),Vector2(240,51),10,g.CREAM,1)
	if timer>0: g.pixel(Vector2(58,55),Vector2(364*timer/limit,2),g.GOLD)
	if fade>0: g.pixel(Vector2.ZERO,Vector2(480,270),Color(g.INK,fade*3))
