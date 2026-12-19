#!/usr/bin/env bash
# Copies Clave, an unofficial custom frontend for T3 Code, into place.
#
#   bash install.sh              unpack a downloaded archive, or fetch the latest release
#   bash install.sh --theme      also install the Pitch theme with the t3 CLI
#   bash install.sh --uninstall  remove the install folder
#
# Environment:
#   CLAVE_FRONTEND_DIR  install folder, default ~/.local/share/clave-frontend
#   CLAVE_FROM         path to clave-frontend-dist.zip, instead of downloading it
#
# Never needs sudo. Writes only inside CLAVE_FRONTEND_DIR.
set -euo pipefail

REPO=0xVirlx/clave-frontend
DEST=${CLAVE_FRONTEND_DIR:-$HOME/.local/share/clave-frontend}
DEST=${DEST%/}
STATE=$DEST/.clave
MARKER=$STATE/created-by-clave-install
BASE=https://github.com/$REPO

say() { printf 'clave: %s\n' "$*"; }
die() { printf 'clave: %s\n' "$*" >&2; exit 1; }

command -v unzip >/dev/null 2>&1 || die "needs unzip"

check_dest() {
  case $DEST in /?*) ;; *) die "CLAVE_FRONTEND_DIR must be an absolute path" ;; esac
  case $DEST in "$HOME" | / | */.. | */../*) die "refusing to use $DEST" ;; esac
}

owned() { [ -d "$DEST" ] && [ -f "$MARKER" ] && [ ! -L "$DEST" ]; }

uninstall() {
  [ -e "$DEST" ] || { say "nothing installed at $DEST"; return 0; }
  owned || die "$DEST was not created by this installer; leaving it alone. Delete it yourself if it is yours."
  rm -rf -- "$DEST"
  say "removed $DEST"
  say "if T3 Code still points at it, choose View > Restore Bundled Frontend"
}

install_theme() {
  if ! command -v t3 >/dev/null 2>&1; then
    say "no t3 CLI on PATH; import theme.json from Settings > Appearance instead"
    return 0
  fi
  local theme=$STATE/theme.json
  [ -f "$theme" ] || theme=$PWD/theme.json
  [ -f "$theme" ] || die "theme.json not found; run this from the repository or pass it later"
  t3 theme set "$theme" --id pitch
  say "theme pitch published and set"
}

install() {
  local archive=${CLAVE_FROM:-}
  SCRATCH=$(mktemp -d "${TMPDIR:-/tmp}/clave.XXXXXX")
  trap 'rm -rf "${SCRATCH:-}"' EXIT
  local tmp=$SCRATCH

  if [ -n "$archive" ]; then
    [ -f "$archive" ] || die "no such file: $archive"
    say "using $archive"
  else
    command -v curl >/dev/null 2>&1 || die "needs curl to download the release, or set CLAVE_FROM"
    archive=$tmp/clave-frontend-dist.zip
    say "downloading $BASE/releases/latest/download/clave-frontend-dist.zip"
    curl -fsSL --proto '=https' --proto-redir '=https' --max-redirs 3 -o "$archive" \
      "$BASE/releases/latest/download/clave-frontend-dist.zip" || die "download failed"
    if curl -fsSL --proto '=https' --proto-redir '=https' -o "$tmp/SHA256SUMS" \
      "$BASE/releases/latest/download/SHA256SUMS"; then
      local want have
      want=$(awk '/clave-frontend-dist\.zip$/ { print $1 }' "$tmp/SHA256SUMS" | head -n 1)
      if [ -n "$want" ]; then
        if command -v sha256sum >/dev/null 2>&1; then have=$(sha256sum "$archive" | cut -d' ' -f1)
        else have=$(shasum -a 256 "$archive" | cut -d' ' -f1); fi
        [ "$want" = "$have" ] || die "sha256 mismatch: expected $want, got $have. Nothing was installed."
        say "sha256 verified"
      fi
    else
      say "no SHA256SUMS in the release; skipping the check"
    fi
  fi

  if [ -e "$DEST" ] && ! owned; then
    die "$DEST exists and was not created by this installer; move it away or set CLAVE_FRONTEND_DIR"
  fi
  mkdir -p "$STATE"
  [ -f "$MARKER" ] || echo "This folder is managed by the Clave installer. It may be replaced." >"$MARKER"

  unzip -q -o "$archive" -d "$DEST"
  [ -f "$DEST/index.html" ] || die "the archive did not contain index.html; nothing usable was installed"
  say "installed in $DEST"
  if [ -f "$PWD/theme.json" ]; then cp "$PWD/theme.json" "$STATE/theme.json"; fi
  say "in T3 Code: View > Use Custom Frontend... > Browse... > $DEST > Trust and Use"
  if [ "${THEME:-0}" = 1 ]; then install_theme; fi
  return 0
}

check_dest
case ${1:-} in
  "") install ;;
  --theme) THEME=1 install ;;
  --uninstall) uninstall ;;
  -h | --help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//' ;;
  *) die "unknown option $1 (try --help)" ;;
esac
