#!/usr/bin/env bash
# Only for a profiling build (GOW3_PGO=generate, see tools/deck_pgo.sh in the source): starts the
# game like kzsf.sh and keeps the profile counters under ~/kzsf-pgo. Play 10-15 minutes of
# ordinary, heavy gameplay; counters are written every 30 s and when the game quits. Then, on the
# build machine: tools/deck_pgo.sh pull deck@<this Deck's address>
set -euo pipefail
here=$(dirname -- "$(readlink -f -- "$0")")
mkdir -p "$HOME/kzsf-pgo"
# GCC writes each counter under the build machine's absolute pgo/ directory: /root/kzsf/pgo for
# the WSL builds, three leading components to strip. KZSF_PGO_STRIP overrides it.
export GCOV_PREFIX=$HOME/kzsf-pgo GCOV_PREFIX_STRIP=${KZSF_PGO_STRIP:-3}
exec "$here/kzsf.sh" "${@:---play}"
