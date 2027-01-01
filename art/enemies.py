"""Rebuild the two enemy prefabs in Blender, using the same industrial materials as the engineer."""
from pathlib import Path
exec(Path(__file__).with_name('parts.py').read_text())
for name,color in [('optic',(1,.017,.002,1)),('hinge',(1,.26,.01,1))]:
 m=mats['lamp'].copy()
 m.name=name
 m.diffuse_color=color
 shader=m.node_tree.nodes.get('Principled BSDF')
 for key in ('Base Color','Emission Color'):shader.inputs[key].default_value=color
 mats[name]=m

def beam(a,z,width,c):
 a,z=Vector(a),Vector(z)
 return shape((a+z)/2,(width,width*.83,(z-a).length),c,width*.16,(z-a).to_track_quat('Z','Y').to_euler())

def hinge(p,d):
 cyl(p,(d,d,d*.86),'joint',Y)
 cyl(p,(d*.72,d*.72,d*.93),'metal',Y)
 cyl(p,(d*.41,d*.41,d),'brass',Y)

for heavy in [False,True]:
 h=1.24 if heavy else .69
 group=core=node('Chassis',(0,0,h))
 shape((0,0,0),(.86,1.32,.61),'joint',.15)
 for j in range(4):
  shape((0,-.57+j*.225,0),(.97,.155,.53),'metal',.042)
 for r,y,c in [(.69,.56,'suit'),(.59,.655,'metal'),(.51,.705,'rust'),(.43,.73,'joint'),(.347,.75,'optic'),(.194,.772,'lamp')]:
  cyl((0,y,0),(r,r,.095),c,X)
 for i in [-1,1]:
  shape((i*.439,.21,.02),(.16,.56,.29),'rust',.04,(0,0,-i*.29))
  shape((i*.525,.195,.05),(.018,.28,.054),'hinge')
 group=node('Shell',(0,0,0),core)
 for j in range(3):
  shape((0,.45-j*.45,.302+j*.037),(.79,.53,.169),'red',.05,(-.19,0,0))
  for i in [-1,1]:
   shape((i*.41,.445-j*.45,.228+j*.04),(.265,.496,.138),'red',.04,(-.2,i*.54,0))
   cyl((i*.283,.537-j*.45,.386+j*.037),(.058,.058,.038),'metal')
 for i in [-1,1]:
  beam((i*.31,-.27,.44),(i*.31,-.75,.64),.11,'joint')
  beam((i*.4,-.58,.2),(i*.44,-.954,.35),.17,'red')
 group=node('Cap',(0,-.045,.438),core)
 cyl((0,0,0),(.263,.263,.12),'joint')
 cyl((0,0,.077),(.18,.18,.12),'hinge')
 for j in range(2 if heavy else 4):
  i=(-1,1)[j%2]
  f=1 if j<2 else -1
  group=node('Leg'+str(j),(i*.34,0 if heavy else f*.255,h-.117))
  if heavy:
   hinge((0,0,0),.32)
   beam((0,0,0),(i*.159,-.465,-.41),.243,'metal')
   beam((i*.08,-.11,0),(i*.166,-.393,-.26),.27,'red')
   hinge((i*.159,-.465,-.41),.26)
   beam((i*.159,-.465,-.41),(i*.245,.04,-.93),.198,'joint')
   rod((i*.25,-.45,-.39),(i*.33,.05,-.92),.068,'brass')
   shape((i*.25,.06,-.981),(.36,.52,.219),'metal',.066)
   for t in [-1,1]:beam((i*.25+t*.085,.17,-.98),(i*.25+t*.111,.49,-1.05),.134,'joint')
   group=node('Pincer'+str(j),(i*.49,.028,0),core)
   cyl((i*.142,0,0),(.356,.356,.306),'hinge',Y)
   hinge((i*.34,0,0),.42)
   beam((i*.32,0,0),(i*.686,.362,-.195),.248,'metal')
   beam((i*.34,.02,.092),(i*.62,.32,-.058),.232,'red')
   hinge((i*.65,.367,-.211),.27)
   beam((i*.65,.37,-.21),(i*.638,.76,-.469),.299,'red')
   for t in [-1,1]:
    beam((i*.63,.74,-.46),(i*(.64+t*.197),1.06,-.65),.146,'metal')
    beam((i*(.64+t*.197),1.06,-.65),(i*(.635+t*.093),1.24,-.862),.097,'joint')
  else:
   knee=(i*.56,f*.335,.19)
   toe=(i*.72,f*.59,-.55)
   beam((0,0,0),knee,.135,'metal')
   beam((i*.15,f*.09,.107),knee,.166,'red')
   hinge(knee,.226)
   beam(knee,toe,.103,'joint')
   beam(knee,(i*.664,f*.495,-.203),.165,'red')
   rod((i*.732,f*.599,-.515),toe,.072,'metal')
 save('Scrapper' if heavy else 'Crawler')
