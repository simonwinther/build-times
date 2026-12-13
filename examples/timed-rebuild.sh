#!/usr/bin/env bash
# Builds a NixOS configuration, then switches to it, appending both durations
# to the times.csv that build-times reads. Arguments go to the build:
#   timed-rebuild.sh --flake .#myhost
set -u

times="${XDG_STATE_HOME:-$HOME/.local/state}/nixos-rebuild/times.csv"
mkdir -p "${times%/*}"

record() { # started operation exit
  printf '%s,%s,%s,%s\n' "$1" "$2" "$SECONDS" "$3" >>"$times"
}

started=$(date -u +%FT%TZ)
SECONDS=0
status=0
nixos-rebuild build "$@" || status=$?
record "$started" build "$status"
((status == 0)) || exit "$status"

started=$(date -u +%FT%TZ)
SECONDS=0
# A prebuilt system needs no re-exec of nixos-rebuild.
nixos-rebuild switch --store-path "$(readlink -f result)" --sudo --no-reexec || status=$?
record "$started" activate "$status"
exit "$status"
