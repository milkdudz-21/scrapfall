"""Blender sources for the first Scrapfall production line."""
from pathlib import Path
exec(Path(__file__).with_name('parts.py').read_text())
for name in ['Generator','Drill','Factory']:
 group=node('Base')
 for z,w,h,c in [(.11,1.92,.22,'joint'),(.25,1.85,.12,'metal'),(.35,1.7,.1,'gold')]:
  shape((0,0,z),(w,w,h),c,.045)
 for i in [-1,1]:
  for j in [-1,1]:
   shape((i*.77,j*.77,.48),(.26,.26,.64),'brass')
   cyl((i*.77,j*.77,.84),(.21,.21,.12),'lamp')
 if name=='Drill':
  for i in [-1,1]:
   shape((i*.73,0,1.31),(.27,.39,1.94),'gold',.065)
   for k in range(4): shape((i*.73,-.2,1.06+k*.19),(.2,.04,.075),'joint')
  shape((0,0,2.28),(1.77,.67,.34),'metal',.09)
  group=node('Rotor')
  for z,w,h,c in [(2.51,.78,.2,'gold'),(2.65,.49,.1,'cyan'),(1.52,.33,1.22,'joint'),(.82,.71,.82,'metal')]:
   cyl((0,0,z),(w,w,h),c)
  for j in range(18):
   a=j*pi/4
   shape((.34*sin(a),.34*cos(a),.46+j*.047),(.33,.21,.14),'gold',.02,(0,.22,-a))
 elif name=='Generator':
  for i in [-1,1]:
   cyl((i*.57,0,1.04),(.48,.48,1.43),'metal')
   for j in range(5):cyl((i*.57,0,.68+j*.18),(.54,.54,.085),'joint')
  group=node('Rotor')
  for z,w,h,c in [(1.18,.69,1.56,'cyan'),(2,.94,.26,'gold'),(2.2,.67,.16,'joint')]:
   cyl((0,0,z),(w,w,h),c)
  for j in range(5):
   a=j*2*pi/5
   shape((.36*sin(a),.36*cos(a),1.15),(.12,.1,1.5),'joint',.02,(0,0,-a))
 else:
  shape((0,0,1.01),(1.64,1.58,1.22),'metal',.12)
  shape((0,0,1.6),(1.79,1.72,.32),'gold',.085)
  for i in [-1,1]:
   shape((i*.83,0,.84),(.07,1.13,.75),'joint')
   shape((i*.86,0,1.23),(.08,.99,.07),'cyan')
   for j in range(6):shape((j*.19-.49,i*.793,1.02),(.105,.08,.47),'joint',.02,(0,.24,0))
  group=node('Rotor')
  for j in range(4):
   cyl((.29*j-.43,0,1.89),(.21,.21,.42),'brass')
   cyl((.29*j-.43,0,2.14),(.18,.18,.11),'lamp')
 save(name)
group=node('Track')
shape((0,0,.09),(.99,1,.18),'joint')
for j in range(5):shape((0,.2*j-.4,.2),(.86,.16,.08),'metal')
for i in [-1,1]:
 shape((.45*i,0,.21),(.09,1,.19),'gold')
 shape((i*.13,0,.25),(.095,.42,.035),'cyan',.01,(0,0,i*.72))
save('Belt')
