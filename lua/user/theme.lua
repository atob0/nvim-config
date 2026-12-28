-- ============================================================
-- theme.lua — GitHub Dark theme + highlight fallback
-- ============================================================

local ok_theme, _ = pcall(vim.cmd, "colorscheme github_dark_default")
if not ok_theme then
    vim.cmd("colorscheme habamax")
end

vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
        local hl = vim.api.nvim_set_hl
        hl(0, "@function",          { fg = "#DCDCAA" })
        hl(0, "@function.call",     { fg = "#DCDCAA" })
        hl(0, "@string",            { fg = "#CE9178" })
        hl(0, "@string.escape",     { fg = "#D7BA7D" })
        hl(0, "@character",         { fg = "#CE9178" })
        hl(0, "@number",            { fg = "#B5CEA8" })
        hl(0, "@number.float",      { fg = "#B5CEA8" })
        hl(0, "@keyword",           { fg = "#569CD6", bold = true })
        hl(0, "@keyword.directive", { fg = "#C586C0" })
        hl(0, "@constant.macro",    { fg = "#C586C0" })
        hl(0, "@type",              { fg = "#4EC9B0" })
        hl(0, "@namespace",         { fg = "#4EC9B0" })
        hl(0, "@variable.member",   { fg = "#9CDCFE" })
    end,
})
