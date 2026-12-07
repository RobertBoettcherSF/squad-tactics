# Squad Tactics

An original turn-based squad tactics game in plain Ada (browser via wasm and native build; both must produce the same state hash). Status: bootstrap, no game features yet. Roadmap: `docs/MILESTONES.md` (DRAFT awaiting Robert's go).

## Commands
- `./run-tests.sh` builds with `-gnat2022 -gnata -gnatwa -gnatwe` and runs all suites; the last line is `smoke ok`. Pick a compiler with `GNATMAKE=/path/to/gnatmake ./run-tests.sh`.
- `sh tools/gates.sh` runs the resumable gates in `tools/gates.list` (GNAT 14, GNAT 12.3, hygiene check).

## Layout
- `src/` Ada sources (every file carries a version header), `tests/` smoke, `data/` text content, `docs/` design and plans, `tools/` gates.
- `docs/DESIGN.md` is the only design source; `docs/DEVIATIONS.md` lists where we deliberately differ.
- Everything in this repo is authored fresh: own names, text, numbers and art.

Licence: MIT.
