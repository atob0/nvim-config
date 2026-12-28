-- ============================================================
-- plugins.lua — Setup plugins installed by install.sh
-- ============================================================

-- nvim-autopairs
local ok_ap, ap = pcall(require, "nvim-autopairs")
if ok_ap then
    ap.setup({
        disable_filetype = { "TelescopePrompt", "vim" },
        enable_check_bracket_line = true,
        enable_moveright = true,
    })
end

-- nvim-treesitter
local ok_ts, ts = pcall(require, "nvim-treesitter.configs")
if ok_ts then
    ts.setup({
        ensure_installed = { "c", "cpp", "query", "lua" },
        highlight = { enable = true },
        indent = { enable = true },
        auto_install = true,
    })
end
