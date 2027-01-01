"""Build the three Siege enemies with articulated meshes."""
from pathlib import Path
exec(Path(__file__).with_name('enemies.py').read_text().split("for heavy in")[0])
for name in ['Sentinel','Saboteur','Excavator']:
 boss=name=='Excavator'
 sent=name=='Sentinel'
 h=1.8 if boss else (1.34 if sent else .57)
 group=core=node('Chassis',(0,0,h))
 w=2.24 if boss else 1.04
 shape((0,0,0),(w,1.23*w,.78*w),'joint',.16)
 shape((0,0,.31*w),(w*1.06,w,.31*w),'gold' if boss else ('ivory' if sent else 'red'),.09)
 for j in range(5): shape(((j-2)*.14*w,0,.47*w),(.073*w,.52*w,.04*w),'joint')
 for i in [-1,1]:
  shape((i*.5*w,.08,-.02),(.2*w,.94*w,.43*w),'metal',.07)
  shape((i*.24*w,.62*w,.11*w),(.42*w,.12*w,.11*w),'optic',.02,(0,i*.21,0))
 if sent:
  for j in range(3):
   a=j*2*pi/3
   p=Vector((sin(a),cos(a),0))
   beam(p*.23,p*.82+Vector((0,0,-.58)),.19,'metal')
   beam(p*.82+Vector((0,0,-.58)),p*.95+Vector((0,0,-1.25)),.23,'ivory')
   cyl(p*.95+Vector((0,0,-1.23)),(.47,.47,.21),'joint')
  cyl((.61,.08,.34),(.24,.24,.69),'hinge')
  group=node('Emitter',(0,0,.59),core)
  for y,d,l,c in [(.32,.48,1.26,'metal'),(.87,.57,.24,'joint'),(1.03,.35,.15,'optic')]:
   cyl((0,y,0),(d,d,l),c,X)
 elif not boss:
  for i in [-1,1]:
   shape((i*.63,0,-.29),(.36,1.54,.51),'joint',.12)
   for j in range(6):shape((i*.63,j*.24-.62,-.05),(.37,.13,.09),'metal')
   beam((i*.42,.48,0),(i*.62,1.13,-.05),.24,'gold')
   beam((i*.62,1.13,-.05),(i*.25,1.42,-.21),.22,'brass')
   for k in range(3):shape((i*(.49+.05*k),.72+k*.12,.1),(.22,.067,.06),'joint')
  group=node('Reel',(0,-.13,.64),core)
  cyl((0,0,0),(.58,.58,.91),'hinge',Y)
  for i in [-1,1]:
   cyl((i*.48,0,0),(.78,.78,.09),'joint',Y)
   shape((i*.54,0,0),(.06,.15,.66),'gold')
 else:
  cyl((0,1.38,-.14),(.99,.99,.31),'brass',X)
  cyl((0,1.58,-.14),(.68,.68,.14),'hinge',X)
  for i in [-1,1]:
   group=core
   for j in [-1,1]:
    beam((i*.82,j*.81,0),(i*1.97,j*1.4,.15),.58,'metal')
    beam((i*1.97,j*1.4,.15),(i*2.19,j*1.78,-1.49),.54,'gold')
    hinge((i*1.97,j*1.4,.15),.76)
    shape((i*2.19,j*1.78,-1.53),(1.01,1.17,.52),'joint',.12)
    rod((i*1.5,j*1.32,.22),(i*1.96,j*1.69,-1.28),.19,'hinge')
   for j in range(3):cyl((i*.79,-.93+j*.31,1.06),(.24,.24,.76),'metal')
   group=node('Shutter'+str(i),(i*.27,1.72,-.14),core)
   shape((0,0,0),(.53,.18,1.02),'gold')
   for j in range(3):shape((0,.11,.29*j-.29),(.4,.04,.14),'joint',.01,(0,.4,0))
   group=node('Bit'+str(i),(i*1.29,.64,-.32),core)
   for j in range(10):
    d=1.19-.104*j
    cyl((0,.15+j*.23,0),(d,d,.29),'metal' if j%2 else 'joint',X)
    a=1.66*j
    for k in [-1,1]:shape((k*sin(a)*d*.5,.19+j*.23,k*cos(a)*d*.5),(.25,.24,.21),'gold',.02,(0,a,0))
 save(name)
