#!/bin/bash
# Run from project root with a godot-cpp godot-4.4.1-stable checkout.
set -eu
cpp=$(cd "${1:?path to godot-cpp}" && pwd)
profile="$PWD/native/profile.json"
(cd "$cpp" && "${PYTHON:-python3}" -m SCons -j4 platform=macos macos_deployment_target=11.0 arch=universal target=template_release build_profile="$profile")
clang++ -dynamiclib -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -std=c++17 -O2 \
  -I"$cpp/include" -I"$cpp/gen/include" -I"$cpp/gdextension" native/predictor.cpp \
  "$cpp/bin/libgodot-cpp.macos.template_release.universal.a" -o native/drift.dylib
codesign -s - -f native/drift.dylib
cat > native/drift.gdextension <<'END'
[configuration]
entry_symbol = "drift_init"
compatibility_minimum = "4.4"
[libraries]
macos = "res://native/drift.dylib"
END
