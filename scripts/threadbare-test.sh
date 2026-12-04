#!/usr/bin/bash
# Play a Threadbare test scene in a window, with the repository's
# tools/run-tests.py. This only adds what's local to this computer: the
# Flatpak Godot, choosing the test by name or with fzf, and connecting to the
# editor debugger.
#
# Usage: threadbare-test.sh <Threadbare repository> [test] [--record] [Godot arguments]
#        threadbare-test.sh <Threadbare repository> --list
#
# The test is a name, like detect_barrels or detect_barrels_test, of a test
# scene in MANUQ/tests/ or of a test scene in the repository that uses
# tools/scene_test.gd. It can also be a path to a .tscn. Without it, choose one
# with fzf. --list prints the names, for completion.
#
# With --record, the test is recorded to the project's movie file and quits at
# the end, see tools/run-tests.py. The other arguments go to Godot, for example
# --debug-collisions.
#
# If the editor keeps its debug server open (Debug > Keep Debug Server Open),
# the game connects to it, so the output, the errors and the remote scene tree
# show in the editor.
set -euo pipefail

repo=$1
shift
runner="$repo/tools/run-tests.py"
# The editor setting network/debug/remote_port.
debug_port=6007

# The test scenes, as paths relative to the repository.
list_scenes() {
    cd "$repo"
    ls -- MANUQ/tests/*_test.tscn 2>/dev/null || true
    grep -rl --include='*_test.gd' 'extends "res://tools/scene_test.gd"' scenes 2>/dev/null |
        sed 's/\.gd$/.tscn/' || true
}

name_of() {
    local base
    base=$(basename "$1" .tscn)
    echo "${base%_test}"
}

if [[ ${1:-} == --list ]]; then
    list_scenes | while read -r scene; do name_of "$scene"; done
    exit
fi

if [[ ! -x $runner ]]; then
    echo "No $runner in the current branch of the repository." >&2
    exit 1
fi

test=
if [[ $# -gt 0 && $1 != -* ]]; then
    test=$1
    shift
fi

scenes=$(list_scenes)
if [[ -z $test ]]; then
    test=$(while read -r scene; do name_of "$scene"; done <<< "$scenes" | fzf --prompt "test> ")
fi
if [[ $test == *.tscn ]]; then
    scene=$test
else
    name=$(name_of "$test")
    scene=$(grep -E "(^|/)${name}_test\.tscn$" <<< "$scenes" | head -1 || true)
    if [[ -z $scene ]]; then
        echo "No test scene named $name. See: $0 $repo --list" >&2
        exit 1
    fi
    scene="$repo/$scene"
fi

mode=--window
godot_args=()
for arg in "$@"; do
    if [[ $arg == --record ]]; then
        mode=--record
    else
        godot_args+=("$arg")
    fi
done
if ss -ltnH "sport = :$debug_port" | grep -q .; then
    godot_args+=(--remote-debug "tcp://127.0.0.1:$debug_port")
else
    echo "The editor debug server isn't open, so the output stays here."
    echo "To see it in the editor, turn on Debug > Keep Debug Server Open."
fi

export GODOT="flatpak run --command=godot org.godotengine.Godot"
status=0
"$runner" "$mode" "$scene" -- "${godot_args[@]}" || status=$?
if [[ $mode == --record && $status -eq 0 ]]; then
    echo "Encode it with mq threadbare-encode-last-recording"
    echo "or mq threadbare-encode-last-recording-audio."
fi
exit "$status"
