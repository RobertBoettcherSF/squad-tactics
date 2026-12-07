# MILESTONES (DRAFT, awaiting Robert's go)

Version: 0.1.0 | Updated: 2026-12-07 | Status: DRAFT. No milestone beyond M0 is started. Each milestone is
planned in detail (numbered plan) and begins only after Robert's own "Go" (D-010). The order and scope are proposals.

Every milestone ends with: `./run-tests.sh` green on GNAT 12.3 and GNAT 14 with 0 warnings, gates pass, CHANGELOG entry,
and a state hash that stays stable across runs. From M2 on, native and wasm hashes must match.

| # | Title | One line |
| --- | --- | --- |
| M0 | Bootstrap | Plain Ada skeleton, hash, diagnostics with stack trace, text-table parser, gates, docs. (Done by this commit.) |
| M1 | Smallest playable loop | One squad, one small map, turn mode, tile line of sight, shooting; native console. Detailed in `docs/M1-PLAN.md`. |
| M2 | Browser build | Wasm build and a single-file page (D-025 defaults, F9, stamp); native and wasm replay hashes match. |
| M3 | Action-point economy | Stances, facing, diagonal and turn costs, cost preview before committing. |
| M4 | Cover curves and hit ledger | Deviations 2 and 3: sample lattice with penetration curve, additive hit-chance ledger with explanation. |
| M5 | Reactions and time modes | Free-flow versus round mode switching, interrupt shots with once-per-target and depth limits. |
| M6 | Scored AI | Deviation 4: candidate utility with danger term, focus target, explanation lines, patrol and alert states. |
| M7 | Damage and wounds | Materials, body regions, armour, health thresholds, bandage reserve, severe effects tables from data. |
| M8 | Perception | Light, hearing events, hiding, heard-only state, shared side knowledge. |
| M9 | Weapons and ammunition | Data-driven weapons, shot modes, magazines, reloading, thrown explosives. |
| M10 | Destruction | Blast flood, fragments with cover tests, simple cell collapse and debris, vision and path updates. |
| M11 | Characters and progression | Attributes, derived skills, use-based growth, classes, perks. |
| M12 | Campaign case board | Deviation 1: facts, operations, expiry, pressure, debrief, auto-save. |
| M13 | Squad management | Roster, hiring, inventory grid, shops, loot, between-mission healing. |
| M14 | Power suit | Deviation 5: per-region plates, deterministic deflection, capability degradation, field patching. |
| M15 | Saves and polish | Profiles, slots, quick-save, F9 reports with seeds and action log, four languages, sound toggle. |

Open questions for Robert (not decided here): does M1 need a browser page (moves M2 forward), single versus
several squads in M1, and whether the suit (M14) belongs in the first release.
