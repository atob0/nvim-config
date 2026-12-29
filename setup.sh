#!/usr/bin/env bash
# setup.sh — cài config Neovim từ repo này
#
# Dùng:
#   ./setup.sh              # symlink ~/.config/nvim -> repo
#   ./setup.sh --copy       # copy thay vì symlink
#   ./setup.sh --force      # backup config cũ rồi ghi đè
#   ./setup.sh --link --force
#
# Yêu cầu: nvim, git
set -euo pipefail

# ----------------------------- Cấu hình -----------------------------
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_CFG="${HOME}/.config/nvim"
MODE="link"
FORCE=0

# ----------------------------- Parse args -----------------------------
for arg in "$@"; do
  case "$arg" in
    --link)  MODE="link" ;;
    --copy)  MODE="copy" ;;
    --force) FORCE=1 ;;
    -h|--help)
      cat <<EOF
Dùng: $0 [--link|--copy] [--force]

  --link    Symlink ~/.config/nvim -> repo (mặc định)
  --copy    Copy repo vào ~/.config/nvim
  --force   Backup config cũ rồi ghi đè
EOF
      exit 0 ;;
    *) echo "Arg lạ: $arg" >&2; exit 1 ;;
  esac
done

# ----------------------------- Kiểm tra -----------------------------
command -v nvim >/dev/null || { echo "Chưa có nvim. Cài trước." >&2; exit 1; }
command -v git  >/dev/null || { echo "Chưa có git." >&2; exit 1; }

echo "==> Repo: $REPO_DIR"
echo "==> Đích: $NVIM_CFG (mode=$MODE)"

# ----------------------------- Backup config cũ -----------------------------
if [[ -e "$NVIM_CFG" && ! -L "$NVIM_CFG" ]]; then
  if [[ "$FORCE" == "1" ]]; then
    BAK="${NVIM_CFG}.bak.$(date +%s)"
    echo "==> Backup $NVIM_CFG -> $BAK"
    mv "$NVIM_CFG" "$BAK"
  else
    echo "!! $NVIM_CFG đã tồn tại. Dùng --force để backup & ghi đè." >&2
    exit 1
  fi
fi

# Xoá symlink cũ nếu có
[[ -L "$NVIM_CFG" ]] && rm -f "$NVIM_CFG"

# ----------------------------- Link hoặc copy -----------------------------
if [[ "$MODE" == "link" ]]; then
  mkdir -p "$(dirname "$NVIM_CFG")"
  ln -s "$REPO_DIR" "$NVIM_CFG"
  echo "==> Đã symlink: $NVIM_CFG -> $REPO_DIR"
else
  mkdir -p "$NVIM_CFG"
  cp -a "$REPO_DIR/." "$NVIM_CFG/"
  echo "==> Đã copy vào $NVIM_CFG"
fi

# ----------------------------- Cài lazy.nvim nếu chưa có -----------------------------
LAZY="${HOME}/.local/share/nvim/lazy/lazy.nvim"
if [[ ! -d "$LAZY" ]]; then
  echo "==> Cài lazy.nvim"
  git clone --filter=Blob:NONE https://github.com/folke/lazy.nvim.git "$LAZY"
else
  echo "==> lazy.nvim đã có"
fi

# ----------------------------- Sync plugin (headless) -----------------------------
echo "==> Chạy :Lazy! sync (headless)"
nvim --headless "+Lazy! sync" +qa 2>/dev/null || \
  echo "!! Không sync được headless — mở nvim và chạy :Lazy sync thủ công"

# ----------------------------- Kiểm tra deprecated -----------------------------
echo "==> Kiểm tra deprecated"
nvim --headless "+checkhealth vim.deprecated" +qa 2>/dev/null || true

# ----------------------------- Xong -----------------------------
echo
echo "==> Xong."
echo "Mở nvim để dùng:  nvim"
echo "Nếu có lỗi, chạy:  nvim +'checkhealth' +q"
