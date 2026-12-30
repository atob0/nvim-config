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

}, {
    install = {
        missing = true,
    },
    checker = {
        enabled = false,
    },
})
