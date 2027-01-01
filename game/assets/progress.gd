extends RefCounted
# Profile and checkpoint share one commit so a reward can't outlive its checkpoint.
const SCHEMA=1
const RUN="angle zoom hp energy dash momentum cool immune elapsed spawn arrivals kills walk aim"
const WAVE="active wave prep pending spawn_in lane level taken boss_down"
const MACHINE="kind pos half tier hp cap free delay rounds progress enabled phase cargo next turns"
const ENEMY="position rotation health phase timer cycle target origin waypoint repath"
const EXTRA="action radius pair old_stage stage buried"
const TITLES=["Scattergun","Foundry crate","Reinforced suit","Sentry package","Plasma rifle"]
const BRANCH=["COMBAT","INDUSTRY","SURVIVAL","ROBOTICS","ENERGY"]
const DESC=["Start with a T1 scattergun and rifle.","Bring 5 scrap and 2 circuits.","Deploy with T2 armor already fitted.","New turrets start with 60 rounds.","Start with a T1 plasma rifle and rifle."]
const COST=[2,1,2,3,4]
const AMBER=Color("ffb452")
const CYAN=Color("63f8da")
const INK=Color("0d171ffa")
var g
var path="user://scrapfall-v1.sav"
var enabled=true
var profile={"rp":0,"known":[],"choice":-1,"trophy":false,"spindles":0,"discoveries":[],"wins":0}
var slot={}
var running=false
var run_kit=-1
var earned=0
var selected=0
var confirm=""
var text=""
var overdue=0.
var dirty=false
var error=""
var locked=false
var game_rng=RandomNumberGenerator.new()

func mount(game):
 g=game
 if g.progress_test: path="user://scrapfall-check-"+str(OS.get_process_id())+".sav"
 elif g.test or g.audio_test or g.build_test or g.craft_test or g.wind_test or g.destruction_test or g.combat_test:
  enabled=false
  return
 read_disk()

func read_disk():
 for suffix in ["",".bak"]:
  if not FileAccess.file_exists(path+suffix): continue
  var file=FileAccess.open(path+suffix,FileAccess.READ)
  if not file or file.get_length()<12: continue
  if file.get_32()!=SCHEMA:
   locked=true
   error="Unknown save version. Saving disabled."
   return
  var checksum=file.get_32()
  var bytes=file.get_buffer(file.get_length()-8)
  if (hash(bytes)&0xffffffff)!=checksum: continue
  var data=bytes_to_var(bytes)
  if not data is Dictionary or not data.get("profile") is Dictionary or not data.get("run") is Dictionary: continue
  if not data.profile.has_all(profile.keys()): continue
  profile=data.profile
  slot=data.run
  if suffix!="": error="Recovered previous checkpoint."
  return
 if FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):
  locked=true
  error="Unreadable save. Saving disabled."

func commit():
 if not enabled or locked: return false
 var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if file:
  file.store_32(SCHEMA)
  var bytes=var_to_bytes({"profile":profile,"run":slot})
  file.store_32(hash(bytes)&0xffffffff)
  file.store_buffer(bytes)
  file.flush()
  var ok=file.get_error()==OK
  file.close()
  var base=ProjectSettings.globalize_path(path)
  if ok and FileAccess.file_exists(path) and error!="Recovered previous checkpoint.":
   ok=DirAccess.rename_absolute(base,base+".bak")==OK
  if ok and DirAccess.rename_absolute(base+".tmp",base)==OK:
   error=""
   return true
 error="Save failed. Check free disk space."
 return false

func fields(obj,keys):
 var d={}
 for k in keys.split(" "): d[k]=obj.get(k)
 return d

func apply(obj,d):
 for k in d: obj.set(k,d[k])

func snapshot():
 var b=g.builder
 var data={"run":fields(g,RUN),"player":g.player.position,"velocity":g.player.velocity,
 "rng":game_rng.state,"kit":run_kit,"earned":earned,"weather":g.weather.clock,
 "gear":fields(g.bench,"stock tiers installed weapon"),"wave":fields(g.siege,WAVE),
 "starter":b.line.kit,"cells":[],"loot":[],"machines":[],"enemies":[]}
 if g.state=="Build": data.run.zoom=b.old_zoom
 if g.siege.boss_down and not g.siege.taken: data.part=g.siege.spindle.position-Vector3.UP*.65
 for c in g.cells: data.cells.append(c.position)
 for drop in g.loot: data.loot.append([drop[0].position,drop[1],drop[2]])
 for u in b.units: data.machines.append(fields(u,MACHINE))
 for bot in g.bots:
  var d={"role":bot.role if bot.special else ("Scrapper" if bot.heavy else "Crawler"),
   "base":fields(bot,ENEMY),"defense":b.units.find(bot.defense),"locked":bot.defense!=null}
  if bot.special:
   d.extra=fields(bot,EXTRA)
   d.mark=b.units.find(bot.mark)
  data.enemies.append(d)
 return data.duplicate(true)

func save_now():
 if not running or not enabled: return false
 slot=snapshot()
 dirty=false
 overdue=0.
 return commit()

func load_run():
 if slot.is_empty() or running: return
 var d=slot.duplicate(true)
 var b=g.builder
 g.siege.g=g
 for bot in g.bots: bot.queue_free()
 g.bots.clear()
 for c in g.cells.duplicate():
  if not d.cells.any(func(p):return is_equal_approx(p.x,c.position.x) and is_equal_approx(p.z,c.position.z)):
   c.queue_free()
   g.cells.erase(c)
 apply(g,d.run)
 g.player.position=d.player
 g.player.velocity=d.velocity
 g.suit.rotation.y=atan2(-g.aim.x,-g.aim.z)
 g.weather.clock=d.weather
 game_rng.state=d.rng
 run_kit=d.kit
 earned=d.earned
 apply(g.bench,d.gear)
 g.bench.equip(d.gear.weapon)
 apply(g.siege,d.wave)
 if d.has("part"): g.siege.drop_part(d.part)
 b.line.kit=d.starter
 for m in d.machines:
  b.kind=m.kind
  b.pos=m.pos
  b.half=m.half
  b.turns=m.turns
  b.construct(true)
  var u=b.units.back()
  u.merge(m,true)
  b.heat(u,0.)
 b.kind=0
 b.turns=0
 b.line.network()
 for row in d.loot:
  g.salvage(row[0]-Vector3.UP*row[0].y,row[1])
  g.loot.back()[2]=row[2]
 for enemy in d.enemies:
  var bot=g.siege.spawn_enemy(enemy.role,enemy.base.position)
  apply(bot,enemy.base)
  if enemy.defense>=0: bot.defense=b.units[enemy.defense]
  elif enemy.locked: bot.defense={}
  if bot.special:
   apply(bot,enemy.extra)
   bot.chassis.visible=not bot.buried
   if enemy.mark>=0: bot.mark=b.units[enemy.mark]
  else: bot.shell.visible=bot.health>bot.capacity/2
 g.camera()
 g.state="Paused"
 running=true
 text="Checkpoint loaded"
 g.hud.queue_redraw()

func start(mode):
 if mode=="Siege": g.siege.start(g)
 else: g.state=""
 if not enabled: return
 running=true
 earned=0
 run_kit=profile.choice
 game_rng.randomize()
 if run_kit in [0,4]:
  var i=2 if run_kit==0 else 3
  g.bench.tiers[i]=1
  g.bench.installed[i]=true
  g.bench.equip(i-1)
 if run_kit==1: g.bench.stock+=Vector3i(5,2,0)
 if run_kit==2:
  g.bench.tiers[1]=2
  g.bench.installed[1]=true
  g.bench.equip(0)
 save_now()

func grant(amount,why):
 if not running: return
 earned+=amount
 profile.rp+=amount
 dirty=true
 g.bench.toast="+%d RP   /   "%amount+why
 g.bench.until=g.elapsed+2.

func discovery(id):
 if not running or id in profile.discoveries: return
 profile.discoveries.append(id)
 grant(1,id)

func tick(dt):
 if not running: return
 if g.siege.boss_down and not profile.trophy:
  profile.trophy=true
  grant(3,"Excavator trophy")
 if g.state in ["Extracted","Siege cleared","Suit offline"]:
  if g.state=="Siege cleared":
   profile.spindles+=1
   grant(5,"Spindle")
  if g.state=="Extracted": grant(3,"Salvage")
  if g.state!="Suit offline": profile.wins+=1
  running=false
  slot={}
  dirty=false
  commit()
  return
 overdue+=dt
 if dirty or overdue>=30: save_now()

func handle(e,key,btn):
 if g.state=="Research":
  if key in [KEY_ESCAPE,KEY_T] or btn==1: g.state="Deploy"
  if key in [KEY_UP,KEY_DOWN] or btn in [11,12]:
   selected=posmod(selected+(-1 if key==KEY_UP or btn==11 else 1),5)
   text=""
  if key==KEY_ENTER or btn==0:
   if locked: return true
   if selected in profile.known:
    profile.choice=-1 if profile.choice==selected else selected
    text="Starting kit updated"
    commit()
   elif profile.rp>=COST[selected]:
    profile.rp-=COST[selected]
    profile.known.append(selected)
    profile.choice=selected
    text="Blueprint unlocked and equipped"
    commit()
   else: text="Need %d more RP"%(COST[selected]-profile.rp)
  g.hud.queue_redraw()
  return true
 if g.state=="Deploy":
  if confirm!="":
   if key==KEY_ENTER:
    start(confirm)
   confirm=""
   g.hud.queue_redraw()
   return true
  if key==KEY_T:
   text=""
   g.state="Research"
  elif key==KEY_F9: load_run()
  elif key in [KEY_V,KEY_ENTER] or btn==0 or (e is InputEventMouseButton and e.button_index==1):
   var mode="Siege" if key==KEY_V else "Salvage"
   if slot.is_empty(): start(mode)
   else: confirm=mode
  else: return false
  g.hud.queue_redraw()
  return true
 if running and key==KEY_F5:
  if save_now():
   text="Checkpoint saved"
   g.bench.toast=text
   g.bench.until=g.elapsed+2
  g.hud.queue_redraw()
  return true
 return false

func panel(rect,c=INK):
 g.hud.draw_rect(rect,c)

func label(x,y,msg,size=17,color=Color.WHITE):
 g.label_at(Vector2(x,y),msg,size,color)

func research():
 panel(Rect2(0,0,1280,720),Color("091217aa"))
 panel(Rect2(110,54,1060,608))
 panel(Rect2(110,54,1060,5),AMBER)
 label(146,111,"RESEARCH   /   BLUEPRINTS",30)
 label(904,110,"%d RP   BANKED"%profile.rp,24,AMBER)
 label(147,147,"Equip one starting kit for new runs. Resuming keeps the original kit.",17,CYAN)
 for i in 5:
  var y=173+i*68
  panel(Rect2(144,y,613,60),Color("31474e") if i==selected else Color("1a2931"))
  panel(Rect2(144,y,5,60),AMBER if i==selected else Color("405865"))
  label(164,y+22,BRANCH[i]+"    /    "+TITLES[i],16,AMBER if i==selected else CYAN)
  label(164,y+46,DESC[i],15)
  label(634,y+33,"EQUIPPED" if profile.choice==i else ("OWNED" if i in profile.known else "%d RP"%COST[i]),15)
 panel(Rect2(777,173,355,332),Color("1b2a32"))
 label(800,210,"FIELD RECORD",19,AMBER)
 label(800,246,"Extractions      %d"%profile.wins)
 label(800,280,"Excavator       "+("TROPHY" if profile.trophy else "Unclaimed"),17,CYAN)
 label(800,314,"Spindles           %d"%profile.spindles)
 label(800,364,"RESERVE DRILL",18,AMBER)
 label(800,398,"Online" if profile.spindles else "Extract the drive spindle",17,CYAN)
 label(800,434,"Finishes the current mining",16)
 label(800,459,"cycle when power fails.",16)
 label(147,545,error if error else (text if text else "Earn RP for discoveries, every five kills, wave milestones and extraction."),17,CYAN)
 panel(Rect2(144,571,988,57),Color("273640"))
 label(165,607,"↑ ↓    Select       Enter    Unlock / equip / remove       Esc    Deploy",19,AMBER)

func summary():
 panel(Rect2(345,45,590,110))
 panel(Rect2(345,45,5,110),CYAN)
 label(368,78,"RESEARCH   %d RP     /     %d BLUEPRINTS"%[profile.rp,profile.known.size()],18,CYAN)
 if g.state=="Deploy":
  var hint="T   Research     •     "+("Standard kit" if profile.choice<0 else TITLES[profile.choice])
  var resume="No checkpoint"
  if not slot.is_empty():
   resume="F9   Resume   /   "+("Siege   Wave %d"%slot.wave.wave if slot.wave.active else "Salvage")+"   •   %d HP"%slot.run.hp
  if confirm!="":
   hint="Replace checkpoint with new "+confirm+" run?"
   resume="Enter   Replace      Esc   Cancel"
  label(368,108,hint,17)
  label(368,136,error if error else resume,17,AMBER)
 elif g.state=="Paused":
  label(368,108,"F5   Save     •     R   Save and return to Deploy",17)
  label(368,136,error if error else (text if text else "Auto-save every 30 seconds"),16,AMBER)
 else:
  label(368,108,"%d RP earned this run    •    %d kills"%[earned,g.kills])
  label(368,136,error if error else ("Spindle secured   /   Reserve drill online" if g.state=="Siege cleared" else "R   Deploy     •     T   Research from Deploy"),16,AMBER)
