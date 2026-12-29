-- ============================================================
-- dashboard.lua — Start menu (Tob Nvim, GitHub Dark style)
-- ============================================================

local ok_dash, dash = pcall(require, "dashboard")

-- [fix] vimgrep an toàn: không gọi :vimgrep rỗng -> tránh E35
local function safe_vimgrep(pattern)
  pattern = pattern or vim.fn.input("vimgrep pattern: ")
  if pattern == nil or pattern == "" then
    vim.notify("vimgrep: cancelled (empty pattern)", vim.log.levels.WARN)
    return
  end
  local ok, err = pcall(
    vim.cmd,
    "vimgrep /" .. pattern:gsub("/", "\\/") .. "/j **/*"
  )
  if not ok then
    vim.notify("vimgrep failed: " .. tostring(err), vim.log.levels.ERROR)
  end
end
if not ok_dash then return end

dash.setup({
    theme = "doom",
    config = {
        header = {
            "",
            "  ████████╗ ██████╗ ██████╗     ███╗   ██╗██╗   ██╗██╗███╗   ███╗",
            "  ╚══██╔══╝██╔═══██╗██╔══██╗    ████╗  ██║██║   ██║██║████╗ ████║",
            "     ██║   ██║   ██║██████╔╝    ██╔██╗ ██║██║   ██║██║██╔████╔██║",
            "     ██║   ██║   ██║██╔══██╗    ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
            "     ██║   ╚██████╔╝██████╔╝    ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
            "     ╚═╝    ╚═════╝ ╚═════╝     ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
            "",
        },
        center = {
            { action = function() vim.cmd("find **/*") end,         desc = " Find File",    icon = "  ", key = "f" },
            { action = function() vim.cmd("ene | startinsert") end,  desc = " New File",     icon = "  ", key = "n" },
            { action = function() vim.cmd("browse oldfiles") end,    desc = " Recent Files", icon = "  ", key = "r" },
            { action = function() vim.cmd("vimgrep // **/*") end,    desc = " Find Text",    icon = "  ", key = "g" },
            { action = function() vim.cmd("e $MYVIMRC") end,         desc = " Config",       icon = "  ", key = "c" },
            { action = function() vim.cmd("qa") end,                 desc = " Quit",         icon = "  ", key = "q" },
        },
        footer = {
            "",
            "  Tob Nvim · GitHub Dark",
            "",
        },
    },
})

vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
        local hl = vim.api.nvim_set_hl
        hl(0, "DashboardHeader",   { fg = "#58A6FF", bold = true })
        hl(0, "DashboardFooter",   { fg = "#8B949E", italic = true })
        hl(0, "DashboardCenter",   { fg = "#C9D1D9" })
        hl(0, "DashboardShortCut", { fg = "#FF7B72", bold = true })
        hl(0, "DashboardIcon",     { fg = "#3FB950" })
    end,
})
