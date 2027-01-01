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
group=body=node('Torso')
shape((0,0,1.16),(.7,.49,.65),'suit',.15)
shape((0,.07,1.37),(.84,.55,.48),'ivory',.14)
shape((0,.28,1.25),(.44,.2,.31),'edge',.08)
shape((0,0,.98),(.82,.56,.16),'joint')
shape((0,.29,.98),(.23,.07,.15),'gold')
cyl((0,0,1.59),(.59,.59,.13),'joint')
shape((0,.05,1.78),(.48,.46,.49),'skin',kind='round')
shape((0,.11,1.68),(.42,.4,.25),'hair',.09)
shape((0,.28,1.74),(.095,.091,.09),'skin')
shape((0,.115,1.83),(.53,.43,.195),'joint',.075)
shape((0,.214,1.83),(.46,.27,.135),'cyan',.05)
shape((0,0,1.956),(.55,.56,.33),'gold',kind='round')
shape((0,.066,1.92),(.625,.67,.06),'gold')
shape((0,0,2.056),(.105,.46,.124),'brass')
shape((0,.286,2.007),(.14,.081,.121),'joint')
shape((0,.33,2.01),(.088,.02,.066),'lamp')
for i in [-1,1]:
 shape((i*.297,.324,1.475),(.104,.091,.27),'brass',.026,(.29,0,i*.15))
 shape((i*.298,.37,1.41),(.085,.076,.119),'gold')
 shape((i*.254,.012,1.799),(.082,.196,.177),'brass')
 for j in range(3):shape((i*.255,.405-j*.079,1.379),(.04,.022,.058),'metal')
group=node('Pack',(0,-.36,1.36),body)
shape((0,0,0),(.68,.29,.85),'joint',.07)
cyl((0,-.16,0),(.51,.51,.71),'cyan')
for h in [-.36,-.15,.15,.36]:cyl((0,-.16,h),(.558,.558,.076),'metal')
for i in [-1,1]:
 shape((.29*i,-.13,0),(.09,.19,.68),'brass')
 rod((i*.21,0,.37),(i*.21,0,.58),.065,'metal')
rod((-.21,0,.58),(.21,0,.58),.065,'metal')
for i in [-1,1]:
 group=node('Arm'+str(i),(i*.48,0,1.42),body)
 shape((0,.01,-.11),(.32,.36,.46),'suit',.13)
 shape((.033*i,0,.067),(.446,.57,.405),'ivory',.124,(0,i*.29,0))
 cyl((i*.27,0,.104),(.196,.196,.047),'gold',Y)
 cyl((i*.289,0,.104),(.083,.083,.026),'ivory',Y)
 for j in range(8):
  a=j*pi/4
  shape((i*.268,.103*sin(a),.104+.103*cos(a)),(.056,.047,.053),'gold',.004,(-a,0,0))
 shape((0,.266,-.19),(.31,.49,.3),'ivory',.075)
 shape((0,.43,-.19),(.33,.087,.31),'gold')
 shape((0,.565,-.19),(.24,.25,.24),'suit',.07)
 for side in [-1,1]:
  cyl((.047*i,.193*side,.133),(.055,.055,.042),'metal',X)
 shape((0,.278,-.039),(.233,.26,.076),'brass')
 shape((0,.278,.001),(.147,.18,.045),'metal')
 group=hip=node('HipL' if i==1 else 'HipR',(i*.235,0,.91))
 shape((0,0,-.205),(.365,.41,.49),'suit',.106)
 shape((0,.05,-.18),(.38,.405,.325),'ivory',.072)
 shape((i*.162,0,-.033),(.16,.27,.25),'brass')
 group=node('ShinL' if i==1 else 'ShinR',(0,0,-.417),hip)
 cyl((0,0,0),(.265,.265,.37),'joint',Y)
 shape((0,.165,0),(.3,.19,.26),'edge',.07)
 shape((0,0,-.19),(.391,.415,.341),'ivory',.058)
 shape((0,.071,-.365),(.424,.603,.214),'ivory',.067)
 shape((0,.071,-.449),(.444,.63,.084),'joint')
 shape((0,.227,-.292),(.44,.093,.093),'gold')
group=node('Rifle',(.24,.68,1.29),body)
shape((0,.067,0),(.23,1.05,.221),'joint')
shape((0,.09,.033),(.25,.68,.224),'gold',.04)
for j in range(5):shape((0,.025+j*.075,.145),(.17,.035,.016),'joint',.003)
cyl((0,.75,0),(.134,.134,.49),'metal',X)
cyl((0,.95,0),(.185,.185,.22),'joint',X)
cyl((0,-.09,.207),(.137,.137,.35),'metal',X)
cyl((0,-.268,.207),(.088,.088,.015),'cyan',X)
shape((0,-.07,-.189),(.14,.22,.27),'metal')
rod((-.7,-.155,-.06),(-.24,.23,-.06),.213,'ivory')
rod((.26,-.13,-.07),(0,-.069,-.08),.18,'suit')
shape((-.103,.24,-.055),(.28,.2,.205),'suit',.067)
for j in range(4):shape((-.126,.17+j*.047,-.07),(.154,.036,.16),'metal',.01)
for i in [-1,1]:
 for j in range(3):shape((i*.13,.15+j*.082,.063),(.018,.042,.077),'joint')
 cyl((.096*i,.963,0),(.023,.023,.032),'brass',Y)
node('Muzzle',(0,1.06,0),group)
save('Engineer')
group=node('Salvager')
shape((0,0,.54),(2.87,1.85,.92),'joint',.15)
shape((0,0,.98),(2.81,1.79,.99),'gold',.168)
for i in [-1,1]:
 shape((i*.95,0,.88),(.27,1.94,1.42),'brass',.08)
 shape((i*1.39,0,.91),(.21,1.32,.67),'metal')
 for j in range(8):
  shape((i*1.5,j*.146-.52,.91),(.05,.072,.45),'joint')
 for j in range(4):
  cyl((j*.63-.94,.908*i,.356),(.52,.52,.18),'metal',X)
  cyl((j*.63-.94,i*1.007,.356),(.298,.298,.068),'joint',X)
 shape((0,.901*i,1.05),(1.43,.17,.53),'joint')
 for j in range(5):shape((j*.25-.5,i,1.08),(.147,.05,.095),'cyan')
 for x in [-1,1]:
  shape((x*1.09,i*.963,1.29),(.207,.11,.11),'lamp')
shape((0,0,1.48),(1.46,1.44,.157),'joint')
for j in range(7):shape((0,j*.172-.51,1.58),(1.12,.081,.073),'metal')
for i in [-1,1]:
 for y in [-.57,.57]:cyl((i*.946,y,1.595),(.145,.145,.06),'metal')
for x in [-1,1]:
 for y in [-1,1]:
  for i in range(4):shape((x*(.42+i*.175),y*.74,1.5),(.069,.205,.031),'suit',.002,(0,0,.34))
  rod((x*1.226,y*.64,1.38),(x*1.226,y*.64,1.59),.06,'metal')
 rod((x*1.226,.64,1.59),(x*1.226,-.64,1.59),.06,'metal')
save('Salvager')
group=node('Rib')
for i in range(9):
 a=i*.26-.35
 shape((1.81*sin(a),0,1.81*cos(a)-.39),(.526,.35,.26),'rust',.027,(0,a,0))
 shape((1.946*sin(a),0,1.946*cos(a)-.39),(.551,.48,.075),'red',.016,(0,a,0))
 for side in [-1,1]:cyl((1.81*sin(a),.185*side,1.81*cos(a)-.39),(.103,.103,.055),'metal',X)
save('Rib')
group=node('Mesa')
for i in range(12):
 x=random.uniform(-1.6,1.6)
 y=random.uniform(-1,1)
 h=random.uniform(1,3.6)
 shape((x,y,h*.27),(random.uniform(1,2.7),2.4,h),random.choice(['stone','rust','sand']),.027,(0,0,x),'rock')
save('Mesa')
group=node('Talus')
for j in range(11):
 w=random.uniform(.08,.47)
 shape((random.uniform(-.8,.8),random.uniform(-.55,.55),.06),(w,w*.9,w*.89),random.choice(['light','stone','rust','sand']),0,(0,j,j),'rock')
for j in range(8):
 shape((.13,.1,.162),(.048,.052,random.uniform(.31,.56)),'plant',0,(random.uniform(-.85,.85),random.uniform(-.85,.85),0),'rock')
save('Talus')
