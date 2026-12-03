# Agent context pack

This folder is written **for AI coding assistants** (Claude Code, Copilot, Cursor, ChatGPT…). Humans should read `docs/` instead.

## How a teammate uses it
- **Claude Code / Codex / Cursor**: nothing to do — `AGENTS.md` and `CLAUDE.md` at the repo root point here and are loaded automatically.
- **Chat assistants**: attach or paste these files at the start of the conversation, in this order.

| File | Read when |
|---|---|
| [PROJECT.md](PROJECT.md) | Always first: what the game is, current state, rules, open decisions |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Before touching code: file map, event model, how to add content |
| [WORKFLOWS.md](WORKFLOWS.md) | Before running, testing, exporting or deploying to the Raspberry Pi |
| [CONSTRAINTS.md](CONSTRAINTS.md) | Before any visual change or engine/platform decision; known pitfalls |

## Ground rules for agents
1. **Docs are in French, code comments are in French.** Keep that. Talk to the user in the language they use.
2. **Godot 4.7.2 only.** Never upgrade the project or change `config/features`.
3. **Content belongs in `poc/data/cuisine.json`**, not hard-coded.
4. **Logic stays in `poc/core/`** (no nodes, no drawing). Display stays in `poc/scenes/`.
5. **Verify before claiming success**: run the game headless, run `tests/sim.gd`, and use `--autoshot` screenshots for visual changes (see WORKFLOWS.md).
6. **The Raspberry Pi 4 (32-bit Buster) is the real target.** Anything heavy (shaders, many particles, big textures) must be justified.
7. When the rules or the state of the project change, **update `docs/01-etat-du-projet.md` and `agents/PROJECT.md`** in the same pull request.
