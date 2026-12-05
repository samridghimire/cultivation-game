#!/usr/bin/env bash
# Runs the pinned Godot version, downloading it into .godot-bin/ if needed.
# Honors $GODOT if set. Usage: tools/godot.sh [godot args...]
# Works on Linux (cloud agents, Steam Deck) and on Windows under Git Bash (MINGW/MSYS),
# where it uses the official win64 build: the console exe for headless/script runs (so
# output reaches the terminal) and the windowed exe for playing.
set -euo pipefail

GODOT_VERSION="4.7.2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN_DIR="$ROOT/.godot-bin"
# shellcheck source=tools/platform.sh
source "$ROOT/tools/platform.sh"

# A fresh checkout has no class cache, so scripts using class_name fail until an import has run.
ensure_imported() {
  local bin="$1"; shift
  [[ -f "$ROOT/.godot/global_script_class_cache.cfg" ]] && return 0
  local a
  for a in "$@"; do [[ "$a" == "--import" ]] && return 0; done
  echo "Importing project (first run)..." >&2
  "$bin" --headless --path "$ROOT" --import >/dev/null 2>&1 || true
}

if [[ -n "${GODOT:-}" ]]; then
  ensure_imported "$GODOT" "$@"
  exec "$GODOT" "$@"
fi

if is_windows; then
  asset="Godot_v${GODOT_VERSION}-stable_win64.exe"
  BIN="$BIN_DIR/Godot_v${GODOT_VERSION}-stable_win64_console.exe"
  GUI_BIN="$BIN_DIR/Godot_v${GODOT_VERSION}-stable_win64.exe"
else
  asset="Godot_v${GODOT_VERSION}-stable_linux.x86_64"
  BIN="$BIN_DIR/$asset"
  GUI_BIN="$BIN"
fi

if [[ ! -f "$BIN" ]]; then
  mkdir -p "$BIN_DIR"
  url="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/${asset}.zip"
  echo "Downloading Godot ${GODOT_VERSION} (${asset})..." >&2
  curl -fsSL -o "$BIN_DIR/godot.zip" "$url"
  extract_zip "$BIN_DIR/godot.zip" "$BIN_DIR"
  rm "$BIN_DIR/godot.zip"
  chmod +x "$BIN" "$GUI_BIN" 2>/dev/null || true
fi

ensure_imported "$BIN" "$@"

# Windows: the windowed exe for playing (no extra console window), the console exe otherwise.
for a in "$@"; do
  case "$a" in --headless|-s|--script|--import|--export-release|--export-debug|--check-only) exec "$BIN" "$@" ;; esac
done
exec "$GUI_BIN" "$@"
