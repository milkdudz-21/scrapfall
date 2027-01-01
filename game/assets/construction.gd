extends RefCounted
const U=Vector3.UP
const TYPES=["Turret","Wall","Generator","Drill","Factory","Belt"]
const PRICES=[Vector3i(3,1,0),Vector3i(2,0,0),Vector3i(3,1,0),Vector3i(3,0,0),Vector3i(4,1,0),Vector3i(1,0,0)]
const GOLD=Color("ffbb54")
const GREEN=Color("64ffe1")
var line=preload("res://assets/industry.gd").new()
var game
var units=[]
var ghosts=[]
var tint=StandardMaterial3D.new()
var kind=0
var turns=0
var cursor=Vector3.ZERO
var pos=Vector3.ZERO
var half=Vector3.ZERO
var selected
var reason=""
var old_zoom

func mount(g):
 game=g
 line.mount(self)
 tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for asset in TYPES:
  var ghost=g.place(asset,Vector3.ZERO)
  ghosts.append(ghost)
  ghost.hide()
  for mesh in ghost.find_children("*","MeshInstance3D",true,false):
   mesh.material_override=tint
   mesh.cast_shadow=0

func inside(delta,h):
 return abs(delta.x)<h.x and abs(delta.z)<h.z

func blocks(p):
 for u in units:
  if u.kind!=5 and inside(p-u.pos,u.half+Vector3.ONE*.5): return true
 return false

func validate(free=false):
 if kind==3 and pos not in line.SEAMS: return "Place on cyan ore"
 if abs(pos.x)+half.x>31 or abs(pos.z)+half.z>31: return "Outside arena"
 if not free and pos.distance_to(game.player.position)>8: return "Beyond 8 m"
 if inside(pos-game.beacon,half+Vector3.ONE*2): return "Landing zone"
 if inside(pos-game.player.position,half+Vector3.ONE*.55): return "Engineer in way"
 for b in game.obstacles:
  if inside(pos-b.position,half+b.get_child(0).shape.size*.5): return "Terrain blocked"
 for u in units:
  if inside(pos-u.pos,half+u.half): return "Occupied"
 for cell in game.cells:
  if inside(pos-cell.position,half+Vector3.ONE*.6): return "Cell in way"
 for drop in game.loot:
  if inside(pos-drop[0].position,half+Vector3.ONE*.4): return "Salvage in way"
 for b in game.bots:
  if inside(pos-b.position,half+Vector3.ONE*.85): return "Enemy in way"
  if b.phase in ["strike","windup"]:
   for i in 21:
    if inside(pos-b.position.lerp(b.target,i*.05),half+Vector3.ONE*.6): return "Attack lane"
 if free: return ""
 var left=game.bench.stock-PRICES[kind]
 if left.x<0 or left.y<0: return "Need materials"
 return ""

func preview():
 if not game.build_test:
  var m=game.get_viewport().get_mouse_position()
  cursor=Plane(U,0).intersects_ray(game.cam.project_ray_origin(m),game.cam.project_ray_normal(m))
 selected=null
 for u in units:
  if inside(cursor-u.pos,u.half): selected=u
 pos=cursor.round() if kind not in [1,5] else cursor.floor()+Vector3(.5,0,.5)
 pos.y=0
 half=Vector3(1,0,1) if kind!=1 else (Vector3(.5,0,1.5) if turns%2 else Vector3(1.5,0,.5))
 if kind==5: half=Vector3(.5,0,.5)
 reason=validate()
 tint.albedo_color=Color("57ffcea0") if reason=="" else Color("ff513698")
 for i in TYPES.size():
  ghosts[i].visible=i==kind and selected==null
  ghosts[i].position=pos
  ghosts[i].rotation.y=turns*PI/2
 game.hud.queue_redraw()

func handle(e,key):
 if game.state=="" and key==KEY_B:
  game.state="Build"
  old_zoom=game.zoom
  game.zoom=maxf(19,game.zoom)
  game.camera()
  preview()
  return true
 if game.state!="Build": return false
 if key in [KEY_B,KEY_ESCAPE] or (e is InputEventJoypadButton and e.button_index==1):
  for ghost in ghosts: ghost.hide()
  game.state=""
  selected=null
  game.zoom=old_zoom
  game.camera()
  game.hud.queue_redraw()
  return true
 if key>=KEY_1 and key<=KEY_6: kind=key-KEY_1
 if key==KEY_L: line.deploy()
 if key==KEY_R: turns=(turns+1)%4
 preview()
 if selected!=null:
  if key==KEY_U: upgrade(selected)
  if key==KEY_P and selected.kind==2:
   selected.enabled=not selected.enabled
   line.network()
  if key==KEY_G and selected.kind==0 and selected.rounds<60 and game.bench.stock.x>0:
   selected.rounds=mini(60,selected.rounds+12)
   game.bench.stock.x-=1
  if key==KEY_R and selected.kind==5:
   selected.dir=selected.dir.rotated(U,PI/2).round()
   selected.body.get_child(0).rotate_y(PI/2)
   if selected.cargo: line.move_item(selected)
   line.network()
  if key==KEY_F and selected.hp<selected.cap and game.bench.stock.x>0:
   game.bench.stock.x-=1
   if selected.kind==5: selected.enabled=true
   selected.hp=mini(selected.cap,selected.hp+40)
   heat(selected,0.)
   game.mix.cue("pickup",-15.,1.2)
  elif key==KEY_X:
   if not selected.free: game.bench.stock.x+=1
   remove(selected)
 elif reason=="" and (key==KEY_ENTER or (e is InputEventMouseButton and e.button_index==1)):
  construct()
 preview()
 return true

func construct(free=false):
 var body=StaticBody3D.new()
 game.add_child(body)
 body.position=pos
 if kind!=5: game.collision(body,U*.7,half*2+U*1.4)
 var model=game.place(TYPES[kind],Vector3.ZERO,turns*PI/2,1.,body)
 var cap=CAPS[kind][0]
 units.append({"tier":1,"fx":null,"body":body,"pos":pos,"half":half,"hp":cap,"cap":cap,"kind":kind,
  "head":model.find_child("Head",true,false),"tip":model.find_child("Tip",true,false),"delay":.25})
 var u=units.back()
 line.setup(u,turns,model)
 body.set_meta("unit",u)
 u.free=free
 line.network()
 if not free: game.bench.stock-=PRICES[kind]
 game.refresh_paths(pos)
 if not free: game.mix.cue("pickup",-14.,.74)

func remove(u):
 units.erase(u)
 line.network()
 u.body.queue_free()
 game.refresh_paths(u.pos)
 game.mix.cue("blast",-16.,.86)

func attack(bot,dt,p):
 if bot.special: return bot.advance(dt,p)
 if bot.phase=="hunt":
  bot.defense=null
  var nearest=4.5 if bot.heavy else 3.
  for u in units:
   if u.kind==5 and bot.position.distance_to(u.pos)>1.5: continue
   var edge=(bot.position-u.pos).clamp(-u.half,u.half)+u.pos
   var dist=edge.distance_to(bot.position)
   if dist<nearest and game.clear_lane(bot.position,edge.move_toward(bot.position,.55)):
    nearest=dist
    bot.defense=u
    p=edge
 elif bot.defense!=null: p=bot.target
 if not bot.tick(dt,game,p): return false
 if bot.defense==null: return true
 var u=bot.defense
 harm(u,30 if bot.heavy else 15,bot.target)
 return false

func harm(u,amount,at):
 if u in units:
  u.hp-=amount
  game.scatter(at+U,10,false)
  game.mix.cue("blast",-14.,.92)
  if u.hp<=0:
   var fx=preload("res://assets/destruction.gd").new()
   game.add_child(fx)
   fx.explode(u.body)
   game.effects.append(fx)
   remove(u)

const CAPS=[[80,120,170],[120,200,320],[100,150,220],[100,150,220],[120,180,260],[40,60,80]]
const RANGES=[9,11,13]
const DELAYS=[.65,.52,.42]
const HITS=[1,2,3]

func price(u):
 return Vector3i(2*u.tier+1,u.tier if u.kind==0 else 0,0 if u.kind==0 else u.tier)

func upgrade(u):
 if u.tier>=3: return
 var left=game.bench.stock-price(u)
 if left.x<0 or left.y<0 or left.z<0: return
 game.bench.stock=left
 var cap=CAPS[u.kind][u.tier]
 u.hp+=cap-u.cap
 u.cap=cap
 u.tier+=1
 line.network()
 heat(u,0.)
 game.mix.cue("pickup",-12.,1.35)

func heat(u,dt):
 if u.hp==u.cap:
  if u.fx:
   u.fx.queue_free()
   u.fx=null
  return
 if not u.fx:
  u.fx=preload("res://assets/heat.gd").new()
  u.body.add_child(u.fx)
  u.fx.position=Vector3(.19,1.64 if u.kind==0 else 1.35,.1)
 u.fx.advance(dt,float(u.hp)/u.cap)

func tick(dt):
 line.tick(dt)
 for u in units:
  heat(u,dt)
  if u.kind!=0 or u.rounds<=0: continue
  u.delay-=dt
  var nearest=RANGES[u.tier-1]
  var target=null
  for bot in game.bots:
   if bot.special and bot.buried: continue
   var d=bot.position.distance_to(u.pos)
   if d>=nearest: continue
   var ray=PhysicsRayQueryParameters3D.create(u.pos+U,bot.position+U)
   ray.exclude=[u.body.get_rid(),game.player.get_rid()]
   if game.get_world_3d().direct_space_state.intersect_ray(ray): continue
   nearest=d
   target=bot
  if target==null: continue
  u.head.look_at(target.position+U*u.head.global_position.y)
  if u.delay>0: continue
  u.rounds-=1
  u.delay=DELAYS[u.tier-1]
  var start=u.tip.global_position
  var end=target.position+U*target.chassis.position.y
  var beam=game.part(game,(start+end)*.5,Vector3(.06,.06,start.distance_to(end)),game.ICE)
  beam.look_at(end)
  game.shots.append([beam,.1])
  game.mix.cue("shot",-17.,1.38)
  game.damage_bot(target,HITS[u.tier-1])

func bars():
 for u in units:
  var info=line.status(u)
  if info!="" and (u.kind!=5 or not u.enabled):
   var loc=game.cam.unproject_position(u.pos+U*2.65)
   var w=info.length()*8+16
   game.hud.draw_rect(Rect2(loc-Vector2(w*.5,15),Vector2(w,21)),Color("10191feb"))
   game.label_at(loc-Vector2(w*.5-7,0),info,12,GOLD if info in ["NO POWER","BLOCKED","EMPTY","OFF"] else GREEN)
  if u.hp==u.cap and (game.state!="Build" or u.kind==5): continue
  var pt=game.cam.unproject_position(u.pos+U*2)-Vector2(33,0)
  game.hud.draw_rect(Rect2(pt-Vector2(2,2),Vector2(70,10)),Color("111921"))
  game.hud.draw_rect(Rect2(pt,Vector2(66.*u.hp/u.cap,6)),GOLD if selected==u else GREEN)

func draw():
 var center=game.player.position.round()
 for i in range(-9,10):
  for axis in [Vector3.RIGHT,Vector3.BACK]:
   var a=center+axis*i
   var span=axis.cross(U)*9
   game.hud.draw_line(game.cam.unproject_position(a-span),game.cam.unproject_position(a+span),Color("bbfff535"),1,true)
 if kind==5 and selected==null:
  var axis=Vector3.FORWARD.rotated(U,turns*PI/2)
  var a=game.cam.unproject_position(pos+U*.32-axis*.43)
  var b=game.cam.unproject_position(pos+U*.32+axis*.43)
  game.hud.draw_line(a,b,Color.BLACK,3,true)
  for signum in [-1,1]:
   game.hud.draw_line(b,b+(a-b).normalized().rotated(signum*.58)*10,Color.BLACK,3,true)
 bars()
 var dark=Color("0c171ef5")
 game.hud.draw_rect(Rect2(24,22,345,258),dark)
 game.hud.draw_rect(Rect2(24,22,5,258),GOLD)
 game.label_at(Vector2(45,51),"FIELD BUILD    /    PAUSED",19,GOLD)
 game.label_at(Vector2(45,81),"%d SCRAP      %d CIRCUITS"%[game.bench.stock.x,game.bench.stock.y],16)
 for i in TYPES.size():
  var price_tag="%d scrap"%PRICES[i].x+(" + 1 circuit" if PRICES[i].y else "")
  game.label_at(Vector2(45,114+i*29),str(i+1)+"   "+TYPES[i],17,GREEN if i==kind else Color("abb9bf"))
  game.label_at(Vector2(182,114+i*29),price_tag,16)
 game.hud.draw_rect(Rect2(820,22,436,105),dark)
 game.label_at(Vector2(838,51),"POWER    %d / %d MW   used / supplied"%[line.demand,line.supply],17,GREEN if line.online else GOLD)
 game.label_at(Vector2(838,81),("L   Starter line   /   "+(line.message if line.message else "free near spawn")) if line.kit else "Drill  →  belts  →  factory  →  belts  →  turret",16)
 game.label_at(Vector2(838,109),"R   Turn belt arrows     •     P   Toggle generator",15,GOLD)
 for seam in line.SEAMS:
  var at=game.cam.unproject_position(seam)
  if not blocks(seam) and Rect2(28,49,1220,545).has_point(at): game.label_at(at-Vector2(20,20),"ORE",16,GREEN)
 game.hud.draw_rect(Rect2(24,616,1232,80),dark)
 var info="Ready" if reason=="" else reason
 if game.siege.active:
  game.hud.draw_rect(Rect2(820,130,436,39),dark)
  game.label_at(Vector2(838,156),"WAVE %02d   /   THREAT   %d → %d of 7"%[mini(10,game.siege.wave+1),game.siege.threat(),game.siege.threat(kind if selected==null else -1)],16,GOLD)
 var actions="Click   Place       R   Rotate       B / Esc   Resume"
 if selected!=null:
  var u=selected
  info="%s T%d    %d / %d HP"%[TYPES[u.kind],u.tier,u.hp,u.cap]
  game.hud.draw_rect(Rect2(24,504,740,104),dark)
  var offer="Maximum tier"
  if u.tier<3:
   var cost=price(u)
   var left=game.bench.stock-cost
   var ready=left.x>=0 and left.y>=0 and left.z>=0
   offer=("U   Upgrade" if ready else "Need materials")+"   /   %d scrap + %d %s   /   T%d   %d HP"%[cost.x,u.tier,"circuits" if u.kind==0 else "plating",u.tier+1,CAPS[u.kind][u.tier]]
  game.label_at(Vector2(45,545),offer,18,GOLD)
  var stats="Plating held   %d"%game.bench.stock.z
  if u.kind>=2:
   stats=["P   Toggle    /    %d MW supplied"% (12*u.tier),"4 MW    /    %.2f s per ore"%(2./u.tier),"4 MW    /    1 ore → 6 rounds every %.2f s"%(2./u.tier),"R   Turn    /    %.1f m per second"%(1.5+.5*u.tier)][u.kind-2]+"    •    "+line.status(u)
   info="%s T%d    %d / %d HP"%[TYPES[u.kind],u.tier,u.hp,u.cap]
  if u.kind==0:
   stats="G  +12 rounds (1 scrap)    "
   for j in range(u.tier-1,mini(3,u.tier+1)):
    stats+="T%d   %d dmg   •   %d m   •   %.2f s       "%[j+1,HITS[j],RANGES[j],DELAYS[j]]
  game.label_at(Vector2(45,582),stats,15,GREEN)
  actions="F   Repair (1 scrap)      X   Dismantle "+("(kit)" if u.free else "(+1 scrap)")+"      B   Resume"
 game.label_at(Vector2(45,665),info,22,GREEN if selected!=null or reason=="" else GOLD)
 game.label_at(Vector2(482,665),actions,19)



