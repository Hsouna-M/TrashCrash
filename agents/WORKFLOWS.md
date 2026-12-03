# Workflows (for agents)

`godot` = the Godot 4.7.2 binary:
- **Linux:** `~/godot/Godot_v4.7.2-stable_linux.x86_64`, or `godot` if symlinked
- **Windows:** `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`

Check the version with `godot --version`. If Godot is missing, see `docs/04-installation.md` and don't upgrade the project. Run all commands from the repo root.

## Verify loop (do this after every change)
```bash
# 1. Import/parse check: prints script errors, if any
godot --headless --path poc --import
godot --headless --path poc --quit-after 60 2>&1 | grep -E "ERROR|SCRIPT"

# 2. Rules/balance: 120 greedy games, prints win rate, mean CO₂, mean score
godot --headless --path poc -s tests/sim.gd

# 3. Visual check (needs a display): plays itself, saves screenshots, then quits
godot --path poc -- --autoshot /tmp/shots
#    → 1-titre, 2-debut, 3-partie, 4-milieu, 4b-residu (forced preview), 5-fin .png
```
**Always look at the screenshots** after any visual change. A clean parse doesn't mean it looks right.

## Export
```bash
godot --headless --path poc --export-release "Linux arm32 (Pi)"  build/pi/matiere/matiere.arm32
godot --headless --path poc --export-release "Linux x86_64 (PC)" build/pc/matiere.x86_64
```
- This needs the 4.7.2 export templates in `~/.local/share/godot/export_templates/4.7.2.stable/` (Linux).
- The path is relative to `poc/`, so the output lands in `poc/build/`, which git ignores.

## Deploy to the Raspberry Pi
The Pi is reached over Ethernet shared from a dev PC: NetworkManager "shared" mode gives `10.42.0.x`, Windows ICS gives `192.168.137.x`. The user is `pi`. **Ask the user for the IP and password; never write them into the repo.**
```bash
scp poc/build/pi/matiere/matiere.arm32 poc/build/pi/matiere/matiere.pck poc/pi/run.sh pi@<IP>:RetroPie/roms/ports/matiere/
scp "poc/pi/Matiere en boucle.sh" pi@<IP>:RetroPie/roms/ports/
ssh pi@<IP> 'chmod +x ~/RetroPie/roms/ports/matiere/* ~/RetroPie/roms/ports/*.sh'
```
Testing on the Pi over SSH. There's no console session there, so X needs `sudo`:
```bash
# screenshots and FPS log from the Pi
ssh pi@<IP> 'printf "#!/bin/bash\nexec /home/pi/RetroPie/roms/ports/matiere/run.sh -- --autoshot /tmp/pishots\n" > /tmp/auto.sh; chmod +x /tmp/auto.sh; mkdir -p /tmp/pishots; sudo timeout 240 xinit /tmp/auto.sh -- :1 vt8 -nocursor; cat ~/RetroPie/roms/ports/matiere/log.txt'
scp "pi@<IP>:/tmp/pishots/*" ./pishots/
# launch for a human to play on the Pi screen (detached)
ssh pi@<IP> 'sudo bash -c "setsid nohup xinit /home/pi/RetroPie/roms/ports/matiere/run.sh -- :1 vt8 -nocursor >/tmp/matiere-x.log 2>&1 < /dev/null &"'
# stop it
ssh pi@<IP> 'sudo pkill -f matiere.arm32'
```
- The game prints `FPS <n>` every 5 s, plus a first line `MATIERE | arch=… | driver=… | gpu=…`.
- After running as root, run `sudo chown -R pi:pi ~/RetroPie/roms/ports`. Otherwise `log.txt` stays owned by root and the normal launch can't write to it.

## Godot editor
To open the editor: `godot -e --path poc`. Scenes are mostly built in code, so `main.tscn` is a single node.
