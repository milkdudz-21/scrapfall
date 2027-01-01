# SCRAPFALL | Game design 0.1

## Direction
A stranded engineer turns the planet’s machines into a fortress. Fight for scrap, craft parts, automate ammunition and decide when to extract. Every new machine increases the danger. The key playtest question is whether players willingly leave a functioning line to fight farther from home.

Use an isometric 3D camera with proposed rotation and zoom. Combine stylized industrial silhouettes with a post-apocalyptic wasteland. Show glowing parts, moving gears and pistons, visible supply links, physically simulated debris, destructible machines, recoil, impact effects and dynamically lit explosions. Dynamic weather, day and night and volumetric fog must preserve readable enemy warnings. Fade occluding roofs and mark threats with shapes as well as color.

Working defaults from the vote column are an expanding procedural world, pilotable mechs alongside the engineer, 45–90 minute runs and single-player first with possible 2–4 player co-op later. SCRAPFALL is a working title.

## Engineer and arsenal
All ten powered exosuit slots change the visible model. Helmet handles detection, chest armor, reactor energy, arms handling and crafting, legs mobility and backpack storage. Mount primary and secondary weapons, a utility device and a companion drone bay. Start with sprint and dash. Unlock dodge roll, jetpack, grapple and temporary shield through progression.

Combine a frame, barrel, reactor, magazine, modifier and special effect. A shotgun frame with plasma reactor, electrical modifier and ricochet effect bounces electrified plasma between targets. Prototype rule to test — each pellet bounces once and cannot hit the same target twice.

| Family | Examples |
|---|---|
| Ballistic | Rifle, shotgun, minigun |
| Energy | Plasma rifle, beam cannon, railgun |
| Explosive | Rocket launcher, mortar, grenade launcher |
| Electrical | Tesla cannon, chain lightning gun |
| Chemical | Acid sprayer, corrosive launcher |
| Melee | Hydraulic hammer, plasma blade |
| Experimental | Gravity cannon, singularity launcher |

Show text and color together. Common white, Uncommon green, Rare blue, Epic purple, Legendary orange and Prototype red.

## Fortress
- Gather with drills, salvage drones, collectors, excavators and enemy recycling stations.
- Process with smelters, refiners, assemblers, ammunition factories, component manufacturers and research labs.
- Press B and choose 3 generator, 4 drill or 5 ammunition factory. Place the drill on a cyan seam. A powered factory within 8 m of the drill automatically receives ore. Place turrets within 8 m of the factory for automatic ammo. Distance is measured centre to centre, including exactly 8 m. Hover a machine to see the range ring, cyan ore links and amber ammo links. Drills rotate between available factories. Each factory prioritizes the turret with the lowest reserve.
- Supply power from basic generators, solar, wind, fuel and fusion with battery banks.
- Defend with machine gun turrets, flamethrowers, missiles, lasers, electric fences, mines, shields, repair stations and walls.

The full chain combines smelted ingots from a drill with recycled components from a collector. An assembler feeds the ammunition factory. Split its output across two nearby turrets.

## First playable run | proposed test
Use a fixed Scrap Desert basin before introducing generation. Place ore west of the wreck, a narrow northern entrance and a longer eastern flank. Give the player a rifle, a manual repair tool and enough salvage to recover from a misplaced drill. Make shotgun and plasma rifle craftable.

| Waves | Decision | Evidence to collect |
|---|---|---|
| 1–2 | Fight Scrappers and Crawlers, salvage and choose a weapon | Can players find and craft the shotgun unaided? |
| 3–4 | Connect generator, drill and ammo factory within 8 m of each other | Time until the first automated shot |
| 5–6 | Split ammo between two machine gun turrets as Sentinels fire from range | Can players spot a starved turret? |
| 7–9 | Saboteurs break the line while pressure rises | Can players repair it under fire or win manually? |
| 10 | Dodge the Excavator’s marked drill charge and attack exposed joints | Can players read the warning and extract the boss part? |

Prototype recipe skips intermediate machines. Test one ore every two seconds, one ore per six-round pack, one pack every two seconds. Two turrets firing two rounds each per second consume four rounds per second against three produced. With 30 rounds buffered per turret and even delivery, continuous fire drains reserves in roughly a minute. Display empty, blocked, damaged and unpowered states. Offer hand-fed ammunition and manual salvage so a jammed machine never ends a run by itself.

## Threat and enemies
Show the projected threat change before placement. Test increases from installed machines plus active power use. Keep a wave-based minimum to prevent shutdown exploits. Telegraph the incoming lane before escalating.

1. Detected — recon drones
2. Located — light attackers
3. Targeted — armored machines
4. Hostile — coordinated attacks
5. Siege — artillery and heavy machines
6. Extermination — elites and bosses
7. Overload — continuous escalation

Scrappers close fast, Crawlers swarm, Sentinels fire at range and Bulwarks absorb damage. Leeches drain power, Saboteurs attack production, Burrowers bypass walls, Fabricators spawn units, Harvesters steal stock and Reapers pursue the engineer.

## World and bosses
Vary deposits, terrain, installations, abandoned facilities and secrets each run. Validate reachable ore and an extraction route for each seed. Proposed regional pairings follow. Boss parts unlock exclusive equipment and machinery.

| Region | Hazard | Encounter |
|---|---|---|
| Scrap Desert | Sandstorms and scarcity | The Excavator, rotating drills |
| Abandoned Factory | Automated defenses and industrial hazards | The Foundry, mobile reinforcement factory |
| Molten Foundry | Lava and extreme temperatures | The Leviathan, tunneling worm |
| Frozen Wasteland | Reduced power efficiency | The Overseer, aerial drone controller |
| Toxic Outlands | Corrosion and contamination | The Titan, walking fortress |
| Mechanical Core | Unstable energy and elites | The Architect, planetary intelligence |

## Death, extraction and research

### Playable in v0.10

Earn 1 RP each for your first cell and first drill, every five kills in a run and clearing waves 3, 6 and 9. Earn 3 RP for Salvage extraction, 3 for the first Excavator trophy and 5 per spindle extraction.

Death or extraction clears the checkpoint. Research, kits, trophies and extracted spindles survive. Defeating the Excavator banks the trophy immediately. Extract its spindle to unlock reserve power for all drills. They can finish a mining cycle already underway during an outage.

F5 saves the current run. Esc pauses and saves. R saves and returns to Deploy outside menus. Press F9 on Deploy to restore the checkpoint, then Enter to resume. One slot is shared between Salvage and Siege. Starting another run requires confirmation if a checkpoint exists.

### Longer-term design
Death clears the factory, run weapons, raw materials, temporary upgrades and current world. Retain discoveries, blueprints, classes, permanent technology, cosmetics, trophies, successfully extracted components and permanent research currency.

Proposed first reward — discovering a drill grants a permanent research point once. Spend it to unlock a choice between a repair kit and a spare power module next run. A boss trophy records the kill immediately. Its physical component stays at risk until extracted. Test dying after the kill and verify these outcomes independently.

| Branch | Research path |
|---|---|
| Combat | Weapons → Damage → Mastery |
| Industry | Mining → Speed → Factory |
| Survival | Armor → Health → Repair |
| Robotics | Drones → AI → Swarms |
| Energy | Reactors → Shields → Fusion |

Favor new tactics over cumulative bonuses. Proposed class kits follow.

| Class | Starter | Passive | Active |
|---|---|---|---|
| Engineer | Rifle | Efficient construction | Repair pulse |
| Gunner | Minigun | Ammo conservation | Sustained barrage |
| Technician | Beam rifle | Reduced energy draw | Grid surge |
| Salvager | Shotgun | Extra recycled parts | Magnetic recovery |
| Commander | Scout drone | Faster drone repairs | Focus swarm |
| Demolitionist | Grenade launcher | Reduced blast damage | Remote detonation |

Campaign culminates in defeating the Architect. Roguelite runs randomize the world and retain research. Endless survival escalates indefinitely. Sandbox grants unrestricted construction. Hardcore increases difficulty and death penalties. Keep sandbox rewards separate. Co-op remains a future option.

## Technical plan
Godot 4 Forward+ on Windows PC, Blender assets, GDScript first and C# where beneficial. GitHub for version control and Steam as the distribution target. Support keyboard, mouse and controller.

- Separate profile, run and presentation. Save versioned local files with stable item IDs. Save the seed, generated changes, inventory, machinery, in-transit packs, wave and RNG state. Preserve a backup during migration. Commit extraction once per run ID.
- Buffer one batch per machine. Pause on outages and keep the batch.
- Use navigation and enemy state machines for approach, telegraph, attack and recovery. Recheck paths after construction. Limit physics debris independently of damage.
- HUD proposal — health and energy lower left, weapons lower right, threat and wave above, supply status beside the selected machine. Build overlay shows port arrows, power and predicted threat. Debrief separates lost, retained and extracted items.

## First engineering gate
Build a small graybox with a slope, wall, ore marker and machine silhouette. Verify camera-relative movement at four rotations, independent aim, sprint, dash, collision, zoom and visibility behind the wall with both input methods. Capture footage or screenshots and record failures before advancing to combat. The dashboard tracks subsequent gates.

## Engineer modeling reference
[Turnaround](engineer.png) · [Kit studies](loadouts.png) · [Numbered equipment map](screenshots/Engineer.png)

Proposed Blender setup — metric units, one unit per meter, Z up, facing −Y. Use a common origin on the floor midway between the boots. Start at 2.00 m including helmet. Set the reference width to 4.435 m for 800 pixels of standing height. Align helmet at image row 34 and soles near row 834. Center front, profile and rear on columns 338, 850 and 1436 respectively, then align by hips. Use front for width, side for depth and rear for pack details. Resolve small discrepancies in the blockout. These are concept views, not exact projections.

Build one flexible graphite undersuit and one skeleton. Fit the standard ivory kit first. Preserve the orange helmet, cyan goggles and guarded reactor across swaps. Use shared transforms for each slot. Keep the reactor and drone mounts on a permanent harness so changing pack capacity never removes their anchors. Route the heavy hose with a flexible curve and hide it when unequipped.

| Slot | Proposed mount |
|---|---|
| 01 Helmet | Head · center above brow. Keep goggles with helmet. |
| 02 Chest | Upper spine · plate follows chest, leaving waist flexible. |
| 03 Reactor | Pack center · replace the cyan cartridge inside the frame. |
| 04 Arms | Upper arms and forearms · separate shells at each elbow. Mirror the pair. |
| 05 Legs | Thigh, shin and foot · separate pivots at knee and ankle on both sides. |
| 06 Backpack | Upper spine · anchor frame between shoulder blades. |
| 07 Primary | Right palm · align grip here. Left hand follows a target on each weapon. |
| 08 Secondary | Right pack rail · stow a compact weapon vertically. Swap to the primary grip to use. |
| 09 Utility | Outer left cuff · keep the wrist joint free for aiming. |
| 10 Drone bay | Top crossbar · launch upward above the handle, clear of the helmet. |

Test each kit in idle, sprint, dash and two-handed aim. Rotate the camera through four quadrants. Check chin against collar, shoulder against cheek, wrist against grip, thigh against belt and pack against stowed gear. Inspect at gameplay zoom before detailing. The heavy cannon is a silhouette study, outside the first playable weapon list.

## Enemy field guide
[Concept plate](enemies.png) · Proposed first encounters for the ten-wave test. Keep earlier types in the mix as new ones appear. The red optic marks allegiance. Each weak point has a distinct shape and motion so color alone never carries a warning. Timings are initial tuning values.

### 01 Scrapper — Melee · Wave 1
Sprints on two legs. Both claws spread and the shoulder rings flare for 0.65 s before a straight lunge. Weak point — shoulder hinge. Dodge sideways. Hit either hinge during the windup to cancel the lunge. A miss leaves it exposed for 1 s.

Rig test — Separate hip and claw pivots. Lock heading as claws open.

### 02 Crawler — Swarm · Wave 2
Fans out with the pack. All four legs fold and the cap pops up for 0.45 s before a short leap. Weak point — dorsal cap. Step out of the landing circle or hit the raised cap to ground it for 0.8 s.

Rig test — Use four foot targets. Keep the raised cap visible from above.

### 03 Sentinel — Ranged · Wave 5
Plants three feet and sweeps a sight line for 1.2 s. The line stops tracking for the last 0.4 s before a single pulse. Weak point — side cell. Cross the locked line before the shot or hit the exposed cell during charging to force a 2 s cooldown.

Rig test — Rotate the emitter independently of the planted base. Show the cell above the chassis rim.

### 04 Saboteur — Factory attack · Wave 7
Targets a drill or factory. Interrupt the two-second jam or repair with one scrap.

Rig test — Animate tracks, jaw hinges and reel independently. Preserve cargo on a jammed machine.

### Encounter checks
Test the four silhouettes at gameplay zoom in dust and in grayscale. Record which attack players anticipate before seeing damage. Check that a successful interrupt clears the pending attack exactly once, even across save and load. On wave 7, keep one safe route to the jammed machine and verify that both turrets resume without duplicating ammunition. Without a machine to jam, the Saboteur attacks the engineer.

## Industrial equipment
[Archived machinery plate](machines.png) · The current build uses automatic supply within 8 m.

| Machine | Tiles | Connection and visual cue |
|---|---|---|
| Mining drill | 2 × 2 | Sends ore directly to nearby factories. |
| Generator | 2 × 2 | Side power socket. Coil darkens on outage. |
| Ammo press | 2 × 2 | Receives ore and sends six-round packs. |
| Storage | 1 × 1 | Rear feed and front outlet. Ten packs maximum. Show fill bars on lid. |
| Turret | 2 × 2 | Receives nearby ammo packs. |
| Repair station | 2 × 2 | Face the pad toward a service lane. Swing arm only within a marked reach. |

Dashboard assumptions — two-second steps, immediate pooled delivery and independent turret cells. Incoming packs can supply shots within a step. Start with 60 rounds loaded and an empty crate. Two guns exhaust reserves at 60 s. Stopping input from 10 to 30 s empties them at the 24 s sample. Repair restores supply but misses continue at one per second until demand falls. With one gun active the crate reaches capacity at 60 s. A full crate pauses production until the next available step. Test actual pack routing and travel time separately in Godot.

## Wave 10 — The Excavator
[Scale study](excavator.png) · Aim for a roughly 9 m machine beside a 2 m engineer. Start in a cleared basin beyond the northern entrance. Frame the full attack lane and at least one safe dodge route. Preserve a way to win on foot if the factory is offline. The red optic tracks the engineer. Exposed amber mechanisms are vulnerable.

### Drill charge · 100–71% health
Both drills align. A striped lane locks for 1.4 s. Dodge sideways. After the rush, aim at either amber piston for 2 s. Breaking its cover shortens the next charge.

### Hydraulic slam · 70–36% health
The legs brace. A ring expands to the impact boundary over 1.6 s. Leave the circle before impact. Strike either glowing knee during the 2.5 s recovery. A broken knee plate adds one second of stagger.

### Underground breach · 35–1% health
The drills burrow. Two dust plumes mark consecutive eruptions. Each target locks for 1.2 s. Move laterally after each lock. After the second breach, the chest shutters open for 3 s. Shoot the exposed reactor for double damage.

Introduce one attack per phase, retaining earlier patterns between new attacks. Finish the active recovery before switching phases. Allow ordinary hull damage above ground. Give no damage during underground travel. Never overlap a locked target with another active attack. A striped lane, solid circle and pulsing dust rings distinguish warnings without color.

Rig four legs with planted feet, independent drill spindles, retractable pistons and two sliding shutters. Detach armor once per break. A shortened charge must also shorten its warning lane. Keep the reactor covered outside recovery despite the open pose in the concept.

At zero health cancel pending impacts, bank the trophy once and stop drill rotation. Fold the legs, vent steam and drop the drive spindle on reachable ground. Debris is cosmetic. Extraction unlocks the reserve-powered drill blueprint. Death before extraction loses the spindle but keeps the trophy. Test both outcomes across reloads. The drill can finish a cycle on stored power, but the factory still requires power to process ore.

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

Run-only inventory resets on restart. A patch is repeatable when wounded. Weapon mods and armor are one-time purchases per run. Test with `godot --path game --fixed-fps 60 --quit-after 220 -- --craft-test`.

