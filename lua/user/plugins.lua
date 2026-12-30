-- ============================================================
-- plugins.lua — Tob Nvim plugin manager
-- ============================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })

    if vim.v.shell_error ~= 0 then
        error("Failed to install lazy.nvim")
    end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    -- Mason: LSP / formatter / linter installer
    {
        "mason-org/mason.nvim",
        cmd = "Mason",
        build = ":MasonUpdate",
        opts = {
            PATH = "prepend",
            ui = {
                border = "rounded",
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },


    -- TokyoNight colorscheme
    {
        "folke/tokyonight.nvim",
        priority = 1000,
        lazy = false,
        config = function()
            require("tokyonight").setup({
                style = "night",
                light_style = "day",
                transparent = false,
                styles = {
                    comments = { italic = true },
                    keywords = { bold = true },
                    sidebars = "dark",
                    floats = "dark",
                },
            })
        end,
    },


    -- Catppuccin colorscheme
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        lazy = false,
        config = function()
            local theme = vim.g.tob_theme or "tokyonight-night"
            local flavour = theme:match("^catppuccin%-(.+)$") or "mocha"

            require("catppuccin").setup({
                flavour = flavour,
                transparent_background = false,
                integrations = {
                    treesitter = true,
                    native_lsp = {
                        enabled = true,
                    },
                    telescope = true,
                    lualine = true,
                    which_key = true,
                },
            })
        end,
    },

    {
        "nvimdev/dashboard-nvim",
        lazy = false,
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
    },

    {
        "nvim-telescope/telescope.nvim",
        lazy = false,
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({
                disable_filetype = { "TelescopePrompt", "vim" },
                enable_check_bracket_line = true,
                enable_moveright = true,
            })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            local ok, ts = pcall(require, "nvim-treesitter.configs")
            if ok then
                ts.setup({
                    ensure_installed = { "c", "cpp", "query", "lua" },
                    highlight = { enable = true },
                    indent = { enable = true },
                    auto_install = true,
                })
            end
        end,
    },

    -- 1. Statusline
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = true,
    },

    -- 2. Git signs
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = true,
    },

    -- 3. Keybinding hints
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        config = true,
    },

    -- 4. Code formatter
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    c = { "clang_format" },
                    cpp = { "clang_format" },
                    lua = { "stylua" },
                },
                format_on_save = {
                    timeout_ms = 1000,
                    lsp_format = "fallback",
                },
            })
        end,
    },

    -- 5. Comment code
    {
        "numToStr/Comment.nvim",
        keys = { "gc", "gb" },
        config = true,
    },


    -- 12. Diagnostics / LSP panel
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        keys = {
            {
                "<leader>xx",
                "<cmd>Trouble diagnostics toggle<cr>",
                desc = "Diagnostics",
            },
            {
                "<leader>xX",
                "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
                desc = "Buffer Diagnostics",
            },
            {
                "<leader>cs",
                "<cmd>Trouble symbols toggle focus=false<cr>",
                desc = "Symbols",
            },
            {
                "<leader>cl",
                "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
                desc = "LSP References",
            },
            {
                "<leader>xL",
                "<cmd>Trouble loclist toggle<cr>",
                desc = "Location List",
            },
            {
                "<leader>xQ",
                "<cmd>Trouble qflist toggle<cr>",
                desc = "Quickfix List",
            },
        },
        opts = {
            auto_close = false,
            auto_open = false,
            warn_no_results = false,
            open_no_results = false,
            win = {
                border = "rounded",
            },
        },
    },

    -- 13. TODO / FIXME comments
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPost", "BufNewFile" },
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope.nvim",
        },
        keys = {
            {
                "]t",
                function()
                    require("todo-comments").jump_next()
                end,
                desc = "Next TODO",
            },
            {
                "[t",
                function()
                    require("todo-comments").jump_prev()
                end,
                desc = "Previous TODO",
            },
            {
                "<leader>ft",
                "<cmd>TodoTelescope<cr>",
                desc = "Find TODOs",
            },
        },
        opts = {
            signs = true,
            sign_priority = 8,
            highlight = {
                before = "",
                keyword = "wide",
                after = "fg",
            },
        },
    },

    -- ToggleTerm: integrated terminal
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        cmd = "ToggleTerm",
        keys = {
            { "<leader>tt", "<cmd>ToggleTerm<cr>", desc = "Toggle Terminal" },
            { "<leader>tf", "<cmd>ToggleTerm direction=float<cr>", desc = "Floating Terminal" },
            { "<leader>th", "<cmd>ToggleTerm direction=horizontal<cr>", desc = "Horizontal Terminal" },
            { "<leader>tv", "<cmd>ToggleTerm direction=vertical<cr>", desc = "Vertical Terminal" },
        },
        opts = {
            size = 15,
            direction = "float",
            shade_terminals = true,
            persist_size = true,
            close_on_exit = true,
            start_in_insert = true,
            float_opts = {
                border = "rounded",
            },
        },
    },

    -- Noice: enhanced Neovim UI
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
        },
        opts = {
            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                lsp_doc_border = true,
            },
        },
    },

    -- Diffview: Git diff and file history
    {
        "sindrets/diffview.nvim",
        cmd = {
            "DiffviewOpen",
            "DiffviewClose",
            "DiffviewFileHistory",
        },
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        keys = {
            {
                "<leader>gd",
                "<cmd>DiffviewOpen<cr>",
                desc = "Git Diff",
            },
            {
                "<leader>gD",
                "<cmd>DiffviewClose<cr>",
                desc = "Close Git Diff",
            },
            {
                "<leader>gh",
                "<cmd>DiffviewFileHistory %<cr>",
                desc = "File Git History",
            },
        },
    },


    -- Bufferline: buffer tabs
    {
        "akinsho/bufferline.nvim",
        version = "*",
        event = "VeryLazy",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            options = {
                mode = "buffers",
                numbers = "none",
                diagnostics = "nvim_lsp",
                separator_style = "slant",
                always_show_bufferline = true,
                show_buffer_close_icons = true,
                show_close_icon = false,
                color_icons = true,
                offsets = {
                    {
                        filetype = "NvimTree",
                        text = "File Explorer",
                        highlight = "Directory",
                        separator = true,
                    },
                },
            },
        },
    },

    -- Nvim-tree: file explorer
    {
        "nvim-tree/nvim-tree.lua",
        cmd = {
            "NvimTreeToggle",
            "NvimTreeFocus",
            "NvimTreeFindFile",
        },
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            disable_netrw = true,
            hijack_netrw = true,
            sync_root_with_cwd = true,
            respect_buf_cwd = true,
            view = {
                width = 30,
                side = "left",
            },
            renderer = {
                group_empty = true,
                highlight_git = true,
                icons = {
                    show = {
                        file = true,
                        folder = true,
                        folder_arrow = true,
                        git = true,
                    },
                },
            },
            filters = {
                dotfiles = false,
            },
            git = {
                enable = true,
                ignore = false,
            },
        },
    },


}, {
    install = {
        missing = true,
    },
    checker = {
        enabled = false,
    },
})
