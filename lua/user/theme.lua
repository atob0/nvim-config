-- ============================================================
-- theme.lua — Tob Nvim: TokyoNight + Catppuccin
-- ============================================================

local function apply_highlights()
    if vim.g.tob_theme ~= "tokyonight-night" then
        return
    end

    local hl = vim.api.nvim_set_hl

    hl(0, "Normal",       { fg = "#C0CAF5", bg = "#1A1B26" })
    hl(0, "NormalFloat",  { fg = "#C0CAF5", bg = "#1F2335" })
    hl(0, "FloatBorder",  { fg = "#565F89", bg = "#1F2335" })
    hl(0, "CursorLine",   { bg = "#24283B" })
    hl(0, "LineNr",       { fg = "#565F89" })
    hl(0, "CursorLineNr", { fg = "#7AA2F7", bold = true })
    hl(0, "Visual",       { bg = "#364A82" })
    hl(0, "Search",       { fg = "#1A1B26", bg = "#E0AF68" })
    hl(0, "IncSearch",    { fg = "#1A1B26", bg = "#BB9AF7" })
    hl(0, "Pmenu",        { fg = "#C0CAF5", bg = "#1F2335" })
    hl(0, "PmenuSel",     { fg = "#1A1B26", bg = "#7AA2F7", bold = true })
    hl(0, "StatusLine",   { fg = "#C0CAF5", bg = "#24283B" })
    hl(0, "WinSeparator", { fg = "#3B4261" })

    hl(0, "@function",          { fg = "#BB9AF7", bold = true })
    hl(0, "@function.call",     { fg = "#7AA2F7" })
    hl(0, "@string",            { fg = "#9ECE6A" })
    hl(0, "@string.escape",     { fg = "#E0AF68" })
    hl(0, "@character",         { fg = "#9ECE6A" })
    hl(0, "@number",            { fg = "#FF9E64" })
    hl(0, "@number.float",      { fg = "#FF9E64" })
    hl(0, "@keyword",           { fg = "#BB9AF7", bold = true })
    hl(0, "@keyword.directive", { fg = "#7DCFFF" })
    hl(0, "@constant.macro",    { fg = "#E0AF68", bold = true })
    hl(0, "@type",              { fg = "#2AC3DE" })
    hl(0, "@namespace",         { fg = "#7DCFFF" })
    hl(0, "@variable.member",   { fg = "#C0CAF5" })
    hl(0, "@comment",           { fg = "#565F89", italic = true })
    hl(0, "@operator",          { fg = "#89DDFF" })
    hl(0, "@property",          { fg = "#7AA2F7" })
end

local function load_theme()
    local theme = vim.g.tob_theme or "tokyonight-moon"

    local flavour = theme:match("^catppuccin%-(.+)$")
if flavour then
  vim.o.background = flavour == "latte" and "light" or "dark"
  vim.cmd.colorscheme("catppuccin")
else
        vim.o.background = theme == "tokyonight-day" and "light" or "dark"
        vim.cmd.colorscheme(theme)
    end
end

vim.api.nvim_create_autocmd("ColorScheme", {
    callback = apply_highlights,
})

local ok, err = pcall(load_theme)

if not ok then
    vim.notify(
        "Tob theme error: " .. tostring(err),
        vim.log.levels.WARN
    )
    vim.cmd.colorscheme("habamax")
end
