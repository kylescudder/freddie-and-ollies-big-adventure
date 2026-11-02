#!/bin/zsh
set -eu
game_root="$(cd -- "$(dirname -- "$0")" && pwd)"
if command -v godot >/dev/null 2>&1; then
  game_engine="$(command -v godot)"
elif [[ -x /Applications/Godot.app/Contents/MacOS/Godot ]]; then
  game_engine=/Applications/Godot.app/Contents/MacOS/Godot
else
  print -u2 'Godot 4 is required. Install Godot, then open project.godot and press F5.'
  exit 1
fi
if [[ ! -f "$game_root/.godot/global_script_class_cache.cfg" ]]; then
  "$game_engine" --headless --path "$game_root" --editor --import
fi
exec "$game_engine" --path "$game_root" "$@"
