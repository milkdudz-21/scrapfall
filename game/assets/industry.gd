extends RefCounted
# Connected belts move one item per tile. A full receiver leaves cargo at the exit.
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

func setup(u,turns,model):
 u.dir=Vector3.FORWARD.rotated(U,turns*PI/2).round()
 u.enabled=true
 u.rounds=30
 u.cargo=0
 u.item=null
 u.progress=0.
 u.rotor=model.find_child("Rotor",true,false)
 u.free=false
 u.phase=0.
 u.neighbors=[]
 u.blocked=false

func touches(a,b):
 var d=(a.pos-b.pos).abs()-a.half-b.half
 return (d.x==0 and d.z<0) or (d.z==0 and d.x<0)

func network():
 supply=0
 demand=0
 for u in owner.units:
  u.neighbors.clear()
  if u.kind==2 and u.enabled: supply+=12*u.tier
  demand+=[0,0,0,4,4,0][u.kind]
  if u.kind<3: continue
  for v in owner.units:
   if v==u or not touches(u,v): continue
   if u.kind==5:
    if (v.kind==0 and (v.pos-u.pos).dot(u.dir)>-1) or (v.kind in [4,5] and (v.pos-u.pos).dot(u.dir)>.9):
     u.neighbors.append(weakref(v.body))
   elif v.kind==5 and (v.pos-u.pos).dot(v.dir)>.9:
    u.neighbors.append(weakref(v.body))
 online=supply>0 and supply>=demand

func load_tile(u,type):
 u.cargo=type
 u.progress=0.
 u.item=owner.game.part(u.body,U*.47,Vector3(.5,.33,.45),"803d28" if type==1 else "29303b")
 if type==1:
  u.item.rotation.y=.52
  owner.game.part(u.item,U*.18,Vector3(.27,.07,.23),"42fff4")
 else:
  for i in 3: owner.game.part(u.item,Vector3(i*.14-.14,.19,0),Vector3(.09,.08,.34),"ffde61")
 move_item(u)

func move_item(u):
 u.item.position=U*.47+u.dir*(u.progress-.5)

func deliver(u,type):
 var receiver=null
 for ref in u.neighbors:
  var body=ref.get_ref()
  if body==null: continue
  var v=body.get_meta("unit")
  if v.kind==0:
   if type==2 and v.rounds<=54 and (receiver==null or receiver.kind!=0 or v.rounds<receiver.rounds): receiver=v
  elif v.enabled and v.cargo==0 and (v.kind==5 or type==1) and receiver==null:
   receiver=v
 if receiver==null: return false
 if receiver.kind==0: receiver.rounds+=6
 elif receiver.kind==4:
  receiver.cargo=1
  receiver.progress=0.
 else: load_tile(receiver,type)
 return true

func tick(dt):
 if not online: return
 for u in owner.units:
  if u.kind<2 or not u.enabled: continue
  if u.kind==5:
   if u.cargo==0: continue
   u.progress=minf(1.,u.progress+dt*(1.5+.5*u.tier))
   move_item(u)
   if u.progress>=1.:
    u.blocked=not deliver(u,u.cargo)
    if not u.blocked:
     u.item.queue_free()
     u.item=null
     u.cargo=0
   continue
  if u.kind==4 and u.cargo==0: continue
  if u.progress<1.:
   u.phase+=dt*u.tier*3
   if u.kind==4: u.rotor.position.y=sin(u.phase*3)*.145
   else: u.rotor.rotation.y=u.phase
  if u.kind==2: continue
  u.progress=minf(1.,u.progress+dt*.5*u.tier)
  if u.progress>=1.:
   u.blocked=not deliver(u,1 if u.kind==3 else 2)
   if not u.blocked:
    u.progress=0.
    u.cargo=0

func status(u):
 if u.kind==0: return "%d / 60   ROUNDS"%u.rounds if u.rounds else "EMPTY"
 if u.kind==1: return ""
 if u.kind==5 and not u.enabled: return "JAMMED   F"
 if u.kind==2: return "+%d MW"%(12*u.tier) if u.enabled else "OFF"
 if not online: return "NO POWER"
 if u.blocked: return "BLOCKED"
 if u.kind==5: return ["","ORE","AMMO"][u.cargo]
 if u.kind==4 and not u.cargo: return "NEED ORE"
 return ("MINE " if u.kind==3 else "PACK ")+str(int(u.progress*100))+"%"

func deploy():
 if not kit: return
 var plan=[[2,-4,-10],[3,-5,-7],[4,0,-7],[0,5,-7],[0,4,-9]]
 for x in [-3.5,-2.5,-1.5,1.5,2.5,3.5]: plan.append([5,x,-7.5])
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
  b.half=Vector3(.5,0,.5) if b.kind==5 else Vector3(1,0,1)
  var issue=b.validate(true)
  if issue!="":
   message="Kit blocked: "+issue
   break
 if message=="":
  kit=false
  for row in plan:
   b.kind=row[0]
   b.pos=Vector3(row[1],0,row[2])
   b.half=Vector3(.5,0,.5) if b.kind==5 else Vector3(1,0,1)
   b.construct(true)
  b.game.mix.cue("pickup",-12.,.9)
 b.kind=old[0]
 b.turns=old[1]
 b.pos=old[2]
 b.half=old[3]

