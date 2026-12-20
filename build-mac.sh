#!/usr/bin/env bash
# Mac/Linux equivalent of Write.bat.
#
# One-time setup on a Mac (Homebrew):
#   brew install rgbds dotnet cmake
#   git clone --recursive https://github.com/Kingcom/armips.git /tmp/armips
#   cmake -S /tmp/armips -B /tmp/armips/build -DCMAKE_BUILD_TYPE=Release
#   cmake --build /tmp/armips/build && cp /tmp/armips/build/armips /usr/local/bin/
# Optional, to also produce a .bps patch: install Flips (Floating IPS) as "flips" on your PATH.
#
# Usage: put "Kaeru no Tame ni Kane wa Naru (Japan).gb" in roms/, then run ./build-mac.sh

set -euo pipefail
cd "$(dirname "$0")"

baseImage="roms/Kaeru no Tame ni Kane wa Naru (Japan).gb"
newImage="roms/Kaeru no Tame ni Kane wa Naru (NEW).gb"
bpsPatch="roms/Kaeru no Tame ni Kane wa Naru (English).bps"

for tool in armips rgbfix dotnet; do
  command -v "$tool" >/dev/null || { echo "Missing '$tool' - see setup notes at the top of this script."; exit 1; }
done
[ -f "$baseImage" ] || { echo "Put your ROM dump at: $baseImage"; exit 1; }

echo "== Copying base ROM"
cp "$baseImage" "$newImage"

echo "== Expanding ROM"
armips asm/expand.asm

echo "== Writing script"
# Spiro targets .NET 5; let it run on whichever newer .NET is installed.
DOTNET_ROLL_FORWARD=Major dotnet tools/spiro/Spiro.dll /ProjectDirectory "$PWD" /Write /Verbose

echo "== Applying ASM patches"
armips asm/main.asm

echo "== Fixing header"
rgbfix -p 62 -v "$newImage"

if command -v flips >/dev/null; then
  echo "== Creating BPS patch"
  flips --create --bps "$baseImage" "$newImage" "$bpsPatch"
fi

echo "Done: $newImage"
