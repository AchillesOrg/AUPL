#!/usr/bin/env sh
set -eu

REPO="AchillesOrg/AUPL"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
MAN_DIR="${MAN_DIR:-$HOME/.local/share/man/man1}"
REPO_URL="https://hub.mandrusia.tech/$REPO.git"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Cloning $REPO..."
git clone --depth 1 "$REPO_URL" "$TMP_DIR/repo" >/dev/null 2>&1

cd "$TMP_DIR/repo"
echo "Bootstrapping AUPL from raw binary notation..."
sh bootstrap/seed.sh auplc-stage0 >/dev/null
./auplc-stage0 compiler/auplc.aupl aupl-bin

mkdir -p "$INSTALL_DIR" "$MAN_DIR"
rm -f "$INSTALL_DIR/aupl" "$INSTALL_DIR/auplc"
cp aupl-bin "$INSTALL_DIR/aupl"
chmod +x "$INSTALL_DIR/aupl"
ln -sf "$INSTALL_DIR/aupl" "$INSTALL_DIR/auplc"
if [ -f man/aupl.1 ]; then
  cp man/aupl.1 "$MAN_DIR/aupl.1"
fi

echo "Installed aupl and auplc to $INSTALL_DIR"
case ":${PATH}:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo ""
    echo "Add $INSTALL_DIR to your PATH:"
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
