#!/usr/bin/env bash
# One-command installer for Omarchy Super.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/drumpat01/omarchy-super/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/drumpat01/omarchy-super/main/install.sh | bash -s -- --all
#
# Options:
#   --all            Also apply Hyprland Lua overrides (desktop layout & bindings)
#   --plymouth       Also install the Omarchy Super Plymouth boot logo (prompts for sudo)
#   --dir <path>     Clone location (default: $HOME/Projects/omarchy-super)
#   --force          Skip Omarchy OS check

set -euo pipefail

REPO_URL="${OMARCHY_SUPER_REPO:-https://github.com/drumpat01/omarchy-super.git}"
INSTALL_DIR="${OMARCHY_SUPER_DIR:-$HOME/Projects/omarchy-super}"
APPLY_ARGS=()
DO_PLYMOUTH=0
FORCE=0

while (( $# > 0 )); do
  case "$1" in
    --all)      APPLY_ARGS+=(--all) ;;
    --plymouth) DO_PLYMOUTH=1 ;;
    --force)    FORCE=1 ;;
    --dir)
      shift
      [[ $# -gt 0 ]] || { echo "Missing value for --dir" >&2; exit 1; }
      INSTALL_DIR="$1"
      ;;
    -h|--help)
      sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      APPLY_ARGS+=("$1")
      ;;
  esac
  shift
done

if (( ! FORCE )); then
  if [[ ! -f /etc/os-release ]] || ! grep -q '^ID=omarchy' /etc/os-release; then
    echo "Omarchy Super requires Omarchy Linux (pass --force to override)." >&2
    exit 1
  fi
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is required to install Omarchy Super." >&2
  exit 1
fi

echo "==> Installing Omarchy Super into $INSTALL_DIR"
mkdir -p "$(dirname "$INSTALL_DIR")"

if [[ -d "$INSTALL_DIR/.git" ]]; then
  echo "==> Existing repo found — updating..."
  git -C "$INSTALL_DIR" pull --ff-only || echo "Warning: could not fast-forward $INSTALL_DIR; using local checkout."
elif [[ -e "$INSTALL_DIR" ]]; then
  echo "Error: $INSTALL_DIR exists and is not a git repository. Use --dir <path>." >&2
  exit 1
else
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

echo "==> Applying Omarchy Super overlay..."
"$INSTALL_DIR/bin/omarchy-super" apply "${APPLY_ARGS[@]}"

if [[ ! -f "$HOME/.config/omarchy-super/machine.conf" ]]; then
  "$HOME/.local/bin/omarchy-super" role client >/dev/null
fi

if (( DO_PLYMOUTH )); then
  echo "==> Installing Omarchy Super Plymouth boot logo..."
  "$HOME/.local/bin/omarchy-super-install-plymouth"
fi

echo ""
echo "==> Done!"
"$HOME/.local/bin/omarchy-super" status || true
echo ""
echo "Next steps:"
echo "  omarchy-super doctor            # Full health check"
if (( ! DO_PLYMOUTH )); then
  echo "  omarchy-super-install-plymouth  # Optional: install boot splash logo (requires sudo)"
fi
