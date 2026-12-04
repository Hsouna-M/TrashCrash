# Architecture (for agents)

## Repository map
```
docs/                 human docs (French) + art direction PDF + specs
agents/               this context pack
hello-pi/             minimal Godot scene used to validate the Pi (keep, not the game)
poc/                  THE GAME (Godot 4.7.2 project)
  project.godot       1280×720, stretch canvas_items/keep, renderer gl_compatibility
  export_presets.cfg  "Linux arm32 (Pi)" and "Linux x86_64 (PC)"; include_filter "*.json, *.svg"
  core/board.gd       class_name Board — pure rules, RefCounted, no nodes
  scenes/main.tscn    single scene; root Node2D with main.gd
  scenes/main.gd      input → Board → animations; HUD, grid background, cursor, FX; --autoshot dev mode
  scenes/art.gd       class_name Art — palette constants, fonts, SVG loading, draw_token/badge/residue/star, text() with CO₂ subscript
  scenes/tile.gd      class_name Tile — one cell (OBJ square / TOK round / RES block)
  scenes/gauge.gd     class_name Gauge — vertical CO₂ gauge
  scenes/card.gd      class_name Card — material sheet or "how to play"
  scenes/screens.gd   class_name Screens — title and end overlays
  scenes/painter.gd   class_name Painter — Node2D that calls a Callable in _draw()
  data/cuisine.json   level, points, objects, materials
  assets/icons/*.svg  64×64 icons + *.svg.import with importer="keep" (raw SVG shipped, rasterised at runtime)
  assets/fonts/       Fredoka (variable, weight 600 via FontVariation), Atkinson Hyperlegible (OFL)
  tests/sim.gd        headless balance simulation (extends SceneTree)
  pi/                 run.sh (GL override + xrandr), "Matiere en boucle.sh" (RetroPie Ports entry)
```

## Core pattern: actions return events
`Board.swap(a: Vector2i, b: Vector2i) -> Array[Dictionary]`. Each dictionary has `"type"` plus data. `main.gd` plays them **sequentially with `await`**, and input is locked meanwhile (`busy`).

| type | data |
|---|---|
| `rejected` | `a, b` |
| `swapped` | `a, b, moves` |
| `slid` | `from, to, moves` |
| `token_created` | `cells, center, material, object` |
| `recycled` | `cells, material` |
| `partially_recycled` | `cells, material, kg, co2` |
| `residue_created` | `cells, center, material, kg, co2` |
| `residue_broken` | `pos` |
| `scored` | `points, score, at, chain, size, mult` (`size` = match length; `mult` = length bonus) |
| `fell` | `moves: [{from, to}]` |
| `refilled` | `cells: [{pos, object, drop}]` |
| `shuffled` | — |
| `game_over` | `state` ∈ `won`, `lost_co2`, `lost_moves` |

Board state:
- `kind[]` holds `EMPTY / OBJ / TOK / RES`; `id[]` holds the object or material key; both are indexed `y * w + x`
- also `moves`, `score`, `target`, `co2`, `co2_log`, `state`

The view keeps `tiles: Dictionary[Vector2i → Tile]` in sync **by replaying events**. It never reads the board mid-animation, except `_anim_shuffled`, which rebuilds the tiles from the board.

## Adding things
- **New object:**
  1. Add an SVG to `assets/icons/<id>.svg` (follow the DA rules in CONSTRAINTS.md).
  2. Create `assets/icons/<id>.svg.import` containing `[remap]\n\nimporter="keep"\n`.
  3. Add `<id>` to `Art.ICONS`.
  4. Add an entry in `objects` in the JSON (`name`, `plural`, `material`).
  5. Add it to `level.objects` if it should spawn.
- **New material:** add an entry in `materials`:
  - `name`, `color`
  - `texture`: `"" | reflet | ondulation | granules | confettis`
  - `recyclability`: `recyclable | partial | none`
  - `co2_kg`
  - `stats {resistance 0-10, weight 1-5, price 1-5, co2 1-5}`
- **New event:** emit it in `board.gd`, add a `match` branch in `main._play()`, and add an `_anim_*` coroutine.
- **New level:** today a single JSON is loaded in `main._ready()` (`res://data/cuisine.json`). Multi-level support means loading `data/levels/*.json` and adding a level-select screen. Not built yet.

## Drawing approach
There are no Control nodes or themes. Everything is drawn in `_draw()` with `draw_*` calls and cached `StyleBoxFlat`s (`Art.box()`). Call `queue_redraw()` only on change: idle frames must stay cheap for the Pi. Animations use `Tween` (position, scale, `modulate:a`, `tween_method` for Bézier arcs).
