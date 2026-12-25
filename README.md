<div align="center">

# Driftlight · Into the Abyss

**55 dives across five regions. One small submarine. Make every boost count.**

[**Download for macOS**](https://github.com/JasonElke/Driftlight/releases/latest) &nbsp; / &nbsp; [All releases](https://github.com/JasonElke/Driftlight/releases) &nbsp; / &nbsp; [Controls](#controls) &nbsp; / &nbsp; [Build from source](#build-from-source)

[![Driftlight title screen with a yellow submarine and the dive controls](preview.png)](https://github.com/JasonElke/Driftlight/releases/latest)

</div>

Drag toward a pearl, watch the dotted line bend around the reef, then release. The submarine slides until it runs out of momentum. A good bank shot can collect two pearls and leave you lined up for the exit. A mine sends you back to the start of the shot and costs a boost.

## From the shallows to the abyss

<table>
<tr>
<td width="50%"><img src="docs/screenshots/first-light.png" alt="A dotted trajectory rebounds off a rock in First Light"></td>
<td width="50%"><img src="docs/screenshots/low-pressure.png" alt="A jellyfish guards two violet portals in Low Pressure"></td>
</tr>
<tr>
<td><b>01 &nbsp; Coral Gardens</b><br>Read the bounce. The gold circle marks your predicted stop.</td>
<td><b>19 &nbsp; The Current</b><br>Use the violet gates to cross the reef. Watch the jellyfish on the way in.</td>
</tr>
<tr>
<td><img src="docs/screenshots/cinder-king.png" alt="The Cinder King guards four pearls in the red volcanic rift"></td>
<td><img src="docs/screenshots/frost-king.png" alt="The Frost King patrols the ice-blue fourth region"></td>
</tr>
<tr>
<td><b>33 &nbsp; Volcanic Rift</b><br>Slip past the Cinder King between pulses. Every pearl takes one heart.</td>
<td><b>44 &nbsp; Frozen Abyss</b><br>Time your approach as the Frost King circles its nest.</td>
</tr>
</table>

### 55 &nbsp; The Deep Unknown

The Leviathan moves toward your submarine. Press **S** to light up the field for two seconds. Collect five pearls to break its defenses and open the final gate.

![Sonar sweeps across the Leviathan and a field of mines, currents and portals](docs/screenshots/leviathan.png)

## Pick a dive

| Mode | Objective |
| --- | --- |
| **Campaign** | Clear 11 dives in each region. Each first clear earns two credits for the hangar. |
| **Endless** | Choose a perk after each room. A failed dive or restart resets the run. |
| **Daily** | Try the same UTC-seeded layout as other players with the standard hull. Best scores stay on your device. |
| **Time trial** | Race any campaign dive with the Scout. Beat your local best time. |
| **Workshop** | Design a map, test it and share a code through the clipboard. |

The **Hangar** offers five hulls. Scout has the standard controls. Magnet widens pickup range, Guardian refunds one impact, Reserve adds one boost and Chronos can undo a shot. Campaign and Endless use your equipped hull.

## Build your own puzzle

Place a start, exit, up to five pearls, reefs and mines. Adjust the boost budget with **−** and **+**. Choose **Solve** for a suggested route, then **Play** to test it. **Save** keeps one local layout. **Copy** and **Paste** exchange JSON map codes.

![Workshop with three pearls, two mines, a reef and a four-boost route](docs/screenshots/workshop.png)

## Controls

| Input | Action |
| --- | --- |
| Drag and release | Aim anywhere in the field. Drag farther for more power. |
| Right-click | Cancel aim or erase a Workshop object. |
| Esc / H | Pause or resume / return home. |
| R / Space | Restart / confirm the result. |
| M / S | Toggle sound / send a sonar pulse. |
| Z / E | Undo once with Chronos / return to the Workshop during a test. |

## Build from source

Download the [latest release](https://github.com/JasonElke/Driftlight/releases/latest) and extract the macOS ZIP, or import **project.godot** in Godot 4.4.1 and press F5. The universal app is ad hoc signed and has not been notarized by Apple. Gatekeeper may block downloaded builds. Source builds use GDScript out of the box.

<details>
<summary><strong>Optional native trajectory predictor on macOS</strong></summary>

Install Xcode command line tools, Python 3 and SCons. Run these commands from the repository root before launching Godot.

```sh
git clone --depth 1 --branch godot-4.4.1-stable https://github.com/godotengine/godot-cpp.git ../godot-cpp
native/build.sh ../godot-cpp
godot --headless --import
godot --headless --script tests/native.gd
```

The C++17 GDExtension and portable preview simulate 120 steps per second. Both account for currents, whirlpools, portals and ricochets. Godot handles the actual hull collisions. The prediction can drift near tangencies and corners, and it does not simulate enemy hits.

</details>

<details>
<summary><strong>Run the test suite and export the Mac build</strong></summary>

Use Godot 4.4.1, Python 3 and a C++17 compiler. Install matching macOS export templates for the final command.

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
clang++ -std=c++17 -O2 tests/route.cpp -o build/route
python3 tests/routes.py > build/routes.txt
for test in input replay menu ocean enemy locker expedition workshop final; do
  godot --headless --script "tests/$test.gd" --quit-after 700
done
godot --headless --export-release macOS build/Driftlight.zip
```

Check the console for assertion errors, PASS lines and all 55 wins. To capture the gallery, run `godot --script tests/photo.gd` with a display available.

</details>

## How the routes are tested

- The [offline C++ planner](tests/route.cpp) searches a visibility graph for a clear path through the pearls in file order. [Godot replay](tests/replay.gd) turns each segment into a launch and checks that the submarine reaches the exit within budget.
- The [Workshop solver](src/planner.gd) compares different pearl orders using a subset search. It considers straight segments on a sampled graph. A player may find a shorter bank shot.
- The [expedition generator](src/expedition.gd) keeps a chain of clear segments through each randomly placed set of obstacles. The tests replay 36 consecutive rooms in one run.

These checks establish playable routes under scripted conditions. They do not measure human difficulty.

## Credits

Built with [Godot Engine](https://godotengine.org/license/) and [godot-cpp](native/GODOT_CPP_LICENSE.md). [Space Grotesk](art/LICENSE-grotesk.txt) and [Space Mono](art/LICENSE-mono.txt) are distributed under the SIL Open Font License. Screenshots show the game running in Godot.
