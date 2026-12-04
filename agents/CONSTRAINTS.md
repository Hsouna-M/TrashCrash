# Constraints and known pitfalls (for agents)

## Art direction (non-negotiable unless the team decides otherwise)
Source: `docs/Direction artistique – Jeu dev durable.pdf`. In code: `poc/scenes/art.gd`.
- **Shape grammar:**
  - used object = **rounded square** tile
  - material = **round token** with a 2–3 letter code and a recyclability badge
  - residue = **irregular hatched dark block** that spills out of its cell
- **Green, orange and red (`#2E9E5B`, `#F08A24`, `#D93B3B`) mean CO₂ only:** the gauge, the CO₂ row of the material sheet, and the end-screen CO₂ bar. Never use them for anything else.
  - The accent colour is signal yellow `#FFC83D`: cursor, matches, "new", stars, score bar.
  - Objects that are green in real life get recoloured (glass is blue).
- **Recyclability is read from the badge shape, not its colour:**
  - looped arrow = recyclable
  - half-black disc = partial
  - crossed black square = none
- **Fonts:** Fredoka 600 for titles and numbers; Atkinson Hyperlegible 400/700 for everything else. **Minimum text size is 18 px.**
- **No text inside the grid** except token codes. Use a French decimal comma (`3,4 kg`). Always write CO₂ with a subscript 2 (`Art.text()` handles `₂`).
- **Icons:**
  - 64×64 viewBox, content within 52×52, ink outline `#1E2A33` 3 px with round joins, inner strokes 2 px
  - 2–3 flat colours from the palette, no gradients or shadows, one signature detail
  - must still be recognisable as a solid black silhouette
- **Colour-blind safe:** every piece of information has a non-colour cue (shape, code, hatching, height, number).
- **Animations** explain a rule each; one full move stays under about 1 s. The CO₂ cloud flying to the gauge is the key animation: never remove it.

## Raspberry Pi target
- Raspberry Pi 4, RetroPie on **Raspbian 10 Buster 32-bit** (armv7l), glibc 2.28, Mesa 19.3.2, V3D 4.2, `vc4-fkms-v3d`.
- Export **arm32**, not arm64.
- **OpenGL ES fails under X** (`EGL_KHR_platform_x11` missing). Run with `--rendering-driver opengl3` and `MESA_GL_VERSION_OVERRIDE=3.3 MESA_GLSL_VERSION_OVERRIDE=330`. `poc/pi/run.sh` does this.
- Desktop OpenGL is natively 2.1; GLES 3.1 is available but can't be used with X here.
- **RetroPie has no X by default.** The `xserver-xorg` and `xinit` packages were installed on the team Pi.
  - Launch path: EmulationStation "Ports" entry → `Matiere en boucle.sh` → `xinit run.sh`.
  - The Ports system was added by hand to `/etc/emulationstation/es_systems.cfg`.
- **Performance:**
  - measured 35 FPS at 1080p and 44 FPS at 720p for 42 constantly animated sprites
  - the POC runs 60 FPS idle and about 46 FPS in heavy animation, at 720p (`run.sh` sets `xrandr -s 1280x720`)
  - keep idle frames free of redraws; no shaders or heavy particles
- Buster apt repos moved to `legacy.raspbian.org`.
- **Pi networking:**
  - NetworkManager (`nmcli`, version 1.14) manages `wlan0`, and `dhcpcd` keeps `eth0` (`99-keep-eth0.conf`, plus `denyinterfaces wlan0` in `dhcpcd.conf`).
  - Don't hand `eth0` to NetworkManager: SSH runs over that link.
  - The Ethernet link dropped right after this change, and the cause hasn't been found yet. Check `eth0` first if the Pi is unreachable.

## Delivery pipeline (Pi auto-update)
- **`update.sh` must never block or break the game launch.**
  - Every network step needs a timeout: 8 s for the version check (with a 4 s connect timeout), 120 s for the download. On the Pi, the GitHub fetch takes about 3.3 s, because of two TLS handshakes across the redirect, so do not go below about 6 s.
  - Every failure exits 0 and leaves the current `matiere/` folder untouched.
  - Swap whole folders; never overwrite files in place.
- `update.sh` and `install.sh` run on **Buster with bash 5.0 and curl 7.64**, as user `pi`, on a text console before X starts. Use only `curl`, `tar` and coreutils. Write messages in French and keep them short.
- `main` ships to the Pi. Don't merge anything that fails the parse check or the sim.
- The release asset names and the `pi-latest` tag are an interface between the CI and the deployed `update.sh`. Changing them breaks every Pi already installed. Keep them stable, or keep the old names alongside the new ones.

## GDScript pitfalls already hit
- **Don't name a method `_set`, `_get`, `_init` or `_draw`** unless you mean to override the built-in (`_set` clashed in `board.gd`).
- **`:=` can't infer types from untyped Array/Dictionary values.** Write `var x: Vector2 = arr[i] + v`.
- **Inline multi-statement lambdas inside call arguments are fragile.** Use a named method (see `_set_shown_score`).
- **SVGs are read raw** with `FileAccess` + `Image.load_svg_from_buffer`. Their `.import` files must say `importer="keep"`, and the export `include_filter` must keep `*.svg, *.json`. Otherwise the files are missing in the exported `.pck`.
- **JSON numbers parse as floats:** cast with `int()`.
- **The `--autoshot` flow** forces an end screen and a fake residue for screenshots. Its CO₂ numbers aren't meaningful.

## Process
- Don't change the rules without the user's agreement. Several "obvious" rule fixes were tested in simulation first (`tests/sim.gd`). Do the same, and report the numbers.
- Line endings: `.gitattributes` forces LF. Keep it, because Windows CRLF breaks the `.sh` scripts on the Pi.
- The CI (`.github/workflows/pi-build.yml`) pins Godot **4.7.2**. Upgrading Godot means changing it there and in `docs/04-installation.md` together.
