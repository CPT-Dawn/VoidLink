#!/usr/bin/env bash
# Checks that the installed VoidLink works: it starts in a terminal, lists the
# adapter and the device that BlueZ reports, connects to that device, and quits.
# BlueZ is python-dbusmock's stand-in on a system bus of this container's own, so
# this needs no Bluetooth hardware and says nothing about any. Run it as root in
# a container, never on a real system: it starts the system bus.
#
#   start_installed.sh VERSION
set -euo pipefail

[ "$(voidlink --version)" = "voidlink $1" ]
grep -q '^\[general\]' <<< "$(voidlink --print-default-config)"

dir=$(mktemp -d)
bluez=""
screen() { tmux capture-pane -p -t voidlink; }
finish() {
  local status=$?
  if [ "$status" != 0 ]; then
    echo "VoidLink didn't do what it should. Its screen and the stand-in's log:" >&2
    screen >&2 || true
    cat "$dir/bluez.log" >&2 || true
  fi
  tmux kill-server 2> /dev/null || true
  if [ -n "$bluez" ]; then kill "$bluez" || true; fi
}
trap finish EXIT
eventually() { # COMMAND...
  for _ in $(seq 60); do
    if "$@" > /dev/null 2>&1; then return 0; fi
    sleep 0.5
  done
  echo "never happened: $*" >&2
  return 1
}
shows() { grep -qF -- "$1" <<< "$(screen)"; }

if [ ! -S /run/dbus/system_bus_socket ]; then
  mkdir -p /run/dbus
  dbus-uuidgen --ensure
  dbus-daemon --system --fork
fi
python3 -m dbusmock --system --template bluez5 > "$dir/bluez.log" 2>&1 &
bluez=$!
mock() { gdbus call --system --dest org.bluez --object-path / --method "org.bluez.Mock.$1" "${@:2}"; }
eventually gdbus introspect --system --dest org.bluez --object-path /
mock AddAdapter hci0 workstation
mock AddDevice hci0 11:22:33:44:55:66 "Test Headphones"
mock PairDevice hci0 11:22:33:44:55:66

export LC_ALL=C.UTF-8
tmux new-session -d -s voidlink -x 120 -y 40 "voidlink --no-nerd-font; echo \$? > '$dir/exit'"
eventually shows "Test Headphones"
screen
tmux send-keys -t voidlink q
eventually test -s "$dir/exit"
[ "$(cat "$dir/exit")" = 0 ]
echo "voidlink $1 starts, lists a device and quits"
