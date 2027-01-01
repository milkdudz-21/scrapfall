"""Generate the two placeable defenses with shared Scrapfall materials."""
from pathlib import Path
exec(Path(__file__).with_name('parts.py').read_text())
group=node('Footing')
for z,w,h,c in [(.12,1.88,.23,'joint'),(.26,1.75,.18,'metal'),(.45,1.65,.36,'gold'),(.66,1.48,.14,'joint'),(.77,1.28,.15,'brass')]:
 cyl((0,0,z),(w,w,h),c)
for i in range(8):
 a=pi*i/4
 shape((.794*sin(a),.794*cos(a),.395),(.214,.254,.435),'metal',.046,(0,0,-a))
 cyl((.798*sin(a),.798*cos(a),.626),(.128,.128,.05),'joint')
for i in [-1,1]:
 shape((0,i*.818,.43),(.418,.086,.234),'joint')
 for j in range(3):shape((j*.101-.101,i*.866,.43),(.068,.03,.105),'cyan')
group=node('Head',(0,0,.82))
cyl((0,0,.085),(1.11,1.11,.21),'metal')
shape((0,-.12,.42),(.99,1.16,.62),'joint',.135)
shape((0,-.17,.685),(1.054,1.02,.275),'gold',.106)
for j in range(5):shape((0,-.5+j*.142,.832),(.623,.062,.036),'joint')
for i in [-1,1]:
 cyl((i*.505,-.14,.466),(.52,.52,.24),'metal',Y)
 cyl((i*.641,-.14,.466),(.372,.372,.075),'joint',Y)
 cyl((i*.69,-.14,.466),(.211,.211,.031),'cyan',Y)
 shape((i*.256,.413,.458),(.425,.466,.444),'brass',.071)
 for y,d,length,c in [(.85,.243,.97,'metal'),(.716,.305,.285,'joint'),(1.24,.32,.307,'joint'),(1.116,.335,.062,'gold'),(1.405,.207,.05,'suit')]:
  cyl((i*.256,y,.46),(d,d,length),c,X)
node('Tip',(0,1.43,.46),group)
save('Turret')
group=node('Barricade')
shape((0,0,.136),(2.97,.94,.264),'joint',.055)
for j in [-1,0,1]:
 shape((j,0,.704),(.965,.56,1.05),'metal',.08)
 shape((j,0,1.2),(.99,.69,.18),'gold',.05)
 for i in [-1,1]:
  shape((j,.286*i,.796),(.775,.08,.562),'joint')
  for k in range(3):shape((j+.221*(k-1),.334*i,.82),(.115,.054,.315),'gold',.01,(0,-.41,0))
  shape((j,.369*i,.464),(.934,.131,.151),'brass')
for j in [-1.38,1.38]:
 shape((j,0,.724),(.206,.862,1.237),'brass',.064)
 shape((j,0,1.335),(.217,.614,.052),'lamp')
save('Wall')
