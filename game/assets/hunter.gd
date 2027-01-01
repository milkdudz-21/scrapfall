extends Node3D

var special=false
var defense=null
var heavy=false
var health=2
var capacity=2
var phase="hunt"
var timer=0.0
var cycle=0.0
var flash=0.0
var target=Vector3.ZERO
var origin=Vector3.ZERO
var waypoint=Vector3.ZERO
var repath=0.0
var chassis
var shell
var cap
var limbs=[]
var claws=[]
var surface=[]
var white=StandardMaterial3D.new()
var rng=RandomNumberGenerator.new()

func setup(model,is_heavy):
 heavy=is_heavy
 capacity=5 if heavy else 2
 health=capacity
 chassis=model.find_child("Chassis",true,false)
 shell=model.find_child("Shell",true,false)
 cap=model.find_child("Cap",true,false)
 for i in (2 if heavy else 4):
  limbs.append(model.find_child("Leg"+str(i),true,false))
 for i in (2 if heavy else 0):
  claws.append(model.find_child("Pincer"+str(i),true,false))
 surface=model.find_children("*","MeshInstance3D",true,false)
 white.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 white.albedo_color=Color("ffe4aca6")
 white.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 rng.seed=int(1000*position.length())+1
 cycle=rng.randf()*TAU

func hit(damage=1):
 var interrupt=phase=="windup"
 health-=damage*(2 if interrupt else 1)
 if interrupt:
  phase="recover"
  timer=.88
 if shell.visible and health<=capacity/2:
  shell.hide()
  get_parent().wreckage(self,true)
 flash=.085
 for mesh in surface: mesh.material_overlay=white
 return health<=0

func tick(dt,arena,p):
 timer-=dt
 repath-=dt
 if flash>0:
  flash-=dt
  if flash<=0:
   for mesh in surface: mesh.material_overlay=null
 var dist=position.distance_to(p)
 var moving=false
 var attack=false
 var lift=0.0
 if phase=="hunt":
  var direct=arena.clear_lane(position,p.move_toward(position,.55 if defense!=null else .32)) if dist<=4.5 else arena.clear_lane(position,p)
  if direct and dist<=(4.5 if heavy else 3.0):
   phase="windup"
   timer=.65 if heavy else .45
   origin=position
   target=p
   if dist>.01: look_at(p)
  else:
   if direct:
    waypoint=p
    repath=0
   elif repath<=0 or waypoint.distance_to(position)<.18:
    waypoint=arena.next_turn(position,p)
    repath=.32
   var dir=position.direction_to(waypoint)
   for peer in arena.bots:
    if peer==self: continue
    var gap=position.distance_to(peer.position)
    if gap<1.85: dir+=peer.position.direction_to(position)*(1.85-gap)*.84
   if dir.length_squared()>.001:
    dir=dir.normalized()
    rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),minf(1,dt*10))
    position=arena.slide_bot(position,dir*dt*(2.7 if heavy else 2.25))
    moving=true
 elif phase=="windup":
  lift=-.12
  if timer<=0:
   phase="strike"
   timer=.28
 elif phase=="strike":
  var t=clampf(1.-timer/.28,0,1)
  var impact=target.move_toward(origin,1.24 if heavy else 1.03)
  position=origin.lerp(impact,t)
  lift=0 if heavy else sin(t*PI)*.94
  if timer<=0:
   attack=target.distance_to(p)<(1.65 if heavy else 1.15)
   phase="recover"
   timer=1.0 if heavy else .8
   repath=0
 elif timer<=0: phase="hunt"
 cycle+=dt*(10 if heavy else 15) if moving else 0
 var gait=1.0 if moving else 0.0
 chassis.position.y=(1.24 if heavy else .69)+lift+abs(sin(cycle))*.072*gait
 cap.position.y=.438+(.15 if phase=="windup" else 0.)
 for j in limbs.size():
  var beat=cycle+(PI if j==1 or j==2 else 0.)
  limbs[j].rotation.x=sin(beat)*gait*(.43 if heavy else .23)
  limbs[j].position.y=(1.123 if heavy else .573)+maxf(0,lift)+maxf(0,cos(beat))*.156*gait
 for j in claws.size():
  var spread=.47 if phase=="windup" else (-.54 if phase=="strike" else sin(cycle)*.09)
  claws[j].rotation.y=spread*(1 if j==0 else -1)
 return attack

func indicators(hud,cam):
 var pt=cam.unproject_position(position+Vector3.UP*(chassis.position.y+1.14))
 var tint=Color("ff8051") if heavy else Color("ff5645")
 var w=76 if heavy else 54
 var left=pt-Vector2(w/2.,0)
 hud.draw_rect(Rect2(left-Vector2(2,2),Vector2(w+4,10)),Color("171920"))
 for i in capacity:
  hud.draw_rect(Rect2(left+Vector2(i*w/float(capacity),0),Vector2(w/float(capacity)-1,6)),tint if i<health else Color("433c41"))
 if phase!="windup" and phase!="strike": return
 var ring=PackedVector2Array()
 for k in 33:
  ring.append(cam.unproject_position(target+Vector3.RIGHT.rotated(Vector3.UP,k*TAU/32.)*(1.65 if heavy else 1.15)))
 hud.draw_colored_polygon(ring,Color(1,.16,.02,.14))
 hud.draw_polyline(ring,Color("ffe18d"),2,true)
 if heavy:
  hud.draw_dashed_line(cam.unproject_position(origin),cam.unproject_position(target),Color("ffc55e"),4,9)


