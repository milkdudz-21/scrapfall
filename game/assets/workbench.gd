extends RefCounted
const ITEMS=["Scrap","Circuits","Plating"]
const SOURCE=["Both enemies","Crawler","Scrapper"]
const NAMES=["Pulse rifle","Suit armor","Scattergun","Plasma rifle","Hull patch"]
const INFO=["Rifle damage  1 → 2 per hit","Incoming damage  −5 per hit","5 pellets  /  8 m  /  0.60 s","4 damage  /  22 m  /  0.45 s","Restore up to 35 hull now"]
const PRICES=[Vector3i(2,2,0),Vector3i(3,0,1),Vector3i(4,1,1),Vector3i(5,3,1),Vector3i(2,0,0)]
const WEAPONS=["RIFLE","SCATTERGUN","PLASMA"]
const DELAY=[.15,.60,.45]
const REACH=[19,8,22]
const GOLD=Color("ffb453")
const TEAL=Color("66f5d6")
const MUTED=Color("acbfc7")
const DARK=Color("10191f")
var stock=Vector3i.ZERO
var installed=[false,false,false,false,false]
var selected=0
var weapon=0
var note=""
var toast=""
var until=0.0
var gear=[]
var original=[]
var owner

func mount(game):
 owner=game
 for child in game.gun.get_children():
  if child is MeshInstance3D and child.position.z<-.47: original.append(child)
 for i in 4:
  var holder=Node3D.new()
  if i==1: game.torso.add_child(holder)
  else: game.gun.add_child(holder)
  gear.append(holder)
  holder.hide()
 game.part(gear[0],Vector3(0,.135,-.21),Vector3(.24,.084,.34),game.ICE)
 for s in [-1,1]:
  game.part(gear[1],Vector3(.535*s,1.685,0),Vector3(.405,.067,.54),game.GOLD).rotation.z=-s*.28
  game.part(gear[1],Vector3(.73*s,1.48,0),Vector3(.082,.29,.40),game.DARK)
  game.part(gear[2],Vector3(.115*s,0,-.59),Vector3(.104,.57,.104),game.DARK,1).rotation.x=PI/2
  game.part(gear[2],Vector3(.115*s,0,-.866),Vector3(.086,.05,.086),game.GOLD,1).rotation.x=PI/2
 game.part(gear[2],Vector3(0,0,-.43),Vector3(.5,.32,.25),game.GOLD)
 game.part(gear[3],Vector3(0,0,-.75),Vector3(.16,.82,.16),game.ICE,1).rotation.x=PI/2
 for j in 4:
  game.part(gear[3],Vector3(0,0,-.45-.225*j),Vector3(.209,.078,.209),game.DARK,1).rotation.x=PI/2

func equip(i):
 if i!=0 and not installed[i+1]: return
 weapon=i
 for mesh in original: mesh.visible=i==0
 gear[0].visible=i==0 and installed[0]
 gear[1].visible=installed[1]
 gear[2].visible=i==1
 gear[3].visible=i==2
 owner.muzzle_node.position.z=[-1.06,-.9,-1.18][i]

func collect(amount):
 var heavy=amount==3
 stock+=Vector3i(amount,0 if heavy else 1,1 if heavy else 0)
 toast="+%d SCRAP     +1 %s" % [amount,"PLATING" if heavy else "CIRCUIT"]
 until=owner.elapsed+1.65

var tiers=[1,1,0,0]
const POWER=[[0,1,2,3], [0,0,5,9], [0,1,2,3], [0,4,6,8]]
func slot():
 return 0 if weapon==0 else weapon+1

func rank():
 return tiers[slot()]

func damage():
 return POWER[slot()][rank()]

func armor():
 return POWER[1][tiers[1]]

func interval():
 return DELAY[weapon]*(.85 if rank()==3 else 1.)

func price(i):
 if i==4 or not installed[i]: return PRICES[i]
 if tiers[i]==3: return Vector3i.ZERO
 return Vector3i(4,0,2) if i==1 else Vector3i(2+tiers[i]*2,tiers[i]+1,1)

func details(i):
 if i==4: return INFO[4]
 var t=tiers[i]
 var stat=["Damage","Damage blocked","Damage per pellet","Damage"][i]
 var result="T%d   %s  %d"%[t,stat,POWER[i][t]]
 if t==0: return "T1   "+INFO[i]
 if t<3: result+="   →   T%d   %d"%[t+1,POWER[i][t+1]]
 if i!=1 and t>=2: result+="    •    T3  −15% delay"
 return result

func reason(i):
 if i!=4 and tiers[i]>=3: return "MAX TIER"
 if i==4 and owner.hp>=100: return "HULL FULL"
 for j in 3:
  if stock[j]<price(i)[j]: return "NEED MATERIALS"
 return "CRAFT"

func craft():
 var i=selected
 if reason(i)!="CRAFT":
  note="Maximum tier" if reason(i)=="MAX TIER" else ("Hull is full" if reason(i)=="HULL FULL" else "Collect the missing parts")
  return
 stock-=price(i)
 if i==4:
  var heal=mini(35,100-owner.hp)
  owner.hp+=heal
  note="Hull repaired  +%d" % heal
 else:
  tiers[i]+=1
  installed[i]=true
  equip(i-1 if i>=2 else (0 if i==0 else weapon))
  note=NAMES[i]+" fitted   T"+str(tiers[i])
 owner.mix.cue("pickup",-12.,.87)

func cycle_weapon():
 for i in range(1,4):
  var n=(weapon+i)%3
  if n==0 or installed[n+1]:
   equip(n)
   return

func handle(e,key,btn):
 if key in [KEY_I,KEY_TAB] or btn==2:
  if owner.state in ["","Inventory"]:
   owner.state="Inventory" if owner.state=="" else ""
   note=""
   return true
 if owner.state=="Inventory":
  if key==KEY_M: owner.mix.adjust(key)
  if key==KEY_ESCAPE or btn in [1,6]: owner.state=""
  if key in [KEY_UP,KEY_DOWN,KEY_W,KEY_S] or btn in [11,12]:
   selected=posmod(selected+(-1 if key in [KEY_UP,KEY_W] or btn==11 else 1),5)
   note=""
  if key in [KEY_ENTER,KEY_SPACE] or btn==0: craft()
  if e is InputEventMouseButton and e.button_index==1:
   for i in 5:
    if Rect2(174,214+i*68,396,61).has_point(e.position):
     selected=i
     note=""
   if Rect2(617,510,454,50).has_point(e.position): craft()
   if Rect2(981,85,112,50).has_point(e.position): owner.state=""
  return true
 if owner.state=="":
  if key in [KEY_1,KEY_2,KEY_3]: equip(key-KEY_1)
  if key==KEY_F or btn==13: cycle_weapon()
 return false

func panel(x,y,w,h,c):
 owner.hud.draw_rect(Rect2(x,y,w,h),c)

func text_at(x,y,t,size=17,c=Color.WHITE):
 owner.label_at(Vector2(x,y),t,size,c)

func draw():
 panel(0,0,1280,720,Color("050e16b8"))
 panel(145,68,990,584,DARK)
 panel(145,68,990,5,GOLD)
 text_at(174,118,"FIELD WORKBENCH",29)
 text_at(548,114,"RUN ONLY    /    COMBAT PAUSED",15,TEAL)
 text_at(992,114,"ESC   CLOSE",15,GOLD)
 for j in 3:
  var x=174+313*j
  panel(x,139,300,55,Color("24323a"))
  text_at(x+16,174,ITEMS[j].to_upper(),17,MUTED)
  text_at(x+234,175,str(stock[j]),23,GOLD)
 for i in 5:
  var y=214+i*68
  panel(174,y,396,61,Color("35464b") if selected==i else Color("1c282f"))
  panel(174,y,4,61,GOLD if selected==i else Color("3b484d"))
  text_at(193,y+27,NAMES[i],19)
  text_at(194,y+48,reason(i),13,TEAL if reason(i)=="CRAFT" else MUTED)
  text_at(519,y+37,("T"+str(tiers[i]) if i<4 and tiers[i] else "—"),15,GOLD)
 var ready=reason(selected)=="CRAFT"
 text_at(617,246,NAMES[selected],26,GOLD)
 text_at(617,278,details(selected),16)
 text_at(617,325,"PART",14,MUTED)
 text_at(801,325,"SOURCE",14,MUTED)
 text_at(963,325,"HELD / COST",14,MUTED)
 for j in 3:
  var y=361+j*39
  var cost=price(selected)[j]
  text_at(617,y,ITEMS[j])
  text_at(801,y,SOURCE[j],16,MUTED)
  text_at(982,y,"%d / %d" % [stock[j],cost],18,Color("ff957a") if stock[j]<cost else TEAL)
 text_at(617,484,note if note else "HULL   %d / 100     •     %s" % [owner.hp,WEAPONS[weapon]],17,TEAL)
 panel(617,510,454,50,GOLD if ready else Color("34434a"))
 text_at(641,542,"ENTER     CRAFT & FIT" if ready and selected!=4 else ("ENTER     REPAIR" if ready else reason(selected)),18,DARK if ready else MUTED)
 text_at(175,609,"↑ ↓   Select      /      Enter   Craft      /      Tab   Return      /      1–3   Switch weapons in combat",17,MUTED)

