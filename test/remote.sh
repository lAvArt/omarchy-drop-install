#!/bin/bash
# Run on the Omarchy machine, over SSH or locally: installs the plugin, drops a
# test package, and saves a log and screenshots in ~/drop-install-test.
# The machine must be logged in to its desktop and unlocked.
id=io.github.lavart.drop-install
src=$(dirname "$(dirname "$(readlink -f "$0")")")
out="$HOME/drop-install-test"
mkdir -p "$out"
exec > >(tee "$out/log.txt") 2>&1

# An SSH login has no desktop variables, so borrow them from the running session.
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
set -a
eval "$(systemctl --user show-environment)"
set +a

command -v omarchy >/dev/null || { echo "STOP: Omarchy is not installed here."; exit 1; }
[[ -n ${WAYLAND_DISPLAY:-} ]] || { echo "STOP: no desktop session. Log in on the laptop first."; exit 1; }
omarchy version

step() {
  echo
  echo "== $*"
  "$@"
  echo "-- exit $?"
}

dest="$HOME/.config/omarchy/plugins/$id"
mkdir -p "$dest"
cp -r "$src/." "$dest/"

step omarchy plugin validate "$dest"
step omarchy-shell shell rescanPlugins
step omarchy plugin enable "$id"
step omarchy bar put "$id" --section right
sleep 5
step pgrep -af "drop-install watch"
step pgrep -a inotifywait

step bash "$dest/test/real-test.sh"
sleep 8
step grim "$out/1-installer.png"
step cat "$HOME/.local/state/omarchy-drop-install/seen"

step omarchy-shell shell summon "$id"
sleep 3
step grim "$out/2-panel.png"

echo
echo "== shell messages about the plugin"
{
  journalctl --user -b --no-pager
  find "$XDG_RUNTIME_DIR/quickshell" -name log.log -exec cat {} +
} 2>/dev/null | grep -iE "drop-install|dropinstall" | tail -40
echo
echo "Finished. Results are in $out"
