extends RefCounted

# Insert three uninterrupted outdoor runs between the authored shorelines.
# All coordinates are world units (two per native pixel).
const SHORE=6380
const SPAN=6000
const HUNT=0
const STEP=1
const BLOOM=2
const RIDGE=3
const GUARD=4
const WEAVE=5
# Each clearing teaches a verb, revisits it, then asks for a charge.
const WOODS=[
	[HUNT,STEP,BLOOM,RIDGE,HUNT,STEP,GUARD],
	[STEP,BLOOM,HUNT,WEAVE,RIDGE,BLOOM,GUARD],
	[BLOOM,WEAVE,STEP,HUNT,RIDGE,WEAVE,GUARD]]
const PLANS=[
	[HUNT,STEP,RIDGE,BLOOM,HUNT,RIDGE,STEP,BLOOM,RIDGE,HUNT],
	[STEP,BLOOM,HUNT,RIDGE,BLOOM,STEP,RIDGE,HUNT,STEP,BLOOM],
	[BLOOM,RIDGE,STEP,HUNT,STEP,BLOOM,HUNT,RIDGE,BLOOM,STEP]]
const SHAPES=[
	[358,308,240,308,384,330,256,196,278,336],
	[318,232,304,380,310,228,288,210,265,339],
	[350,278,212,166,230,320,384,290,340,260],
	[300,362,290,196,248,334,264,182,256,372],
	[344,252,170,238,318,384,286,196,244,328]]
var count:=7
var extra:=0
var runs:Array[Dictionary]=[]
var done:=0
var insects:=0
var pulse:=0.0
var label:=""
var mark:=Vector2.ZERO
var ring:=0.0
var pad_index:=-1
var opened_at:=-10000.0
var opening:=0.0
var flex_pad:Dictionary={}
var flex_time:=0.0
var flex_force:=0.0

func needs_lick(r:Dictionary)->bool:
	return r.kind==BLOOM or (r.kind==WEAVE and r.got%2==1)

func tick(dt:float):
	opening=maxf(0,opening-dt)
	flex_time=maxf(0,flex_time-dt)
	if not flex_pad.is_empty():
		flex_pad.bend=roundf(flex_force*sin((.38-flex_time)*19)*pow(flex_time/.38,2))
		if flex_time<=0: flex_pad={}

func bend()->float:
	if flex_pad.is_empty() or pad_index<0: return 0
	return flex_pad.bend

var outside:=0.0
var inside:=0.0
var combat:=0.0
var curtains:=0.0

func shift(x:float)->float:
	return x+mini(3,floori(x/SHORE))*extra

func build(g):
	count=7+g.stage/2
	extra=count*SPAN
	for s in range(3):
		var start:=SHORE+s*(SHORE+extra)
		for n in range(count):
			var id:=runs.size()
			var left:=start+n*SPAN
			var kind:int=WOODS[s][n] if g.stage==0 else PLANS[s][(n+g.stage)%10]
			var layout:int=(id*3+s+g.stage)%5
			var pads:Array[Dictionary]=[]
			var food:Array=[]
			var guards:Array=[]
			var targets:Array=[]
			var sequence:Array=[[3,9,16],[4,12,17],[6,14,11,18],[5,11,8,16],[3,8,13,18]][(id+s)%5].duplicate()
			if kind==RIDGE: sequence=[2,5,8,11,14,17]
			if kind in [HUNT,GUARD]: sequence=[]
			if kind==WEAVE: sequence=[[3,6,10,13,16,18],[2,5,8,11,15,17],[3,7,5,10,14,18]][(n+s)%3]
			if g.stage==0 and s==0 and kind==STEP: sequence=[3,8,13,17]
			for j in range(21):
				var edge:=j==0 or j==20
				var x:float=left+j*300+(0 if edge else ((id*11+j*7)%9-4)*7)
				var y:float=418 if j==0 else 402 if j==20 else SHAPES[layout][(j+id)%10]
				if j==1 or j==19: y=338
				if y<270 and pads[j-1].y<300: y=314
				if y<270 and pads[j-1].y>364: y=270
				var w:float=440 if edge else 204-g.stage*18+((id+j*3)%4)*14
				if kind==RIDGE and not edge: w-=24
				if j==20 and n<count-1: y=418
				if g.stage==0 and not edge:
					# Broad low boughs, a broken middle tier and a high crown route.
					w+=24-s*16
					if kind==GUARD and j>=16: y=360
				pads.append({"bend":0.0,"x":x,"y":y,"w":w,"edge":edge})
				if edge: continue
				if j%2==1 or kind==HUNT or (kind==GUARD and j>=16):
					var p:=Vector2(x+32,y-60)
					food.append({"base":p,"pos":p,"p":float(j*2+id),"alive":true,"arena":false,"respawn":0.0,"slot":-1,"run":id})
					insects+=1
				if (j in [6,15] and not (kind==GUARD and j==15)) or (g.stage>=2 and j==10) or (g.stage==4 and j==18):
					var bird:String=["hawk","hawk","owl","wasp","crow"][g.stage]
					guards.append({"kind":bird,"pos":Vector2(x,120),"home":120.0,"lo":x-145,"hi":x+145,"dir":-1,"phase":0,"t":0.0,"dead":false,"target":Vector2.ZERO})
			# The safe lower bank lets a missed jump become a recovery route.
			# Every raised goal is reachable again from a neighbouring step.
			for j in sequence:
				targets.append(Vector2(pads[j].x,pads[j].y-60))
			if kind==GUARD:
				# Two repeatable food sources at ground level. Refills never award score.
				for gap in [315,170]:
					var base:=Vector2(left+SPAN-gap,393)
					food.append({"base":base,"pos":base,"p":float(gap),"alive":true,"arena":false,"respawn":0.0,"slot":-1,"run":id,"refill":true})
				targets.append(Vector2(left+SPAN-116,385))
			var amount:int=1 if kind==GUARD else 5+g.stage if kind==HUNT else sequence.size()
			runs.append({"id":id,"left":left,"end":left+SPAN,"kind":kind,"pads":pads,"food":food,"guards":guards,"seq":sequence,"targets":targets,"need":amount,"got":0,"mounted":false})
		g.terrain.append(Rect2(start,474,extra,380))
		g.terrain.append(Rect2(start,418,216,420))
		g.terrain.append(Rect2(start+extra-214,402,214,440))

func nearby(g):
	for r in runs:
		var live:bool=g.player.x>=r.left-1250 and g.player.x<=r.end+1250 and not g.arena_active
		if live==r.mounted: continue
		r.mounted=live
		if live:
			g.flies.append_array(r.food)
			g.enemies.append_array(r.guards)
		else:
			for b in r.food: g.flies.erase(b)
			for e in r.guards: g.enemies.erase(e)

func current()->Dictionary:
	return runs[done] if done<runs.size() else {}

func flash_at(g,p:Vector2,text:String,col:Color):
	pulse=1.12
	label=text
	mark=p
	ring=.35
	g.burst(p,12,col,126)

func award(g,id:int,p:Vector2):
	if id!=done: return
	var r:=runs[id]
	r.got+=1
	if r.got==r.need:
		done+=1
		opened_at=r.end-70
		opening=.32
		flash_at(g,p,"Passagem aberta  >>",g.LIME)
		g.shake=maxf(g.shake,2.1)
		g.sfx("eat")
	else:
		flash_at(g,p,"%d / %d"%[r.got,r.need],g.GOLD)
		if r.kind!=HUNT: g.sfx("eat")

func eaten(g,b:Dictionary):
	if not b.has("run"): return
	var r:Dictionary=runs[b.run]
	if r.kind!=HUNT: return
	# A player can reach the next set of flies before the previous exit.
	if r.id==done: award(g,r.id,b.pos)
	elif r.id>done: r.got=mini(r.got+1,r.need)

func flower()->Vector2:
	var r:=current()
	if r.is_empty() or not needs_lick(r): return Vector2.INF
	return r.targets[r.got]

func aim(g,origin:Vector2)->bool:
	var p:=flower()
	if origin.distance_to(p)>184 or (p.x-g.player.x)*g.face< -58: return false
	g.tongue_angle=(p-origin).angle()
	return true

func lick(g,origin:Vector2)->bool:
	var p:=flower()
	if p==Vector2.INF or Geometry2D.get_closest_point_to_segment(p,origin,g.tongue_tip).distance_to(p)>17: return false
	award(g,done,p)
	return true

func land(g,old:Vector2):
	var previous:=pad_index
	pad_index=-1
	if g.arena_active or g.velocity.y<0: return
	for r in runs:
		if not r.mounted or g.player.x<r.left-2 or g.player.x>r.end+2: continue
		var j:=clampi(roundi((g.player.x-r.left)/300.0),0,20)
		var p:Dictionary=r.pads[j]
		if absf(g.player.x-p.x)>p.w*.5+9 or old.y+17>p.y+1 or g.player.y+17<p.y: continue
		g.player.y=p.y-17
		g.velocity.y=0
		g.grounded=true
		pad_index=j
		if g.stage==0 and not p.edge and previous!=j:
			if not flex_pad.is_empty(): flex_pad.bend=0.0
			flex_pad=p
			flex_time=.38
			flex_force=clampf((g.player.y-old.y)*1.8,3,10)
		if done==r.id and r.kind in [STEP,RIDGE,WEAVE] and not needs_lick(r) and r.seq[r.got]==j:
			award(g,done,g.player)
		return

func constrain(g,prior:float):
	if opening>0 and prior<=opened_at-42 and g.player.x>opened_at-42:
		g.player.x=opened_at-42
		g.velocity.x=0
	if done>=runs.size() or g.arena_active: return
	var r:=current()
	if r.got>=r.need:
		done+=1
		return
	if r.kind==GUARD and g.player.x>=r.end-136 and g.grounded and g.poisonous() and g.hp>0:
		g.venom-=5
		g.transform_time=0
		g.invuln=maxf(g.invuln,.65)
		g.burst(g.player,18,g.PINK,160)
		award(g,r.id,g.player)
		return
	if prior<=r.end-112 and g.player.x>r.end-112:
		g.player.x=r.end-112
		g.velocity.x=0

func draw_shore(g):
	# Clip both sides at the insertions, including tiles straddling a seam.
	for s in range(4):
		var start:=s*SHORE
		var stop:int=start+SHORE if s<3 else int(g.data.arenaRight)
		var offset:=s*extra
		if start+offset>g.camera.x+964 or stop+offset<g.camera.x-4: continue
		var first:=maxi(start/960,floori((g.camera.x-offset)/960))
		for i in range(first,mini(first+3,g.data.ground.size())):
			var a:=maxi(i*960,start)
			var b:=mini((i+1)*960,stop)
			if b<=a: continue
			var src:Rect2=g.region(g.data.ground["tile%d"%i])
			src.position.x+=(a-i*960)*.5
			src.size.x=(b-a)*.5
			g.draw_texture_rect_region(g.ground_atlas,Rect2(g.screen_pos(Vector2(a+offset,0)),src.size),src)

func draw(g):
	for r in runs:
		if not r.mounted or r.end<g.camera.x-4 or r.left>g.camera.x+965: continue
		var first:=maxi(0,floori((g.camera.x-r.left)/120.0))
		for k in range(first,mini(50,first+10)):
			var q:Vector2=g.screen_pos(Vector2(r.left+k*120,474))
			var variant:int=(k*7+r.id*3)%11
			var top:=209
			if g.stage!=4 and variant in [0,2,3,7,9]:
				top=187 if g.stage==3 else 196
			var src:=Rect2([3,66,74,0,94,105,57,69,88,1,31][variant],top,60,389-top)
			q.y-=209-top
			g.grove.terrain_piece(g,src,q)
			if g.stage!=4 and top==209 and (k+r.id)%4==0:
				g.grove.sprite(g,g.grove.ROOT,q+Vector2(24,-12),k%3==1)
		for j in range(21):
			var p:Dictionary=r.pads[j]
			if p.x<g.camera.x-230 or p.x>g.camera.x+1190: continue
			var pos:Vector2=g.screen_pos(Vector2(p.x,p.y))+Vector2(0,p.bend)
			if j==20 and r.id%count!=count-1: continue
			var half:=floori(p.w*.25)
			if p.edge:
				var begin:=0 if j==0 and r.id%count==0 else -half
				var finish:=0 if j==20 else half
				for x in range(begin,finish,55):
					g.grove.terrain_piece(g,Rect2(40,209,mini(55,finish-x),38),pos+Vector2(x,0))
				continue
			var stem:Rect2=g.grove.STEM[g.stage]
			var y:=pos.y+6
			var bottom:float=g.screen_pos(Vector2(p.x,474)).y
			while y<bottom:
				var length:=minf(stem.size.y,bottom-y)
				g.grove.terrain_piece(g,Rect2(stem.position,Vector2(stem.size.x,length)),Vector2(pos.x-stem.size.x*.5,y))
				y+=length
			if g.stage!=4 and (j+r.id)%3==0:
				g.draw_texture_rect_region(g.CROWNS,Rect2(pos-Vector2(76,85),Vector2(152,124)),Rect2(152*((j/3+r.id)%3 if g.stage==0 else 2 if g.stage==1 else 1),0,152,124),Color(1,1,1,.86))
			var branch:Rect2=g.grove.BRANCH[g.stage]
			for side in [0,1]:
				var src:=Rect2(branch.position+Vector2(side*(branch.size.x-half),0),Vector2(half,branch.size.y))
				g.grove.terrain_piece(g,src,pos+Vector2((side-1)*half,0))
			if g.stage==0:
				# Moss, twigs and small shoots use the original woodland palette.
				var seed_id:int=j*13+r.id*5
				for h in range(2+seed_id%4):
					var x:=((seed_id*7+h*23)%(half*2-12))-half+5
					var tip:=pos+Vector2(x,0)
					var sway:=roundf(sin(g.clock*2+h+seed_id))
					g.pixel(tip+Vector2(0,-3),Vector2(1,4),g.INK)
					g.pixel(tip+Vector2(-2+sway,-4),Vector2(3,2),g.ui_color("leaf"))
					g.pixel(tip+Vector2(1,-2),Vector2(3,1),g.ui_color("green"))
				if seed_id%3!=0:
					var anchor:=pos+Vector2((half-12)*(1 if j%2 else -1),7)
					for h in range(3+seed_id%5):
						var stem_tip:=anchor+Vector2(roundf(sin(g.clock*1.8+seed_id)*h*.4),h*3)
						g.pixel(stem_tip,Vector2(1,3),g.ui_color("green"))
						g.pixel(stem_tip+Vector2(-2 if h%2 else 1,1),Vector2(2,2),g.ui_color("leaf"))
			if r.id!=done or not j in r.seq: continue
			var order:int=r.seq.find(j)
			var color:Color=g.LIME if order<r.got else g.GOLD if order==r.got else g.CREAM
			var center:=pos-Vector2(0,30)
			if order==r.got:
				for h in range(4): g.pixel(center+Vector2(h-4,-22+h+roundf(sin(g.clock*5)*2)),Vector2(9-2*h,1),g.GOLD)
			if r.kind==BLOOM or (r.kind==WEAVE and order%2==1):
				for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]: g.ui_disk(center+v*8,4,color)
			elif order==r.got:
				g.pixel(pos-Vector2(half,1),Vector2(half*2,2),color)
			g.ui_disk(center,8,g.INK)
			g.line_label("+" if order<r.got else str(order+1),center+Vector2(0,4),10,color,1)
		if r.id==done and absf(r.end-g.player.x)<900:
			g.grove.barrier(g,g.screen_pos(Vector2(r.end-70,0)).x,1.0)
			if r.kind==GUARD:
				var seal:Vector2=g.screen_pos(Vector2(r.end-70,330))
				g.ui_disk(seal,13,g.INK)
				g.ui_icon("venom",seal,1,g.UI_POISON_PINK)
				for i in range(5): g.ui_disk(seal+Vector2(i*6-12,17),2,g.UI_POISON_PINK if i<g.venom else g.INK)
	if opening>0 and absf(opened_at-g.player.x)<900:
		g.grove.barrier(g,g.screen_pos(Vector2(opened_at,0)).x,opening/.32)
	if ring>0: g.fx_ring(g.screen_pos(mark),6+(1-ring/.35)*18,g.GOLD,ring/.35)

func hud(g):
	if g.arena_active or g.grove.active or g.grove.travel!="" or g.grove.returned>0: return
	var r:=current()
	if not r.is_empty() and g.player.x>=r.left-100 and g.player.x<r.end:
		if r.kind==GUARD:
			g.panel(Rect2(86,37,308,21))
			var hint:="Encoste na raiz com veneno  >>" if g.poisonous() else "Cace para romper a raiz  %d/5  >>"%g.venom
			g.line_label(hint,Vector2(240,51),10,g.CREAM,1)
			return
		var task:String=["Capture insetos","Pouse na ordem","Língua nas flores","Siga os brotos","", "Use a língua" if needs_lick(r) else "Pouse na base"][r.kind]
		var dx:float=0
		if r.kind!=HUNT: dx=r.targets[r.got].x-g.player.x
		else:
			dx=INF
			for b in r.food:
				if b.alive and absf(b.pos.x-g.player.x)<absf(dx): dx=b.pos.x-g.player.x
		var arrow:=" <<" if dx< -65 else " >>" if dx>65 else ""
		g.panel(Rect2(123,37,234,21))
		g.line_label("%s  %d/%d%s"%[task,r.got,r.need,arrow],Vector2(240,51),10,g.CREAM,1)
	elif pulse>0 and absf(g.player.x-g.grove.entrance())>330:
		g.panel(Rect2(152,38,176,20))
		g.line_label(label,Vector2(240,52),10,g.GOLD,1)
