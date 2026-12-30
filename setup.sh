
#!/usr/bin/env bash
# setup.sh — Tob Nvim installer
set -Eeuo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_CFG="$(nvim --clean --headless \
  '+lua io.write(vim.fn.stdpath("config"))' +qa)"
NVIM_DATA="$(nvim --clean --headless \
  '+lua io.write(vim.fn.stdpath("data"))' +qa)"
LAZY="${NVIM_DATA}/lazy/lazy.nvim"

MODE="link"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --link) MODE="link" ;;
    --copy) MODE="copy" ;;
    --force) FORCE=1 ;;
    -h|--help)
      echo "Usage: $0 [--link|--copy] [--force]"
      exit 0
      ;;
    *) echo "Unknown argument: $arg" >&2; exit 1 ;;
  esac
done

echo "==> Tob Nvim installer"
echo "==> Repo: $REPO_DIR"
echo "==> Target: $NVIM_CFG"
echo "==> Mode: $MODE"

command -v nvim >/dev/null || {
  echo "ERROR: Neovim not installed." >&2
  exit 1
}

command -v git >/dev/null || {
  echo "ERROR: Git not installed." >&2
  exit 1
}

# Backup existing config
if [[ -e "$NVIM_CFG" || -L "$NVIM_CFG" ]]; then
  if [[ "$FORCE" != "1" ]]; then
    echo "ERROR: Config already exists. Use --force." >&2
    exit 1
  fi

  BAK="${NVIM_CFG}.bak.$(date +%Y%m%d-%H%M%S)"
  echo "==> Backup: $BAK"
  mv "$NVIM_CFG" "$BAK"
fi

mkdir -p "$(dirname "$NVIM_CFG")"

# Link or copy
if [[ "$MODE" == "link" ]]; then
  ln -s "$REPO_DIR" "$NVIM_CFG"
  echo "==> Symlink created."
else
  mkdir -p "$NVIM_CFG"
  cp -a "$REPO_DIR/." "$NVIM_CFG/"
  echo "==> Config copied."
fi

# Install lazy.nvim
if [[ ! -d "$LAZY" ]]; then
  echo "==> Installing lazy.nvim..."
  mkdir -p "$(dirname "$LAZY")"

  git clone --branch=stable \
    https://github.com/folke/lazy.nvim.git "$LAZY"
else
  echo "==> lazy.nvim already installed."
fi

# Verify lazy.nvim
if [[ ! -f "$LAZY/lua/lazy/init.lua" ]]; then
  echo "ERROR: lazy.nvim installation is incomplete." >&2
  exit 1
fi

# Sync plugins
echo "==> Syncing plugins..."
if nvim --headless "+Lazy! sync" +qa; then
  echo "==> Plugin sync completed."
else
  echo "WARNING: Headless plugin sync failed."
  echo "Open nvim and run :Lazy sync manually."
fi

# Check Tob command module
if [[ -f "$NVIM_CFG/lua/user/tob.lua" ]] &&
   grep -q 'require("user.tob")' "$NVIM_CFG/init.lua"; then
  echo "==> Tob command module found."
else
  echo "WARNING: Tob command is not registered."
fi

echo
echo "==> Installation completed."
echo "Config: $(readlink -f "$NVIM_CFG" 2>/dev/null || echo "$NVIM_CFG")"
echo "Start: nvim"

