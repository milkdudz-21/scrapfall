extends RefCounted
const RANGE=8.0
const U=Vector3.UP
const SEAMS=[Vector3(-5,0,-7),Vector3(-17,0,4),Vector3(16,0,-8),Vector3(13,0,20),Vector3(-16,0,-21)]
var kit=true
var supply=0
var demand=0
var online=false
var link
var owner:
 get: return link.get_ref()
var message=""

func mount(builder):
 link=weakref(builder)
 for p in SEAMS:
  for i in 9:
   var offset=Vector3.RIGHT.rotated(U,i*2.4)*(.24+.076*i)
   var rock=owner.game.part(owner.game,p+offset+U*.13,Vector3(.35,.29,.38),"803d28")
   rock.rotation.y=i
   owner.game.part(rock,U*.16,Vector3(.23,.055,.21),"42fff4")

func setup(u,model):
 u.next=0
 u.inputs=0
 u.enabled=true
 u.rounds=30
 u.cargo=0
 u.progress=0.
 u.rotor=model.find_child("Rotor",true,false)
 u.free=false
 u.phase=0.
 u.neighbors=[]
 u.blocked=false

func network():
 supply=0
 demand=0
 for u in owner.units:
  u.neighbors.clear()
  u.inputs=0
  u.blocked=false
  if u.kind==2 and u.enabled: supply+=12*u.tier
  if u.kind>=3: demand+=4
 for u in owner.units:
  if u.kind<3: continue
  for v in owner.units:
   if v.kind!=(4 if u.kind==3 else 0): continue
   if u.pos.distance_squared_to(v.pos)<=RANGE*RANGE:
    u.neighbors.append(weakref(v.body))
    v.inputs+=1
 online=supply>0 and supply>=demand

func deliver(u):
 var receiver=null
 var count=u.neighbors.size()
 for i in count:
  var idx=(u.next+i)%count
  var body=u.neighbors[idx].get_ref()
  if body==null: continue
  var v=body.get_meta("unit")
  if not v.enabled: continue
  if u.kind==3:
   if v.cargo: continue
   v.cargo=1
   v.progress=0.
   u.next=(idx+1)%count
   return true
  if v.rounds<=54 and (receiver==null or v.rounds<receiver.rounds): receiver=v
 if receiver==null: return false
 receiver.rounds+=6
 return true

func coverage(center,kind):
 if kind not in [0,3,4]: return
 var g=owner.game
 var ring=PackedVector2Array()
 for i in 81:
  ring.append(g.cam.unproject_position(center+Vector3.RIGHT.rotated(U,i*TAU/80.)*RANGE))
 g.hud.draw_colored_polygon(ring.slice(0,80),Color("3dfddd14"))
 g.hud.draw_polyline(ring,Color("76ffe7ca"),2,true)
 var links=0
 for v in owner.units:
  if center.distance_to(v.pos)>RANGE: continue
  if not ((kind==4 and v.kind in [0,3]) or (kind in [0,3] and v.kind==4)): continue
  var a=g.cam.unproject_position(center+U*.35)
  var b=g.cam.unproject_position(v.pos+U*.35)
  var color=Color("ffbd49") if kind==0 or v.kind==0 else Color("53ffe2")
  g.hud.draw_line(a,b,Color("13252b"),5,true)
  g.hud.draw_dashed_line(a,b,color,3,9)
  g.hud.draw_circle(b,5,color)
  links+=1
 g.hud.draw_rect(Rect2(24,254,345,39),Color("0c171ef5"))
 g.label_at(Vector2(45,280),"8 m   /   %d links"%links,16)
 g.label_at(Vector2(196,280),"Ore",16,Color("53ffe2"))
 g.label_at(Vector2(252,280),"Ammo",16,Color("ffbd49"))

func tick(dt):
 if not online:
  if owner.game.progress.profile.spindles>0:
   for u in owner.units:
    if u.kind==3 and u.enabled and u.progress>0 and u.progress<1:
     u.progress=minf(1.,u.progress+dt*.5*u.tier)
     u.rotor.rotate_y(dt*3*u.tier)
  return
 for u in owner.units:
  if u.kind<2 or not u.enabled: continue
  if u.kind==4 and u.cargo==0: continue
  if u.progress<1.:
   u.phase+=dt*u.tier*3
   if u.kind==4: u.rotor.position.y=sin(u.phase*3)*.145
   else: u.rotor.rotation.y=u.phase
  if u.kind==2: continue
  u.progress=minf(1.,u.progress+dt*.5*u.tier)
  if u.progress>=1.:
   u.blocked=not deliver(u)
   if not u.blocked:
    u.progress=0.
    u.cargo=0

func status(u):
 if u.kind==0: return "%d / 60   ROUNDS"%u.rounds if u.rounds else "EMPTY"
 if u.kind==1: return ""
 if u.kind>=3 and not u.enabled: return "JAMMED   F"
 if u.kind==2: return "+%d MW"%(12*u.tier) if u.enabled else "OFF"
 if not online:
  if u.kind==3 and u.progress>0 and owner.game.progress.profile.spindles: return "BUFFERED" if u.progress>=1 else "RESERVE"
  return "NO POWER"
 if u.kind==4 and not u.inputs and not u.cargo: return "NO DRILL"
 if not u.neighbors: return "NO FACTORY" if u.kind==3 else "NO TURRET"
 if u.blocked: return "OUTPUT FULL"
 if u.kind==4 and not u.cargo: return "NEED ORE"
 return ("MINE " if u.kind==3 else "PACK ")+str(int(u.progress*100))+"%"

func deploy():
 if not kit: return
 var plan=[[2,-4,-10],[3,-5,-7],[4,0,-7],[0,5,-7],[0,4,-9]]
 var b=owner
 if b.game.player.position.length()>4:
  message="Move near spawn"
  return
 var old=[b.kind,b.turns,b.pos,b.half]
 b.turns=3
 message=""
 for row in plan:
  b.kind=row[0]
  b.pos=Vector3(row[1],0,row[2])
  b.half=Vector3(1,0,1)
  var issue=b.validate(true)
  if issue!="":
   message="Kit blocked: "+issue
   break
 if message=="":
  kit=false
  for row in plan:
   b.kind=row[0]
   b.pos=Vector3(row[1],0,row[2])
   b.half=Vector3(1,0,1)
   b.construct(true)
  b.game.mix.cue("pickup",-12.,.9)
 b.kind=old[0]
 b.turns=old[1]
 b.pos=old[2]
 b.half=old[3]

