# Tob Nvim

A lightweight Neovim config for C/C++ — zero heavy plugins, Termux-friendly.

## Features

- **Tab = 4 spaces**, auto indent (C/C++ style)
- **Intellisense** via `clangd` (built-in LSP) with auto-completion,
  snippet support, signature help
- **Auto-pairs** with `nvim-autopairs` (smart skip-over, backspace pair delete)
- **Treesitter highlight** for C/C++: strings, char literals, raw strings,
  keywords, function names, numbers, floats, macros, namespaces, types, ...
- **GitHub Dark** colorscheme (`github-nvim-theme`)
- **Dashboard** (start menu) — "Tob Nvim", GitHub Dark palette
- **GDB** quick launch via `<leader>d`
- **No plugin manager** — plugins cloned into `pack/start`

## Requirements

- Neovim >= 0.9
- `clangd` in `$PATH` (`clangd --version`)
- `git`, `curl`

### Install clangd

```bash
# Termux
pkg install clang

# Ubuntu / Debian
sudo apt install clangd

# Fedora
sudo dnf install clang-tools-extra

# Arch
sudo pacman -S clang

# macOS
brew install llvm
```

## Installation

```bash
git clone https://github.com/<your-username>/nvim-config.git
cd nvim-config
bash install.sh
```

Then open Neovim and install Treesitter parsers:

```vim
:TSInstall c cpp
```

## Keymaps

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gi` | Go to implementation |
| `gr` | References |
| `K` | Hover docs |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action |
| `<leader>f` | Format |
| `[d` / `]d` | Prev / next diagnostic |
| `<leader>e` | Diagnostic float |
| `<C-Space>` | Trigger completion |
| `<C-k>` | Signature help |
| `<Tab>` / `<S-Tab>` | Next / prev completion item |
| `<CR>` | Confirm completion |
| `<leader>w` | Save |
| `<leader>q` | Quit all |
| `<leader>h` | Clear search highlight |
| `<leader>t` | Open terminal |
| `<leader>d` | Debug current file with gdb |

## Start menu keys

| Key | Action |
|---|---|
| `f` | Find file (netrw) |
| `n` | New file |
| `r` | Recent files |
| `g` | Find text (grep) |
| `c` | Open config |
| `q` | Quit |

## Structure

```
nvim-config/
├── init.lua
├── lua/
│   └── user/
│       ├── options.lua
│       ├── keymaps.lua
│       ├── plugins.lua
│       ├── theme.lua
│       ├── highlight.lua
│       ├── lsp.lua
│       ├── completion.lua
│       └── dashboard.lua
├── install.sh
└── README.md
```

## License

MIT — see [LICENSE](LICENSE)
