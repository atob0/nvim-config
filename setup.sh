#!/usr/bin/env bash
# setup.sh — Tob Nvim installer
set -euo pipefail

# Enforce bash
if [[ -z "${BASH_VERSION:-}" ]]; then
  echo "ERROR: This script requires bash. Run with: bash setup.sh" >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------- Dependency checks ----------
command -v nvim >/dev/null || {
  echo "ERROR: Neovim not installed." >&2
  exit 1
}

command -v git >/dev/null || {
  echo "ERROR: Git not installed." >&2
  exit 1
}

# Portable timeout: use `timeout` if available, otherwise fall back to none
if command -v timeout >/dev/null 2>&1; then
  TIMEOUT_CMD=(timeout 180)
elif command -v gtimeout >/dev/null 2>&1; then
  TIMEOUT_CMD=(gtimeout 180)
else
  TIMEOUT_CMD=()
  echo "WARNING: neither 'timeout' nor 'gtimeout' found; plugin sync has no timeout."
fi

# ---------- Detect Neovim paths ----------
NVIM_CFG="$(nvim --clean --headless \
  '+lua io.write(vim.fn.stdpath("config"))' +qa 2>/dev/null)"
NVIM_DATA="$(nvim --clean --headless \
  '+lua io.write(vim.fn.stdpath("data"))' +qa 2>/dev/null)"

[[ -n "$NVIM_CFG" ]] || {
  echo "ERROR: Cannot detect Neovim config path." >&2
  exit 1
}
[[ -n "$NVIM_DATA" ]] || {
  echo "ERROR: Cannot detect Neovim data path." >&2
  exit 1
}

LAZY="${NVIM_DATA}/lazy/lazy.nvim"

MODE="link"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --link)  MODE="link" ;;
    --copy)  MODE="copy" ;;
    --force) FORCE=1 ;;
    -h|--help)
      echo "Usage: $0 [OPTIONS]"
      echo
      echo "Options:"
      echo "  --link      Symlink the repository to the Neovim config directory (default)"
      echo "  --copy      Copy configuration files"
      echo "  --force     Back up an existing configuration before replacing it"
      echo "  -h, --help  Show this help"
      exit 0
      ;;
    *) echo "Unknown argument: $arg" >&2; exit 1 ;;
  esac
done

echo "==> Tob Nvim installer"
echo "==> Repo:   $REPO_DIR"
echo "==> Target: $NVIM_CFG"
echo "==> Mode:   $MODE"

# Warn if clangd is missing
command -v clangd >/dev/null || \
  echo "WARNING: clangd not found. C/C++ LSP will not work until installed."

# ---------- Rollback machinery ----------
BACKUP_DIR=""
ROLLBACK_ACTIVE=0

rollback() {
  local rc=$?
  if [[ "$ROLLBACK_ACTIVE" == "1" ]]; then
    echo "==> Installation failed (exit $rc). Rolling back..." >&2

    # Remove whatever we installed
    if [[ -e "$NVIM_CFG" || -L "$NVIM_CFG" ]]; then
      rm -rf "$NVIM_CFG" 2>/dev/null || true
    fi

    # Restore backup if we made one
    if [[ -n "$BACKUP_DIR" && -e "$BACKUP_DIR" ]]; then
      echo "==> Restoring backup from: $BACKUP_DIR" >&2
      mv "$BACKUP_DIR" "$NVIM_CFG" 2>/dev/null || {
        echo "ERROR: Could not restore backup. It is preserved at: $BACKUP_DIR" >&2
        exit "$rc"
      }
    fi
  fi
  exit "$rc"
}
trap rollback ERR

# Ensure parent dir exists BEFORE any mv/ln
mkdir -p "$(dirname "$NVIM_CFG")"

# ---------- Backup existing config ----------
if [[ -e "$NVIM_CFG" || -L "$NVIM_CFG" ]]; then
  if [[ "$FORCE" != "1" ]]; then
    echo "ERROR: Config already exists. Use --force." >&2
    exit 1
  fi

  BACKUP_DIR="${NVIM_CFG}.bak.$(date +%Y%m%d-%H%M%S)"
  echo "==> Backup: $BACKUP_DIR"

  if [[ -L "$NVIM_CFG" ]]; then
    # Symlink: preserve the actual contents, not the link target reference.
    # Use rsync if available (handles symlinks/dotfiles correctly),
    # otherwise fall back to cp -a with explicit error checking.
    mkdir -p "$BACKUP_DIR"
    if command -v rsync >/dev/null 2>&1; then
      if ! rsync -a "$NVIM_CFG/" "$BACKUP_DIR/"; then
        echo "ERROR: Failed to back up symlinked config." >&2
        rm -rf "$BACKUP_DIR"
        exit 1
      fi
    else
      if ! cp -a "$NVIM_CFG/." "$BACKUP_DIR/"; then
        echo "ERROR: Failed to back up symlinked config." >&2
        rm -rf "$BACKUP_DIR"
        exit 1
      fi
    fi
    rm "$NVIM_CFG"
  else
    # Regular directory or file: move atomically (no partial backup risk)
    mv "$NVIM_CFG" "$BACKUP_DIR"
  fi
fi

# ---------- Install (link or copy) ----------
ROLLBACK_ACTIVE=1

if [[ "$MODE" == "link" ]]; then
  ln -s "$REPO_DIR" "$NVIM_CFG"
  echo "==> Symlink created."
else
  mkdir -p "$NVIM_CFG"
  # Copy only Neovim config artifacts, excluding repo metadata and install files.
  if command -v rsync >/dev/null 2>&1; then
    rsync -a \
      --exclude '.git/' \
      --exclude 'setup.sh' \
      --exclude 'README.md' \
      --exclude '*.bak.*' \
      "$REPO_DIR/" "$NVIM_CFG/"
  else
    cp -a "$REPO_DIR/." "$NVIM_CFG/"
    rm -rf "$NVIM_CFG/.git" "$NVIM_CFG/setup.sh" "$NVIM_CFG/README.md"
    # Remove any accidental nested backups
    find "$NVIM_CFG" -maxdepth 1 -name '*.bak.*' -exec rm -rf {} + 2>/dev/null || true
  fi
  echo "==> Config copied."
fi

# ---------- Install lazy.nvim ----------
if [[ ! -d "$LAZY" ]]; then
  echo "==> Installing lazy.nvim..."
  mkdir -p "$(dirname "$LAZY")"

  if ! git clone --branch=stable \
       https://github.com/folke/lazy.nvim.git "$LAZY"; then
    echo "ERROR: Failed to clone lazy.nvim." >&2
    exit 1
  fi
else
  echo "==> lazy.nvim already installed."
fi

# Verify lazy.nvim
if [[ ! -f "$LAZY/lua/lazy/init.lua" ]]; then
  echo "ERROR: lazy.nvim installation is incomplete." >&2
  exit 1
fi

# ---------- Verify Neovim is using our config ----------
echo "==> Verifying active config path..."
ACTIVE_CFG="$(nvim --headless \
  '+lua io.write(vim.fn.stdpath("config"))' +qa 2>/dev/null || true)"

RESOLVED_TARGET="$(readlink -f "$NVIM_CFG" 2>/dev/null || echo "$NVIM_CFG")"
RESOLVED_ACTIVE="$(readlink -f "$ACTIVE_CFG" 2>/dev/null || echo "$ACTIVE_CFG")"

if [[ -z "$ACTIVE_CFG" || "$RESOLVED_ACTIVE" != "$RESOLVED_TARGET" ]]; then
  echo "WARNING: Neovim is reporting config path: ${ACTIVE_CFG:-<empty>}" >&2
  echo "         Expected:                        $RESOLVED_TARGET" >&2
  echo "         Skipping headless plugin sync to avoid modifying the wrong config." >&2
else
  # ---------- Sync plugins ----------
  echo "==> Syncing plugins..."
  set +e
  "${TIMEOUT_CMD[@]}" nvim --headless "+Lazy! sync" +qa
  SYNC_RC=$?
  set -e

  if [[ "$SYNC_RC" -eq 0 ]]; then
    echo "==> Plugin sync completed."
  elif [[ "$SYNC_RC" -eq 124 ]]; then
    echo "WARNING: Plugin sync timed out." >&2
    echo "Open nvim and run :Lazy sync manually."
  else
    echo "WARNING: Headless plugin sync failed (exit $SYNC_RC)." >&2
    echo "Open nvim and run :Lazy sync manually."
  fi
fi

# ---------- Check Tob command module ----------
TOB_INIT=""
if [[ -L "$NVIM_CFG" ]]; then
  TOB_INIT="$(readlink "$NVIM_CFG")/init.lua"
else
  TOB_INIT="$NVIM_CFG/init.lua"
fi

if [[ -f "$TOB_INIT" ]] && \
   grep -qE '^[[:space:]]*require[[:space:]]*\([[:space:]]*["'\'']user\.tob["'\'']' "$TOB_INIT"; then
  echo "==> Tob command module found."
else
  echo "WARNING: Tob command is not registered in init.lua."
fi

# ---------- Success: disarm rollback ----------
ROLLBACK_ACTIVE=0

echo
echo "==> Installation completed."
echo "Config: $RESOLVED_TARGET"
if [[ -n "$BACKUP_DIR" && -e "$BACKUP_DIR" ]]; then
  echo "Backup: $BACKUP_DIR"
fi
echo "Start: nvim"
