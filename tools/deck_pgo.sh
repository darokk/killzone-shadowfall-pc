#!/usr/bin/env bash
# Profile-guided optimisation of the GPU library from Steam Deck play sessions (Linux, GCC).
#
#   1. Build the instrumented library:   GOW3_PGO=generate GOW3_CPU=deck bash build.sh
#      and package it (packaging/deck/build.sh) or copy out/ to the Deck.
#   2. On the Deck, start the game with the variables `tools/deck_pgo.sh env` prints (the Deck
#      package's kzsf-pgo.sh sets them) and play 10-15 minutes of ordinary, heavy gameplay. The
#      library writes its counters every 30 s (bb:pgo thread) and when the game quits.
#   3. tools/deck_pgo.sh pull deck@<deck address>   copies the counters into pgo/ here.
#   4. GOW3_CPU=deck bash build.sh   builds with them (build.sh uses pgo/ when it holds *.gcda).
#
# GCC writes each counter file under the absolute -fprofile-generate directory of the build
# machine ($PWD/pgo here); GCOV_PREFIX/GCOV_PREFIX_STRIP move them under ~/kzsf-pgo on the Deck.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
pgo_dir=$PWD/pgo
strip=$(awk -F/ '{print NF-1}' <<<"$pgo_dir")
case ${1:-} in
env)
    echo "GCOV_PREFIX=\$HOME/kzsf-pgo GCOV_PREFIX_STRIP=$strip"
    ;;
pull)
    host=${2:?usage: tools/deck_pgo.sh pull deck@<address> [ssh options]}
    shift 2
    mkdir -p "$pgo_dir"
    count=$(ssh "$@" "$host" 'find ~/kzsf-pgo -name "*.gcda" | wc -l')
    [[ $count -gt 0 ]] || { echo "No counters in ~/kzsf-pgo on $host: play with kzsf-pgo.sh first" >&2; exit 1; }
    ssh "$@" "$host" 'cd ~/kzsf-pgo && tar -cf - $(find . -name "*.gcda")' | tar -xf - -C "$pgo_dir"
    echo "Copied $count counter files into $pgo_dir; next: GOW3_CPU=deck bash build.sh"
    ;;
*)
    sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
    ;;
esac
