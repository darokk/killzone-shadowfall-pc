#!/usr/bin/env bash
# Killzone Shadow Fall, native Linux / Steam Deck build.
#   ./kzsf.sh          the launcher (Desktop Mode): choose your dump's folder once, change settings.
#   ./kzsf.sh --play   the game with the saved settings and no launcher window: the command to
#                      add to Steam for Game Mode.
# Settings, saves and logs live in user/ next to this script (KZSF_USER_DIR moves them).
set -euo pipefail
here=$(dirname -- "$(readlink -f -- "$0")")
cd -- "$here"
command -v python3 >/dev/null || { echo 'python3 is needed (SteamOS includes it).' >&2; exit 1; }
exec python3 launcher/kzsf_launcher.py "$@"
