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
}, {
    install = {
        missing = true,
    },
    checker = {
        enabled = false,
    },
})
