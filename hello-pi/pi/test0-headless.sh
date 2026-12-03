#!/bin/bash
# Test 0 : sans X ni internet. Vérifie que Godot 4 s'exécute sur ce système.
cd "$(dirname "$(readlink -f "$0")")"
echo "== Système ==" ; uname -m ; ldd --version | head -1
echo "== Godot ==" ; ./hello-pi.arm32 --version
./hello-pi.arm32 --headless --quit 2>&1 | tee test0.log
if [ "${PIPESTATUS[0]}" -eq 0 ]; then echo "TEST 0 : OK"; else echo "TEST 0 : ECHEC (voir test0.log)"; fi
