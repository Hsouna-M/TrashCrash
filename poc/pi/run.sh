#!/bin/bash
# Lance Matière en boucle (appelé par xinit). Journal dans log.txt.
# Pi 4 / Buster (Mesa 19.3) : OpenGL desktop forcé en 3.3, écran passé en 1280x720.
cd "$(dirname "$(readlink -f "$0")")"
export MESA_GL_VERSION_OVERRIDE=3.3 MESA_GLSL_VERSION_OVERRIDE=330
export GODOT_SILENCE_ROOT_WARNING=1
xrandr -s 1280x720 2>/dev/null
./matiere.arm32 --rendering-driver opengl3 --fullscreen "$@" 2>&1 | tee log.txt
