# Squad Tactics Game: Mechanics Design Document

Status: clean-room specification. It describes game *ideas and processes* only.
It contains no source code, no identifiers, no data tables and no concrete numbers.
Every quantity is marked **TUNE** and must be chosen by the implementer through play-testing.
Every setting element is a placeholder invented for this document.

How to read the markers:
- **TUNE**: the implementer needs their own value or curve. Nothing numeric is supplied here.
- **CHOICE**: the implementer must decide between alternatives (collected again in "Open design choices").

---

## Setting placeholder (replaceable)

A fictional, invented world, with made-up regions and
organisations. The player runs a small private team of specialists hired by a coalition of fictional
authorities to resolve incidents at facilities and settlements across a made-up region.
Factions, people, places, items, story and dialogue are all to be authored fresh by the implementer.
The mechanics below do not depend on any particular setting. A different era or a science-fiction skin works too.

---

## Design pillars

- Tactical squad combat on a discrete grid with a budget of action points per unit per round.
- Believable physical consequences: shots travel through the world and lose force as they pass materials,
   buildings can be damaged and can collapse, explosions shape the space.
- Characters are people with strengths that grow through what they do.
- A campaign of linked missions with a light strategic wrapper: hire, equip, heal, choose where to go next.
- Situations are often resolved by information, positioning and cover rather than by raw numbers.

---

## Core loop

Campaign screen (choose a site) -> squad preparation (roster, equipment, shop) -> mission (tactical play) ->
debriefing (experience, losses, captured items, new locations opened) -> back to the campaign screen.
Saving is possible at the campaign level and during missions.

---

## Time model: hybrid real time and rounds

The tactical layer has two modes with automatic switching.

**Free-flow mode.** While no hostile unit is perceived by anyone on the player's side, and every side is
idle, the game runs in continuous time. Units walk, interact and explore without spending a budget.
The player may pause.

**Round mode.** As soon as any unit perceives a hostile unit, or a hostile acts in view, play switches to rounds.
- Sides act in a fixed order. During its own turn a side's units spend action points on actions.
- Actions are *timed performances*. Moving, aiming and attacking play out over time. Visibility, reactions and
  structural checks are only evaluated *after the performance of the current action has finished*, not mid-way.
- A side's turn ends when the player (or AI) ends it, or when its units are spent.
- When no hostile is perceived any more and all sides are finished, the game returns to free-flow mode.
- A "first round" flag exists for the first round after contact. Some bonuses or exemptions apply only then
  (for example, no penalty for a target's lateral movement). **TUNE**.

**Reactions (interrupts).** During another side's turn a unit may get a chance to react: it takes an out-of-turn action
(usually a shot) at a unit that has just become visible, just acted, or just missed someone.
- Trigger situations: mutual first sighting; one-sided sighting; being shot at and missed.
- The chance is built from a base value for the situation, plus the reacting unit's reaction skill, minus the
  acting unit's reaction skill, reduced by how much of its own budget the reacting unit has already spent this round,
  then clamped to a floor and a ceiling. **TUNE** all of it.
- A given unit may react against a given target only once per round, so there is no endless ping-pong.
- A reaction does not itself open a chain of unlimited further reactions. The reaction rules need a depth limit. **CHOICE**.
- Reactions are resolved with a randomised check; there is no reaction at all if the unit cannot see or cannot act.

---

## Grid, layers and movement

**Space.** The tactical map is a discrete tile grid, stacked in *layers*: ground terrain and one layer per building floor.
Tiles are connected to their neighbours in the eight compass directions. Facing matters (eight facings).
Each tile can be traversed in each stance. A *path network* is derived from the map geometry and rebuilt
when geometry changes (doors opening, walls destroyed).

**Stances.** Units have an ordered ladder of stances from lowest to highest (e.g. lying, crouched, walking, running).
- Moving in a lower stance costs more action points per tile. **TUNE**.
- Diagonal steps cost somewhat more than orthogonal steps. **TUNE**.
- Changing stance costs in proportion to the distance travelled on the ladder. **TUNE**.
- Lower stances reduce how far the unit sees, make it harder to hit and make hiding easier.
- Higher stances move faster but expose the unit.
- Turning on the spot costs a little; more when lying down.

**Vertical movement.** Climbing up and down between layers, ladders, jumping across gaps and dropping down cost
action points that rise with the height difference. Falling from a height above a tolerance causes damage
rolled from several random components. **TUNE**.

**Movement cost model.** A route is evaluated as a sum of per-tile costs given the stance. The UI shows the
cost before committing. A unit carrying a body or heavy object pays more. A unit may also move
without budget when a scripted sequence forces it.

**Hiding.** A unit may take a "hiding" posture at an action-point cost. While hiding it is detected with a
per-round probability that falls with distance and with the hider's concealment skill.

**Lateral movement of a target** reduces the attacker's hit chance, an effect that is limited and absent
in the first round.

**Doors, windows, containers.** Can be opened and closed, locked, unlocked with a tool or a skill, sometimes trapped
(a trap is an explosive device attached to a door with a difficulty to detect or disarm).
Opening and closing changes vision and the path network.

---

## Perception: vision and hearing

**Vision grid.** Vision is computed on a fine three-dimensional voxel grid of the map.
Each cell is *empty*, *semi-transparent* (glass, foliage, smoke) or *solid*.
Line of sight between two points is a straight-line walk through cells.
- Empty cells cost nothing. Semi-transparent cells consume a budget that depends on distance, so sight through glass
  works at close range and fails far away. **TUNE**.
- Each unit has a maximum sight distance that depends on stance and spotting skill, and a facing cone.
- The target is sampled at several points of its body volume. It counts as seen if enough of the samples are visible
  (roughly half). **TUNE**.
- Results are cached and invalidated when geometry changes or units move.
- Visibility is shared among members of the same side (and allies).

**Light.** Illumination at a target scales detection and hit chances (see below). **TUNE**.

**Hearing.** Events such as shots, impacts, explosions, footsteps and breaking things emit sounds
with a category and a radius.
- A listener's hearing range grows with its spotting skill, starting from a small minimum radius.
- Loud sounds are always heard inside range.
- Quieter sounds are heard with a probability that rises with the listener's skill and falls with distance
  and with the source's stealth. A hiding source is harder to hear. **TUNE**.
- A deafened unit hears nothing. Some armour or equipment extends or reduces hearing.
- Heard sounds give AI units a location to investigate and give the player a map indicator.

**Perception states.** A unit may be: unseen, heard only (approximate position known), or seen.

---

## Cover and line of fire

Cover is not a tile flag; it is *measured by physically probing the world*.
- From the shooter's eye, a dense bundle of probe rays is sent toward the intended target area.
- Each ray passes through whatever lies in between (walls, furniture, other units, foliage). Each material takes force from
  the ray depending on its density and thickness, compared against the projected weapon's penetration power.
- The *cover value* is the share of rays that arrive with force left, weighted by how much force is left.
  Zero means the shot is impossible, and the interface tells the player.
- Partially exposed targets (an arm around a corner) therefore have partial cover that can be read and compared.
- The same machinery serves aimed fire at body parts: the part's visible area enters the calculation.
- Weapons with optics reduce the importance of cover at long range. **TUNE**.

---

## Hit resolution

**Inputs.** The shooter's relevant skill, wound penalties, weapon quality, distance, stance, recent movement of the shooter,
cumulative "settling" from repeated shots at the same target, extra budget spent on aiming, light, target stance and motion,
target defensive skill, cover value and the exposed area of the body part targeted.

**Shape of the calculation** (all curves **TUNE**):
- A *base quality* adds up from: weapon quality; a distance term that falls smoothly with distance,
   where the effective range stretches with skill between the weapon's shortest and longest rated range
   and the term is zero beyond a multiple of that range; a bonus for low stances (per weapon class);
   a penalty for the shooter having moved earlier in the turn (capped, per weapon class);
   a bonus for repeated consecutive shots at the same target (capped);
   a bonus for additional aiming effort (capped by a sniping skill).
- The base is *multiplied* by the light factor and, in the first round after contact, a boost factor.
- It is then multiplied by the *exposure factor*: cover value, times exposed area of the targeted body part.
- The target's defensive skill is subtracted. Lateral movement of the target subtracts a bit more.
   Attacks from behind ignore the defensive skill.
- The result is clamped on both ends so that a shot is never certain and rarely hopeless (unless cover is zero).
- Burst fire: the effective skill declines with each successive bullet in the burst (recoil), with a floor
   given by a separate burst skill.

**Roll.** A random roll is compared with the result. To avoid unlucky streaks the generator rejects rolls too close
to the previous roll. **TUNE** the rejection band, or omit it. **CHOICE**.

**Outcome geometry.** If it is a hit, the shot travels along a ray that goes through the intended point. If it is
a miss, the ray is *perturbed*: it misses by a distance that grows with how badly the roll failed.
A missed ray still flies on, can hit other things in its path (bystanders, furniture, glass, explosive barrels)
and can trigger reactions from the unit that was shot at.

**Melee.** Resolved separately: chance rises with the attacker's melee skill minus the target's, plus weapon
bonus and a movement penalty, times an accessibility factor for the targeted region and a wound factor.
Attacks from behind multiply the attacker's skill. If no region is chosen, a random reachable region is struck.
Thrown knives use strength for range.

---

## Weapons and shot modes

**Data-driven weapons.** Each weapon has a class, a quality value, rated minimum and maximum range, a noise category,
a magazine and compatible ammunition, firing modes, and a repair state.
Penetration power is derived from the projectile's speed and mass. Ammunition types differ in damage type,
penetration, damage range and chances for severe effects.
Different ammunition types cannot be mixed in one magazine. Reloading from compatible containers costs budget.

**Shot modes** (names are generic; the implementer defines the exact set):
- *Snap*: cheapest, least accurate.
- *Aimed*: extra budget for better chance.
- *Careful*: more extra budget, higher cap.
- *Hold-aim (overwatch on a target)*: budget is saved against a target and released when the target moves or acts.
- *Short burst* and *long burst*: several projectiles per action with decaying accuracy.
- Called shots at a body region.

**Projectiles.** A projectile is a ray that travels through the world and hits *everything it intersects in order*,
losing force at each material and stopping when it has none left. Damage dealt at each stage depends on the
force still left. Thrown objects bounce, stick, are ignored, or break depending on material.

**Thrown explosives.** Reach grows with the thrower's strength and throwing skill and falls with object weight (sublinearly).
The flight is a ballistic arc. Accuracy depends on skill, distance, stance and recent movement.

**Launchers.** Direct-fire explosive launchers use rated range and a hit chance; they detonate on impact.

---

## Damage, armour and wounds

**Attack description.** Each attack has: a penetration value, a damage type, a minimum and maximum damage,
a chance for severe effects and a difficulty for that effect, and a chance to cause unconsciousness.

**Materials.** Every material has a density (force lost per unit length), a damage threshold, and a response table
(how each damage type affects that material). The same data covers walls, bodies and armour.

**Body regions.** Head, torso, two arms, two legs. A region multiplier applies to damage: the head is highest, arms lowest. **TUNE**.

**Armour.** Armour pieces cover regions with a material. Force is taken from the projectile as through any other material.
Only what gets through hurts the body. Armour also alters weapon sets, noise and speed, **CHOICE**.

**Health and wounds.**
- Each character has a health pool. Wound penalties to skills and budget apply in steps as health falls below thresholds. **TUNE**.
- Chance to fall unconscious grows as health falls.
- Below zero a character is dying and will bleed out unless treated or the mission ends (see strategic layer).
- Death occurs at a negative threshold relative to maximum health. **TUNE**.
- Field treatment: a character can be bandaged. A bandage provides a *protected reserve* that absorbs a proportion of subsequent damage,
  and restores a limited amount of health. The limit and cost depend on the medic's skill. **TUNE**.
- Between missions, healing follows a difficulty-dependent policy (full, partial, or none, plus availability of care). **CHOICE**.

**Severe effects (critical conditions).** After a hit, a multi-stage roll decides: did a severe effect occur at all,
how severe is it, and which one, using per-region tables that the implementer authors.
Examples of effects, all timed or permanent and always mergeable by taking the worst:
reduced skills or budget, forced sitting, dropped weapon, one hand disabled, accidental discharge, damaged weapon,
temporary blindness, stun, deafness, bleeding, collapse, instant death.
Treatment by a medic uses a difficulty class check. Some conditions can be suspended by treatment and resume later.

---

## Explosives and destruction

**Fragmentation.** An explosion emits fragments in random directions. Each fragment is handled as a ranged attack
with its own cover test and hit chance, so walls protect and distance matters.

**Blast waves.** A blast also floods outward through the voxel grid: each step enters free cells, the volume it can reach is limited, so closed rooms
concentrate force while open areas disperse it. Units and structures touched take damage, with attenuation per step.
Shock can push or topple objects and units. **TUNE**.

**Buildings.** Buildings are composed of structural cells (wall pieces, floors, roofs, supports).
- Each cell has its own health and material. Damage destroys cells.
- A *structural stability solver* represents each building as a network of joints and rods with weights, anchors
  to the ground and anchors to cellars. After any destruction, the solver checks which parts are still supported.
  Free or overloaded parts fall. It runs incrementally over several frames.
- Falling parts become physical debris (rigid bodies) that can hurt units beneath, block paths and change visibility.
- While anything is collapsing the round is kept alive (no new action starts) until the structure settles.
- Destroyed cells change cover, vision and path network immediately. This is a main source of tactical variety.
- Doors and windows can be destroyed, opened, shot through.
- Optional: stability checking can be turned off per map for performance. **CHOICE**.

---

## Characters, skills and progression

**Attributes.** A small set of primary attributes (physical power, agility, intellect or similar; **CHOICE** of count and names).
**Derived skills** are weighted combinations of the attributes: melee, shooting, throwing, burst control, sniping,
stealth, spotting, medicine, engineering. **Pools** are derived too: health (grows with power), action budget (grows with agility),
reaction skill and defensive skill.

**Growth.** Skills improve through *use*: each use adds a small, clamped amount of progress that diminishes near the
current cap. Level is derived from accumulated experience on a logarithmic curve, so each level needs more than the last.
Each *class* defines caps for skills. Experience is awarded for defeating enemies, completing objectives, and using skills. **TUNE**.

**Perks.** Levelling grants perk points. Each class has a dependency graph of perks: a perk is available when all
its parent perks are taken and a point is free. A perk has a few parameters and is consulted at the point of use
(cheaper actions, longer bursts, reduced wound influence, better stance change, etc.). The implementer defines the tree. **CHOICE**.

**Classes.** Several archetypes with different attribute emphasis, skill caps and perk trees (a close-combat type, a marksman, a medic,
an engineer, a scout, a heavy-weapons type or similar; **CHOICE**).

**Enemy scaling.** Enemy level is derived from the mission's level plus a per-unit offset plus a difficulty offset.
Difficulty also multiplies enemy health and budget. **TUNE**.

---

## Inventory and equipment

- Each character has a grid-style backpack with items of different footprints, body slots for armour pieces, hand slots,
  one active item and a drag hand for rearranging.
- Moving items in and out of the backpack during a round can cost budget (a toggle, **CHOICE**).
- Weight does *not* limit carrying. It only affects throwing distance and projectile momentum. (**CHOICE**: the implementer may add encumbrance.)
- Item families: weapons, ammunition and magazines, armour, medical kits, tools requiring skill (lockpicks, repair, demolition),
  keys, detectors, mines, thrown explosives with selectable fuse modes, melee weapons.
- Tools and some weapons require a minimum skill or perk.
- Mines are placed, armed and can be detected and disarmed by skill checks.
- Containers on the map and fallen enemies' belongings can be looted.

---

## Powered exoskeleton (heavy suit) concept

A rare, powerful equipment class that a character can *enter and leave* for an action-point cost.
- While worn, incoming damage is first applied to a separate *structure pool* in front of the pilot.
- Projectiles may deflect (a ricochet chance). It has resistance to severe effects and a "broken" state when the structure is gone,
  after which the suit is a liability.
- Restricted set of usable weapons; special heavy weapons; distinct movement profile; larger sensor range.
- Pilots are protected until the structure fails. Repair happens between missions. **TUNE**.

---

## Computer-controlled units

Two layers.

**Task layer (unalerted units).** Scripted routines: patrol a route, roam inside an area, stand guard with an idle animation,
look around, go to a place, wait. Groups of units can share a route. Units on this layer notice the squad via
vision and sound checks.

**Tactical layer (alerted units).** When a unit knows of an enemy, the AI side processes its units one by one.
For each unit: pick a target; find reachable positions within the unit's remaining budget;
evaluate for each position the options of shooting, throwing explosives and firing a launcher, using the *same
hit-chance estimator the player uses* (estimation, not rolling).
Decision cascade (order is a design choice, **CHOICE**):
- Reload if empty.
- Launcher if worthwhile.
- Thrown explosive if a shot would not surely kill, or if the target group is healthy.
- Shoot.
- Otherwise advance in a low stance toward better positions.
Position preference: first any position with a good-enough hit chance; then higher hit chance; then shorter travel.
After losing sight, a unit goes to the last known enemy position and looks around, and may return to its task routine.
Sound events alert nearby AI. AI units also react as in the reaction rules. Some units can be set to panic or to flee
at low health. **CHOICE**.

---

## Strategic layer

**Campaign graph.** The campaign consists of *zones* (mission sites), *clues* (findable items or persons) and *objectives*
(things done on clues or in zones). Completing an objective can open new zones, reveal clues, or *block* other zones.
The graph is expanded at campaign start so that the required path is always reachable.
Each zone has a difficulty derived from its graph distance. A zone may have several map variants, each with slots for items and persons.
A "recommended next site" is the available, unblocked zone with a clue whose difficulty is closest to the squad's average level.
Map variants regenerate identically on revisit thanks to a stored random seed per variant.

**Squad management.** A roster of owned characters, a pool of recruits for hire, hiring and dismissal costs, one or more story-critical
characters that cannot be dismissed, shops with constant or regenerating stock, a currency, selling of looted items.
Team healing uses the best medic's skill plus a smaller contribution from the others. **TUNE**.

**Mission outcomes.** Unconscious allies left behind die unless carried out. Captured enemies and rescued persons count as objectives.
Bodies can be carried across exit points. Survivors gain experience, objectives update the graph, and an automatic save is made.

**Levels of map.** World map -> region map -> mission site, as three zoom levels of the same scenario state. **CHOICE** (could be flat).

**Diplomacy.** Each non-player side has a stance towards the player (hostile, neutral, friendly) that can change through scripted events.

---

## Mission setup and scripting

A mission map is assembled from an authored template and a random seed: terrain, buildings with floors, props, doors, containers,
named waypoints with action lists, enemy units with levels, initial postures and behaviour type, group routes,
deployment spots for the player's squad, and slots for clues. A scripting language (embedded, interpreted) drives triggers:
cutscenes, forced movement, dialogue, reinforcements, objective updates. Clues are placed in random matching slots,
either on the ground or in a named person's inventory. The squad starts on the deployment spots.

---

## Save model

- Players have named profiles; each profile has several named save slots plus one working slot that the game continuously uses.
- Saving copies the working slot to a named slot; loading does the reverse.
- A quick-save slot and an automatic save at the end of every mission exist.
- A save stores the complete simulation state (all objects, the building structural state, unit states, the scenario graph with seeds)
  plus a small screenshot and a date.
- The implementer should choose a serialisation approach that makes every game object restorable. **CHOICE**.

---

## Architecture (conceptual)

- **Single spatial database** of all collidable geometry (buildings, props, unit body volumes with per-region sub-volumes), tagged with category masks
  (blocks movement, blocks sight, blocks shots, pickable), supporting: ray queries returning ordered intersections; bundled-ray queries
  (cover); voxel queries (vision, explosions); change notifications.
- **World versus presentation.** The simulation world is independent of rendering; entities publish their geometry to the spatial database and
  separately to the renderer. Actions are timed performances driven by animation events.
- **Lazy derived data** (visibility, path network, structural state) recomputed on demand when something they depend on changed.
- **Data-driven content.** Weapons, materials, units, items, perks and zones live in data records, not code.
- **Physics** only for debris and thrown objects; core combat remains deterministic given the random stream.
- **Interface stack.** Menus, campaign screens and the mission view are layered screens; commands push, pop or replace them.
  In-mission input is a small state machine (idle, select, move, attack, interact, heal) with cursors that reflect what is under the pointer.
- **Random stream** is seedable, so that missions and tests are reproducible.

---

## Cross-system interactions (summary)

- Movement spends budget; moving makes noise and reduces accuracy of the next shot; stance changes vision, cover and chance to be seen.
- Seeing someone triggers reaction checks; reaction checks consume the reactor's budget share; a miss against a unit can trigger its own reaction.
- Shots pass through cover, other units and structures; damage to structures changes cover, vision and paths, which triggers recomputation of visibility.
- Explosives hurt units, structures and items; structures fall and hurt units; collapses delay round progression.
- Wounds reduce skills, which reduces hit chance, reaction, budget and carrying actions; medics reverse this partially.
- Skills used in play improve; level unlocks perks which alter costs and caps at the point of use.
- Mission results alter the campaign graph, which alters which missions exist and how hard they are.
- AI uses the same estimates as the player, so the player can learn to predict it.

---

## Open design choices

- Real-time/round hybrid versus pure rounds; whether to allow pausing in free-flow mode.
- Count and names of primary attributes; the set of derived skills; the set of classes.
- Number and order of stances; whether diagonal costs differ.
- Depth limit for chained reactions; whether reactions are optional per unit.
- Whether to include roll-streak rejection.
- Burst model: fixed rounds per mode or budget-based.
- Whether weight limits carrying; whether inventory management costs budget during rounds.
- How armour trades protection against speed or noise.
- Whether suit-pilots are included in the first release or later.
- Level-of-detail of the building solver (full solver versus simple cell collapse); performance toggles.
- AI cascade ordering; panic and fleeing; whether the AI cheats on visibility (recommended not).
- Campaign graph: authored, generated, or hybrid; number of map zoom levels.
- Difficulty model: enemy level offsets, health or budget multipliers, healing policy.
- Save format and whether saves are allowed mid-round.
- Language and tooling for scripts (own design recommended).
- Visual style, audio, narrative, naming: all fresh.

---

## Behavioural acceptance scenarios (for testing the implementation)

- A target behind a thin wall is hittable with a weak weapon only if the weapon's penetration exceeds the wall's resistance; a thick wall makes the shot impossible and the UI says so.
- A unit that sprints past an enemy's view may be shot by a reaction; the same sprint with a high reaction skill on the enemy fails more often.
- Destroying a ground-floor support collapses the floor above, blocks the corridor with debris, and updates visibility immediately.
- A grenade thrown into a closed room hurts more than one thrown into an open yard.
- Bandaging reduces damage from the next hit but does not restore full health.
- A unit hiding at long range is rarely found; at short range it is found quickly.
- The suit's structure pool takes hits first; once broken, the pilot is exposed.
- After the mission, an objective opens a new site on the campaign screen.
