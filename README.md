# MindGrid

**AI-assisted educational 15-puzzle, built in Flutter.**

MindGrid is a modern, polished take on the classic sliding tile puzzle. It is
designed as a research-internship deliverable for *Design and Development of
Innovative Educational and Strategy-Based Mobile Games*, and demonstrates:

- A clean separation between game engine, AI solver, persistence, and UI.
- Two informed-search algorithms (A* and IDA*) backed by an admissible
  Manhattan + linear-conflict heuristic.
- An interactive **Educational Mode** that walks through the algorithms with
  live numbers on a small example board.
- A **Watch AI Solve** visualisation that animates the path the solver
  found, alongside real telemetry — states explored, frontier peak,
  elapsed time, and path cost.
- Adaptive difficulty driven by a running skill index, with stats,
  achievements, and ranks (Bronze → Master).

---

## Screens

| Screen | Purpose |
|---|---|
| Splash | Branded entry animation; routes to onboarding or home. |
| Onboarding | Four-slide intro to MindGrid's core ideas. |
| Home | Skill index, recommended difficulty, quick stats, navigation. |
| Difficulty | Pick difficulty (Easy → Expert) and board size (3×3 / 4×4 / 5×5). |
| Game | Live board with HUD (time, moves, heuristic) and Hint / Watch AI controls. |
| AI Solve | Animated replay of the solver's path with algorithm telemetry. |
| Stats | Lifetime overview, wins-by-difficulty, averages. |
| Educational | Interactive primer on heuristics, A*, IDA*, solvability. |
| Achievements | Badges with progress bars (first win, streaks, speed, etc.). |
| Settings | Theme (light/dark/system), haptics, sound, adaptive toggle, data reset. |

---

## Architecture

The project follows a layered architecture with strict directional
dependencies — UI depends on providers depends on domain depends on data:

```
lib/
├── main.dart                        # bootstraps SharedPreferences + runApp
├── app.dart                         # MultiProvider + MaterialApp + theme wiring
├── core/
│   ├── theme/app_theme.dart         # Material 3 light/dark themes, brand tokens
│   └── utils/format.dart            # duration / number formatters
├── data/
│   ├── models/                      # Difficulty, GameStats, Achievement
│   └── repositories/                # StorageRepository (SharedPreferences)
├── domain/
│   ├── engine/puzzle_state.dart     # Immutable board, shuffle, solvability
│   ├── ai/
│   │   ├── heuristics.dart          # Manhattan + linear conflict
│   │   ├── priority_queue.dart      # Min-heap for A*
│   │   └── solver.dart              # A*, IDA*, bestHintTileIndex()
│   └── scoring/score_calculator.dart
├── providers/                       # ChangeNotifiers (Provider state mgmt)
│   ├── game_provider.dart           # Live board, timer, hints, replay
│   ├── settings_provider.dart       # Theme, haptics, sound, adaptive
│   └── stats_provider.dart          # Persisted stats, skill index, achievements
└── presentation/
    ├── screens/                     # One file per screen
    └── widgets/                     # PuzzleBoard, GlassCard, GradientBackground, …
```

Why this layout:

- **`domain/` has no Flutter imports** beyond a single `material.dart` for
  the `Color` tokens in `Difficulty`. The engine, solver, and scoring are
  trivially unit-testable from Dart only.
- **`providers/`** is the only layer that touches both `domain/` and
  `data/`. Widgets read state through `context.watch`; they never invoke
  the engine directly.
- **`presentation/`** is split into screens (one per route) and reusable
  widgets. The shared widgets (`GlassCard`, `GradientBackground`,
  `PuzzleBoard`) encapsulate the design system so screens stay short.

---

## Algorithms

### State representation

The board is a flat `List<int>` in row-major order, with `0` denoting the
blank. Index `i` maps to row `i ÷ n`, column `i mod n`. This keeps the
state hashable (FNV-1a mix), comparable, and compact — important for the
~10⁵–10⁶ nodes A* expands on hard positions.

### Heuristics

**Manhattan distance.** For each tile, sum `|Δrow| + |Δcol|` against its
goal slot. Admissible (no overestimate) → A* / IDA* return optimal paths.

**Linear conflict.** Two tiles in their goal row/column but inverted force
at least two extra moves. Adding `2` per conflict keeps the heuristic
admissible and cuts node expansions by an order of magnitude on harder
4×4 scrambles. MindGrid uses `Manhattan + Linear Conflict` as the
default.

### A\*

Best-first search keyed by `f(s) = g(s) + h(s)`:

1. Push the start onto a min-heap.
2. Pop the lowest-`f` node. If it is the goal, reconstruct the path via
   parent pointers.
3. Generate neighbours by sliding each tile adjacent to the blank. Skip
   the immediate undo move.
4. For each neighbour, push it if we haven't seen it (or seen it via a
   longer path).

Capped at `200 000` expansions in MindGrid — that is well within phone
RAM and handles all but the worst 4×4 scrambles.

### IDA\*

When A* bails out, MindGrid falls back to **Iterative Deepening A\***:
depth-first search bounded by `f`, with the bound raised to the minimum
`f` that exceeded it last iteration. Memory cost is linear in solution
depth, so the harder a position is, the more IDA\* wins.

### Hints

`bestHintTileIndex` tries a tight-budget A* first (instant on most
positions), falling back to a 1-ply greedy descent of the heuristic if
that bails. Either way the player always gets a tile to slide — the UI
never has to show a blank loading state.

### Solvability

`isSolvable` implements the inversion-count rule:

- Odd N: solvable iff inversions are even.
- Even N: solvable iff (inversions + blank-row-from-bottom) is odd.

This is exposed for completeness, but **shuffles are generated by random
walks from the solved state**, so every position the game produces is
reachable by construction.

### Scoring

```
base        = 1000
timeBonus   = max(0, 600 - seconds)
movePenalty = max(0, moves - 0.85 * shuffleMoves) * 4
hintPenalty = hintsUsed * 75
score       = max(0, base + timeBonus - movePenalty - hintPenalty) * difficulty.multiplier
```

Ranks: Master ≥ 4500, Gold ≥ 3000, Silver ≥ 1500, otherwise Bronze.

### Adaptive difficulty

A running **skill index** (0–100, starts at 30) is nudged after every
finished game. The bump scales with difficulty and is dampened by
hints used. The home screen reads this index and pre-selects a
recommended difficulty:

| Skill | Recommendation |
|---|---|
| 0 – 29 | Easy |
| 30 – 54 | Medium |
| 55 – 74 | Hard |
| 75 – 100 | Expert |

---

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter ≥ 3.0 (the repo was developed against Dart SDK
`^3.9.2`). No native plugins beyond `shared_preferences` and
`google_fonts`, so iOS, Android, web, and desktop targets all build.

### Running the tests

```bash
flutter test
```

The unit suite covers the engine (move correctness, solvability,
shuffle guarantees), the heuristics, and the A* solver / hint
extraction.

### Static analysis

```bash
flutter analyze
```

`analysis_options.yaml` uses the recommended `flutter_lints` rules.

---

## Screenshot mockup ideas

A reviewer flipping through screenshots should see, in order:

1. **Splash** — branded 3×3 grid logo on a soft indigo→cyan gradient.
2. **Onboarding (slide 3)** — the *"Learn the algorithms"* card, hero
   icon and tight typography.
3. **Home** — skill index ring at 62, recommended *Hard*, four explore
   cards (Stats, Achievements, How AI Solves, Difficulty), quick stats
   pill row.
4. **Game in progress** — HUD with `01:42 · 38 moves · h=18`, board
   mid-animation, a hint highlight on the tile next to the blank.
5. **AI Solve** — telemetry card showing `Path 47 · Explored 12,402 ·
   Frontier 3,118 · 482 ms`, replay slider at 2.0×.
6. **Educational** — 3×3 mini board with per-tile `d=` overlays and the
   `Manhattan / Linear conflict / h(s)` equation pills.
7. **Stats** — lifetime grid (Best score / Wins / Win rate / Streak /
   Best time / Fewest moves) plus the wins-by-difficulty bars.
8. **Achievements** — five unlocked, three locked with progress bars.
9. **Settings** — segmented theme picker on Dark, all toggles on.

---

## Roadmap

- Daily challenges (deterministic seed by date).
- Online leaderboards (Firebase optional).
- Custom puzzle input via camera (OCR the goal state).
- Undo / replay system (state is already immutable — easy).
- Walking-distance heuristic (better than linear conflict on 4×4).

---

## License

MIT.
