extends Node3D
# Separate RNG and fixed pools keep cosmetic effects independent of combat.
var rng=RandomNumberGenerator.new()
var tracks=[]
var clouds=[]
var flecks=[]
var cursor=0
var plume=0
var travelled=0.0
var side=1
var wind=Vector3(1,0,-.26).normalized()
var strength=0.0
var clock=0.0
var dawn=0.0

func patch(material,size):
 var item=MeshInstance3D.new()
 var quad=PlaneMesh.new()
 quad.size=size
 item.mesh=quad
 item.material_override=material
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 item.visible=false
 add_child(item)
 return item

func _ready():
 rng.seed=902
 var sole=ShaderMaterial.new()
 sole.shader=preload("res://assets/print.gdshader")
 var dust=ShaderMaterial.new()
 dust.shader=preload("res://assets/dust.gdshader")
 var noise=FastNoiseLite.new()
 noise.frequency=.029
 noise.fractal_octaves=4
 var tex=ImageTexture.create_from_image(noise.get_image(256,256))
 dust.set_shader_parameter("clouds",tex)
 for i in 48:
  tracks.append([patch(sole,Vector2(.36,.59)),0.0])
 for i in 84:
  clouds.append([patch(dust,Vector2.ONE),0.0,1.0,Vector3.ZERO,1.0])
 var grit=StandardMaterial3D.new()
 grit.albedo_color=Color("ffd27e")
 grit.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for i in 160:
  var g=patch(grit,Vector2(.075,.018))
  g.rotation.y=.25
  g.position=Vector3(rng.randf_range(-20,20),rng.randf_range(.08,.82),rng.randf_range(-20,20))
  flecks.append(g)

func puff(p,velocity,duration,width,air):
 var i=plume%54
 plume+=1
 if air:
  i=54+int(dawn)%30
  dawn+=1
 var entry=clouds[i]
 var obj=entry[0]
 obj.position=p
 obj.rotation.y=.25+rng.randf_range(-.16,.16)
 obj.rotation.z=rng.randf_range(-.016,.016) if air else 0.0
 obj.visible=true
 entry[1]=duration
 entry[2]=duration
 entry[3]=velocity
 entry[4]=width

func step_at(p,dir,speed):
 if p.distance_to(Vector3(0,0,3))<2.33: return
 var sprint=speed>6
 if speed<12:
  var track=tracks[cursor%tracks.size()]
  cursor+=1
  var mark=track[0]
  mark.position=p+Vector3.UP*.014
  mark.rotation.y=atan2(-dir.x,-dir.z)+side*.095
  mark.visible=true
  track[1]=1.0
 for n in (5 if sprint else 3):
  var v=-dir*rng.randf_range(.15,1.45)+wind*.34+Vector3.UP*rng.randf_range(.13,.55)
  puff(p+Vector3.UP*.055,v,rng.randf_range(.48,1.12),rng.randf_range(.85,1.6)*(1.55 if sprint else 1.),false)

func update_sand(dt,p,delta):
 var before=clock
 clock+=dt
 strength=.12+.88*pow(.5+.5*sin(clock*.54-1.35),2)
 if int(before*6)!=int(clock*6):
  var spawn=p+Vector3(rng.randf_range(-13,-1),rng.randf_range(.12,1.0),rng.randf_range(-8,10))
  puff(spawn,wind*rng.randf_range(2.3,4.5),4.9,rng.randf_range(6,14),true)
 var dist=delta.length()
 travelled+=dist
 var speed=dist/dt
 if travelled>(.48 if speed>12 else 1.12):
  travelled=0
  side=-side
  var dir=delta.normalized()
  step_at(p-dir*.25+dir.cross(Vector3.UP)*.215*side,dir,speed)
 for track in tracks:
  if track[1]<=0: continue
  track[1]=maxf(0,track[1]-dt*(.05+.095*strength))
  track[0].visible=track[1]>0
  track[0].set_instance_shader_parameter("opacity",smoothstep(0,.87,track[1]))
 for i in clouds.size():
  var entry=clouds[i]
  if entry[1]<=0: continue
  var obj=entry[0]
  entry[1]=maxf(0,entry[1]-dt)
  var age=1.0-entry[1]/entry[2]
  var air=i>=54
  obj.visible=entry[1]>0
  obj.position+=dt*(entry[3]+wind*strength*(2.0 if air else .53))
  var sz=entry[4]*(.55+age if air else .32+age)
  obj.scale=Vector3(sz,1,sz*(.32 if air else .84))
  obj.set_instance_shader_parameter("opacity",sin(age*PI)*(.47*strength if air else .68))
  obj.set_instance_shader_parameter("drift",i*.713+age*.23)
 for i in flecks.size():
  var g=flecks[i]
  g.visible=i<strength*flecks.size()
  g.position+=dt*wind*(3.+strength*5.+i%4)
  g.position.x=wrapf(g.position.x,-20,20)
  g.position.z=wrapf(g.position.z,-20,20)

