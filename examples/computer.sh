#!/usr/bin/env bash
#
# Computer use: create a sandbox with a desktop, check it is up, take a screenshot,
# click, type and press a key, and save the screen after the last action.
#
# Prerequisite: ./examples/quickstart.sh <org> <project>

set -euo pipefail

NAME="example-desktop-$RANDOM"
OUT=$(mktemp -d)

echo "Creating ${NAME} with a desktop…"
neev-cli sandbox create --name "$NAME" --template-id sb-ubuntu-26-04-playwright \
  --desktop --memory-gb 2 --wait
trap 'neev-cli sandbox delete "$NAME" --yes >/dev/null 2>&1 || true' EXIT

# The desktop can come up a moment after the sandbox; give it two minutes.
for _ in $(seq 60); do
  neev-cli sandbox computer status "$NAME" -o json 2>/dev/null | grep -q '"ready": *true' && break
  sleep 2
done
neev-cli sandbox computer status "$NAME"

echo "Taking a screenshot…"
neev-cli sandbox computer screenshot "$NAME" --out "$OUT/before.png"

echo "Clicking, typing and pressing enter…"
neev-cli sandbox computer click "$NAME" --x 640 --y 360
neev-cli sandbox computer type "$NAME" "hello from NeevCloud"
neev-cli sandbox computer key "$NAME" enter --screenshot-out "$OUT/after.png"

echo "Done. Screenshots are in $OUT."
