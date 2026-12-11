#!/usr/bin/env bash
set -euo pipefail

PORTAL_BASE="${AGF_PORTAL_BASE:-https://sunnyxorange.github.io/AIGoodFriend-Releases}"
MANIFEST_URL="${PORTAL_BASE%/}/releases-manifest.json"
INSTALL_DIR="${AGF_INSTALL_DIR:-/Applications}"
APP_NAME="AIGoodFriend.app"
TOKEN="${AGF_TOKEN:-}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --token)
      TOKEN="${2:-}"
      shift 2
      ;;
    --token=*)
      TOKEN="${1#--token=}"
      shift
      ;;
    *)
      shift
      ;;
  esac
done

if [ "$(uname -s)" != "Darwin" ]; then
  echo "Error: install-mac.sh only runs on macOS." >&2
  exit 1
fi

UNAME_ARCH="$(uname -m)"
ARCH="arm64"
if [ "$UNAME_ARCH" = "x86_64" ]; then
  ARCH="x64"
fi

echo "[AIGoodFriend] Fetching latest release manifest for macOS ($ARCH)..."
MANIFEST_FLAT="$(curl -fsSL "$MANIFEST_URL" | tr '\r\n' '  ')"
VERSION="$(printf '%s' "$MANIFEST_FLAT" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
if [ -z "$VERSION" ]; then
  echo "Error: Unable to parse version from $MANIFEST_URL" >&2
  exit 1
fi

ZIP_NAME="AIGoodFriend-macOS-${ARCH}-v${VERSION}.zip"
ENTRY="$(printf '%s' "$MANIFEST_FLAT" | tr '{}' '\n\n' | grep "\"name\"[[:space:]]*:[[:space:]]*\"${ZIP_NAME}\"" | head -n 1 || true)"
if [ -z "$ENTRY" ]; then
  echo "Error: Package $ZIP_NAME not found in manifest." >&2
  exit 1
fi

ZIP_URL="$(printf '%s' "$ENTRY" | sed -n 's/.*"url"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
ZIP_SHA="$(printf '%s' "$ENTRY" | sed -n 's/.*"sha256"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
if [ -z "$ZIP_URL" ] || [ -z "$ZIP_SHA" ]; then
  echo "Error: Incomplete download metadata for $ZIP_NAME." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d /tmp/agf-install.XXXXXX)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

ZIP_FILE="$TMP_DIR/$ZIP_NAME"
EXTRACT_DIR="$TMP_DIR/extract"
mkdir -p "$EXTRACT_DIR"

echo "[AIGoodFriend] Downloading $ZIP_NAME (v$VERSION)..."
curl -fL --progress-bar "$ZIP_URL" -o "$ZIP_FILE"

ACTUAL_SHA="$(shasum -a 256 "$ZIP_FILE" | awk '{print $1}')"
if [ "$ACTUAL_SHA" != "$ZIP_SHA" ]; then
  echo "Error: SHA-256 mismatch!" >&2
  echo "  expected: $ZIP_SHA" >&2
  echo "  actual:   $ACTUAL_SHA" >&2
  exit 1
fi
echo "[AIGoodFriend] SHA-256 verified ($ACTUAL_SHA)"

ditto -x -k "$ZIP_FILE" "$EXTRACT_DIR"
APP_SRC="$EXTRACT_DIR/$APP_NAME"
if [ ! -d "$APP_SRC" ]; then
  echo "Error: Extracted bundle missing $APP_NAME" >&2
  exit 1
fi

xattr -cr "$APP_SRC" || true
codesign --verify --deep --strict "$APP_SRC"

osascript -e 'tell application "AIGoodFriend" to quit' >/dev/null 2>&1 || true
sleep 1

mkdir -p "$INSTALL_DIR"
APP_DST="${INSTALL_DIR%/}/$APP_NAME"
echo "[AIGoodFriend] Installing to $APP_DST..."
if [ -w "$INSTALL_DIR" ]; then
  rm -rf "$APP_DST"
  ditto "$APP_SRC" "$APP_DST"
  xattr -cr "$APP_DST" || true
  touch "$APP_DST" || true
else
  sudo rm -rf "$APP_DST"
  sudo ditto "$APP_SRC" "$APP_DST"
  sudo xattr -cr "$APP_DST" || true
  sudo touch "$APP_DST" || true
fi
codesign --verify --deep --strict "$APP_DST"

if [ -n "$TOKEN" ]; then
  CFG_DIR="$HOME/Library/Application Support/AIGoodFriend"
  mkdir -p "$CFG_DIR"
  printf '%s' "$TOKEN" > "$CFG_DIR/agf-bootstrap-token.txt"
  chmod 600 "$CFG_DIR/agf-bootstrap-token.txt"
  echo "[AIGoodFriend] Pre-bound bootstrap token saved."
fi

echo "[AIGoodFriend] Installed v$VERSION cleanly to $APP_DST."
if [ "${AGF_NO_OPEN:-0}" != "1" ]; then
  open "$APP_DST"
fi
