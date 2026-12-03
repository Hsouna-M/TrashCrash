# AGENTS.md

This repository is a Godot 4.7.2 game (French-language school project) targeting PC and a Raspberry Pi 4 running RetroPie.

**Before doing anything, read the context pack in [`agents/`](agents/README.md)**, in this order:
1. `agents/PROJECT.md` — what the game is, current state, current rules, open decisions
2. `agents/ARCHITECTURE.md` — file map, event model, how to add content
3. `agents/WORKFLOWS.md` — how to run, verify, export and deploy
4. `agents/CONSTRAINTS.md` — art-direction rules, Pi constraints, known pitfalls

Key rules: Godot 4.7.2 only; logic in `poc/core/`, display in `poc/scenes/`, content in `poc/data/cuisine.json`; verify with the headless checks, `tests/sim.gd` and `--autoshot` screenshots before claiming success; keep docs and comments in French; never commit credentials.
