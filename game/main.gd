extends Node3D
const U=Vector3.UP
const DARK="29303b"
const GOLD="f49a25"
const ICE="42fff4"
const WHITE="ffe3b8"
const RED="b83823"
var cam=Camera3D.new()
var player=CharacterBody3D.new()
var suit=Node3D.new()
var hud=Control.new()
var mats={}
var obstacles=[]
var cells=[]
var bots=[]
var legs=[]
var torso:Node3D
var muzzle_node:Node3D
var gun:Node3D
var rig:Node3D
var kick=0.0
var scenery={}
func place(asset:String,pos:Vector3,yaw=0.0,factor=1.0,parent=self):
 if not scenery.has(asset):
  scenery[asset]=load("res://assets/"+asset+".glb")
 var obj=scenery[asset].instantiate()
 parent.add_child(obj)
 obj.position=pos
 obj.rotation.y=yaw
 obj.scale=Vector3.ONE*factor
 return obj

var beacon=Vector3(0,0,3)
var angle=0.55
var zoom=9.8
var energy=100.0
var hp=100
var dash=0.0
var momentum=Vector3.ZERO
var cool=0.0
var immune=0.0
var spawn=4.0
var elapsed=0.0
var state="Deploy"
var aim=Vector3.RIGHT
var pad=false
var kills=0
var shots=[]
var walk=0.0
var test=OS.get_cmdline_user_args().has("--verify")
var frame=0
var mix=preload("res://assets/mix.gd").new()
var audio_test=OS.get_cmdline_user_args().has("--audio-test")
var recorder=AudioEffectCapture.new()
var audio_time=0.0
var test_events=0
var weather=preload("res://assets/weather.gd").new()
var wind_test=OS.get_cmdline_user_args().has("--wind-test")

func part(parent,pos,size,col,kind=0):
 var obj=MeshInstance3D.new()
 var mesh
 if kind==0:
  mesh=BoxMesh.new()
  mesh.size=size
 else:
  mesh=CylinderMesh.new()
  mesh.radial_segments=10
  mesh.bottom_radius=size.x
  mesh.top_radius=size.z
  mesh.height=size.y
 if not mats.has(col):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(col)
  m.roughness=0.85
  if col in [ICE,"ff4214","ffde61"]:
   m.emission_enabled=true
   m.emission=Color(col)
   m.emission_energy_multiplier=2
  mats[col]=m
 obj.mesh=mesh
 obj.material_override=mats[col]
 parent.add_child(obj)
 obj.position=pos
 return obj

func collision(body,pos,size):
 var node=CollisionShape3D.new()
 var box=BoxShape3D.new()
 box.size=size
 node.shape=box
 body.add_child(node)
 node.position=pos

func block(p,size,col):
 var body=StaticBody3D.new()
 add_child(body)
 body.position=p
 collision(body,U*size.y/2,size)
 part(body,U*size.y/2,size,col)
 obstacles.append(body)
 return body

func _ready():
 seed(264)
 add_child(weather)
 add_child(mix)
 if audio_test:
  recorder.buffer_length=32.0
  AudioServer.add_bus_effect(0,recorder)

 if test:
  var license_file=FileAccess.open("user://Godot.txt",FileAccess.WRITE)
  license_file.store_string(Engine.get_license_text())
 var sky=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("e8b184")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("a4adf9")
 env.ambient_light_energy=0.54
 env.ssao_enabled=true
 env.ssao_radius=1.3
 env.ssao_intensity=3
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure=0.91
 env.tonemap_white=4.0
 env.glow_enabled=true
 env.glow_intensity=0.45
 sky.environment=env
 add_child(sky)
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-34,48,0)
 sun.light_color=Color("ffdfab")
 sun.light_energy=1.58
 sun.shadow_enabled=true
 sun.shadow_blur=0.65
 sun.shadow_normal_bias=0.5
 sun.directional_shadow_max_distance=50
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.current=true
 var sand=part(self,-U*0.15,Vector3(140,0.3,140),"cc774b")
 var surface=ShaderMaterial.new()
 surface.shader=load("res://assets/sand.gdshader")
 sand.material_override=surface
 for i in 540:
  var point=Vector3(randf_range(-32,32),0,randf_range(-32,32))
  if point.distance_to(beacon)>2.4 and point.length()>1.6:
   place("Talus",point,randf()*TAU,randf_range(0.2,1.02))
 for i in 4:
  var dir=Vector3.RIGHT.rotated(U,i*PI/2)
  block(dir*32,Vector3(2,1,66) if i%2==0 else Vector3(66,1,2),"95402e")
  for j in 19:
   var p=dir*33+dir.cross(U)*(j*3.8-33)
   place("Mesa",p,randf()*TAU,randf_range(1.1,1.5))
   place("Mesa",p+dir*5,randf()*TAU,2.7)
 for p in [Vector3(-5,0,1),Vector3(6,0,-4),Vector3(7,0,8),Vector3(-10,0,-9),Vector3(-8,0,10),Vector3(1,0,-12),Vector3(-23,0,6),Vector3(20,0,15),Vector3(18,0,-19),Vector3(-22,0,-17),Vector3(-14,0,24),Vector3(8,0,23),Vector3(0,0,-24),Vector3(25,0,-3)]:
  var base=block(p,Vector3(3,1.45,2),DARK)
  base.get_child(1).hide()
  for i in [-1,1]:
   place("Talus",p+Vector3(i*1.47,0,.81),i,1.23)
  if p.x==-5 or p.z==8 or p.x==-10:
   place("Salvager",p)
  else:
   place("Mesa",p-Vector3(.4,.19,0),.24,.63)
   for n in 3:
    place("Rib",p+Vector3(-0.85,0,n*.72-.72),0,1.12)
   place("Talus",p+Vector3(1,0,0),1.6,1.9)
 for i in 12:
  var a=i*TAU/12
  var marker=beacon+Vector3.RIGHT.rotated(U,a)*1.88
  part(self,marker+U*.106,Vector3(.33,.1,.68),DARK).rotation.y=a
  part(self,marker+U*.168,Vector3(.16,.04,.36),GOLD if i%3 else ICE).rotation.y=a
 for i in 3:
  part(self,beacon+U*(0.03+i*0.055),Vector3(1.95-i*0.23,0.08,1.95-i*0.23),[DARK,ICE,DARK][i],1)
 for i in 8:
  var a=i*PI/4
  part(self,beacon+Vector3.RIGHT.rotated(U,a)*1.29+U*0.2,Vector3(0.32,0.07,0.35),GOLD).rotation.y=a
 for p in [Vector3(3,0,0),Vector3(-20,0,-12),Vector3(22,0,6),Vector3(-9,0,21),Vector3(8,0,-22)]:
  var c=part(self,p+U*0.85,Vector3(0.44,0.86,0.44),DARK,1)
  for h in [-0.31,0,0.31]:
   part(c,U*h,Vector3(0.46,0.12,0.46),ICE,1)
  part(c,U*0.48,Vector3(0.32,0.14,0.32),GOLD,1)
  cells.append(c)
 add_child(player)
 player.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
 collision(player,U,Vector3(0.8,2,0.8))
 player.add_child(suit)
 rig=place("Engineer",Vector3.ZERO,0,1.0,suit)
 torso=rig.find_child("Torso",true,false)
 gun=rig.find_child("Rifle",true,false)
 muzzle_node=rig.find_child("Muzzle",true,false)
 bench.mount(self)
 for suffix in ["L","R"]:
  legs.append([rig.find_child("Hip"+suffix,true,false),rig.find_child("Shin"+suffix,true,false)])
 for x in [-1,1]:
  for z in [-1,1]:
   var scrap=block(Vector3(12*x,0,12*z),Vector3(3,0.9,2),"803d28")
   for j in 3:
    part(scrap,Vector3(j-1,1.36,0),Vector3(0.27,1.52,1.71),"b65934").rotation.x=0.35
   part(scrap,U*1.29,Vector3(3.4,0.31,1.4),DARK)
 progress.mount(self)
 builder.mount(self)
 fx_rng.seed=73
 prepare_paths()
 crawler(Vector3(-2,0,-5),true)
 crawler(Vector3(6,0,2))
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hud.draw.connect(draw_hud)
 camera()

var progress=preload("res://assets/progress.gd").new()
var progress_test=OS.get_cmdline_user_args().has("--progress-test")
var builder=preload("res://assets/construction.gd").new()
var tier_test=OS.get_cmdline_user_args().has("--tier-test")
var siege=preload("res://assets/siege.gd").new()
var siege_test=OS.get_cmdline_user_args().has("--siege-test")
var factory_test=OS.get_cmdline_user_args().has("--factory-test")
var build_test=progress_test or siege_test or factory_test or tier_test or OS.get_cmdline_user_args().has("--build-test")
var paths=AStarGrid2D.new()
var debris=[]
var loot=[]
var bench=preload("res://assets/workbench.gd").new()
var arrivals=0
var fx_rng=RandomNumberGenerator.new()

func prepare_paths():
 paths.region=Rect2i(-61,-61,123,123)
 paths.cell_size=Vector2(.5,.5)
 paths.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 paths.update()
 for x in range(-61,62):
  for z in range(-61,62):
   paths.set_point_solid(Vector2i(x,z),not passable(Vector3(x*.5,0,z*.5)))


func refresh_paths(p):
 # Largest footprint plus clearance fits within two metres.
 var cx=roundi(p.x*2)
 var cz=roundi(p.z*2)
 for x in range(maxi(cx-4,-61),mini(cx+5,62)):
  for z in range(maxi(cz-4,-61),mini(cz+5,62)):
   paths.set_point_solid(Vector2i(x,z),not passable(Vector3(x*.5,0,z*.5)))

func passable(p):
 if builder.blocks(p): return false
 if maxf(abs(p.x),abs(p.z))>30.5: return false
 for body in obstacles:
  var offset=p-body.position
  if abs(offset.x)<2 and abs(offset.z)<1.5: return false
 return true

func clear_lane(a,b):
 for i in range(1,ceili(a.distance_to(b)*5)+1):
  if not passable(a.move_toward(b,i*.2)): return false
 return true

func slide_bot(p,step):
 var q=p+step
 if passable(q): return q
 q.z=p.z
 if passable(q): return q
 q=Vector3(p.x,0,p.z+step.z)
 return q if passable(q) else p

func next_turn(a,b):
 var start=Vector2i(roundi(a.x*2),roundi(a.z*2))
 var end=Vector2i(clampi(roundi(b.x*2),-61,61),clampi(roundi(b.z*2),-61,61))
 var route=paths.get_point_path(start,end,true)
 if route.size()<2: return a
 var pt=route[1]
 # Round corners only after the center reaches the clear grid edge.
 if not clear_lane(a,Vector3(pt.x,0,pt.y)):
  pt=route[0]
 return Vector3(pt.x,0,pt.y)

func crawler(pos,heavy=false):
 var bot=preload("res://assets/hunter.gd").new()
 add_child(bot)
 bot.position=pos
 bot.setup(place("Scrapper" if heavy else "Crawler",Vector3.ZERO,0,1.,bot),heavy)
 bots.append(bot)
 return bot

func scatter(p,count,metal):
 for i in count:
  var velocity=Vector3(fx_rng.randf_range(-1,1),fx_rng.randf_range(.2,1.4),fx_rng.randf_range(-1,1))*(3.2 if metal else 5.)
  var obj=part(self,p,Vector3(.27,.12,.19) if metal else Vector3(.038,.038,.31),[RED,DARK,GOLD][i%3] if metal else "ffde61")
  obj.look_at(p+velocity)
  debris.append([obj,velocity,1.15 if metal else .2,metal])

func salvage(p,amount):
 var item=part(self,p+U*.29,Vector3(.26,.18,.26),GOLD,1)
 part(item,U*.105,Vector3(.155,.052,.155),DARK,1)
 part(item,U*.158,Vector3(.065,.067,.065),"ffde61",1)
 for j in (3 if amount==3 else 1):
  part(item,U*(.23+j*.075),Vector3(.29,.059,.21),WHITE if amount==3 else ICE)
 loot.append([item,amount,22.])

var effects=[]
func wreckage(bot,armor_only):
 var fx=preload("res://assets/destruction.gd").new()
 add_child(fx)
 fx.begin(bot,armor_only)
 effects.append(fx)

func update_fx(dt,p):
 for fx in effects.duplicate():
  fx.advance(dt)
  if fx.is_queued_for_deletion(): effects.erase(fx)
 for bit in debris.duplicate():
  var obj=bit[0]
  bit[1].y-=14*dt
  obj.position+=bit[1]*dt
  if bit[3]: obj.rotate_x(dt*8)
  if obj.position.y<.09:
   obj.position.y=.09
   bit[1].y=abs(bit[1].y)*.36
   bit[1]*=.72
  bit[2]-=dt
  obj.scale=Vector3.ONE*clampf(bit[2]*8,.01,1)
  if bit[2]<=0:
   obj.queue_free()
   debris.erase(bit)
 for drop in loot.duplicate():
  var obj=drop[0]
  drop[2]-=dt
  obj.rotate_y(dt*3)
  obj.position.y=.29+minf(1.,maxf(0.,drop[2]-18.5))*.92
  if Vector2(obj.position.x-p.x,obj.position.z-p.z).length()<1.55:
   bench.collect(drop[1])
   for j in 8:
    var spark=part(self,obj.position,Vector3(.055,.16,.055),"ffde61")
    var push=Vector3.RIGHT.rotated(U,j*PI/4)*1.45+U*3.1
    debris.append([spark,push,.3,false])
   energy=minf(100,energy+drop[1]*8)
   mix.cue("pickup",-17.,1.55)
   drop[2]=0
  if drop[2]<=0:
   obj.queue_free()
   loot.erase(drop)

func camera():
 var center=player.position+U*0.7
 cam.position=center+Vector3(0,19,25).rotated(U,angle)
 cam.look_at(center)
 cam.size=zoom


func _input(e):
 if e is InputEventJoypadMotion and abs(e.axis_value)>0.24: pad=true
 if e is InputEventMouseMotion: pad=false
 if e is InputEventKey and e.echo: return
 if not e.is_pressed(): return
 var key=e.keycode if e is InputEventKey else 0
 var btn=e.button_index if e is InputEventJoypadButton else -1
 if progress.handle(e,key,btn): return
 if siege.active and state=="" and key==KEY_N and siege.prep>0:
  siege.begin_wave()
  return
 if builder.handle(e,key): return
 if bench.handle(e,key,btn):
  hud.queue_redraw()
  return
 if key==KEY_M or (state!="" and key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]):
  mix.adjust(key)
  hud.queue_redraw()
  return
 if key==KEY_R or btn==3:
  if progress.running and not progress.save_now():
   state="Paused"
   hud.queue_redraw()
   return
  get_tree().reload_current_scene()
  return
 if key==KEY_ESCAPE or btn==6:
  if state in ["","Paused"]:
   state="Paused" if state=="" else ""
   if state=="Paused" and progress.running: progress.save_now()
 elif key==KEY_ENTER or btn==0 or (e is InputEventMouseButton and e.button_index==1):
  if state in ["Deploy","Paused"]: state=""
 elif key==KEY_Q or btn==9: angle-=PI/4
 elif key==KEY_E or btn==10: angle+=PI/4
 elif key==KEY_SPACE or btn==1:
  if energy>=28 and dash<=0 and state=="":
   mix.cue("step",-10.0,.75)
   dash=0.16
   energy-=28
   momentum=player.velocity.normalized() if player.velocity.length()>0 else aim
 if e is InputEventMouseButton and e.button_index in [4,5]:
  zoom=clamp(zoom+(-2 if e.button_index==4 else 2),4,23)
 if btn in [11,12]: zoom=clamp(zoom+(-2 if btn==11 else 2),4,23)
 camera()
 hud.queue_redraw()

func fire():
 mix.cue("shot",-10.5,mix.rng.randf_range(.96,1.04)*[1.,.71,1.24][bench.weapon])
 if bench.weapon==1:
  for offset in [0.,-.14,.14,-.28,.28]: bolt(aim.rotated(U,offset),bench.damage())
 else:
  bolt(aim,bench.damage())

func bolt(direction,damage):
 var start=player.position+U*0.7
 var end=start+direction*bench.REACH[bench.weapon]
 var ray=PhysicsRayQueryParameters3D.create(start,end)
 ray.exclude=[player.get_rid()]
 var hit=get_world_3d().direct_space_state.intersect_ray(ray)
 if hit: end=hit.position
 var victim=null
 for b in bots:
  if b.special and b.buried: continue
  var v=b.position+U*.7-start
  var along=v.dot(direction)
  if (along>0 or v.length()<.55) and along<start.distance_to(end) and (v-direction*along).length()<(1.04 if b.heavy else .86):
   end=start+direction*along
   victim=b
 if victim:
  end=victim.position+U*victim.chassis.position.y
  damage_bot(victim,damage)
 elif hit:
  mix.cue("blast",-17.0,1.6)
 var muzzle=muzzle_node.global_position
 kick=0.11
 var tracer=part(self,(muzzle+end)/2,Vector3(0.055,0.055,muzzle.distance_to(end)),ICE if bench.weapon==2 else "ffde61")
 if muzzle.distance_to(end)>0.01: tracer.look_at(end)
 shots.append([tracer,0.07])

func damage_bot(victim,damage):
 var end=victim.position+U*victim.chassis.position.y
 scatter(end,8,false)
 if victim.hit(damage):
  salvage(victim.position,3 if victim.heavy else 1)
  if victim.special:
   if victim.heavy: siege.drop_part(victim.position)
   var fx=preload("res://assets/destruction.gd").new()
   add_child(fx)
   fx.explode(victim)
   effects.append(fx)
   victim.queue_free()
  else: wreckage(victim,false)
  bots.erase(victim)

  kills+=1
  if kills%5==0: progress.grant(1,"Five kills")
  mix.cue("blast",-10.0)
 else:
  mix.cue("blast",-14.0,1.32)

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and progress.running: progress.save_now()

func _physics_process(dt):
 if progress_test: verify_progress()
 simulate(dt)
 if progress.running: progress.tick(dt if state=="" else 0.)

func simulate(dt):
 mix.ambience(weather.strength,state)
 if audio_test: verify_audio(dt)
 if test: verify()
 if siege_test: verify_siege()
 elif factory_test: verify_factory()
 elif tier_test: verify_tiers()
 elif build_test and not progress_test: verify_build()
 if state=="Build": builder.preview()
 if craft_test: verify_crafting()
 if combat_test: verify_combat()
 if destruction_test: verify_destruction()
 if wind_test: verify_wind()
 if state!="": return
 elapsed+=dt
 cool-=dt
 immune-=dt
 spawn-=dt
 var move=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var stick=Vector2(Input.get_joy_axis(0,0),Input.get_joy_axis(0,1))
 if stick.length()>0.22: move=stick
 var speed=5.0
 if (Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,7)) and energy>1 and move.length()>0:
  speed=8.0
  energy-=dt*14
 else: energy=min(100,energy+dt*19)
 player.velocity=Vector3(move.x,0,move.y).rotated(U,angle).limit_length()*speed
 if dash>0:
  player.velocity=momentum*21
  dash-=dt
 var previous=player.position
 player.move_and_slide()
 weather.update_sand(dt,player.position,player.position-previous)
 var p=player.position
 var stride=minf(player.velocity.length()/5.0,1.0)
 walk+=dt*minf(player.velocity.length(),8)*2.5
 for j in 2:
  var cycle=walk+j*PI
  legs[j][0].rotation.x=(sin(cycle)*0.49+0.12)*stride
  legs[j][1].rotation.x=-maxf(0,cos(cycle))*stride*0.72
 torso.position.y=abs(sin(walk))*stride*.048+sin(elapsed*3)*.012
 torso.rotation.x=-.12 if dash>0 else -.035*stride
 kick=move_toward(kick,0,dt)
 gun.position.z=-.68+kick
 camera()
 var right=Vector2(Input.get_joy_axis(0,2),Input.get_joy_axis(0,3))
 if pad:
  if right.length()>0.22: aim=Vector3(right.x,0,right.y).rotated(U,angle).normalized()
 else:
  var mouse=get_viewport().get_mouse_position()
  var target=Plane(U,0.7).intersects_ray(cam.project_ray_origin(mouse),cam.project_ray_normal(mouse))
  var delta=target-p-U*0.7
  if delta.length()>0.12: aim=delta.normalized()
 suit.rotation.y=atan2(-aim.x,-aim.z)
 if cool<=0 and (Input.is_mouse_button_pressed(1) or Input.get_joy_axis(0,5)>0.4):
  fire()
  cool=bench.interval()
 for shot in shots.duplicate():
  shot[1]-=dt
  if shot[1]<=0:
   shot[0].queue_free()
   shots.erase(shot)
 for cell in cells.duplicate():
  cell.position.y=0.86+sin(elapsed*3+cell.position.x)*0.12
  cell.rotate_y(dt)
  if (cell.position-p).length()<1.6:
   mix.cue("pickup",-12.0,1.0+(5-cells.size())*.06)
   cells.erase(cell)
   cell.queue_free()
   hp=min(hp+10,100)
   progress.discovery("First cell")
 if not siege.active and cells.is_empty() and p.distance_to(beacon)<1.9:
  state="Extracted"
  mix.cue("pickup",-9.0,.8)
  get_tree().create_timer(.34).timeout.connect(win_cue)
  hud.queue_redraw()
  return
 update_fx(dt,p)
 if siege.active:
  siege.step(dt)
  if state!="":
   hud.queue_redraw()
   return
 elif spawn<=0 and bots.size()<12:
  spawn=2.6
  var pos=(p+Vector3.RIGHT.rotated(U,progress.game_rng.randf()*TAU)*10).clamp(Vector3(-29,0,-29),Vector3(29,0,29))
  if p.distance_to(pos)>5 and passable(pos):
   arrivals+=1
   crawler(pos,arrivals%3==0)
  else: spawn=.35
 builder.tick(dt)
 var nearest_bot=100.0
 for bot in bots:
  nearest_bot=minf(nearest_bot,bot.position.distance_to(p))
  if builder.attack(bot,dt,p) and immune<=0 and dash<=0:
   hp=maxi(0,hp-(38 if bot.special and bot.heavy else (30 if bot.heavy else 15))+bench.armor())
   mix.cue("blast",-10.0,.82)
   immune=0.85
   if hp<=0:
    state="Suit offline"
    mix.cue("reactor",-11.0,.58)
 mix.movement(dt,player.position.distance_to(previous),nearest_bot)
 hud.queue_redraw()

func label_at(pos,txt,size=18,color=Color.WHITE):
 hud.draw_string(ThemeDB.fallback_font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func draw_hud():
 if state=="Research":
  progress.research()
  return
 if state=="Build":
  builder.draw()
  return
 if state=="inspect": return
 if state=="Inventory":
  bench.draw()
  return
 var ink=Color("10191fed")
 var cyan=Color(ICE)
 var gold=Color("ffb044")
 hud.draw_rect(Rect2(24,22,296,80),ink)
 hud.draw_rect(Rect2(24,22,5,80),gold)
 if siege.active: siege.draw()
 else:
  label_at(Vector2(44,53),"SCRAP DESERT    /    01",19,gold)
  label_at(Vector2(44,83),"SALVAGE    %d / 5     •     %d KILLS" % [5-cells.size(),kills],16)
 hud.draw_rect(Rect2(24,616,280,80),ink)
 for i in 2:
  var y=640+i*31
  label_at(Vector2(38,y+5),["HULL","ENERGY"][i],14)
  hud.draw_rect(Rect2(115,y-7,168,10),Color("34424a"))
  hud.draw_rect(Rect2(115,y-7,168*[hp,energy][i]/100.0,10),[gold,cyan][i])
 if mix.muted or mix.levels[0]==0: label_at(Vector2(1110,48),"MUTED  /  M",18,gold)
 if state=="":
  if progress.running:
   hud.draw_rect(Rect2(24,150,296,32),ink)
   label_at(Vector2(40,172),progress.error if progress.error else ("%d RP   BANKED     /     F5   SAVE"%progress.profile.rp),13,cyan)
  builder.bars()
  for bot in bots: bot.indicators(hud,cam)
  hud.draw_rect(Rect2(24,104,296,44),ink)
  label_at(Vector2(40,132),"Tab Gear   B Build   /   %d scrap" % bench.stock.x,16,gold)
  if elapsed<bench.until and not (siege.active and siege.wave==10):
   hud.draw_rect(Rect2(442,34,396,46),ink)
   label_at(Vector2(466,64),bench.toast,18,cyan)
  if not siege.active:
   var focus=beacon
   var nearest=1000
   for c in cells:
    if c.position.distance_to(player.position)<nearest:
     nearest=c.position.distance_to(player.position)
     focus=c.position
   var loc=cam.unproject_position(focus+U).clamp(Vector2(55,169),Vector2(1225,590))
   hud.draw_circle(loc,10,Color.BLACK)
   hud.draw_circle(loc,7,cyan,false,3)
   label_at(loc+Vector2(-22,-17),"HOME" if cells.is_empty() else str(roundi(nearest))+" m",16)
  if immune>0.62 and not wind_test: hud.draw_rect(Rect2(0,0,1280,720),Color("ff503348"))
  hud.draw_rect(Rect2(953,648,302,48),ink)
  label_at(Vector2(970,679),bench.WEAPONS[bench.weapon]+" T%d   /   F  SWAP"%bench.rank(),17)
  if pad: hud.draw_circle(cam.unproject_position(player.position+aim*3+U*0.7),8,cyan,false,2)
  return
 hud.draw_rect(Rect2(0,0,1280,720),Color("09121d55"))
 hud.draw_rect(Rect2(345,172,590,376),ink)
 hud.draw_rect(Rect2(345,172,590,5),gold)
 label_at(Vector2(381,222),"S C R A P F A L L      /      FIELD TEST  0.10",18,gold)
 progress.summary()
 label_at(Vector2(380,289),state.to_upper(),44)
 label_at(Vector2(382,329),"Survive ten waves. Recover the spindle and return." if siege.active else "Collect five cyan cells and return to the landing ring.",18,cyan)
 label_at(Vector2(382,376),"WASD   Move       Shift   Sprint       Space   Dash",18)
 label_at(Vector2(382,410),"Mouse   Aim / fire       Q E   Rotate       Wheel   Zoom",18)
 label_at(Vector2(382,444),"Esc   Pause      F5   Save      Tab   Craft     B   Build",18)
 label_at(Vector2(382,508),"ENTER   Salvage      /      V   Siege  •  10 waves" if state=="Deploy" else ("ENTER  /  A     CONTINUE" if state=="Paused" else "R  /  Y     DEPLOY"),20,gold)

 hud.draw_rect(Rect2(345,557,590,135),ink)
 label_at(Vector2(370,582),"AUDIO    ↑ ↓  Select     ← →  Adjust     M  Mute",16,gold)
 for i in 3:
  var y=610+i*29
  var tint=cyan if i==mix.selected else Color.WHITE
  label_at(Vector2(370,y),("> " if i==mix.selected else "   ")+mix.NAMES[i],16,tint)
  hud.draw_rect(Rect2(510,y-10,318,8),Color("34424a"))
  hud.draw_rect(Rect2(510,y-10,3.18*mix.levels[i],8),tint)
  label_at(Vector2(846,y),str(mix.levels[i])+"%",16,tint)

func win_cue():
 if state=="Extracted": mix.cue("pickup",-10.0,1.35)

func verify_audio(dt):
 audio_time+=dt
 if audio_time<test_events*.8: return
 match test_events:
  0:
   mix.adjust(KEY_M)
   check(AudioServer.is_bus_mute(0))
   mix.adjust(KEY_M)
   mix.adjust(KEY_DOWN)
   mix.adjust(KEY_RIGHT)
   check(mix.levels[1]==70)
   state=""
   immune=20
   pad=true
   angle=0
   key_test(KEY_D,true)
  1: key_test(KEY_D,false)
  2:
   fire()
   for n in range(1,5):
    get_tree().create_timer(.15*n).timeout.connect(fire)
  3: mix.cue("blast",-10.0)
  4: mix.cue("pickup",-12.0)
  5:
   state="Extracted"
   win_cue()
  7:

   var samples=recorder.get_buffer(recorder.get_frames_available())
   var bytes=PackedByteArray()
   bytes.resize(samples.size()*4)
   var peak=0.0
   for i in samples.size():
    peak=maxf(peak,maxf(absf(samples[i].x),absf(samples[i].y)))
    bytes.encode_s16(i*4,clampi(int(samples[i].x*32767),-32768,32767))
    bytes.encode_s16(i*4+2,clampi(int(samples[i].y*32767),-32768,32767))
   check(peak>0.005 and peak<1.0)
   var recording=AudioStreamWAV.new()
   recording.format=AudioStreamWAV.FORMAT_16_BITS
   recording.stereo=true
   recording.mix_rate=AudioServer.get_mix_rate()
   recording.data=bytes
   check(recording.data.size()>100000)
   recording.save_to_wav("user://mixcheck.wav")
   print("MUTE LEVEL RECORD OK")
   AudioServer.remove_bus_effect(0,0)
   finish_check()
 test_events+=1

func verify():
 frame+=1
 if frame in [8,18,28,38,48]:
  var title=["Deploy","Basin","Paused","Extracted","Defeat"][int((frame-8)/10)]
  get_viewport().get_texture().get_image().save_png("user://"+title+".png")
  print(title," ",ProjectSettings.globalize_path("user://"))
 if frame==9:
  state=""
  pad=true
  aim=Vector3(0.95,0,0.35).normalized()
 if frame==19:
  state="Paused"
  hud.queue_redraw()
 if frame==78:
  zoom=4
  angle=0.5
  suit.rotation.y=PI+1.0
  camera()
 if frame==82 or frame==87:
  get_viewport().get_texture().get_image().save_png("user://"+("Front" if frame==82 else "Rear")+".png")
 if frame==83: suit.rotation.y=1.1
 if frame==88:
  player.position=Vector3(-13,0,-15)
  zoom=12
  angle=0.25
  camera()
 if frame==92:
  get_viewport().get_texture().get_image().save_png("user://Canyon.png")
  finish_check()
 if frame==29:
  state=""
  for c in cells: c.position=beacon+U
  player.position=beacon
 if frame==39:
  check(state=="Extracted")
  state=""
  player.position=Vector3.ZERO
  var attacker=crawler(Vector3(.4,0,0))
  attacker.phase="strike"
  attacker.timer=.02
  attacker.origin=attacker.position
  attacker.target=player.position
  hp=15
 if frame==49:
  check(state=="Suit offline")
  state=""
  immune=5
  hp=100
  for bot in bots: bot.queue_free()
  bots.clear()
  player.position=Vector3.ZERO
  angle=0
  key_test(KEY_W,true)
 if frame==54:
  check(player.position.z< -0.25)
  key_test(KEY_SHIFT,true)
 if frame==57:
  check(player.velocity.length()>7)
  key_test(KEY_SPACE,true)
 if frame==59:
  check(player.velocity.length()>19)
  key_test(KEY_SPACE,false)
  key_test(KEY_SHIFT,false)
  key_test(KEY_W,false)
  dash=0
  player.position=Vector3(-5,0,3)
  key_test(KEY_W,true)
 if frame==74:
  check(player.position.z>=2.38 and player.position.z<2.6)
  key_test(KEY_W,false)
  for n in 4:
   key_test(KEY_E,true)
   key_test(KEY_E,false)
  check(is_equal_approx(angle,PI))
  player.position=Vector3.ZERO
  aim=Vector3.RIGHT
  crawler(Vector3(3,0,0))
  fire()
  fire()
  check(kills>0)
  if frame<0: return
  print("MOVEMENT COLLISION CAMERA COMBAT OK")
  for shot in shots: shot[0].queue_free()
  for fx in effects: fx.queue_free()
  for bit in debris: bit[0].queue_free()
  for drop in loot: drop[0].queue_free()
  state="inspect"
  for pair in legs:
   pair[0].rotation.x=0
   pair[1].rotation.x=0
  hud.queue_redraw()

func check(ok):
 if not ok:
  push_error("Failed frame "+str(frame))
  get_tree().quit(1)
  frame=-1000

func key_test(code,down):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()



func verify_wind():
 frame+=1
 if frame==1:
  state=""
  immune=100
  pad=true
  aim=Vector3.RIGHT
  angle=0
  weather.clock=3.6
  player.position=Vector3(-9,0,-1.8)
  key_test(KEY_D,true)
 if frame==74: key_test(KEY_SHIFT,true)
 if frame==92: zoom=4
 if frame==97:
  check(weather.cursor>5)
  get_viewport().get_texture().get_image().save_png("user://Tracks.png")
  zoom=9.8
 if frame==106: key_test(KEY_SPACE,true)
 if frame==114:
  get_viewport().get_texture().get_image().save_png("user://Gust.png")
  key_test(KEY_D,false)
  key_test(KEY_SPACE,false)
  key_test(KEY_SHIFT,false)
  zoom=23
 if frame==122:
  get_viewport().get_texture().get_image().save_png("user://Wide.png")
  state="Paused"
  set_meta("freeze",weather.clock)
 if frame==128:
  check(weather.clock==get_meta("freeze"))
  var count=weather.cursor
  for i in 1400: weather.update_sand(1./60.,player.position,Vector3.ZERO)
  check(count==weather.cursor)
  for item in weather.tracks: check(not item[0].visible)
  if frame>0:
   print("TRACKS WIND PAUSE FADE OK")
   finish_check()






func finish_check():
 set_physics_process(false)
 for v in mix.loops+mix.voices:
  v.stop()
 await get_tree().create_timer(.16).timeout
 get_tree().quit()




var combat_test=OS.get_cmdline_user_args().has("--combat-test")
func verify_combat():
 frame+=1
 if frame==1:
  state=""
  pad=true
  aim=Vector3.RIGHT
  angle=0
  zoom=7
  spawn=90
  cells[0].position.x=12
  player.position=Vector3(0,0,-1)
  bots[0].position=Vector3(3,0,-1)
  bots[1].position=Vector3(-2.55,0,-1.9)
  angle=-.49
 if frame==18:
  check(bots[0].phase=="windup" and bots[1].phase=="windup")
  get_viewport().get_texture().get_image().save_png("user://Ambush.png")
  fire()
  check(bots[0].health==3 and bots[0].phase=="recover")
 if frame==24:
  fire()
  check(not bots[0].shell.visible)
 if frame==31:
  get_viewport().get_texture().get_image().save_png("user://Break.png")
 if frame==52:
  check(hp==85)
  fire()
  fire()
  check(kills==1 and loot.size()==1)
 if frame==63:
  get_viewport().get_texture().get_image().save_png("user://Wreck.png")
  player.position=Vector3(3,0,-1)
  energy=20
 if frame==66:
  check(bench.stock.x==3 and energy>=44)
  bots[0].queue_free()
  bots.clear()
  player.position=Vector3(-5,0,4)
  crawler(Vector3(-5,0,-2),true)
 if frame==110:
  check(effects[-1].impact)
 if frame==298:
  check(effects.is_empty())
  check(hp==55)
  if frame>0:
   print("INTERRUPT ARMOR LEAP SALVAGE PATH RUSH OK")
   finish_check()


var destruction_test=OS.get_cmdline_user_args().has("--destruction-test")
func verify_destruction():
 pad=true
 aim=Vector3.RIGHT
 frame+=1
 if frame==1:
  state=""
  pad=true
  aim=Vector3.RIGHT
  spawn=100
  angle=.29
  zoom=6.6
  player.position=Vector3(-2,0,-2)
  for i in 2:
   bots[i].position=Vector3(1.1,0,-2 if i==0 else -6)
   bots[i].phase="recover"
   bots[i].timer=10
   bots[i].rotation.y=2.28
 if frame==6:
  for i in 5: fire()
  check(kills==1 and loot.size()==1)
 if frame==44:
  check(loot[0][0].position.distance_to(Vector3(1.1,1.21,-2))<.15)
  check(effects[-1].impact and bots.size()==1)
  effects[-1].discharge()
 if frame==47:
  get_viewport().get_texture().get_image().save_png("user://ShortCircuit.png")
  state="Paused"
  set_meta("age",effects[-1].age)
 if frame==57:
  check(effects[-1].age==get_meta("age"))
  state=""
 if frame==90:
  aim=Vector3.RIGHT
  player.position=Vector3(-2,0,-6)
  fire()
  fire()
  check(kills==2 and loot.size()==2 and bots.is_empty())
  check(effects[-1].chunks.size()>20)
 if frame==98: get_viewport().get_texture().get_image().save_png("user://Burst.png")
 if frame==245:
  check(effects.is_empty() and loot.size()==2 and hp==100)
  if frame>0:
   print("COLLAPSE SPARKS BURST CLEANUP PAUSE OK")
   finish_check()



var craft_test=OS.get_cmdline_user_args().has("--craft-test")
func tap(code):
 key_test(code,true)
 key_test(code,false)

func verify_crafting():
 frame+=1
 pad=true
 aim=Vector3.RIGHT
 if frame==1:
  state=""
  spawn=100
  for bot in bots: bot.queue_free()
  bots.clear()
  for i in 2: salvage(Vector3.ZERO,1)
  salvage(Vector3.ZERO,3)
 if frame==3:
  check(bench.stock==Vector3i(5,2,1))
  tap(KEY_TAB)
  check(state=="Inventory")
  set_meta("start",elapsed)
 if frame==8:
  get_viewport().get_texture().get_image().save_png("user://Inventory.png")
  check(elapsed==get_meta("start"))
  click_workbench(Vector2(300,375))
  click_workbench(Vector2(720,534))
  check(bench.weapon==1 and bench.stock==Vector3i(1,1,0))
  tap(KEY_ENTER)
  check(bench.stock==Vector3i(1,1,0))
  tap(KEY_UP)
  tap(KEY_ENTER)
  check(not bench.installed[1] and bench.stock==Vector3i(1,1,0))
 if frame==13:
  get_viewport().get_texture().get_image().save_png("user://Missing.png")
  tap(KEY_ESCAPE)
  check(state=="")
  crawler(Vector3(2.1,0,0),true)
  fire()
  check(kills==1)
 if frame==16:
  get_viewport().get_texture().get_image().save_png("user://Scatter.png")
  for i in 4: salvage(Vector3.ZERO,1)
  for i in 3: salvage(Vector3.ZERO,3)
 if frame==19:
  tap(KEY_I)
  tap(KEY_ENTER)
  check(bench.installed[1])
  tap(KEY_UP)
  tap(KEY_ENTER)
  check(bench.weapon==0 and bench.installed[0])
  tap(KEY_UP)
  var held=bench.stock
  tap(KEY_ENTER)
  check(bench.stock==held)
  hp=90
  tap(KEY_ENTER)
  check(hp==100 and bench.stock.x==held.x-2)
  tap(KEY_UP)
  tap(KEY_ENTER)
  check(bench.weapon==2 and bench.installed[3])
 if frame==24:
  get_viewport().get_texture().get_image().save_png("user://Fitted.png")
  tap(KEY_TAB)
  var foe=crawler(Vector3(3.3,0,0),true)
  fire()
  check(foe.health==1)
  foe.phase="strike"
  foe.target=Vector3.ZERO
  foe.origin=foe.position
  foe.timer=.01
 if frame==28:
  check(hp==75)

  tap(KEY_1)
  check(bench.weapon==0)
  var other=crawler(Vector3(.91,0,0))
  fire()
  check(other.health==0)
  tap(KEY_F)
  check(bench.weapon==1)
  tap(KEY_3)
  check(bench.weapon==2)
  zoom=5.5
  player.position=Vector3(-1,0,-2.1)
  for enemy in bots: enemy.queue_free()
  bots.clear()
  bench.until=0
 if frame==169: fire()
 if frame==172:
  get_viewport().get_texture().get_image().save_png("user://Plasma.png")
  if frame>0:
   print("INVENTORY PRICES ARMOR REPAIR WEAPONS OK")
   finish_check()

func click_workbench(pos):
 var event=InputEventMouseButton.new()
 event.button_index=MOUSE_BUTTON_LEFT
 event.pressed=true
 event.position=pos
 _input(event)


func verify_build():
 frame+=1
 var a=Vector3(-2,0,-2)
 var b=Vector3(2,0,-3)
 var wall=Vector3(4.5,0,-.5)
 if frame==1:
  for bot in bots: bot.queue_free()
  bots.clear()
  spawn=90
  state=""
  bench.stock=Vector3i(10,2,0)
  tap(KEY_B)
  builder.cursor=beacon
  tap(KEY_ENTER)
  check(builder.units.is_empty())
  builder.cursor=a
  tap(KEY_ENTER)
  tap(KEY_ENTER)
  check(builder.units.size()==1 and not passable(a))
  builder.cursor=b
  tap(KEY_ENTER)
  tap(KEY_2)
  tap(KEY_R)
  builder.cursor=wall
 if frame==8:
  get_viewport().get_texture().get_image().save_png("user://BuildMode.png")
  tap(KEY_ENTER)
  check(builder.units.size()==3 and bench.stock==Vector3i(2,0,0))
 if frame==10:
  check(not passable(wall+Vector3.BACK))
  tap(KEY_B)
  var enemy=crawler(Vector3(6,0,0),true)
  enemy.timer=1.
  enemy.phase="recover"
  for u in builder.units: u.delay=0.
 if frame==13:
  check(bots[0].health==5)
  crawler(Vector3(-1,0,-5),true)
  for u in builder.units: u.delay=0.
 if frame==17:
  check(bots[1].health==3)
  get_viewport().get_texture().get_image().save_png("user://TurretFire.png")
  for u in builder.units: u.delay=30.
 if frame==130:
  tap(KEY_B)
  check(builder.units[2].hp==90)
 if frame==136:
  get_viewport().get_texture().get_image().save_png("user://Maintain.png")
  tap(KEY_F)
  check(builder.units[2].hp==120 and bench.stock.x==1)
  tap(KEY_X)
  check(passable(wall) and not paths.is_point_solid(Vector2i(9,-1)) and bench.stock.x==2)
  builder.cursor=wall
  tap(KEY_1)
  tap(KEY_ENTER)
  check(builder.units.size()==2)
  builder.units[0].hp=1
  tap(KEY_ESCAPE)
 if frame==245:
  check(builder.units.size()==1 and passable(a) and not paths.is_point_solid(Vector2i(-4,-4)))
  print("BUILD ROTATE LOS FIRE DAMAGE REPAIR REFUND OK")
  finish_check()


func verify_tiers():
 frame+=1
 var site=Vector3(22,0,22)
 if frame==1:
  state=""
  spawn=99
  for bot in bots: bot.queue_free()
  bots.clear()
  player.position=site
  zoom=19
  camera()
  check(passable(site) and not passable(Vector3(31,0,0)))
  for c in cells:
   check(not paths.get_id_path(Vector2i(44,44),Vector2i(c.position.x*2,c.position.z*2)).is_empty())
 if frame==9:
  get_viewport().get_texture().get_image().save_png("user://OuterBasin.png")
  bench.stock=Vector3i(75,32,20)
  tap(KEY_TAB)
  for i in 4:
   bench.selected=i
   while bench.tiers[i]<3:
    var before=bench.tiers[i]
    tap(KEY_ENTER)
    check(bench.tiers[i]==before+1)
    if frame<0: return
   var held=bench.stock
   tap(KEY_ENTER)
   check(held==bench.stock)
  check(bench.damage()==8 and bench.armor()==9 and bench.interval()<.45)
  bench.selected=2
 if frame==15:
  get_viewport().get_texture().get_image().save_png("user://Loadout.png")
  tap(KEY_ESCAPE)
  zoom=7
  tap(KEY_B)
  builder.cursor=site+Vector3(-2,0,-2)
  tap(KEY_ENTER)
  tap(KEY_U)
  check(builder.units[0].cap==120)
 if frame==20:
  get_viewport().get_texture().get_image().save_png("user://Retrofit.png")
  tap(KEY_U)
  check(builder.units[0].cap==170)
  tap(KEY_2)
  builder.cursor=site+Vector3(2.5,0,-1.5)
  tap(KEY_ENTER)
  tap(KEY_U)
  tap(KEY_U)
  check(builder.units[1].cap==320)
  builder.units[1].hp=80
  builder.units[0].hp=120
  tap(KEY_B)
 if frame==65:
  check(builder.units[1].fx.light.visible and not builder.units[0].fx.light.visible)
  get_viewport().get_texture().get_image().save_png("user://Burning.png")
  tap(KEY_B)
  tap(KEY_F)
  check(not builder.units[1].fx.light.visible)
  builder.units[1].hp=15
  tap(KEY_B)
  var bot=crawler(site+Vector3(3,0,0))
  bot.defense=builder.units[1]
  bot.target=bot.position
  bot.origin=bot.position
  bot.phase="strike"
  bot.timer=.01
  builder.units[0].delay=5
 if frame==73:
  check(builder.units.size()==1 and effects.size()>0)
  get_viewport().get_texture().get_image().save_png("user://Detonation.png")
 if frame==211:
  check(effects.is_empty())
  print("OUTER ARENA TIERS SMOKE FIRE REPAIR BLAST OK")
  finish_check()





func verify_factory():
 frame+=1
 var line=builder.line
 if frame==1:
  spawn=999
  state=""
  tap(KEY_B)
  tap(KEY_L)
  check(builder.units.size()==5 and line.online)
  if frame<0: return
  tap(KEY_L)
  check(builder.units.size()==5)
  for bot in bots: bot.queue_free()
  bots.clear()
  builder.cursor=Vector3(0,0,-7)
 if frame==7:
  get_viewport().get_texture().get_image().save_png("user://GridPower.png")
  tap(KEY_B)
  player.position=Vector3(0,0,-5.6)
  angle=0.
  zoom=10.5
  camera()
  for i in 29: builder.tick(.1)
  check(builder.units[2].cargo==1)
  builder.cursor=Vector3(-4,0,-10)
  tap(KEY_B)
  tap(KEY_P)
  check(not line.online)
  tap(KEY_B)
  var saved=builder.units[2].progress
  builder.tick(10.)
  check(saved==builder.units[2].progress)
 if frame==12:
  get_viewport().get_texture().get_image().save_png("user://PowerCut.png")
  tap(KEY_B)
  tap(KEY_P)
  tap(KEY_B)
  for i in 31: builder.tick(.1)
 if frame==17:
  get_viewport().get_texture().get_image().save_png("user://Production.png")
  for i in 50: builder.tick(.1)
  check(builder.units[3].rounds>30 and builder.units[4].rounds>30)
  for i in 290: builder.tick(.1)
  check(builder.units[3].rounds==60 and builder.units[4].rounds==60 and builder.units[2].blocked)
 if frame==24:
  get_viewport().get_texture().get_image().save_png("user://Backpressure.png")
  tap(KEY_B)
  tap(KEY_P)
  tap(KEY_B)
  var turret=builder.units[3]
  turret.rounds=1
  turret.delay=0
  builder.units[4].rounds=0
  var enemy=crawler(Vector3(7,0,-6))
  builder.tick(.1)
  builder.tick(1.)
  check(turret.rounds==0 and enemy.health==1)
  tap(KEY_B)
  tap(KEY_P)
  tap(KEY_B)
  for i in 40: builder.tick(.1)
  check(kills==1 and turret.rounds>0 and builder.units[4].rounds>0)
  tap(KEY_B)
  bench.stock.x=1
  builder.cursor=turret.pos
  var before=turret.rounds
  tap(KEY_G)
  check(turret.rounds==before+12 and bench.stock.x==0)
  # Western drill at x=-17. Check the exact range boundary and a one-metre gap.
  player.position=Vector3(-14,0,6)
  bench.stock=Vector3i(32,8,0)
  tap(KEY_5)
  builder.cursor=Vector3(-8,0,4)
  tap(KEY_ENTER)
  tap(KEY_4)
  builder.cursor=Vector3(-17,0,4)
  tap(KEY_ENTER)
  tap(KEY_3)
  builder.cursor=Vector3(-20,0,4)
  tap(KEY_ENTER)
  check(builder.units.size()==8 and line.online)
  if frame<0: return
  var drill=builder.units[6]
  for i in 30: builder.tick(.1)
  check(drill.blocked and not builder.units[5].cargo)
  builder.cursor=Vector3(-8,0,4)
  tap(KEY_X)
  tap(KEY_5)
  builder.cursor=Vector3(-9,0,4)
  tap(KEY_ENTER)
  var factory=builder.units.back()
  builder.tick(.1)
  check(factory.cargo==1 and factory.inputs==1)
  tap(KEY_1)
  builder.cursor=Vector3(-12,0,7)
  tap(KEY_ENTER)
  for i in 22: builder.tick(.1)
  check(builder.units.back().rounds==36)
  builder.cursor=drill.pos
  tap(KEY_X)
  check(factory.inputs==0)
  if frame<0: return
  print("KIT ORE AMMO SPLIT OUTAGE FULL EMPTY RECOVERY OK")
  finish_check()



func verify_siege():
 frame+=1
 if frame==1:
  tap(KEY_V)
  check(siege.active and bots.is_empty() and cells.is_empty())
  tap(KEY_B)
  tap(KEY_L)
  check(siege.threat()>1)
  tap(KEY_B)
 if frame==7:
  get_viewport().get_texture().get_image().save_png("user://SiegePrep.png")
  for u in builder.units:
   if u.kind==0: u.rounds=0
  tap(KEY_N)
 if frame==13:
  check(siege.wave==1 and bots.size()==1)
  for b in bots: b.queue_free()
  bots.clear()
  # Accelerate spawn intervals and clear enemies to check every transition.
  for i in range(1,10):
   var guard=60
   while not siege.pending.is_empty():
    guard-=1
    check(guard>0)
    if frame<0: return
    siege.step(2.)
    if not bots.is_empty():
     var foe=bots.pop_front()
     foe.queue_free()
   siege.step(.1)
   check(siege.prep>0 and siege.wave==i)
   if frame<0: return
   tap(KEY_N)
  check(siege.wave==10 and siege.pending==["Excavator"])
  siege.wave=7
  siege.spawn_in=90
  var sent=siege.spawn_enemy("Sentinel",Vector3(-3,0,-3))
  var sab=siege.spawn_enemy("Saboteur",Vector3(-2,0,-7.1))
  player.position=Vector3(-1,0,-4)
  zoom=10
  angle=.1
  camera()
 if frame==26:
  get_viewport().get_texture().get_image().save_png("user://Raiders.png")
  check(bots[0].phase=="windup" and bots[1].phase=="windup")
  var sab=bots[1]
  var machine=sab.mark
  check(machine!=null)
  if frame<0: return
  var held=machine.cargo
  sab.advance(2.,player.position)
  check(not machine.enabled and machine.cargo==held)
  tap(KEY_B)
  builder.cursor=machine.pos
  tap(KEY_F)
  check(machine.enabled)
  tap(KEY_B)
  check(bots[0].advance(1.3,player.position))
  for b in bots: b.queue_free()
  bots.clear()
  player.position=Vector3(12,0,-4)
  zoom=16
  siege.wave=10
  siege.spawn_in=0
  siege.step(.1)
  var boss=bots[0]
  boss.position=Vector3(16,0,-9)
  camera()
 if frame==36:
  get_viewport().get_texture().get_image().save_png("user://DrillCharge.png")
  var boss=bots[0]
  check(boss.action=="CHARGE")
  boss.advance(1.5,player.position)
  check(boss.advance(.6,player.position))
  damage_bot(boss,26)
  check(boss.health==108)
  boss.position=Vector3(13,0,-7)
  boss.advance(3.,player.position)
 if frame==45:
  get_viewport().get_texture().get_image().save_png("user://Hydraulic.png")
  var boss=bots[0]
  check(boss.action=="SLAM" and boss.advance(2.,player.position))
  damage_bot(boss,30)
  boss.advance(3.,player.position)
 if frame==55:
  get_viewport().get_texture().get_image().save_png("user://Burrow.png")
  var boss=bots[0]
  check(boss.buried and not boss.hit(100))
  for i in 2: boss.advance(1.3,player.position)
  check(not boss.buried and boss.phase=="recover")
  boss.position=Vector3(13,0,-7)
  damage_bot(boss,25)
  check(siege.boss_down and bots.is_empty() and not siege.taken)
 if frame==85:
  player.position=siege.spindle.position-Vector3.UP*.65
 if frame==88:
  check(siege.taken)
  player.position=beacon
 if frame==96:
  check(state=="Siege cleared")
  get_viewport().get_texture().get_image().save_png("user://SiegeClear.png")
  if frame>0:
   print("TEN WAVES THREAT PULSE JAM BOSS SPINDLE EXTRACTION OK")
   finish_check()

func progress_reload(step):
 get_tree().set_meta("save_stage",step)
 set_physics_process(false)
 get_tree().call_deferred("reload_current_scene")

func verify_progress():
 frame+=1
 var step=get_tree().get_meta("save_stage",0)
 if step==0:
  if frame==1:
   tap(KEY_V)
   tap(KEY_B)
   tap(KEY_L)
   tap(KEY_B)
   check(progress.running and builder.units.size()==5)
  if frame==5:
   check(progress.profile.rp==1)
   siege.wave=7
   siege.prep=0.
   siege.pending=["Crawler","Scrapper"]
   siege.spawn_in=4.
   var enemy=siege.spawn_enemy("Saboteur",Vector3(-2,0,-7))
   enemy.advance(.01,player.position)
   check(enemy.mark!=null)
   hp=63
   bench.tiers[2]=2
   bench.installed[2]=true
   bench.equip(1)
   builder.units[2].progress=.42
   builder.units[2].cargo=1
   builder.units[2].enabled=false
   builder.units[2].hp=84
   builder.units[3].rounds=17
   salvage(Vector3.RIGHT*5,3)
   tap(KEY_ESCAPE)
   tap(KEY_F5)
   check(progress.error=="" and not progress.slot.is_empty())
   progress_reload(1)
 elif step==1:
  if frame==1:
   check(not progress.slot.is_empty() and progress.profile.rp==1)
   tap(KEY_ENTER)
   check(progress.confirm=="Salvage")
   tap(KEY_ESCAPE)
  if frame==6:
   get_viewport().get_texture().get_image().save_png("user://Checkpoint.png")
   tap(KEY_F9)
   check(state=="Paused" and hp==63 and siege.wave==7 and siege.pending.size()==2)
   if frame<0: return
   check(bots.size()==1 and bots[0].mark==builder.units[2] and bots[0].phase=="windup")
   check(is_equal_approx(builder.units[2].progress,.42) and not builder.units[2].enabled)
   check(builder.units[2].hp==84 and builder.units[3].rounds==17 and not builder.line.kit)
   check(loot.size()==1 and bench.rank()==2 and bench.weapon==1)
  if frame==11:
   get_viewport().get_texture().get_image().save_png("user://Restored.png")
   tap(KEY_ENTER)
   for bot in bots: bot.queue_free()
   bots.clear()
   siege.pending.clear()
   siege.wave=10
   var boss=siege.spawn_enemy("Excavator",Vector3(6,0,6))
   damage_bot(boss,200)
  if frame==13:
   check(progress.profile.trophy and progress.profile.spindles==0)
   progress_reload(2)
 elif step==2:
  if frame==1:
   tap(KEY_F9)
   check(siege.boss_down and not siege.taken and is_instance_valid(siege.spindle))
   tap(KEY_ENTER)
   state="Suit offline"
  if frame==3:
   check(progress.slot.is_empty() and not progress.running)
   progress_reload(3)
 elif step==3:
  if frame==1:
   check(progress.slot.is_empty() and progress.profile.trophy and progress.profile.spindles==0)
   tap(KEY_T)
   tap(KEY_DOWN)
   tap(KEY_ENTER)
   check(progress.profile.choice==1 and progress.profile.rp==3)
   tap(KEY_ESCAPE)
   tap(KEY_V)
   check(bench.stock==Vector3i(10,3,1))
   siege.wave=10
   siege.prep=0.
   var boss=siege.spawn_enemy("Excavator",Vector3.ZERO)
   damage_bot(boss,200)
  if frame==3:
   check(siege.taken)
   player.position=beacon
  if frame==6:
   check(progress.profile.spindles==1 and progress.profile.rp==8)
   progress_reload(4)
 elif step==4:
  if frame==1:
   check(progress.profile.spindles==1 and progress.profile.wins==1 and progress.slot.is_empty())
   tap(KEY_T)
   tap(KEY_DOWN)
  if frame==9:
   get_viewport().get_texture().get_image().save_png("user://Research.png")
   tap(KEY_ESCAPE)
   tap(KEY_ENTER)
   check(bench.stock==Vector3i(5,2,0))
   tap(KEY_B)
   tap(KEY_L)
   builder.units[1].progress=.75
   builder.units[0].enabled=false
   builder.line.network()
   builder.line.tick(1.)
   check(builder.units[1].progress==1. and builder.units[2].cargo==0)
   tap(KEY_B)
   player.position=cells[0].position-Vector3.UP*.85
  if frame==12:
   check(cells.size()==4)
   tap(KEY_F5)
   tap(KEY_F5)
   var bad=FileAccess.open(progress.path,FileAccess.WRITE)
   bad.store_32(1)
   bad.store_32(0)
   bad.store_32(0)
   bad.close()
   progress_reload(5)
 elif step==5:
  if frame==1:
   check(progress.error=="Recovered previous checkpoint.")
   tap(KEY_F9)
   check(not siege.active and cells.size()==4 and progress.profile.rp==9)
   check(not builder.line.online and builder.units[1].progress==1.)
   tap(KEY_ENTER)
   for c in cells: c.position=beacon+Vector3.UP
   player.position=beacon
  if frame==4:
   check(progress.slot.is_empty() and progress.profile.rp==12 and progress.profile.wins==2)
   if frame<0: return
   for suffix in ["",".bak",".tmp"]:
    var f=progress.path+suffix
    if FileAccess.file_exists(f): DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
   print("RESEARCH SAVE RESUME DEATH TROPHY SPINDLE BOTH MODES OK")
   finish_check()

