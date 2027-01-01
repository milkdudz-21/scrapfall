extends Node3D
# All time comes from the arena, so pausing also freezes the wreckage.
var age=0.0
var chunks=[]
var wreck=null
var lamp
var arcs=[]
var random=RandomNumberGenerator.new()
var impact=false
var next_arc=0.0
var arc_until=0.0
var duration=2.2
var start_height=0.0
var arena
var flash
var burst=false

func fragment(mesh,force):
 var piece=MeshInstance3D.new()
 piece.mesh=mesh.mesh
 add_child(piece)
 piece.global_transform=mesh.global_transform
 var outward=piece.position
 outward.y=0
 var dir=outward.normalized()+Vector3(random.randf_range(-.85,.85),0,random.randf_range(-.85,.85))
 var v=dir*random.randf_range(.65,force)+Vector3.UP*random.randf_range(1.4,force+1.1)
 var axis=Vector3(random.randf_range(-1,1),random.randf_range(-1,1),.4).normalized()
 chunks.append([piece,v,axis,random.randf_range(5,15),random.randf_range(1.38,2.15)])

func begin(bot,armor_only):
 arena=get_parent()
 position=bot.position
 random.seed=arena.fx_rng.randi()
 start_height=bot.chassis.position.y
 if armor_only:
  for panel in bot.shell.get_children():
   if panel is MeshInstance3D: fragment(panel,2.1)
  return
 lamp=OmniLight3D.new()
 add_child(lamp)
 lamp.position.y=start_height
 lamp.omni_range=3.6
 lamp.light_energy=0
 if bot.heavy:
  wreck=bot
  bot.reparent(self,true)
  duration=3.35
  for mesh in bot.surface:
   mesh.material_overlay=null
  lamp.light_color=Color("53cbff")
  var arc_mat=StandardMaterial3D.new()
  arc_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  arc_mat.albedo_color=Color("a4fdff")
  arc_mat.emission_enabled=true
  arc_mat.emission=Color("19aeff")
  arc_mat.emission_energy_multiplier=4.0
  for i in 24:
   var segment=arena.part(self,Vector3.ZERO,Vector3.ONE,"42fff4")
   segment.material_override=arc_mat
   segment.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   segment.visible=false
   arcs.append(segment)
 else:
  burst=true
  for mesh in bot.surface:
   if mesh.is_visible_in_tree(): fragment(mesh,4.6)
  bot.queue_free()
  lamp.light_color=Color("ff8226")
  flash=arena.part(self,Vector3.UP*start_height,Vector3.ONE,"ffde61")
  var sphere=SphereMesh.new()
  flash.mesh=sphere
  flash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  arena.scatter(global_position+Vector3.UP*start_height,20,false)
  dust(9)

func explode(body):
 arena=get_parent()
 position=body.position
 random.seed=arena.fx_rng.randi()
 burst=true
 start_height=.95
 lamp=OmniLight3D.new()
 add_child(lamp)
 lamp.position.y=1
 lamp.light_color=Color("ff6922")
 lamp.omni_range=6
 flash=arena.part(self,Vector3.UP,Vector3.ONE,"ffde61")
 flash.mesh=SphereMesh.new()
 flash.cast_shadow=0
 for mesh in body.find_children("*","MeshInstance3D",true,false):
  if mesh.is_visible_in_tree() and not mesh.get_parent().is_in_group("damage_fx"): fragment(mesh,5.)
 arena.scatter(position+Vector3.UP,26,false)
 dust(12)
 arena.mix.cue("blast",-9.,.68)

func dust(count):
 for i in count:
  var out=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/count)
  arena.weather.puff(global_position+out*.32+Vector3.UP*.15,out*1.5+Vector3.UP*.45,.83,1.85,false)

func discharge():
 var core=wreck.chassis.position+Vector3.UP*.28
 for strand in 3:
  var start=core
  var tip=Vector3(random.randf_range(-1.45,1.45),.08,random.randf_range(-1.05,1.05))
  if strand<2: tip=wreck.to_local(wreck.claws[strand].global_position)+Vector3((2*strand-1)*.62,.04,-.83)
  for j in 8:
   var f=(j+1)/8.0
   var end=core.lerp(tip,f)
   if j<7:
    end+=Vector3(random.randf_range(-.14,.14),random.randf_range(-.1,.21)+sin(PI*f)*.32,random.randf_range(-.15,.15))
   var seg=arcs[strand*8+j]
   seg.position=(start+end)*.5
   seg.look_at(global_position+end,Vector3.UP)
   seg.scale=Vector3(.022,.022,start.distance_to(end)+.01)
   start=end
 arc_until=age+.115
 next_arc=age+random.randf_range(.17,.34)

func collapse():
 var t=clampf(age/.54,0.,1.)
 var fall=t*t
 var bounce=sin(clampf((age-.54)*17,0.,PI))*.105
 wreck.chassis.position.y=lerpf(start_height,.39,fall)+bounce
 wreck.chassis.rotation.x=-.27*fall
 wreck.chassis.rotation.z=.16*fall
 for i in 2:
  var side=i*2-1
  wreck.limbs[i].rotation.x=lerpf(0,1.38,fall)
  wreck.limbs[i].position.y=lerpf(1.123,.22,fall)
  wreck.limbs[i].rotation.y=side*.83*fall
  wreck.claws[i].rotation.y=side*(.19+.38*fall)
  wreck.claws[i].rotation.x=.69*fall
 if t>=1 and not impact:
  impact=true
  arena.mix.cue("blast",-14.0,.65)
  arena.scatter(global_position+Vector3.UP*.24,14,false)
  dust(7)
  for mesh in wreck.surface:
   var mat=mesh.mesh.surface_get_material(0)
   if mat and mat.resource_name in ["optic","lamp","hinge"]:
    mesh.material_override=arena.mats[arena.DARK]
 if age>=next_arc and age<1.85: discharge()
 for segment in arcs: segment.visible=age<arc_until
 lamp.position.y=wreck.chassis.position.y+.35
 lamp.light_energy=2.6 if age<arc_until else .03
 if age>2.75: wreck.position.y=-1.3*clampf((age-2.75)/.58,0,1)

func advance(dt):
 age+=dt
 if wreck: collapse()
 if burst:
  lamp.light_energy=9.*maxf(0.,1.-age/.25)
  flash.visible=age<.16
  flash.scale=Vector3.ONE*maxf(.01,sin(minf(1.,age/.16)*PI)*1.32)
 for bit in chunks:
  var obj=bit[0]
  if not obj.visible: continue
  bit[1].y-=15.*dt
  obj.position+=bit[1]*dt
  obj.rotate(bit[2],bit[3]*dt)
  if obj.position.y<.072:
   obj.position.y=.072
   bit[1].y=absf(bit[1].y)*.38
   bit[1]*=.74
   bit[3]*=.61
  obj.scale=Vector3.ONE*clampf((bit[4]-age)*3.8,.001,1.)
  obj.visible=age<bit[4]
 if age>=duration: queue_free()

