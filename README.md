# SCRAPFALL | Windows prototype 0.10.0
[Download the Windows x64 build](https://github.com/milkdudz-21/scrapfall/releases/tag/v0.10.0). Extract the ZIP and run Scrapfall.exe. The unsigned standalone build uses Forward+ and needs a compatible graphics driver. No editor required. Engine notices are in Godot.txt and [third-party credits](https://godotengine.org/license/).

Collect the five cyan cells and return to the landing ring. Each cell restores up to ten health. Keep moving and fight Crawlers and Scrappers. The engineer and desert use Blender models. Cell pickups are placeholders. The tracked machines are static scenery. Earn permanent research points in either mode.

| Action | Keyboard and mouse | Controller (untested) |
|---|---|---|
| Start Salvage or unpause | Enter | A |
| Load checkpoint from Deploy | F9 | Keyboard |
| Move / aim | WASD / mouse | Left / right stick |
| Fire | Hold left click | RT |
| Sprint / dash | Shift / Space | Left stick click / B |
| Rotate / zoom | Q and E / wheel | Bumpers / D-pad up and down |
| Pause / return to Deploy | Esc / R | Start / Y |

## Research and checkpoints

On Deploy, press T for research. Select a kit with ↑ or ↓ and press Enter to unlock or equip it. Equip one kit per new run. Resuming preserves your original kit. Esc returns to Deploy.

F5 saves the current run. Esc pauses and saves. R saves and returns to Deploy outside menus. Press F9 on Deploy to restore the checkpoint, then Enter to resume. One slot is shared between Salvage and Siege. Starting another run requires confirmation if a checkpoint exists.

Earn 1 RP each for your first cell and first drill, every five kills in a run and clearing waves 3, 6 and 9. Earn 3 RP for Salvage extraction, 3 for the first Excavator trophy and 5 per spindle extraction.

Death or extraction clears the checkpoint. Research, kits, trophies and extracted spindles survive. Defeating the Excavator banks the trophy immediately. Extract its spindle to unlock reserve power for all drills. They can finish a mining cycle already underway during an outage.

| Branch | Cost | New run benefit |
|---|---:|---|
| Combat | 2 RP | T1 scattergun |
| Industry | 1 RP | Five extra scrap and two circuits |
| Survival | 2 RP | T2 armor |
| Robotics | 3 RP | New turrets deploy fully loaded |
| Energy | 4 RP | T1 plasma rifle |

The game saves after rewards, on pause, during normal window close and every 30 seconds of live play. The local file is `%APPDATA%/Godot/app_userdata/SCRAPFALL/scrapfall-v1.sav`. Keep its .bak alongside it when moving PCs. Profile and run share a versioned file so rewards and checkpoint changes commit together. A failed checksum triggers backup recovery, which can roll back the most recent change. Transient visual effects and sound playback reset. No cloud sync.

Run `godot --path game --fixed-fps 60 --quit-after 280 -- --progress-test` to exercise five scene reloads with an isolated test save, including simulated death and a damaged checkpoint.

![Progression dashboard](screenshots/Progression.png)

Dashboard guide to rewards and resume controls.

![Research](screenshots/Research.png)

Five permanent kit blueprints and your extraction record.

![Checkpoint](screenshots/Checkpoint.png)

Deploy shows the saved mode, wave and hull. F9 loads the shared slot.

![Restored](screenshots/Restored.png)

The game pauses after loading so you can inspect the situation before resuming.

## Siege

Press V on Deploy for Siege or Enter for five-cell Salvage. During the opening 18 seconds press B, L, B for the starter line. Press N to skip preparation. Build mode and the workbench pause the clock.

Waves 1–9 grant 20 hull up to full, two scrap, one circuit and a 16-second break on clear. Threat scales with the wave, structures, upgrades and active power draw. Each wave locks its threat when it begins. Higher threat adds enemies and shortens spawn intervals. Wave 10 is a solo boss fight.

Sidestep the striped charge, leave the slam ring and keep moving through two breach warnings. The Excavator is invulnerable underground. Any hit during recovery deals double damage. Collect the drive spindle, then return to the landing ring. Extraction unlocks reserve power for drills. Individual joint hitboxes are still planned.

Run `godot --path game --fixed-fps 60 --quit-after 280 -- --siege-test` to check accelerated wave transitions, special attacks, machine recovery, boss damage and extraction. This scripted test removes ordinary waves and forces boss transitions. It does not establish real-time difficulty. Rebuild the models using Blender and art/siege.py.

![Siege dashboard](screenshots/Siege.png)

Dashboard guide to encounter timing and extraction.

![SiegePrep](screenshots/SiegePrep.png)

The preparation clock shows the incoming direction and threat.

![Raiders](screenshots/Raiders.png)

Sentinels fire from wave 5. Saboteurs jam production machines from wave 7. Shoot during windup to interrupt. Press B and hover a jammed machine, then press F with one scrap to restore it.

![DrillCharge](screenshots/DrillCharge.png)

Drill charge locks for 1.4 seconds. Dash across the lane.

![Hydraulic](screenshots/Hydraulic.png)

Hydraulic slam starts at 70% health. Clear the circle in 1.6 seconds.

![Burrow](screenshots/Burrow.png)

At 35% health the boss can breach twice. Each eruption gives 1.2 seconds of warning.

![SiegeClear](screenshots/SiegeClear.png)

Deliver the spindle to finish Siege. R returns to Deploy.

## Industrial automation

At spawn, press B, then L to deploy the free starter line once per run. Press B again to resume production. The kit includes two turrets. Dismantling kit parts gives no scrap.

Press B and choose 3 generator, 4 drill or 5 ammunition factory. Place the drill on a cyan seam. A powered factory within 8 m of the drill automatically receives ore. Place turrets within 8 m of the factory for automatic ammo. Distance is measured centre to centre, including exactly 8 m. Hover a machine to see the range ring, cyan ore links and amber ammo links. Drills rotate between available factories. Each factory prioritizes the turret with the lowest reserve.

P over a generator toggles the shared grid. A tier-one generator supplies 12 MW. Drills and factories each require 4 MW. Insufficient supply freezes production without losing buffered ore. Turrets keep firing from reserves. G over a turret spends one scrap for up to 12 rounds.

A base drill produces one ore every two seconds. A factory turns one ore into six rounds every two seconds. U upgrades generator capacity or production speed. Turrets start at 30/60. The engineer retains unlimited shots. Ore seams are fixed and inexhaustible for this prototype. Dismantling a factory discards its current batch.

Run `godot --path game --fixed-fps 60 --quit-after 280 -- --factory-test` to exercise the kit, a manually built line, power cuts, starvation, recovery and blocked output. Blender sources are in art/industry.py and the three corresponding .blend files.

![Automation dashboard](screenshots/Automation.png)

Dashboard guide to setup, production and troubleshooting.

![GridPower](screenshots/GridPower.png)

A selected factory shows three nearby connections. The grid supplies 12 MW against 8 MW of demand.

![Production](screenshots/Production.png)

The factory receives ore automatically and delivers six rounds per pack.

![PowerCut](screenshots/PowerCut.png)

Power off. The current batch waits until the generator restarts.

![Backpressure](screenshots/Backpressure.png)

Full turrets stop accepting packs. The factory holds its output until space opens.

## Outer basin and upgrades

The Scrap Desert now spans 62 × 62 m. Four cells sit in the outer basin. Press B, hover a defense and press U to upgrade. Open Tab and craft the selected weapon or armor again to advance it. Tiers reset with each run.

| Stat | T1 | T2 | T3 |
|---|---:|---:|---:|
| Wall HP | 120 | 200 | 320 |
| Turret HP | 80 | 120 | 170 |
| Turret damage | 1 | 2 | 3 |
| Turret range (m) | 9 | 11 | 13 |
| Turret delay (s) | 0.65 | 0.52 | 0.42 |
| Rifle damage | 1 | 2 | 3 |
| Scattergun per pellet | 1 | 2 | 3 |
| Plasma damage | 4 | 6 | 8 |
| Armor damage blocked per hit | 0 | 5 | 9 |

Tier 3 weapons have 15% less delay. Upgrading a structure preserves missing HP. Damage produces smoke. At 35% HP or less, flames signal critical damage. Repair above that threshold to extinguish the fire. Full repairs stop smoke. Destruction throws debris without splash damage.

Run `godot --path game --fixed-fps 60 --quit-after 280 -- --tier-test` for the outer arena and upgrade checks.

![Upgrades](screenshots/Upgrades.png)

Dashboard tour of the new build.

![OuterBasin](screenshots/OuterBasin.png)

The outer basin has space for a second defensive position.

![Loadout](screenshots/Loadout.png)

The workbench shows the maximum tier for each weapon and armor.

![Retrofit](screenshots/Retrofit.png)

Hover the turret footprint to compare damage, range, delay and upgrade cost.

![Burning](screenshots/Burning.png)

A damaged turret smokes beside a burning wall.

![Detonation](screenshots/Detonation.png)

A destroyed wall bursts into fragments.

## Building defenses

Press B to pause combat and open the grid. Use 1 for a turret (3 scrap and 1 circuit) or 2 for a wall (2 scrap). R rotates in build mode. Click a cyan preview or press Enter within 8 m. Press B or Esc to resume. Construction requires keyboard and mouse. Starting a new run clears structures.

![Placement](screenshots/BuildMode.png)

Two turrets flank the engineer as a rotated wall snaps to the grid.

![Automatic fire](screenshots/TurretFire.png)

Tier-one turrets have 80 HP and deal one damage every 0.65 seconds within 9 m. Walls block fire. Nearby factories or manual reloads replenish ammunition.

![Maintenance](screenshots/Maintain.png)

A Scrapper takes 30 HP off a 120 HP wall. In build mode hover the structure footprint. F spends one scrap for up to 40 HP. X dismantles for one scrap. Remove walls if you close an escape route.

![Building dashboard](screenshots/Building.png)

The Building tab covers placement, targeting and maintenance. Run the regression with `godot --path game --fixed-fps 60 --quit-after 280 -- --build-test`. Blender sources are in art/ alongside defenses.py.

## Development
Import game/project.godot with Godot 4.5.1 and press F5. The level is built at runtime. For Windows exports install matching export templates, create build/ beside game/ and use Project → Export → Windows Desktop. Run the automated smoke test from the repository root with a graphical display using `godot --path game --fixed-fps 60 --quit-after 180 -- --verify`. It writes eight screenshots to the project user data directory. Controller hardware still needs testing.

## In-game captures

![Deploy](screenshots/Deploy.png)
Deployment and controls.

![Basin](screenshots/Basin.png)
Live arena, salvage and suit meters.

![Paused](screenshots/Paused.png)
Pause and resume.

![Extracted](screenshots/Extracted.png)
Successful extraction.

![Defeat](screenshots/Defeat.png)
Suit offline and retry.

## Dashboard tour
Open index.html locally. Tab and Enter operate the controls. Progress is updated manually with each revision.

![Overview](screenshots/Overview.png)
Planning and verified gameplay progress are tracked separately.

![Roadmap](screenshots/Roadmap.png)
Each release has a test gate.

![Prototype](screenshots/Prototype.png)
Thirteen checks define the first playable milestone.

![References](screenshots/References.png)
Design, research and tool references with their intended uses.

![Work log](screenshots/Work-log.png)
Planning history, assumptions and open investigations.

## Visual development
Open Visuals and use the View selector to compare three studies. These are AI-generated concept art with HTML overlays. All readings are examples.

![Combat](screenshots/Visuals.png)
Combat reserves the center for aiming.

![Construction](screenshots/Construction.png)
Construction shows the ammunition deficit and time until starvation.

![Artwork](screenshots/Artwork.png)
Clean art shows the proposed color and silhouette language.

## Engineer
Select Engineer for the ten mounting points and their descriptions. Open either clean PNG for modeling.

![Mount map](screenshots/Engineer.png)
Proposed equipment sockets and interchangeable kits.

![Turnaround](engineer.png)
Standard armor from the front, side and rear.

![Kits](loadouts.png)
Light scatter blaster, standard rifle and heavy plasma cannon studies on a shared character. AI concept art, pending 3D validation.

## Enemy field guide
Open Enemies and select a numbered marker or use the dropdown. The [clean concept plate](enemies.png) shows all four AI-generated designs.

![Scrapper](screenshots/Scrapper.png)
Scrapper · Melee · Wave 1. The selected marker identifies the shoulder hinge.

![Crawler](screenshots/Crawler.png)
Crawler · Swarm · Wave 2. The selected marker identifies the dorsal cap.

![Sentinel](screenshots/Sentinel.png)
Sentinel · Ranged · Wave 5. The selected marker identifies the side cell.

![Saboteur](screenshots/Saboteur.png)
Saboteur · Factory attack · Wave 7. The selected marker identifies the cable reel.

## Machinery
Select Machinery, choose a scenario and drag the time slider or use its arrow keys in two-second increments. This is a planning simulation. [Full concept sheet](machines.png).

![Machinery](screenshots/Machinery.png)
Two turrets draw down the loaded reserve.

![Sabotage](screenshots/Sabotage.png)
A jammed drill stops ore delivery until repaired.

![Outage](screenshots/Outage.png)
An outage stops the factory while turret cells stay online.

![Reserve](screenshots/Reserve.png)
One firing turret leaves surplus ammunition in storage.

## Wave 10
Select Boss and change phase to view the proposed weak points and dodge diagrams. [Clean AI scale reference](excavator.png).

![Drill charge](screenshots/Boss.png)
Drill charge · Shoulder pistons become vulnerable during recovery.

![Hydraulic slam](screenshots/Slam.png)
Hydraulic slam · Front knee joints become vulnerable during recovery.

![Underground breach](screenshots/Breach.png)
Underground breach · Molten reactor becomes vulnerable during recovery.

## Art pipeline
Open the seven editable Blender 5.3.1 sources in art/. Engineer has separate Torso, Pack, Rifle, Muzzle, HipL/R and ShinL/R transforms. Preserve names and local pivots for the runtime motion script. The two legs use rigid joint animation, without skinning. Export glTF binary with modifiers applied and +Y up to the corresponding game/assets file. The sand material runs in Godot. The desert floor remains flat for collision.

To regenerate the original five models in a clean checkout use `blender --background --factory-startup --python art/build.py`. This overwrites the blend and GLB files, so commit manual edits first. No Blender installation is required for gameplay.

![Comparison](screenshots/Compare.png)
Compare shows the old build, new build and approved concept art.

![Front](screenshots/Front.png)
Engineer and rifle at close zoom in Godot.

![Rear](screenshots/Rear.png)
The cyan reactor identifies the engineer from behind.

![Canyon](screenshots/Canyon.png)
A rock wall and scattered debris at the outer boundary.

## Wind and footprints
Open Weather in the dashboard to review the captures below. Walking and sprinting stamp the sand. Dashing throws a dust trail. Strong winds erase the marks faster. Cosmetic effects pause with gameplay. Test with `godot --path game --fixed-fps 60 --quit-after 180 -- --wind-test`.

![Weather dashboard](screenshots/Weather.png)
Close, normal and wide views of the wind test.

![Sprint](screenshots/Tracks.png)
Boot tread and dust on open sand.

![Dash](screenshots/Gust.png)
Dust lifted by a dash.

![Wide view](screenshots/Wide.png)
Wind over the basin at maximum zoom distance.

## Sound
Seven game clips using original effects and ambience recordings generated with Sound, edited and mixed in Godot. Wind follows gust strength, Crawler movement follows proximity, and footsteps follow travel. Nonlethal hits use a shorter, brighter version of the destruction cue. Impacts on cover and damage to your suit use distinct pitches. Pickups, extraction and shutdown also have cues. No music.

Press Esc then ↑ / ↓ to select Master, Ambience or Effects and ← / → to change by 5%. M toggles mute. Settings persist in user://audio.cfg. Run the stereo mix check with `godot --audio-driver Dummy --path game -- --audio-test`. It records only internal game output to user://mixcheck.wav.

![Mixer](screenshots/Audio.png)
Audio tab with a heavy plasma single-shot preview, mixer settings and hit feedback. The stereo test includes a five-shot burst.

## Combat
Crawlers leap after 0.45 seconds. Scrappers spread their claws and rush after 0.65 seconds. Leave the locked circle or shoot during windup to stagger and deal two damage instead of one. Any body hit works. Localized weak points remain planned.

| Enemy | Health | Damage | Scrap |
|---|---:|---:|---:|
| Crawler | 2 | 15 | 1 |
| Scrapper | 5 | 30 | 3 |

The shell breaks at half health or less. Gold drops last 22 seconds and restore eight energy per unit up to the suit limit. Scrap counts only for this run and does not replace the five cyan cells.

Run `godot --path game --fixed-fps 60 --quit-after 355 -- --combat-test` for the ambush, interrupt, destruction, pickup and pathfinding checks. Rebuild both enemy assets using `blender --background --factory-startup --python art/enemies.py` from the root. This overwrites the two enemy Blender and GLB files. Keep parts.py beside both generators.

![Combat guide](screenshots/Combat.png)
Dashboard with the live combat rules.

![Warnings](screenshots/Ambush.png)
Two target circles and the Scrapper charge line.

![Break](screenshots/Break.png)
A Scrapper with its shell knocked off.

![Wreck](screenshots/Wreck.png)
Scrap and fragments after a kill.

## Enemy destruction
The final hit immediately removes the enemy from combat. Collect scrap while the effect plays. Fragments and sparks do no damage. Test with `godot --path game --fixed-fps 60 --quit-after 300 -- --destruction-test`.

![Crawler breakup](screenshots/Burst.png)
Crawler parts scatter away from a brief orange flash.

![Scrapper collapse](screenshots/ShortCircuit.png)
The Scrapper folds down and discharges electricity across its claws. The gold pickup hovers above the wreck.

## Field workbench · v0.6
Collect gold drops from Crawlers (one scrap and one circuit) or Scrappers (three scrap and one plating). Each scrap still restores eight energy when picked up. The cyan mission cells cannot be spent.

Press Tab or I during combat. Select a row and click the orange button, or use ↑ / ↓ and Enter. Esc or Tab closes the workbench. Combat pauses while it is open. Crafted gear equips immediately. F cycles owned weapons. Keys 1–3 select rifle, scattergun and plasma rifle. Controller mappings are X, D-pad up/down, A to craft, B to close and D-pad left to cycle. Physical controller testing is pending.

| Recipe | Scrap | Circuits | Plating | Result |
|---|---:|---:|---:|---|
| Pulse capacitor | 2 | 2 | 0 | Standard rifle deals 2 damage instead of 1 |
| Reinforced armor | 3 | 0 | 1 | Reduce each incoming hit by 5 |
| Scattergun | 4 | 1 | 1 | Five 1-damage pellets up to 8 m |
| Plasma rifle | 5 | 3 | 1 | 4 damage up to 22 m |
| Hull patch | 2 | 0 | 0 | Instantly restore up to 35 health |

Run-only inventory resets on a new run. A patch is repeatable when wounded. Each purchase advances one tier until T3. Test with `godot --path game --fixed-fps 60 --quit-after 220 -- --craft-test`.

![Crafting dashboard](screenshots/Crafting.png)
Drop sources and recipe reference.

![Workbench](screenshots/Inventory.png)
Inventory balances before crafting.

![Missing resources](screenshots/Missing.png)
An unaffordable craft leaves balances unchanged.

![Installed](screenshots/Fitted.png)
Fitted equipment shows its current tier.

![Scattergun](screenshots/Scatter.png)
Close-range pellet spread.

![Plasma](screenshots/Plasma.png)
Plasma barrel and shoulder reinforcement.

