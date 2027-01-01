extends "res://assets/hunter.gd"
var role=""
var action=""
var parts=[]
var radius=0.
var pair=0
var game
var mark=null
var old_stage=0
var stage=0
var buried=false

func configure(g,model,name_id):
 special=true
 game=g
 role=name_id
 capacity={"Sentinel":6,"Saboteur":7,"Excavator":160}[role]
 health=capacity
 heavy=role=="Excavator"
 chassis=model.find_child("Chassis",true,false)
 surface=model.find_children("*","MeshInstance3D",true,false)
 white.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 white.albedo_color=Color("ffe4aca6")
 white.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 for id in ["Bit-1","Bit1","Shutter-1","Shutter1","Emitter","Reel"]:
  var mesh=model.find_child(id,true,false)
  if mesh: parts.append(mesh)

func hit(damage=1):
 if buried: return false
 var interrupt=not heavy and phase=="windup"
 health-=damage*(2 if interrupt or (heavy and phase=="recover") else 1)
 if interrupt: rest(2.)
 flash=.08
 for mesh in surface: mesh.material_overlay=white
 return health<=0

func rest(seconds):
 phase="recover"
 timer=seconds
 repath=0
 buried=false
 chassis.show()

func face(p):
 if position.distance_to(p)>.05: look_at(p)

func follow(p,dt,speed):
 if repath<=0 or waypoint.distance_to(position)<.15:
  waypoint=p if game.clear_lane(position,p) else game.next_turn(position,p)
  repath=.26
 face(waypoint)
 position=game.slide_bot(position,position.direction_to(waypoint)*speed*dt)

func lock_on(p,move,delay,size):
 action=move
 origin=position
 target=p
 phase="windup"
 timer=delay
 radius=size
 face(p)

func pulse(p):
 var end=target
 var dir=origin.direction_to(target)
 if dir.length_squared()<.1: dir=Vector3.FORWARD
 end=origin+dir*12
 var ray=PhysicsRayQueryParameters3D.create(origin+Vector3.UP,end+Vector3.UP)
 ray.exclude=[game.player.get_rid()]
 var hit_info=game.get_world_3d().direct_space_state.intersect_ray(ray)
 if hit_info:
  end=hit_info.position-Vector3.UP
  if hit_info.collider.has_meta("unit"): game.builder.harm(hit_info.collider.get_meta("unit"),18,end)
 var a=origin+Vector3.UP*1.9
 var b=end+Vector3.UP*.76
 var shot=game.part(game,(a+b)*.5,Vector3(.09,.09,a.distance_to(b)),"ff4214")
 shot.look_at(b)
 game.shots.append([shot,.15])
 game.mix.cue("shot",-13.,.65)
 rest(1.8)
 return Geometry3D.get_closest_point_to_segment(p,origin,end).distance_to(p)<.69

func impact(at,size):
 game.scatter(at+Vector3.UP,24,false)
 game.mix.cue("blast",-9.,.58)
 for i in 14:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/14.)
  game.weather.puff(at+dir*.55,dir*3.+Vector3.UP,.94,2.,false)
 for u in game.builder.units.duplicate():
  if (u.pos-at).length()<size+.7: game.builder.harm(u,45,at)

func advance(dt,p):
 timer-=dt
 repath-=dt
 if flash>0:
  flash-=dt
  if flash<=0:
   for mesh in surface: mesh.material_overlay=null
 if heavy:
  for i in 2:
   parts[i].rotate_z(dt*(2 if phase=="recover" else 11))
   parts[2+i].position.x=(2*i-1)*(.68 if phase=="recover" else .27)
 elif role=="Saboteur": parts[0].rotate_x(dt*(14 if phase=="windup" else 2))
 if phase=="recover":
  if timer<=0: phase="hunt"
  return false
 if phase=="hunt":
  var dist=p.distance_to(position)
  if role=="Sentinel":
   if dist<11 and game.clear_lane(position,p): lock_on(p,"PULSE",1.2,.68)
   else: follow(p,dt,2.35)
  elif role=="Saboteur":
   var nearest=INF
   mark=null
   for u in game.builder.units:
    if u.kind not in [3,4] or not u.enabled: continue
    var d=position.distance_to(u.pos)
    if d<nearest:
     nearest=d
     mark=u
   var goal=p
   if mark!=null:
    var side=Vector3.RIGHT
    var distance=INF
    for axis in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
     var point=mark.pos+axis*1.55
     if game.passable(point) and point.distance_to(position)<distance:
      distance=point.distance_to(position)
      side=axis
    if distance<INF: goal=mark.pos+side*1.55
    else: mark=null
   if mark!=null and position.distance_to(mark.pos)<2.5: lock_on(mark.pos,"JAM",2.,1.72)
   elif mark==null and position.distance_to(goal)<1.65: lock_on(goal,"JAM",2.,1.72)
   else: follow(goal,dt,3.4)
  else:
   stage=1 if health>capacity*.7 else (2 if health>capacity*.35 else 3)
   if stage==3 and old_stage!=3:
    pair=2
    buried=true
    chassis.hide()
    lock_on(p,"BREACH",1.2,2.75)
    old_stage=3
   elif stage>=2 and old_stage!=2 and dist<5.:
    lock_on(position,"SLAM",1.6,5.)
    old_stage=2
   elif dist<=12. and (game.clear_lane(position,p) or (dist<7 and game.builder.blocks(position.move_toward(p,1.1)))):
    lock_on(p,"CHARGE",1.4,1.75)
    old_stage=1
   else: follow(p,dt,3.7)
  return false
 if phase=="strike":
  position=origin.lerp(target,clampf(1.-timer/.52,0,1))
  if timer>0: return false
  impact(position,2.)
  rest(2.)
  return Geometry3D.get_closest_point_to_segment(p,origin,target).distance_to(p)<radius
 if action=="PULSE" and timer>.4:
  target=p
  face(p)
 if timer>0: return false
 if action=="PULSE": return pulse(p)
 if action=="JAM":
  rest(1.5)
  if mark!=null and mark in game.builder.units:
   mark.enabled=false
   mark.hp=maxi(1,mark.hp-25)
   game.scatter(target,12,false)
   game.mix.cue("blast",-12.,.7)
  return mark==null and p.distance_to(target)<radius
 if action=="CHARGE":
  phase="strike"
  timer=.52
  for i in range(1,65):
   var point=origin.lerp(target,i/64.)
   if not game.passable(point):
    target=origin.lerp(target,(i-1)/64.)
    break
  return false
 var struck=p.distance_to(target)<radius
 impact(target,radius)
 if action=="BREACH":
  if game.passable(target): position=target
  pair-=1
  if pair>0:
   lock_on(p,"BREACH",1.2,2.75)
   return struck
  rest(3.)
 else: rest(2.5)
 return struck

func indicators(hud,cam):
 var at=cam.unproject_position(position+Vector3.UP*2.75)
 if not heavy:
  game.label_at(at-Vector2(44,5),role.to_upper(),14,Color("ffcc83"))
  hud.draw_rect(Rect2(at-Vector2(40,0),Vector2(80,6)),Color.BLACK)
  hud.draw_rect(Rect2(at-Vector2(40,0),Vector2(80.*health/capacity,6)),Color("ff6342"))
 else:
  hud.draw_rect(Rect2(345,17,590,55),Color("11171ff5"))
  hud.draw_rect(Rect2(345,64,590.*maxi(health,0)/capacity,8),Color("ff733d"))
  game.label_at(Vector2(362,47),"EXCAVATOR    %d / %d     •     "%[health,capacity]+("CORE OPEN   ×2" if phase=="recover" else ("TRACKING" if phase=="hunt" else action)),18,Color("ffcd80"))
 if phase not in ["windup","strike"]: return
 var c=cam.unproject_position(target)
 var a=cam.unproject_position(origin)
 if action in ["PULSE","CHARGE"]:
  if action=="PULSE": c=cam.unproject_position(origin+origin.direction_to(target)*12.)
  var width=3 if action=="PULSE" else 12
  if action=="CHARGE" and target.distance_to(origin)>.1:
   var side=origin.direction_to(target).cross(Vector3.UP)*radius
   var lane=PackedVector2Array()
   for corner in [origin+side,target+side,target-side,origin-side]: lane.append(cam.unproject_position(corner))
   hud.draw_colored_polygon(lane,Color("ff491434"))
   hud.draw_line(lane[0],lane[1],Color("ffb747"),2)
   hud.draw_line(lane[2],lane[3],Color("ffb747"),2)
  hud.draw_line(a,c,Color("ff4125aa"),width,true)
  hud.draw_dashed_line(a,c,Color("ffdf8e"),3,10)
 var ring=PackedVector2Array()
 for k in 49:
  ring.append(cam.unproject_position(target+Vector3.RIGHT.rotated(Vector3.UP,k*TAU/48.)*radius))
 hud.draw_colored_polygon(ring,Color("ff370938"))
 hud.draw_polyline(ring,Color("ffb747"),3,true)
 if phase=="windup":
  var warn=(cam.unproject_position(target)+Vector2(-49,-19)).clamp(Vector2(10,46),Vector2(1140,665))
  hud.draw_rect(Rect2(warn-Vector2(7,20),Vector2(133,27)),Color("271716df"))
  game.label_at(warn,action+" %.1f"%timer,16,Color("fff2b6"))
