#!/usr/bin/env bash
# Mac/Linux equivalent of Write.bat.
#
# One-time setup on a Mac (Homebrew):
#   brew install rgbds dotnet cmake
#   The asm needs armips with Game Boy support (the ".gb" directive), which is
#   in Prof9's fork, not Kingcom's upstream armips:
#   git clone --recursive -b gameboy https://github.com/Prof9/armips.git /tmp/armips-gb
#   cmake -S /tmp/armips-gb -B /tmp/armips-gb/build -DCMAKE_BUILD_TYPE=Release
#   cmake --build /tmp/armips-gb/build
#   cp /tmp/armips-gb/build/armips ~/.local/bin/   (any folder on your PATH)
# The .bps patch is made with Flips if "flips" is on your PATH, otherwise with
# tools/bps.py (needs python3, which macOS provides).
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

echo "== Creating BPS patch"
if command -v flips >/dev/null; then
  flips --create --bps "$baseImage" "$newImage" "$bpsPatch"
else
  python3 tools/bps.py create "$baseImage" "$newImage" "$bpsPatch"
fi

echo "Done: $newImage"
