"""Run in Blender background with --factory-startup --python art/build.py."""
import bpy as b, math, random
from pathlib import Path
from mathutils import Vector
from math import pi,sin,cos
root=Path(__file__).resolve().parent
random.seed(23)
b.ops.wm.read_factory_settings(use_empty=True)
b.context.preferences.filepaths.save_version=0
mats={}
for key,h in dict(ivory='efcd99',edge='fff0cd',suit='302933',joint='171c27',gold='ec8415',brass='a05219',metal='606272',cyan='10dfec',red='aa4427',rust='73332a',skin='a85f38',hair='46251c',sand='cb6742',stone='ab472e',light='e88d56',dark='73302b',plant='d79836',lamp='ffdd74').items():
 m=b.data.materials.new(key)
 m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF')
 rgba=[(int(h[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
 p.inputs['Base Color'].default_value=rgba
 m.diffuse_color=rgba
 p.inputs['Metallic'].default_value=.48 if key in ['metal','joint','brass'] else .09
 p.inputs['Roughness'].default_value=.42 if key in ['ivory','gold','metal'] else .79
 if key in ['cyan','lamp']:
  p.inputs['Emission Color'].default_value=rgba
  p.inputs['Emission Strength'].default_value=2
 mats[key]=m
def node(name,pos=(0,0,0),parent=None):
 o=b.data.objects.new(name,None)
 b.context.collection.objects.link(o)
 o.parent=parent
 o.location=pos
 o.empty_display_size=.08
 return o
def shape(p,d,c,r=.025,rot=(0,0,0),kind='box'):
 if kind=='box': b.ops.mesh.primitive_cube_add(size=1)
 elif kind=='round': b.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=.5)
 elif kind=='rock': b.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.5)
 else: b.ops.mesh.primitive_cylinder_add(vertices=16,radius=.5,depth=1)
 o=b.context.object
 for v in o.data.vertices:
  v.co=Vector([v.co[i]*d[i] for i in range(3)])
  if kind=='rock': v.co*=random.uniform(.75,1.26)
 o.parent=group
 o.location=p
 o.rotation_euler=rot
 o.data.materials.append(mats[c])
 if kind=='round':
  for f in o.data.polygons:f.use_smooth=True
 elif r:
  mod=o.modifiers.new('Edge radius','BEVEL')
  mod.width=min(r,min(d)*.38)
  mod.segments=2
  mod.harden_normals=True
  o.modifiers.new('Face normals','WEIGHTED_NORMAL')
 return o
def cyl(p,d,c,rot=(0,0,0)):return shape(p,d,c,.012,rot,'cyl')
def rod(a,z,w,c):
 a,z=Vector(a),Vector(z)
 return cyl((a+z)/2,(w,w,(a-z).length),c,(z-a).to_track_quat('Z','Y').to_euler())
def save(name):
 b.ops.wm.save_as_mainfile(filepath=str(root/(name+'.blend')),compress=True)
 b.ops.export_scene.gltf(filepath=str(root.parent/'game/assets'/(name+'.glb')),export_apply=True,export_animations=False,export_yup=True)
 b.ops.object.select_all(action='SELECT')
 b.ops.object.delete()
X=(pi/2,0,0)
Y=(0,pi/2,0)
