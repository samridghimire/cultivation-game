#!/usr/bin/env bash
# Shared helpers for the tools/*.sh scripts so they run on Linux and on Windows (Git Bash).
# Source it: `source "$ROOT/tools/platform.sh"`.

# True on Windows shells (Git Bash / MSYS2 / Cygwin).
is_windows() {
  case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) return 0 ;; *) return 1 ;; esac
}

# extract_zip <zip> <dest dir>: unzip, else python3, else PowerShell (always there on Windows).
# Windows ships a python3 "app execution alias" that only opens the Store, so python3 is tried
# only when it really runs.
extract_zip() {
  local zip="$1" dest="$2"
  mkdir -p "$dest"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q -o "$zip" -d "$dest"
  elif python3 -c "" >/dev/null 2>&1; then
    python3 -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$zip" "$dest"
  elif command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -Command "Expand-Archive -Force -LiteralPath '$(cygpath -w "$zip")' -DestinationPath '$(cygpath -w "$dest")'"
  else
    echo "Need unzip, python3 or PowerShell to extract $zip" >&2
    return 1
  fi
}

# Godot's data folder (export templates live in <it>/export_templates/<version>.stable).
godot_data_dir() {
  if is_windows; then
    cygpath -u "${APPDATA:?APPDATA is not set}/Godot"
  else
    echo "${XDG_DATA_HOME:-$HOME/.local/share}/godot"
  fi
}
