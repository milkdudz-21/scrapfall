extends Node3D
var light=OmniLight3D.new()
var motes=[]
var clock=0.

func _ready():
 add_to_group("damage_fx")
 add_child(light)
 light.light_color=Color("ff6716")
 light.omni_range=3.6
 for i in 21:
  var m=MeshInstance3D.new()
  m.mesh=SphereMesh.new()
  m.mesh.radial_segments=8
  m.mesh.rings=4
  m.cast_shadow=0
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.material_override=mat
  add_child(m)
  motes.append(m)

func advance(dt,ratio):
 clock+=dt
 var burning=ratio<=.35
 light.visible=burning
 light.light_energy=2.+sin(clock*27)*.56
 for i in motes.size():
  var m=motes[i]
  var smoke=i<9
  m.visible=smoke or burning
  if not m.visible: continue
  var t=fposmod(clock*(.68 if smoke else 2.2)+i*.382,1.)
  var x=sin(i*4.7+clock*3)*(.23 if smoke else .42)
  m.position=Vector3(x+t*t*(.94 if smoke else .14),t*(2.75 if smoke else 1.22),cos(i*4.7)*.21)
  if smoke:
   m.scale=Vector3.ONE*(.29+t*.85)
   m.material_override.albedo_color=Color(.13,.115,.11,(1.-t)*(.83 if burning else .58))
  else:
   m.scale=Vector3(.47,1.18,.47)*(1.-t)
   m.material_override.albedo_color=Color(1.,.8-.77*t,.08,1.-t*t)

