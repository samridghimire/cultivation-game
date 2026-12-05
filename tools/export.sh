#!/usr/bin/env bash
# Exports release builds for Windows and Linux into build/<platform>/.
# Downloads the export templates for the pinned Godot version if missing.
# Runs on Linux and on Windows (Git Bash); both builds come out of either host.
# Not part of tools/test.sh (the templates are large). Usage: tools/export.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=tools/platform.sh
source "$ROOT/tools/platform.sh"
GODOT_VERSION="$(grep -m1 '^GODOT_VERSION=' "$ROOT/tools/godot.sh" | cut -d'"' -f2)"
TEMPLATE_DIR="$(godot_data_dir)/export_templates/${GODOT_VERSION}.stable"

if [[ ! -f "$TEMPLATE_DIR/version.txt" ]]; then
  mkdir -p "$ROOT/.godot-bin" "$TEMPLATE_DIR"
  zip="$ROOT/.godot-bin/templates.tpz"
  echo "Downloading export templates ${GODOT_VERSION}..." >&2
  curl -fsSL -o "$zip" "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
  tmp="$(mktemp -d)"
  # A .tpz is a zip; PowerShell's Expand-Archive only accepts the .zip extension.
  cp "$zip" "$tmp/templates.zip"
  extract_zip "$tmp/templates.zip" "$tmp"
  cp -r "$tmp"/templates/* "$TEMPLATE_DIR"/
  rm -rf "$tmp" "$zip"
fi

mkdir -p "$ROOT/build/windows" "$ROOT/build/linux"
"$ROOT/tools/godot.sh" --headless --path "$ROOT" --import
"$ROOT/tools/godot.sh" --headless --path "$ROOT" --export-release "Windows Desktop" "$ROOT/build/windows/CultivationGame.exe"
"$ROOT/tools/godot.sh" --headless --path "$ROOT" --export-release "Linux" "$ROOT/build/linux/CultivationGame.x86_64"
