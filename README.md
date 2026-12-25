# Driftlight

A six-stage underwater puzzle game built with Godot 4.4.1. Line up a shot, collect every pearl and reach the exit before the last boost runs out. Try banking a shot through two pearls to save a boost. Your best remaining boost count is recorded for each dive.

![First Light](preview.png)

## Play

Import project.godot in Godot 4.4.1 and press F5. To build a local ad hoc signed macOS app, follow the export steps below and unzip build/Driftlight.zip.

Drag anywhere in the playfield toward the target. A longer drag increases speed. Release to fire, or right-click to cancel. The dots estimate the trajectory for up to six segments. Mines undo the current shot and consume one boost. Press R to restart, Esc to pause, M to mute and Space to advance or retry. Progress is saved at dive boundaries in user://log.cfg.

## Engineering notes

- scenes/dive.tscn owns the world, HUD and audio. src/dive.gd drives the state machine, constructs static colliders from src/levels.json and handles pickup rollback.
- scenes/sub.tscn contains the CharacterBody2D and its circular hull. The ship reports stops and impacts with signals. Linear deceleration at 120 Hz gives a stopping distance of speed squared divided by twice the deceleration. test_move previews the same hull. Near corners, discrete impacts can diverge from the preview.
- art/sea.gdshader animates light shafts. src/reef.gd draws the reef, fish and drifting particles. Sound effects are generated from short waveforms.
- tests/route.cpp builds a visibility graph over sampled waypoints, inflates obstacles by the hull radius and a margin, then uses breadth-first search between successive targets. It finds feasible direct shots in a fixed pearl order. It cannot prove optimality or rule out bank shots. The runtime uses GDScript. C++ runs offline.

## Verify and export

Use Godot 4.4.1, matching macOS export templates, Python 3 and a C++17 compiler. Run from this folder.

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
clang++ -std=c++17 -O2 tests/route.cpp -o build/route
python3 tests/routes.py > build/routes.txt
godot --headless --script tests/replay.gd
godot --headless --script tests/input.gd --quit-after 500
godot --headless --export-release macOS build/Driftlight.zip
```

The replay calls the game physics step with computed launch velocities. The input smoke test exercises dragging, pausing, pickup, mine rollback, saving, loss and retry. Look for six wins and the PASS line. These checks do not measure human difficulty.

## Credits

Built with [Godot Engine](https://godotengine.org/license/). Space Grotesk and Space Mono are distributed under the SIL Open Font License. See art/LICENSE-grotesk.txt and art/LICENSE-mono.txt.

## Native trajectory preview (macOS)

The preview samples 120 steps per second, including current deflection, portals and approximate circular collisions. Godot owns the actual collisions. Near tangencies or corners the final stop may differ. To use the C++17 GDExtension, install SCons and Xcode command line tools, then run the following before opening the editor. Without the library a portable GDScript implementation runs automatically.

```sh
git clone --depth 1 --branch godot-4.4.1-stable https://github.com/godotengine/godot-cpp.git ../godot-cpp
native/build.sh ../godot-cpp
godot --headless --import
godot --headless --script tests/native.gd
```
