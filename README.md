Tob Nvim

A lightweight, cross-platform Neovim configuration focused on C/C++ development. Designed to work on Termux, Linux, macOS, and Windows.

Features

- C/C++ development with "clangd" LSP.
- Auto-completion with snippet support and signature help.
- Treesitter syntax highlighting and indentation.
- Auto-pairs with smart skip-over and pair deletion.
- TokyoNight colorscheme with configurable styles.
- Dashboard start screen.
- Telescope fuzzy finder.
- Mason for managing LSP servers and development tools.
- Conform for code formatting.
- Git integration with Gitsigns.
- Statusline powered by Lualine.
- Which-key keybinding hints.
- Comment.nvim for commenting code.
- Tob Control Center for managing the configuration.
- Backup, restore, sync, health checks, and configuration validation.
- Cross-platform paths using Neovim's standard directories.

Plugins

Plugin| Purpose
"lazy.nvim"| Plugin manager
"mason.nvim"| LSP / formatter / linter installer
"tokyonight.nvim"| Colorscheme
"dashboard-nvim"| Start screen
"telescope.nvim"| Fuzzy finder
"nvim-autopairs"| Automatic brackets and quotes
"nvim-treesitter"| Syntax highlighting and indentation
"lualine.nvim"| Statusline
"gitsigns.nvim"| Git signs
"which-key.nvim"| Keybinding hints
"conform.nvim"| Code formatter
"Comment.nvim"| Code commenting

Requirements

- Neovim >= 0.9
- Git
- "clangd" for C/C++ LSP
- A Nerd Font is recommended for icons.

Install clangd

# Termux
pkg install clang

# Ubuntu / Debian
sudo apt install clangd

# Fedora
sudo dnf install clang-tools-extra

# Arch Linux
sudo pacman -S clang

# macOS
brew install llvm

Make sure "clangd" is available in your PATH:

clangd --version

Installation

Clone the repository:

git clone https://github.com/atob0/nvim-config.git
cd nvim-config

Linux / macOS / Termux

chmod +x setup.sh
./setup.sh

Available options:

./setup.sh --link
./setup.sh --copy
./setup.sh --force

- "--link": Symlink the repository to the Neovim config directory.
- "--copy": Copy configuration files.
- "--force": Back up an existing configuration before replacing it.

Open Neovim and install plugins:

:Lazy sync

Keymaps

Key| Action
"gd"| Go to definition
"gD"| Go to declaration
"gi"| Go to implementation
"gr"| Find references
"K"| Hover documentation
"<leader>rn"| Rename symbol
"<leader>ca"| Code action
"<leader>f"| Format code
"[d" / "]d"| Previous / next diagnostic
"<leader>e"| Show diagnostic float
"<C-Space>"| Trigger completion
"<C-k>"| Signature help
"<Tab>" / "<S-Tab>"| Next / previous completion item
"<CR>"| Confirm completion
"<leader>w"| Save
"<leader>q"| Quit all
"<leader>h"| Clear search highlight
"<leader>t"| Open terminal
"<leader>d"| Debug current file with GDB

Tob Commands

Tob Nvim includes its own configuration management commands.

Command| Action
":Tob Sync"| Sync configuration from Git
":Tob Status"| Show repository and config status
":Tob Backup"| Create a configuration backup
":Tob Restore"| Restore a backup
":Tob Clean"| Clean old backups
":Tob Check"| Validate Lua configuration
":Tob Update"| Update configuration
":Tob Health"| Run health checks
":Tob Help"| Show command help
":Tob UI"| Open Tob Control Center

Tob Control Center

Open the GUI:

:Tob UI

The Control Center provides quick access to configuration management, backups, plugin management, health checks, and editor settings.

Theme

Tob Nvim uses TokyoNight.

Available styles:

- "tokyonight-night"
- "tokyonight-storm"
- "tokyonight-moon"
- "tokyonight-day"

The theme can be configured through:

vim.g.tob_theme = "tokyonight-moon"

Structure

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
│       ├── dashboard.lua
│       ├── tob.lua
│       └── tob_ui.lua
├── setup.sh
└── README.md

Platform Support

Platform| Support
Android / Termux| Supported
Linux| Supported
macOS| Supported
Windows| Supported through a compatible installation setup

License

MIT — see "LICENSE" (LICENSE).
