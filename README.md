# Tob Nvim

A lightweight, cross-platform Neovim configuration focused on C/C++
development. Designed for Termux, Linux, macOS, and Windows.

## Features

-   C/C++ development with `clangd` LSP.
-   Auto-completion with snippet support and signature help.
-   Treesitter syntax highlighting and indentation.
-   Automatic pairs with smart skip-over and pair deletion.
-   TokyoNight and Catppuccin colorschemes.
-   Dashboard start screen.
-   Telescope fuzzy finder.
-   Mason for managing LSP servers and development tools.
-   Conform for code formatting.
-   Git integration with Gitsigns.
-   Statusline powered by Lualine.
-   Which-key keybinding hints.
-   Comment.nvim for commenting code.
-   Trouble for diagnostics, symbols, and LSP references.
-   TODO Comments for finding and navigating TODO markers.
-   Tob Control Center for configuration management.
-   Backup, restore, sync, health checks, and configuration validation.
-   Cross-platform paths using Neovim's standard directories.

## Plugins

  Plugin                 Purpose
  ---------------------- --------------------------------------
  `lazy.nvim`            Plugin manager
  `mason.nvim`           LSP / formatter / linter installer
  `tokyonight.nvim`      TokyoNight colorscheme
  `catppuccin/nvim`      Catppuccin colorscheme
  `dashboard-nvim`       Start screen
  `telescope.nvim`       Fuzzy finder
  `nvim-autopairs`       Automatic brackets and quotes
  `nvim-treesitter`      Syntax highlighting and indentation
  `lualine.nvim`         Statusline
  `gitsigns.nvim`        Git signs
  `which-key.nvim`       Keybinding hints
  `conform.nvim`         Code formatter
  `Comment.nvim`         Code commenting
  `trouble.nvim`         Diagnostics and navigation
  `todo-comments.nvim`   TODO comment highlighting and search
  `plenary.nvim`         Lua utility library
  `nvim-web-devicons`    File and UI icons

## Requirements

-   Neovim \>= 0.9
-   Git
-   Python 3
-   `clangd` for C/C++ LSP
-   A Nerd Font is recommended for icons.

## Install clangd

### Termux

``` bash
pkg install clang
```

### Ubuntu / Debian

``` bash
sudo apt install clangd
```

### Fedora

``` bash
sudo dnf install clang-tools-extra
```

### Arch Linux

``` bash
sudo pacman -S clang
```

### macOS

``` bash
brew install llvm
```

Check that `clangd` is available:

``` bash
clangd --version
```

## Installation

Clone the repository:

``` bash
git clone https://github.com/atob0/nvim-config.git
cd nvim-config
```

### Linux / macOS / Termux

``` bash
chmod +x setup.sh
./setup.sh
```

Available options:

``` bash
./setup.sh --link
./setup.sh --copy
./setup.sh --force
```

  Option      Description
  ----------- -------------------------------------------------------
  `--link`    Symlink the repository to the Neovim config directory
  `--copy`    Copy configuration files
  `--force`   Back up an existing configuration before replacing it

Open Neovim and install plugins:

``` vim
:Lazy sync
```

## Keymaps

  Key                   Action
  --------------------- ---------------------------------
  `gd`                  Go to definition
  `gD`                  Go to declaration
  `gi`                  Go to implementation
  `gr`                  Find references
  `K`                   Hover documentation
  `<leader>rn`          Rename symbol
  `<leader>ca`          Code action
  `<leader>f`           Format code
  `[d` / `]d`           Previous / next diagnostic
  `<leader>e`           Show diagnostic float
  `<C-Space>`           Trigger completion
  `<C-k>`               Signature help
  `<Tab>` / `<S-Tab>`   Next / previous completion item
  `<CR>`                Confirm completion
  `<leader>w`           Save
  `<leader>q`           Quit all
  `<leader>h`           Clear search highlight
  `<leader>t`           Open terminal
  `<leader>d`           Debug current file with GDB

## Tob Commands

Tob Nvim includes its own configuration management commands.

  Command          Action
  ---------------- -----------------------------------
  `:Tob Sync`      Sync configuration from Git
  `:Tob Status`    Show repository and config status
  `:Tob Backup`    Create a configuration backup
  `:Tob Restore`   Restore a backup
  `:Tob Clean`     Clean old backups
  `:Tob Check`     Validate Lua configuration
  `:Tob Update`    Update configuration
  `:Tob Health`    Run health checks
  `:Tob Help`      Show command help
  `:Tob UI`        Open Tob Control Center

## Tob Control Center

Open the Control Center:

``` vim
:Tob UI
```

It provides quick access to:

-   Git synchronization and repository status.
-   Configuration backups and restore.
-   Plugin management.
-   Health checks and configuration validation.
-   Editor settings and theme selection.

## Themes

Tob Nvim supports TokyoNight and Catppuccin.

### TokyoNight

-   `tokyonight-night`
-   `tokyonight-storm`
-   `tokyonight-moon`
-   `tokyonight-day`

### Catppuccin

-   `catppuccin-latte` --- Light
-   `catppuccin-frappe` --- Soft dark
-   `catppuccin-macchiato` --- Dark blue-purple
-   `catppuccin-mocha` --- Dark warm

The default theme can be configured in `lua/user/options.lua`:

``` lua
vim.g.tob_theme = "tokyonight-moon"
```

Themes can also be changed through `:Tob UI`, then **Editor Settings →
Theme**.

## Structure

``` text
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
```

## Platform Support

  Platform           Support
  ------------------ -----------------------------
  Android / Termux   Supported
  Linux              Supported
  macOS              Supported
  Windows            Requires a compatible setup

## License

MIT --- see [LICENSE](LICENSE).
