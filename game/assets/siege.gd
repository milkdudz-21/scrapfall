extends RefCounted
var g
var active=false
var wave=0
var prep=18.
var pending=[]
var spawn_in=0.
var lane=0
var level=1
var spindle
var taken=false
var boss_down=false
const LANES=["EAST","NORTH","WEST","SOUTH"]
const ALERT=["DETECTED","LOCATED","TARGETED","HOSTILE","SIEGE","EXTERMINATION","OVERLOAD"]

func start(game):
 g=game
 active=true
 for b in g.bots: b.queue_free()
 g.bots.clear()
 for cell in g.cells: cell.queue_free()
 g.cells.clear()
 g.state=""
 g.zoom=15
 g.camera()
 g.bench.stock=Vector3i(5,1,1)

func threat(kind=-1):
 var load_points=0
 var demand=g.builder.line.demand
 var supply=g.builder.line.supply
 if kind>=0:
  load_points=[3,1,2,3,3][kind]
  if kind==2: supply+=12
  if kind in [3,4]: demand+=4
 for u in g.builder.units:
  load_points+=[3,1,2,3,3][u.kind]+u.tier-1
 if supply>=demand: load_points+=demand
 return mini(7,1+floori(mini(10,wave+(1 if prep>0 else 0))*.4)+floori(load_points/14.))

func begin_wave():
 wave+=1
 level=threat()
 prep=0.
 spawn_in=0.
 if wave==10:
  pending.append("Excavator")
  return
 if wave>=5: pending.append("Sentinel")
 if wave>=7: pending.append("Saboteur")
 for i in 2+wave+level-1:
  pending.append("Scrapper" if wave==1 or i%3==0 else "Crawler")

func spawn_enemy(role,p):
 if role in ["Scrapper","Crawler"]: return g.crawler(p,role=="Scrapper")
 var b=preload("res://assets/siege_bot.gd").new()
 g.add_child(b)
 b.position=p
 b.configure(g,g.place(role,Vector3.ZERO,0,1.,b),role)
 g.bots.append(b)
 return b

func drop_part(p):
 boss_down=true
 spindle=g.part(g,p+Vector3.UP*.65,Vector3(.35,1.1,.35),g.GOLD,1)
 for i in [-1,0,1]: g.part(spindle,Vector3.UP*i*.38,Vector3(.41,.12,.41),g.ICE,1)

func step(dt):
 if boss_down:
  if not taken:
   spindle.rotate_y(dt*2)
   if g.player.position.distance_to(spindle.position)<1.95:
    taken=true
    spindle.queue_free()
    g.mix.cue("pickup",-10.,1.22)
  elif g.player.position.distance_to(g.beacon)<1.9:
   g.state="Siege cleared"
   g.mix.cue("pickup",-9.,.8)
  return
 if prep>0:
  prep-=dt
  if prep<=0: begin_wave()
  return
 if pending.is_empty():
  if g.bots.is_empty():
   if wave%3==0: g.progress.grant(1,"Wave secured")
   prep=16.
   lane=(lane+3)%4
   g.hp=mini(100,g.hp+20)
   g.bench.stock+=Vector3i(2,1,0)
   g.mix.cue("pickup",-11.,1.)
  return
 spawn_in-=dt
 if spawn_in>0 or g.bots.size()>=12: return
 for i in 48:
  var a=lane*PI/2+g.progress.game_rng.randf_range(-.55,.55)+(PI if i>22 else 0.)
  var pos=(g.player.position+Vector3.RIGHT.rotated(Vector3.UP,a)*g.progress.game_rng.randf_range(10,15)).clamp(Vector3(-29,0,-29),Vector3(29,0,29))
  if g.player.position.distance_to(pos)<8 or not g.passable(pos): continue
  if not g.bots.all(func(b):return b.position.distance_to(pos)>1.7): continue
  spawn_enemy(pending.pop_front(),pos)
  spawn_in=maxf(.45,1.6-.12*level)
  break

func draw():
 var title="WAVE %02d / 10    •    %d LEFT"%[wave,g.bots.size()+pending.size()]
 if prep>0: title="PREP %02ds   •   %s   •   N"%[ceili(prep),LANES[lane]]
 if boss_down: title="RETURN TO RING" if taken else "GET DRIVE SPINDLE"
 g.label_at(Vector2(40,53),title,17,Color("ffb044"))
 var value=threat() if prep>0 else level
 g.label_at(Vector2(40,83),"THREAT %d   /   "%value+ALERT[value-1],16)
 var focus=g.beacon
 var tag="HOME"
 if boss_down and not taken:
  focus=spindle.position
  tag="SPINDLE"
 elif not boss_down:
  if g.bots.is_empty(): return
  var dist=INF
  for bot in g.bots:
   var d=bot.position.distance_to(g.player.position)
   if d<dist:
    dist=d
    focus=bot.position
  if Rect2(60,95,1150,535).has_point(g.cam.unproject_position(focus)): return
  tag="FOE %dm"%roundi(dist)
 var loc=g.cam.unproject_position(focus).clamp(Vector2(104,190),Vector2(1150,590))
 g.hud.draw_circle(loc,7,Color("ffaf41"))
 g.label_at(loc-Vector2(32,15),tag,16)
