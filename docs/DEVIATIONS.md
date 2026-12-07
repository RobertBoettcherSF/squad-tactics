# DEVIATIONS: where Squad Tactics deliberately differs from docs/DESIGN.md

Version: 0.1.0 | Updated: 2026-12-07 | Status: DRAFT awaiting Robert's go

`docs/DESIGN.md` describes one workable way to build a squad tactics game. We use it as a
checklist of *problems to solve*, not as the solution. For five subsystems we chose a
different solution on purpose. Each entry: what the doc suggests, our alternative, why, and how we test it.

Common constraints for all alternatives: integer-only arithmetic in the simulation (native and wasm must
hash-match), tunable numbers live in `data/`, every decision can print a plain-text explanation.

---

## 1. Campaign structure: case board of facts instead of a zone/clue/objective graph

**Doc suggests.** A graph of zones, clues and objectives, expanded at campaign start. Objectives open, reveal or
block zones. Zone difficulty comes from graph distance. The "recommended site" is the unblocked zone whose clue is closest to the squad's average level.

**Our alternative.** A *case board*: the nodes are **facts** the squad can know (unknown, rumour, confirmed).
Missions are **operations** with a precondition over facts (for example "fact A confirmed and fact B at least rumour")
and outcomes that set facts, each with a confidence. Places are only where evidence can be gathered; they do not
form the graph. Nothing is ever *blocked*: leads **expire** after a number of campaign days instead (and a new
rumour of the same fact appears), so the campaign cannot dead-lock. Difficulty comes from a single **pressure** value
(how alerted the opposition is, raised by noisy or sloppy outcomes, lowered by quiet ones), not from distance.
The board shows a **readiness gap** per operation with a one-line reason instead of one "recommended" site.
Authoring: a hand-written spine of facts plus side leads generated from a seeded grammar.

**Rationale.** A fact network lets the player reason ("what do I actually know?") and makes information the
currency, which fits the pillar "situations are resolved by information". Expiry removes the failure mode of a
blocked required path that the doc has to repair at generation time. Pressure ties difficulty to how the player
plays, not to where on a map they are.

**Testability.** (a) Fixpoint test over the data: every spine fact is reachable from the start facts, even after
every expirable lead has expired. (b) Property test: for 1000 seeds the generated board validates and has a
stable hash. (c) Table tests: operation preconditions, expiry day counts, pressure after a scripted outcome list.
(d) Golden text of the readiness-gap explanation for fixed boards.

---

## 2. Cover: fixed sample lattice with a penetration curve instead of a dense bundle of probe rays

**Doc suggests.** From the shooter's eye a dense bundle of rays crosses the world. Each ray loses force in
materials. Cover value is the share of rays arriving with force left, weighted by that force.

**Our alternative.** Put a **fixed, deterministic lattice** of sample points on the target's body silhouette (a small
set per body region; no random rays). One ray per sample. For each sample record the **required penetration**: the
sum of material resistances along the path. Sorting those values gives a **cover curve** for the shooter-tile,
target-tile and stance triple. For any weapon and ammunition, exposure is the share of samples whose required
penetration is at most the weapon's penetration. The curve is cached once and reused for every weapon, for the
UI preview and for the AI. Residual force only matters in the damage stage, not in the cover value.

**Rationale.** Cover is independent of the weapon, so one measurement serves every weapon comparison; this is cheap
enough for the AI to evaluate many candidate positions per turn. A fixed lattice is deterministic, integer-only and
needs no random stream, which protects the native/wasm hash match. The player can read the curve ("this wall stops
everything below X").

**Testability.** Hand-built scenes: a thin wall, a thick wall, a corner exposing one arm, a window. Assert exact
curve values (integers). Properties: exposure is monotone in penetration, zero when the wall exceeds the
weapon, full in open ground; swapping nothing but weapon changes only the lookup, not the curve; same input gives the same hash.

---

## 3. Hit chance: ledger of additive points with one table lookup instead of an ordered add, multiply, subtract chain

**Doc suggests.** Add up a base quality, multiply by light and first-round boost, multiply by the exposure
factor, subtract defence and lateral movement, clamp both ends.

**Our alternative.** A **ledger**: every factor (skill, distance, stance, recent movement, aiming effort, light,
target stance, target defence, lateral motion, first round, wounds) contributes **signed integer points** on a
log-odds-like scale. The points are summed (the order does not matter) and converted once by a lookup table to a
percentage. The table flattens at both ends, so a shot is never certain and rarely hopeless without a separate clamp.
Geometry is a separate **line gate** before the skill stage: the exposure from deviation 2 is the chance that the
aimed point is reachable at all, and exposure zero means "impossible". The UI shows the ledger as a list of
reasons with points.

**Rationale.** Chained multiplication makes the effect of any one factor depend on all the others and hides why a
number is what it is. Points on an odds scale compose predictably, make tuning local (change one row of data), and
give the player and the AI a readable explanation. Splitting geometry from skill keeps cover and marksmanship independent.

**Testability.** Permutation test: any ordering of the same ledger entries gives the same result. Per-factor
monotonicity tests. Table bounds test (never 0 or 100 unless exposure says so). Golden ledgers: fixed
situations with expected point lists and percentages in `data/`. Statistical test over a seeded stream
checks that observed hit frequency matches the table within a tolerance.

---

## 4. AI decisions: scored candidates with a danger term instead of a fixed decision cascade

**Doc suggests.** Per unit, a fixed order of options (reload, launcher, thrown explosive, shoot, advance) and a
position preference by hit chance, then travel distance. Units are processed one by one.

**Our alternative.** Generate **candidates** (position plus action) within the remaining budget and give each one
an integer **utility**: expected damage dealt, minus expected damage received at that position from all *known*
enemies, plus small role biases from data (for example "marksman prefers range"). Take the highest utility with a deterministic tie-break.
Units are ordered **most constrained first** (fewest candidates). A side-level step first chooses a **shared focus
target**, so the squad concentrates fire. The AI uses the same estimator as the UI (deviations 2 and 3), only
knowledge the side has (no cheating on visibility), and records an **explanation line** per decision.

**Rationale.** A cascade is predictable but dumb about risk: it will step into a worse spot because the hit chance is
slightly better. A single utility function adds the danger term naturally, removes hard-coded ordering, and is easy
to tune in data. The explanation line keeps the AI learnable, which the doc wants.

**Testability.** Scenario table in `data/`: each scenario fixes a position and expects an action (and the
explanation text). A test asserts that the AI and the UI call the same estimator (one shared function, covered by the same golden cases).
Determinism: the same seed and scenario give the same decision hash. Knowledge test: an unseen enemy never influences the chosen action.

---

## 5. Power suit: per-region integrity plates instead of one separate structure pool

**Doc suggests.** The pilot is shielded by one structure pool that takes all damage first. Projectiles may
deflect with a ricochet chance. When the pool is gone the suit is "broken" and a liability.

**Our alternative.** The suit is a set of **plates, one per body region**, each with its own small integrity
counter. A plate is just armour in the shared material model plus an integrity value, so the suit needs no special
damage path. Damage that exceeds a plate's remaining integrity **bleeds through** to the pilot in that region.
Deflection is **deterministic**: a shot whose impact angle against the plate is shallower than the plate
material's threshold glances off; there is no ricochet dice roll. A broken plate degrades one capability (a leg slows
movement, an arm limits heavy weapons, the head plate shrinks sensor range) instead of one global "broken" state.
Engineers can patch a plate for budget in the field; full repair is between missions.

**Rationale.** One global pool makes the suit all-or-nothing and gives the player no reading of where it is
weak. Per-region plates reuse the same hit-region and cover machinery as every other character, create tactical
choices (flank the weak side), and cut special-case code. Deterministic deflection keeps reproducibility and
makes angle meaningful.

**Testability.** Unit tests per plate: bleed-through arithmetic at exact integer boundaries. Angle table tests
(a shallow angle always deflects, a steep angle never does at the threshold). Capability table test per broken
plate. Reuse test: the same hit sequence on a suit and on equivalent armour without integrity gives identical
damage until integrity is exhausted. Field-repair cost test.
