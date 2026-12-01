#!/bin/sh
set -eu

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS:$ARCH" in
    Darwin:arm64)
        SEED="bootstrap/stage0-arm64.bits"
        ;;
    Linux:x86_64)
        SEED="bootstrap/stage0-x86_64.bits"
        ;;
    *)
        echo "Unsupported platform: $OS $ARCH" >&2
        exit 1
        ;;
esac

OUT="${1:-auplc-stage0}"
perl -ne 's/#.*//; s/[^01]//g; print pack("B*", $_) if length' "$SEED" > "$OUT"
chmod +x "$OUT"
echo "Decoded $SEED -> $OUT"
