#!/bin/bash
# Lance Hello Pi (appelé par xinit). Journal dans log.txt.
# Pi 4 / Buster (Mesa 19.3) : l'EGL de Mesa n'a pas EGL_KHR_platform_x11 → opengl3_es échoue.
# Solution validée : OpenGL desktop avec version forcée à 3.3 + écran en 1280x720.
cd "$(dirname "$(readlink -f "$0")")"
export MESA_GL_VERSION_OVERRIDE=3.3 MESA_GLSL_VERSION_OVERRIDE=330
export GODOT_SILENCE_ROOT_WARNING=1
xrandr -s 1280x720 2>/dev/null
./hello-pi.arm32 --rendering-driver opengl3 --fullscreen "$@" 2>&1 | tee log.txt
