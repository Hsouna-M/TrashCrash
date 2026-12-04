# Project context

## What it is
- **"Matière en boucle"** (working title). A sustainable-development **serious game** for a CESI school project, built by a small student team that is new to game development.
- **Genre:** match-3 puzzle about recycling.
- **The teaching message:** recycling avoids CO₂; non-recyclable waste pollutes and clutters; repairing afterwards does not remove CO₂ already emitted.
- **Targets:**
  - **Raspberry Pi 4 running RetroPie**, an arcade cabinet played with a gamepad
  - PC (Windows / Linux), keyboard and mouse
- **The subject may still change.** Keep content data-driven.

## Current state (2026-12-03)
| Item | Status |
|---|---|
| Art direction (PDF, French) | Done; the visual source of truth: `docs/Direction artistique – Jeu dev durable.pdf` |
| Specs | `docs/Cahier des charges – POC.md` (functional reqs F01–F34, **original rules**), `docs/Spécifications techniques – POC.md` |
| Godot on the Pi | Validated (`hello-pi/`, results in `docs/Plan – Hello Pi.md`) |
| **Playable POC** | `poc/`: 1 level (Cuisine), title, game and end screens, all animations; 60 FPS on PC, 46–60 FPS on the Pi |
| Launch from the RetroPie "Ports" menu as user `pi` | Installed, **not yet tested** |
| Gamepad on the Pi | Not yet tested |
| Sourced CO₂ and material data | Missing: all values are placeholders |
| Levels 2–5, level select, sound, save | Not started |

## Current rules (they differ from the original spec; user-requested)
- **Grid and spawns:** 6×7 grid. Objects spawn from the top: can, glass bottle, yoghurt pot, cardboard box.
- **Moves:**
  - swap two neighbouring cells; only swaps that make a match are accepted
  - **or slide a piece sideways into an empty cell** (empty cells only exist under residues)
- **Matches:**
  - 3 identical **objects** become 1 material **token**: +30 points
  - 3 identical **tokens**, depending on the material:
    - recyclable: they fly to the factory, +100 points
    - partial: +60 points and some CO₂
    - non-recyclable: a **residue block** appears; 0 points, +2.8 kg of CO₂, and its column is blocked
  - A recyclable match adjacent to a residue **breaks** it: +80 points, but the CO₂ stays.
  - A match consumes **all** its pieces (3, 4 or 5). Matches of 4 score ×2 and matches of 5 or more score ×3: `level.length_bonus` in the JSON, `Board.size_multiplier()`. A long match still makes only one token, residue or CO₂ dose. Chain reactions multiply points as well (×2, ×3…).
- **Refill:** after gravity, new objects fall from the top, **except under a residue**.
- **Win:** reach the score target (**2200**) within the move limit (**25**).
- **Lose:**
  - moves run out first
  - **or CO₂ reaches the red zone (≥ 8 kg)**. This takes priority over winning.
- **No move possible:** the grid reshuffles.
- **Stars:** based on CO₂ (3 stars under 3 kg, 2 under 6 kg).
- **Balance:** a greedy bot (`poc/tests/sim.gd`) wins about 50% of games at 2200 points / 25 moves.
- **All numbers** live in `poc/data/cuisine.json`.

## Open decisions (ask the user / team, do not decide silently)
- Keep the score-and-refill rules, or go back to the original "clear the grid" goal?
- The final score target and move count (after playtests).
- Is losing at 8 kg too harsh?
- Real, sourced values for CO₂ and material stats.
- The final game name.

## Team and environment
- **Team operating systems:** Pop!_OS (Ubuntu), Fedora and Windows. Setup instructions: `docs/04-installation.md`.
- **Git:** branch per task, pull request with review, no direct pushes to `main` (`docs/05-contribuer.md`).
- **The team's Pi:** Raspberry Pi 4, RetroPie on Raspbian 10 Buster **32-bit**. It's reached over Ethernet shared from a dev PC; IP and credentials vary, so ask the user and never store passwords in the repo.
