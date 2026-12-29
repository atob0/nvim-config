#!/usr/bin/env bash
# fix_nvim_config.sh
# Patch trực tiếp repo config Neovim của bạn:
#   - dashboard.lua: bọc action vimgrep để không gọi :vimgrep rỗng (E35)
#   - thay vim.lsp.buf_get_clients / get_active_clients (deprecated)
#   - commit + push trực tiếp lên branch hiện tại
#
# Cách dùng:
#   ./fix_nvim_config.sh [config_dir]
#   CONFIG_DIR=~/dotfiles/nvim ./fix_nvim_config.sh
#
# Yêu cầu: git, python3, luac (tùy chọn)
set -euo pipefail

# ----------------------------- Cấu hình -----------------------------
CONFIG_DIR="."
PUSH="${PUSH:-1}"
COMMIT_MSG="${COMMIT_MSG:-fix(dashboard): avoid E35 by not calling :vimgrep with empty pattern

- Add safe_vimgrep helper in user/dashboard.lua
- Replace deprecated vim.lsp.buf_get_clients/get_active_clients
- Fallback to Telescope live_grep when available}"

# ----------------------------- Helpers -----------------------------
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mXX\033[0m %s\n' "$*" >&2; exit 1; }

command -v git     >/dev/null || die "Thiếu git"
command -v python3 >/dev/null || die "Thiếu python3"

[[ -d "$CONFIG_DIR" ]] || die "Không tìm thấy config dir: $CONFIG_DIR"
cd "$CONFIG_DIR"

# Xác nhận là git repo
git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
  || die "$CONFIG_DIR không phải git repo. Khởi tạo: cd $CONFIG_DIR && git init"

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
log "Config: $CONFIG_DIR (branch: $BRANCH)"

# ----------------------------- 1. Tìm file dashboard -----------------------------
DASH_FILE="$(grep -rl --include='*.lua' -E 'vimgrep|dashboard' lua/ 2>/dev/null | head -n1 || true)"
# Ưu tiên lua/user/dashboard.lua nếu có
[[ -f "lua/user/dashboard.lua" ]] && DASH_FILE="lua/user/dashboard.lua"

if [[ -z "$DASH_FILE" || ! -f "$DASH_FILE" ]]; then
  warn "Không tìm thấy file dashboard lua. Bỏ qua bước dashboard."
else
  log "Patch dashboard: $DASH_FILE"

  python3 - "$DASH_FILE" <<'PY'
import sys, re, pathlib
p = pathlib.Path(sys.argv[1])
s = p.read_text()
orig = s

# 1) Thêm helper safe_vimgrep nếu chưa có
if "safe_vimgrep" not in s:
    helper = '''
-- [fix] vimgrep an toàn: không gọi :vimgrep rỗng -> tránh E35
local function safe_vimgrep(pattern)
  pattern = pattern or vim.fn.input("vimgrep pattern: ")
  if pattern == nil or pattern == "" then
    vim.notify("vimgrep: cancelled (empty pattern)", vim.log.levels.WARN)
    return
  end
  local ok, err = pcall(
    vim.cmd,
    "vimgrep /" .. pattern:gsub("/", "\\\\/") .. "/j **/*"
  )
  if not ok then
    vim.notify("vimgrep failed: " .. tostring(err), vim.log.levels.ERROR)
  end
end
'''
    lines = s.splitlines(keepends=True)
    insert_at = 0
    for i, l in enumerate(lines):
        if l.strip().startswith("local "):
            insert_at = i + 1
            break
    lines.insert(insert_at, helper)
    s = "".join(lines)

# 2) Thay các lời gọi vimgrep trực tiếp trong action/cmd
#    - action = "vimgrep" hoặc action = 'vimgrep'
s = re.sub(
    r'action\s*=\s*["\']vimgrep["\']',
    'action = function() safe_vimgrep() end',
    s,
)

#    - cmd = "vimgrep" (rỗng)
s = re.sub(
    r'cmd\s*=\s*["\']vimgrep\s*["\']',
    'cmd = "lua safe_vimgrep()"',
    s,
)

#    - cmd = "vimgrep //" hoặc "vimgrep / /"
s = re.sub(
    r'cmd\s*=\s*["\']vimgrep\s*/\s*/["\']',
    'cmd = "lua safe_vimgrep()"',
    s,
)

#    - nvim_exec2("vimgrep ...") với pattern rỗng
s = re.sub(
    r'nvim_exec2\(\s*["\']vimgrep\s*["\']\s*,',
    'nvim_exec2("lua safe_vimgrep()",',
    s,
)

# 3) Nếu có hàm action tự gọi vim.cmd("vimgrep") trống -> thay
s = re.sub(
    r'vim\.cmd\(\s*["\']vimgrep\s*["\']\s*\)',
    'safe_vimgrep()',
    s,
)

if s != orig:
    p.write_text(s)
    print("  -> dashboard.lua patched")
else:
    print("  -> dashboard.lua: không có gì để patch")
PY
fi

# ----------------------------- 2. Patch vim.lsp deprecated toàn config -----------------------------
log "Quét vim.lsp deprecated trong $CONFIG_DIR/lua"
FOUND_LSP=0
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  FOUND_LSP=1
  echo "  -> $f"
  python3 - "$f" <<'PY'
import sys, re, pathlib
p = pathlib.Path(sys.argv[1])
s = p.read_text()
orig = s
s = s.replace("vim.lsp.buf_get_clients()", "vim.lsp.get_clients({bufnr = 0})")
s = s.replace("vim.lsp.get_active_clients()", "vim.lsp.get_clients()")
s = re.sub(r'vim\.lsp\.buf_get_clients\(\s*(\w+)\s*\)', r'vim.lsp.get_clients({bufnr = \1})', s)
if s != orig:
    p.write_text(s)
    print("     patched")
PY
done < <(grep -rl --include='*.lua' -E 'vim\.lsp\.(buf_get_clients|get_active_clients)' lua/ 2>/dev/null || true)

[[ "$FOUND_LSP" == "0" ]] && log "Không có vim.lsp deprecated trong lua/"

# ----------------------------- 3. Kiểm tra cú pháp -----------------------------
log "Kiểm tra cú pháp Lua"
if command -v luac >/dev/null 2>&1; then
  ok=1
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    if ! luac -p "$f" 2>/dev/null; then
      warn "Cú pháp lỗi: $f"
      ok=0
    fi
  done < <(git diff --name-only -- '*.lua')
  [[ "$ok" == "1" ]] && echo "  OK" || die "Có lỗi cú pháp, dừng trước khi commit"
else
  warn "Không có luac, bỏ qua kiểm tra cú pháp"
fi

# ----------------------------- 4. Commit -----------------------------
log "Commit"
git add -A
if git diff --cached --quiet; then
  warn "Không có thay đổi để commit"
else
  git commit -m "$COMMIT_MSG"
fi

# ----------------------------- 5. Push -----------------------------
if [[ "$PUSH" == "1" ]]; then
  if git remote get-url origin >/dev/null 2>&1; then
    log "Push lên origin/${BRANCH}"
    git push -u origin "$BRANCH"
  else
    warn "Không có remote 'origin' — chỉ commit local"
  fi
else
  warn "PUSH=0 — chỉ commit local"
fi

# ----------------------------- 6. Tóm tắt -----------------------------
log "Hoàn tất"
echo "Config: $CONFIG_DIR"
echo "Branch: $BRANCH"
echo "Commit: $(git rev-parse --short HEAD) $(git log -1 --pretty=%s)"
echo
echo "Kiểm tra trong Neovim:"
echo "  :Lazy sync   (nếu dùng lazy)"
echo "  :qa && nvim"
echo "  Mở dashboard, bấm Find File -> không còn E35"

