extends RefCounted

# Each grove pauses the overworld. The same jump integrator and input buffer
# drive both spaces. Only contact rules, camera and tongue targets change.
var stride:=6380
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
	"Língua muda vizinhas. Acenda todas", "Pouse na ordem e volte ao início", "Use a língua antes que o tempo acabe",
	"Alterne pouso e língua nas flores", "Copie as luzes acima. A língua troca três",
	"Memorize. Volte ao início para rever"]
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
var crumble := 0.0
var retries := 0

func entrance() -> int:
	return stride*gate+5920

var travel:=""
var travel_time:=0.0
var returned:=0.0
var reason:=""
var origin_name:=""
var destination:=""
var objective:=""

func ready(g) -> bool:
	return gate<3 and not active and not g.arena_active and travel=="" and g.grounded and not g.swimming and g.hp>0 and g.knock<=0 and absf(g.player.x-entrance())<=62

func block_path(g,prior:float):
	if returned>1.6 and gate>0 and g.player.x>saved.x+34:
		g.player.x=saved.x+34
		g.velocity.x=0
	if active or gate>=3 or g.arena_active: return
	var edge:=entrance()+34
	if prior<=edge and g.player.x>edge:
		g.player.x=edge
		g.velocity.x=0

func request_entry(g):
	if active:
		if solved() and foot==6 and travel=="": begin(g,"next" if room+1<STEPS else "exit")
		return
	if not ready(g): return
	saved={"x":entrance(),"player":g.player,"velocity":Vector2.ZERO,"camera":g.camera,"ground":true,
		"swim":false,"jumps":0,"coyote":0.0,"face":g.face}
	room=0
	retries=0
	begin(g,"enter")

func begin(g,kind:String):
	travel=kind
	travel_time=0
	g.clear_controls()
	g.jump_request=false
	g.lick_request=false
	g.jump_buffer=0
	g.tongue=0
	var trail:String=g.NAMES[g.stage]
	var zone:="Toca %d"%(gate+1)
	origin_name=trail if kind=="enter" else zone+"  /  Sala %d"%(room+1)
	destination=zone+"  /  Sala 1" if kind=="enter" else "Sala %d de 4"%(room+2)
	objective="Solte as quatro raízes para abrir a trilha."
	if kind=="next": objective="Raiz %d de 4 solta. Siga para a próxima sala."%(room+1)
	if kind=="exit":
		destination=trail
		objective="Quatro raízes soltas. A trilha está livre!"
	if kind=="retry":
		destination="Tente de novo"
		objective=reason

func offset() -> float:
	var t:=travel_time/pace()
	if travel=="enter" and t<.60: return roundf(15*minf(1,t/.45))
	if travel=="exit" and t>1.35: return roundf(15*maxf(0,(1.9-t)/.55))
	return 0

func pace()->float:
	return .34 if travel=="retry" else .68 if travel=="next" else .95

func advance(g,dt:float):
	var before:=travel_time
	travel_time+=dt
	var speed:=pace()
	if before<.60*speed and travel_time>=.60*speed:
		match travel:
			"enter":
				active=true
				setup(g)
			"retry": recover(g)
			"next":
				room+=1
				setup(g)
			"exit": leave(g)
	if travel_time>=1.90*speed:
		if travel=="exit": returned=2.4
		travel=""
		g.clear_controls()

func overlay(g):
	if travel=="":
		if returned>0:
			g.panel(Rect2(123,39,234,23))
			g.line_label("Trilha livre! Siga para a direita  >>",Vector2(240,54),10,g.CREAM,1)
		return
	var t:=travel_time/pace()
	g.draw_gate(clampf(maxf(1-t/.56,(t-1.34)/.56),0,1))
	if t>.33 and t<1.55:
		g.panel(Rect2(32,100,416,70))
		g.line_label(origin_name+"  >  "+destination,Vector2(240,128),13,g.ui_color("honey"),1,true)
		g.line_label(objective,Vector2(240,150),11,g.CREAM,1)

func setup(g):
	var difficulty:int=g.stage
	var seed_id:int=gate*STEPS+room
	var chapter:int=[[0,1,3],[0,2,4],[1,3,5],[2,4,7],[3,6,8]][difficulty][gate]
	rule=FINALES[chapter] if room==3 else PLAN[chapter][room]
	var shape:int=(seed_id+difficulty*2+room*gate)%HEIGHTS.size()
	path=PATHS[(seed_id+difficulty+gate*room)%6].duplicate()
	if room==3: path.reverse()
	goal=[21,10,19,25,13][(gate+difficulty)%5] if rule==MATCH else 31
	if seed_id==0 or (difficulty==0 and seed_id<3): path=PATHS[0].duplicate()
	if rule==RETURN: path.append(0)
	var distance:=0
	for i in range(1,path.size()): distance+=absi(path[i]-path[i-1])
	limit=distance*1.4+8.0-difficulty*.95
	crumble=1.32-.115*difficulty-.045*gate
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
		if gate==0 and room==2 and i==2: kind=CRACK
		var shift:int=0 if edge or seed_id==0 else ((seed_id*7+i*11+difficulty*5)%5-2)*9
		pads.append({"x":60+i*140+shift,"y":y,"base":y,"kind":kind,"age":-1.0,
			"width":120 if edge else 120-difficulty*8-gate*3,"gone":false})
	reset(g)

func toggle(i:int):
	lights^=(7<<(i-1))>>1 & 31

# Restore physical surfaces separately from the puzzle state. Only an
# expired timer starts a timed sequence over. A solved exit stays open.
func recover(g):
	var saved_progress:=progress
	var saved_lights:=lights
	var saved_timer:=timer
	var expired:=rule in [RELAY,RUSH] and not solved() and timer<=0
	reset(g)
	if expired: return
	progress=saved_progress
	lights=saved_lights
	timer=saved_timer
	if progress>0 and rule not in [LINKS,MATCH]:
		foot=path[progress-1]
		var pad:=pads[foot]
		g.player=Vector2(pad.x,pad.y-17)
		if not solved(): g.face=1 if pads[path[progress]].x>pad.x else -1

func reset(g):
	age=0
	reveal=3.0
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
		slip=.09+.017*g.stage
	elif slip>0: slip-=dt
	if slip>0:
		return move_toward(g.velocity.x,a*350,dt*(1150-110*g.stage if a==0 else 1650-100*g.stage))
	return a*350

func step(g,dt:float):
	age+=dt
	if rule==MEMORY:
		reveal=3.0 if foot==0 else maxf(0,reveal-dt)
	if timer>0:
		timer-=dt
		if timer<=0:
			retries+=1
			reason="Tempo esgotado. O relógio começa no primeiro acerto."
			begin(g,"retry")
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
		# A recovered pad is stable until the player takes off.
		if pad.kind==CRACK and pad.age<0 and previous!=i: pad.age=0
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
		reason="Espinhos! O progresso da sala foi mantido." if progress>0 or rule in [LINKS,MATCH] else "Espinhos! Pouse nas bases para atravessar."
		begin(g,"retry")
		return
	g.update_tongue(dt)
	g.update_particles(dt)

func leave(g):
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

# Native pixel clusters for a split root, moss and thorns. The left rim
# uses the current biome's lit edge. No filtered or fractional scaling.
const ROOT = [
	".......ll........",
	"...l..lgg...l....",
	"...lg.ggs..lg....",
	"....gggs..lgs....",
	"..kkksskkggs.....",
	".khhhbbhhsskk....",
	"khbbbsbbbhhbbk...",
	"kbskskkksbbhbk...",
	"kbsk....kkshbbk..",
	"kssk......ksbbk..",
	".kk.......kshbk..",
	"..........kshbbk.",
	".........ksbbbsk.",
	"........kshbssbk.",
	".......khbbskkbsk",
	".....kkhbbsk.kssk",
	"...kkhbbssk...kk.",
	"..khbbsskk.......",
	".ksssskk.........",
	"..kkkk..........."]
const THORN = [
	"......k..",
	".....khk.",
	".....khk.",
	"....khbk.",
	"....khbk.",
	"...khbbk.",
	"..khbbsk.",
	"..khbbsk.",
	".khbbssk.",
	"khbbbsssk",
	"ksssssssk",
	".kkkkkkk."]
var sprites:Dictionary={}

func sprite(g,rows:Array,p:Vector2,flip:=false):
	var spike:=rows==THORN
	var key:=str(g.stage)+str(spike)
	if not sprites.has(key):
		var colors:={"k":g.ui_color("ink"),"s":g.ui_color("deep"),"g":g.ui_color("green"),
			"l":g.ui_color("leaf"),"h":g.ui_color("lit") if spike else g.ui_color("honey").darkened(.19),
			"b":g.ui_color("rose") if spike else g.ui_color("rusLit").darkened(.46)}
		var im:=Image.create(rows[0].length(),rows.size(),false,Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in rows[y].length():
				var code:String=rows[y][x]
				if code!=".": im.set_pixel(x,y,colors[code])
		sprites[key]=ImageTexture.create_from_image(im)
	var tex:Texture2D=sprites[key]
	g.draw_texture_rect(tex,Rect2(p.round(),Vector2(-tex.get_width() if flip else tex.get_width(),tex.get_height())),false)

func portal(g,p:Vector2,opened:bool):
	g.center_stamp(g.art,g.data.art,"portal",p-Vector2(0,12),Vector2(2,2))
	for side in [-1,1]:
		sprite(g,ROOT,p+Vector2(-23 if side<0 else 6,-21),side<0)
		sprite(g,ROOT,p+Vector2(-17 if side<0 else 0,-31),side<0)
	if opened:
		var q:=p+Vector2(0,-13+roundf(2*sin(g.clock*5)))
		for i in range(5): g.pixel(q+Vector2(i-5,i),Vector2(11-i*2,2),g.ui_color("honey"))
	else:
		for i in range(3): sprite(g,THORN,p+Vector2(-13+9*i,-12),i==1)

func barrier(g,x:float,amount:float):
	# Four intertwined thorn roots recede toward the ground on return.
	for j in range(4):
		var y:=270-roundi(amount*300)+j*5
		while y<270:
			var dx:=roundf(sin((y+j*18)*.077)*5)+j*6
			sprite(g,ROOT,Vector2(x+dx,y),j%2==0)
			if j==0: sprite(g,THORN,Vector2(x+dx-4,y-4),true)
			y+=15

func marker(g):
	if returned>0 and gate>0:
		var old:Vector2=g.screen_pos(Vector2(saved.x,saved.player.y+17))
		portal(g,old,true)
		barrier(g,old.x+28,clampf((returned-1.6)/.8,0,1))
	if gate>=3: return
	var x:=entrance()
	if absf(g.player.x-x)>980: return
	var y:=480.0
	for r in g.terrain:
		if x>=r.position.x and x<r.end.x: y=minf(y,r.position.y)
	if ready(g) or travel=="enter": y=g.player.y+17
	var pos:Vector2=g.screen_pos(Vector2(x,y))
	portal(g,pos,true)
	barrier(g,pos.x+26,1.0)
	if absf(g.player.x-x)<310 and travel=="":
		g.panel(Rect2(52,38,376,36))
		g.line_label("Toca %d   /   Solte 4 raízes para liberar a trilha"%(gate+1),Vector2(240,52),10,g.CREAM,1)
		g.line_label("Aperte BAIXO para entrar" if ready(g) else "Pouse junto à toca",Vector2(240,66),10,g.ui_color("honey"),1)

# Source rectangles from tile0 of each original terrain atlas.
const BRANCH = [Rect2(195,166,80,10),Rect2(151,160,70,10),Rect2(175,153,80,10),Rect2(168,157,77,10),Rect2(176,151,96,10)]
const STEM = [Rect2(191,105,18,54),Rect2(147,105,13,45),Rect2(176,162,12,38),Rect2(227,174,12,12),Rect2(180,161,11,28)]

func terrain_piece(g,src:Rect2,at:Vector2):
	g.draw_texture_rect_region(g.ground_atlas,Rect2(at.round(),src.size),src)

func instruction() -> String:
	if solved():
		if foot==6: return "BAIXO para voltar à trilha" if room==3 else "BAIXO para a próxima sala"
		return "Raiz solta! Vá até a toca  >>"
	if rule in [MATCH,LINKS,MEMORY]: return HINTS[rule]
	if rule==RETURN and path[progress]==0: return "Volte à base inicial, à esquerda"
	var action:="Use a língua na flor %d" if uses_tongue() else "Pouse na base %d"
	return (action % (progress+1))+("  /  Contra o tempo" if rule in [RELAY,RUSH] else "")

func draw(g):
	# The same parallax, light and palette continue behind the roots.
	for i in range(8):
		terrain_piece(g,Rect2(42+i%3*65,209,64,34),Vector2(i*64,236))
	for x in range(-2,480,9): sprite(g,THORN,Vector2(x,225+(x%3)),x%2==0)
	portal(g,Vector2(450,199),solved())
	for i in range(7):
		var pad:=pads[i]
		var p:=(Vector2(pad.x,pad.y)*.5).round()
		var half:=floori(pad.width*.25)
		if pad.kind!=FLOAT:
			var stem:Rect2=STEM[g.stage]
			var y:=p.y+6
			while y<236:
				var cut:=Rect2(stem.position,Vector2(stem.size.x,minf(236-y,stem.size.y)))
				terrain_piece(g,cut,Vector2(p.x-stem.size.x*.5,y))
				y+=stem.size.y
		if not pad.gone:
			if pad.age>=0: p.x+=roundf(sin(pad.age*65)*pad.age/crumble*2)
			var branch:Rect2=BRANCH[g.stage]
			for side in [0,1]:
				var src:=Rect2(branch.position+Vector2(side*(branch.size.x-half),0),Vector2(half,branch.size.y))
				terrain_piece(g,src,p+Vector2((side-1)*half,0))
			if pad.kind==MUD:
				g.pixel(p-Vector2(half-2,0),Vector2(half*2-4,3),Color("935435"))
				for j in range(4-half,half-4,7):
					g.pixel(p+Vector2(j,0),Vector2(4,1),Color("e9ad65"))
					g.pixel(p+Vector2(j+1,2),Vector2(2,4),Color("935435"))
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
			if pad.gone: g.line_label("...",q+Vector2(0,22),10,g.CREAM,1)
			elif not uses_tongue(): g.pixel(p-Vector2(half,1),Vector2(half*2,1),g.GOLD)
			for j in range(4): g.pixel(q+Vector2(j-4,-20+j),Vector2(9-2*j,1),g.GOLD)
	if gate==0 and g.stage<=1 and room in [1,2] and age<4 and not solved():
		g.panel(Rect2(125,57,230,18))
		g.line_label("Barro desliza. Freie antes da borda" if room==1 else "Rachadura? Salte antes de cair",Vector2(240,70),10,g.GOLD,1)
	g.panel(Rect2(21,36,438,22))
	for j in range(4):
		var done:bool=j<room or (j==room and solved())
		g.ui_disk(Vector2(31+j*8,47),3,g.ui_color("leaf") if done else g.ui_color("deep"))
	g.line_label("%02d/03  /  %d/4    "%[gate+1,room+1]+instruction(),Vector2(254,51),10,g.CREAM,1)
	if timer>0: g.pixel(Vector2(58,55),Vector2(364*timer/limit,2),g.GOLD)
