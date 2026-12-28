#!/usr/bin/env bash
# ============================================================
# install.sh — Install this Neovim config
# ============================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_DIR="$HOME/.config/nvim"
PACK="$HOME/.local/share/nvim/site/pack/plugins/start"

GREEN='\033[0;32m'; BLUE='\033[0;34m'; NC='\033[0m'
log() { echo -e "${BLUE}[*]${NC} $*"; }
ok()  { echo -e "${GREEN}[✓]${NC} $*"; }

log "Installing config from $REPO_DIR -> $NVIM_DIR"

# Backup existing config
if [[ -e "$NVIM_DIR" ]]; then
    b="$NVIM_DIR.bak.$(date +%Y%m%d-%H%M%S)"
    log "Backup -> $b"
    mv "$NVIM_DIR" "$b"
fi

cp -r "$REPO_DIR" "$NVIM_DIR"

# Clone plugins
mkdir -p "$PACK"
clone() {
    local url="$1" name="$2"
    if [[ ! -d "$PACK/$name" ]]; then
        log "Cloning $name"
        git clone --depth=1 "$url" "$PACK/$name"
    else
        ok "$name already exists"
    fi
}

clone https://github.com/windwp/nvim-autopairs.git          nvim-autopairs
clone https://github.com/nvim-treesitter/nvim-treesitter.git nvim-treesitter
clone https://github.com/projekt0n/github-nvim-theme.git    github-nvim-theme
clone https://github.com/nvimdev/dashboard-nvim.git         dashboard-nvim

ok "Done. Run: nvim"
echo "    Then: :TSInstall c cpp"
