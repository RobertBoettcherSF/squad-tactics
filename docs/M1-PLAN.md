# M1 PLAN: the smallest playable loop (DRAFT, awaiting Robert's go)

Version: 0.1.0 | Updated: 2026-12-07 | Status: DRAFT. Nothing in this plan is implemented. Implementation starts only
after Robert's own "Go" (D-010).

**Goal.** One squad fights one small enemy group on one small map in turn mode, with line of sight and shooting.
A player can finish a mission (win or lose) in a native console build, and a scripted replay of the same mission
reproduces a fixed state hash on GNAT 12.3 and GNAT 14. All numbers and text live in `data/`.

**Out of scope for M1** (later milestones): browser/wasm (M2), stances, facing, diagonal moves (M3), cover and the hit
ledger (M4), reactions (M5), real AI (M6), body regions and wounds (M7), hearing and hiding (M8), items and weapons variety (M9).

## 1. What the player sees

A 24 x 14 ASCII map. Four squad units (letters A to D), three enemy units (shown only while seen). Round counter, the
selected unit with action points (AP) and HP, a list of visible enemies with hit chance. Commands typed as text:
`select <unit>`, `move <x> <y>` (prints the path cost first, then asks no questions: cost over budget is refused),
`shoot <enemy>`, `end`, `help`, `quit`.

## 2. Rules for M1 (placeholders, all in `data/rules.txt`, all TUNE)

- Grid of tiles, 4-neighbour movement, tiles are `Floor` or `Wall`.
- AP per unit per round, refilled at the start of its side's turn. Move costs AP per tile; a shot costs AP.
- Line of sight: integer supercover line between tile centres, blocked by any `Wall` tile strictly between;
  symmetric (A sees B exactly when B sees A); sight range limit in tiles.
- Hit chance (percent) = base minus a penalty per tile beyond a free range, with explicit minimum and maximum, then one seeded roll.
- Damage is a fixed range from data; HP at zero removes the unit. No cover, stance or facing yet.
- Side order: squad, then enemies, one round counter.
- Enemy behaviour (placeholder, replaced in M6): shoot the nearest *seen* squad unit in range, otherwise move one step along the shortest path to the squad deployment area (a map marker). It never uses knowledge it has not seen.
- Win: all enemies dead. Lose: all squad units dead. Invalid commands produce a visible error event with a reason; nothing is clamped silently.

## 3. Files and packages (all new, plain Ada, version headers, contracts where cheap)

| File (under `src/`) | Purpose |
| --- | --- |
| `squad_tactics-rng.ads/.adb` | Seedable integer generator (SplitMix64); one stream per game. |
| `squad_tactics-grid.ads/.adb` | Coordinates, tile kinds, fixed-size map (max 32 x 32), bounds checks. |
| `squad_tactics-map_loader.ads/.adb` | Parses the ASCII map from text content (pure, no file access). Errors name file and line. |
| `squad_tactics-los.ads/.adb` | Symmetric tile line of sight and sight range. |
| `squad_tactics-pathing.ads/.adb` | Breadth-first shortest path on floor tiles, with cost. |
| `squad_tactics-rules.ads/.adb` | Loads `data/rules.txt` into a record; hit chance function; AP costs. |
| `squad_tactics-units.ads/.adb` | Unit record (id, side, position, HP, AP), roster from data. |
| `squad_tactics-events.ads/.adb` | Events as data (moved, shot hit or miss, died, round started, error, game over) plus text image. |
| `squad_tactics-game.ads/.adb` | Game state, `Command` type, `Apply (State, Command)` returning events. The simulation imports no console or host code. |
| `squad_tactics-ai_basic.ads/.adb` | The placeholder enemy turn described above. |
| `squad_tactics-replay.ads/.adb` | Runs a command script with a seed, returns the event log and its FNV-1a hash. |
| `squad_tactics-console.ads/.adb` | Native only: renders the map and parses typed commands. |
| `squad_tactics_main.adb` | Extended: default is `play`; `replay <script>` prints the final hash. |

Dependency direction: console, native_files and main depend on the simulation, never the reverse (keeps the wasm port in M2 simple).

## 4. Data files (under `data/`)

- `data/maps/yard.txt`: the 24 x 14 map. `#` wall, `.` floor, digits mark squad deployment and enemy start tiles; header lines `name=`, `width=`, `height=`.
- `data/rules.txt`: AP per round, move and shot cost, sight range, base hit, penalty per tile, free range, min and max hit chance, damage min and max, HP.
- `data/units/roster.txt`: three enemy and four squad units (id, side, name, start marker, HP and AP overrides optional).
- `data/text/en-GB.txt`: extended with every console string and error reason.
- `data/replays/yard-win.txt` and `data/replays/yard-win.expected`: command script, seed, and the golden final hash. A second script `yard-lose.txt` covers the lose path.

All names, the map and the numbers are authored fresh for this project.

## 5. Tests (one summary line each from `./run-tests.sh`, `smoke ok` last)

| Suite | Line | What it checks |
| --- | --- | --- |
| `tests/test_grid_los.adb` | `los ok` | Symmetry of LOS for every tile pair of the yard map; hand-built cases (open, wall between, wall behind, adjacent, off-map fails with file and line). |
| `tests/test_rules.adb` | `rules ok` | Hit-chance table for distances; clamp bounds come from data; AP overspend refused; bad `rules.txt` (missing key, non-number) fails with file and line. |
| `tests/test_game.adb` | `game ok` | Move cost and refusal; shooting at an unseen target refused; kill removes a unit; win and lose detection; round and AP refill; fog (unseen enemies not listed). |
| `tests/test_stats.adb` | `stats ok` | Seeded 10 000 shots: observed hit frequency within a stated tolerance of the table value. |
| `tests/test_replay.adb` | `replay ok` | Both replay scripts produce the golden hashes; the same seed gives the same log; a different seed differs. |
| `tests/smoke.adb` | `smoke ok` | Calls every unit once with contracts on (D-027). |

Bug-fix rule applies: any bug found later gets a failing test committed red first.

## 6. Gates (`tools/gates.list`, resumable via `tools/gates.sh`)

`gnat14` and `gnat12` (full `run-tests.sh`, 0 warnings), `check_clean` (version headers, no secrets), and new in M1:
`hash_cross` (builds the replay runner with both compilers and requires identical hashes for both scripts).

## 7. Acceptance criteria for M1

1. `./run-tests.sh` from a fresh clone prints one line per suite above, ends with `smoke ok`, exit code 0, on GNAT 12.3 and GNAT 14, with 0 warnings and no suppressed warnings.
2. The yard map, rules and roster load from `data/`; no map, number or player-facing string is hard-coded in Ada.
3. A human can play a full mission in the console: select, move (cost shown first), shoot (hit chance shown first), end turn, see the enemy turn as events, reach win or lose.
4. Line of sight is symmetric and wall-blocked; unseen enemies are not shown and cannot be targeted.
5. Every invalid command gives a readable reason; no silent clamp or fallback. A failed internal check prints file, line and a stack trace and exits non-zero.
6. Same seed plus same command script gives the same event log; the golden FNV-1a hash matches on both compilers (`hash_cross`).
7. The simulation has no dependency on console, file or host code.
8. `docs/M1-PLAN.md` is updated with what landed and what is unverified; CHANGELOG has the M1 entry; the commit-pinned link and hashes are reported to Robert.

## 8. Proposed implementation order (each step is a small commit; I post the numbered plan and wait for Go first)

1. Rng, Grid, Map_Loader, yard map, tests `los` start (red first for LOS symmetry).
2. Los and Pathing with tests.
3. Rules loader, hit chance, `rules.txt`, tests `rules` and `stats`.
4. Units, Events, Game core (move, shoot, end turn, win/lose), test `game`.
5. Ai_basic and Replay, golden hashes, test `replay`, gate `hash_cross`.
6. Console and main wiring, text in `en-GB.txt`, playthrough by hand, report.

## 9. Decisions needed from Robert

- Is a native console enough for M1, with the browser page in M2, or should the page come first?
- 4 versus 3 units and a 24 x 14 map are proposals; change them freely before Go.
