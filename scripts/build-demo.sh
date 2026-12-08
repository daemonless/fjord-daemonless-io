#!/bin/sh
set -eu

SITE_DIR="${1:-site}"
FJORD_SRC="${FJORD_SRC:-../fjord}"

if [ ! -d "$FJORD_SRC/ui" ] || [ ! -f "$FJORD_SRC/go.mod" ]; then
    echo "error: FJORD_SRC ($FJORD_SRC) does not look like a daemonless/fjord checkout" >&2
    exit 1
fi

FJORD_ABS="$(cd "$FJORD_SRC" && pwd)"
mkdir -p "$SITE_DIR"
SITE_ABS="$(cd "$SITE_DIR" && pwd)"
DEMO_OUT="$SITE_ABS/demo"

if [ ! -d "$FJORD_ABS/ui/node_modules" ]; then
    npm --prefix "$FJORD_ABS/ui" ci
fi

npm --prefix "$FJORD_ABS/ui" run build:demo

# ui/embed.go embeds ui/dist/* at Go compile time; provide a placeholder when
# running against a fresh checkout that has not run a production UI build.
CLEAN_STUB=0
if [ ! -f "$FJORD_ABS/ui/dist/index.html" ]; then
    mkdir -p "$FJORD_ABS/ui/dist"
    : > "$FJORD_ABS/ui/dist/index.html"
    CLEAN_STUB=1
fi
cleanup() {
    if [ "$CLEAN_STUB" = "1" ]; then
        rm -f "$FJORD_ABS/ui/dist/index.html"
        rmdir "$FJORD_ABS/ui/dist" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

go -C "$FJORD_ABS" test ./cmd/fjordd \
    -run '^TestDemoFixtures$' \
    -count=1 \
    -args -demo-fixtures="$FJORD_ABS/ui/dist-demo/demo-fixtures.json"

rm -rf "$DEMO_OUT"
mkdir -p "$DEMO_OUT"
cp -R "$FJORD_ABS/ui/dist-demo/." "$DEMO_OUT/"

test -f "$DEMO_OUT/index.html"
test -f "$DEMO_OUT/demo-fixtures.json"
echo "Built interactive fjord demo at $DEMO_OUT"
