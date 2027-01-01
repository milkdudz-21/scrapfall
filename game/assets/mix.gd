extends Node
const NAMES=["Master","Ambience","Effects"]
var levels=[80,65,85]
var muted=false
var selected=0
var sounds={}
var loops=[]
var voices=[]
var rng=RandomNumberGenerator.new()
var step_distance=0.0
var bot_timer=0.0
var cfg=ConfigFile.new()
var testing=false

func _ready():
 rng.randomize()
 testing=OS.get_cmdline_user_args().has("--audio-test")
 if not testing and cfg.load("user://audio.cfg")==OK:
  for i in 3: levels[i]=clampi(int(cfg.get_value("mix",NAMES[i],levels[i])),0,100)
  muted=cfg.get_value("mix","mute",false)
 for key in ["wind","reactor","step","bot","shot","blast","pickup"]:
  var clip=load("res://assets/"+key+".wav")
  if key in ["wind","reactor"]:
   clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
   clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
  sounds[key]=clip
 for i in 2:
  var voice=AudioStreamPlayer.new()
  add_child(voice)
  voice.stream=sounds[["wind","reactor"][i]]
  voice.volume_db=-80
  voice.play()
  loops.append(voice)
 for i in 20:
  var voice=AudioStreamPlayer.new()
  add_child(voice)
  voices.append(voice)
 apply()

func apply():
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.0001,levels[0]*.01)))
 AudioServer.set_bus_mute(0,muted or levels[0]==0)
 for voice in voices:
  if voice.playing:
   voice.volume_db=voice.get_meta("base",-18.0)+gain(2)

func gain(idx):
 return linear_to_db(maxf(.00001,levels[idx]*.01))

func adjust(key):
 if key==KEY_M: muted=not muted
 elif key in [KEY_UP,KEY_DOWN]:
  selected=posmod(selected+(1 if key==KEY_DOWN else -1),3)
  return
 elif key in [KEY_LEFT,KEY_RIGHT]:
  levels[selected]=clampi(levels[selected]+(5 if key==KEY_RIGHT else -5),0,100)
 else: return
 apply()
 if not testing:
  for i in 3: cfg.set_value("mix",NAMES[i],levels[i])
  cfg.set_value("mix","mute",muted)
  cfg.save("user://audio.cfg")
 if key!=KEY_M: cue("pickup",-18.0)

func cue(id,db,pitch=1.0):
 for v in voices:
  if not v.playing:
   v.stream=sounds[id]
   v.set_meta("base",db)
   v.volume_db=db+gain(2)
   v.pitch_scale=pitch
   v.play()
   return

func ambience(strength,state):
 var quiet=0.0 if state=="" else -8.0
 loops[0].volume_db=-20.0+strength*9+gain(1)+quiet
 loops[1].volume_db=-23.0+gain(1)+quiet
 loops[1].pitch_scale=.68 if state=="Suit offline" else 1.0

func movement(dt,travel,distance):
 step_distance+=travel
 if step_distance>=1.18:
  step_distance=0
  cue("step",-13.0,rng.randf_range(.91,1.12))
 bot_timer-=dt
 if distance<7 and bot_timer<=0:
  cue("bot",-15.0-distance*1.7,rng.randf_range(.85,1.08))
  bot_timer=rng.randf_range(.52,.88)


