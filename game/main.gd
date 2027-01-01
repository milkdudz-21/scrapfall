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
 for i in 250:
  var point=Vector3(randf_range(-21,21),0,randf_range(-21,21))
  if point.distance_to(beacon)>2.4 and point.length()>1.6:
   place("Talus",point,randf()*TAU,randf_range(0.2,1.02))
 for i in 4:
  var dir=Vector3.RIGHT.rotated(U,i*PI/2)
  block(dir*20,Vector3(2,1,42) if i%2==0 else Vector3(42,1,2),"95402e")
  for j in 12:
   var p=dir*21+dir.cross(U)*(j*3.8-21)
   place("Mesa",p,randf()*TAU,randf_range(1.1,1.5))
   place("Mesa",p+dir*5,randf()*TAU,2.7)
 for p in [Vector3(-5,0,1),Vector3(6,0,-4),Vector3(7,0,8),Vector3(-10,0,-9),Vector3(-8,0,10),Vector3(1,0,-12)]:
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
 for p in [Vector3(3,0,0),Vector3(-6,0,-6),Vector3(10,0,4),Vector3(-4,0,8),Vector3(4,0,-9)]:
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
 for suffix in ["L","R"]:
  legs.append([rig.find_child("Hip"+suffix,true,false),rig.find_child("Shin"+suffix,true,false)])
 for x in [-1,1]:
  for z in [-1,1]:
   var scrap=block(Vector3(12*x,0,12*z),Vector3(3,0.9,2),"803d28")
   for j in 3:
    part(scrap,Vector3(j-1,1.36,0),Vector3(0.27,1.52,1.71),"b65934").rotation.x=0.35
   part(scrap,U*1.29,Vector3(3.4,0.31,1.4),DARK)
 crawler(Vector3(-2,0,-5))
 crawler(Vector3(6,0,2))
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hud.draw.connect(draw_hud)
 camera()

func crawler(pos):
 var bot=part(self,pos+U*0.53,Vector3(0.62,0.59,0.43),RED,1)
 part(bot,Vector3(0,0,-0.46),Vector3(0.41,0.32,0.19),"ff4214")
 for x in [-1,1]:
  for z in [-1,1]:
   part(bot,Vector3(0.59*x,-0.13,0.38*z),Vector3(0.14,0.9,0.19),DARK).rotation.z=x*0.65
 part(bot,U*0.32,Vector3(0.22,0.17,0.18),DARK,1)
 part(bot,U*0.44,Vector3(0.12,0.12,0.09),"ffde61",1)
 for side in [-1,1]:
  part(bot,Vector3(side*0.41,0.17,0),Vector3(0.18,0.27,0.63),"762c24").rotation.z=side*0.34
 bots.append(bot)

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
 if key==KEY_M or (state!="" and key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]):
  mix.adjust(key)
  hud.queue_redraw()
  return
 if key==KEY_R or btn==3:
  get_tree().reload_current_scene()
  return
 if key==KEY_ESCAPE or btn==6:
  if state in ["","Paused"]: state="Paused" if state=="" else ""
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
 mix.cue("shot",-10.5,mix.rng.randf_range(.96,1.04))
 var start=player.position+U*0.7
 var end=start+aim*19
 var ray=PhysicsRayQueryParameters3D.create(start,end)
 ray.exclude=[player.get_rid()]
 var hit=get_world_3d().direct_space_state.intersect_ray(ray)
 if hit: end=hit.position
 var victim=null
 for b in bots:
  var v=b.position-start
  var along=v.dot(aim)
  if along>0 and along<start.distance_to(end) and (v-aim*along).length()<0.88:
   end=start+aim*along
   victim=b
 if victim:
  bots.erase(victim)
  victim.queue_free()
  kills+=1
  mix.cue("blast",-10.0)
 elif hit:
  mix.cue("blast",-17.0,1.6)
 var muzzle=muzzle_node.global_position
 kick=0.11
 var tracer=part(self,(muzzle+end)/2,Vector3(0.055,0.055,muzzle.distance_to(end)),"ffde61")
 if muzzle.distance_to(end)>0.01: tracer.look_at(end)
 shots.append([tracer,0.07])

func _physics_process(dt):
 mix.ambience(weather.strength,state)
 if audio_test: verify_audio(dt)
 if test: verify()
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
  cool=0.15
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
 if cells.is_empty() and p.distance_to(beacon)<1.9:
  state="Extracted"
  mix.cue("pickup",-9.0,.8)
  get_tree().create_timer(.34).timeout.connect(win_cue)
  hud.queue_redraw()
  return
 if spawn<=0 and bots.size()<12:
  spawn=2.6
  var pos=(p+Vector3.RIGHT.rotated(U,randf()*TAU)*10).clamp(Vector3(-17,0,-17),Vector3(17,0,17))
  if p.distance_to(pos)>5: crawler(pos)
 var nearest_bot=100.0
 for bot in bots:
  nearest_bot=minf(nearest_bot,bot.position.distance_to(p))
  var goal=p+U*0.53
  var dir=bot.position.direction_to(goal)
  bot.position+=dir*dt*2.05
  if dir.length()>0.01: bot.look_at(goal)
  for b in obstacles:
   var v=bot.position-b.position
   if abs(v.x)<2 and abs(v.z)<1.5:
    if 2-abs(v.x)<1.5-abs(v.z): bot.position.x=b.position.x+sign(v.x)*2
    else: bot.position.z=b.position.z+sign(v.z)*1.5
  if bot.position.distance_to(goal)<1.05 and immune<=0 and dash<=0:
   hp-=20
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
 if state=="inspect": return
 var ink=Color("10191fed")
 var cyan=Color(ICE)
 var gold=Color("ffb044")
 hud.draw_rect(Rect2(24,22,296,80),ink)
 hud.draw_rect(Rect2(24,22,5,80),gold)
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
  var focus=beacon
  var nearest=1000
  for c in cells:
   if c.position.distance_to(player.position)<nearest:
    nearest=c.position.distance_to(player.position)
    focus=c.position
  var loc=cam.unproject_position(focus+U).clamp(Vector2(55,125),Vector2(1225,590))
  hud.draw_circle(loc,10,Color.BLACK)
  hud.draw_circle(loc,7,cyan,false,3)
  label_at(loc+Vector2(-22,-17),"HOME" if cells.is_empty() else str(roundi(nearest))+" m",16)
  if immune>0.62 and not wind_test: hud.draw_rect(Rect2(0,0,1280,720),Color("ff503348"))
  hud.draw_rect(Rect2(953,648,302,48),ink)
  label_at(Vector2(974,679),"RIFLE   /   ∞        ESC   PAUSE",17)
  if pad: hud.draw_circle(cam.unproject_position(player.position+aim*3+U*0.7),8,cyan,false,2)
  return
 hud.draw_rect(Rect2(0,0,1280,720),Color("09121d55"))
 hud.draw_rect(Rect2(345,172,590,376),ink)
 hud.draw_rect(Rect2(345,172,590,5),gold)
 label_at(Vector2(381,222),"S C R A P F A L L      /      FIELD TEST  0.4.2",18,gold)
 label_at(Vector2(380,289),state.to_upper(),44)
 label_at(Vector2(382,329),"Collect five cyan cells and return to the landing ring.",19,cyan)
 label_at(Vector2(382,376),"WASD   Move       Shift   Sprint       Space   Dash",18)
 label_at(Vector2(382,410),"Mouse   Aim / fire       Q E   Rotate       Wheel   Zoom",18)
 label_at(Vector2(382,444),"Esc   Pause       R   Restart",18)
 label_at(Vector2(382,508),"ENTER  /  A     CONTINUE" if state in ["Deploy","Paused"] else "R  /  Y     RETRY",21,gold)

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
  crawler(Vector3(0.4,0,0))
  hp=20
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
  check(kills>0)
  if frame<0: return
  print("MOVEMENT COLLISION CAMERA COMBAT OK")
  for shot in shots: shot[0].queue_free()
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



