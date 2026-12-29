-- ============================================================
-- dashboard.lua — Start menu (Tob Nvim, GitHub Dark style)
-- ============================================================

local ok_dash, dash = pcall(require, "dashboard")
if not ok_dash then return end

local ok_telescope, telescope = pcall(require, "telescope.builtin")
if not ok_telescope then
  vim.notify("dashboard.lua: telescope.builtin not found", vim.log.levels.WARN)
end

-- helper: mở file picker
local function find_file()
  if vim.bo.modified then
    vim.notify("Buffer modified — save or :e! first", vim.log.levels.WARN)
    return
  end
  if ok_telescope then
    telescope.find_files()
  else
    vim.cmd("Explore")
  end
end

-- helper: new file an toàn
local function new_file()
  vim.cmd("enew!")
  vim.cmd("startinsert")
end

-- helper: live grep
local function find_text()
  if ok_telescope then
    telescope.live_grep()
  else
    vim.notify("telescope not available", vim.log.levels.ERROR)
  end
end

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
      { action = find_file,   desc = " Find File",    icon = "  ", key = "f" },
      { action = new_file,    desc = " New File",     icon = "  ", key = "n" },
      { action = "Telescope oldfiles", desc = " Recent Files", icon = "  ", key = "r" },
      { action = find_text,   desc = " Find Text",    icon = "  ", key = "g" },
      { action = "e $MYVIMRC", desc = " Config",      icon = "  ", key = "c" },
      { action = "qa",        desc = " Quit",         icon = "  ", key = "q" },
    },
    footer = {
      "",
      "  Tob Nvim · GitHub Dark",
      "",
    },
  },
})

local function apply_dashboard_hl()
  local hl = vim.api.nvim_set_hl
  hl(0, "DashboardHeader",   { fg = "#58A6FF", bold = true })
  hl(0, "DashboardFooter",   { fg = "#8B949E", italic = true })
  hl(0, "DashboardCenter",   { fg = "#C9D1D9" })
  hl(0, "DashboardShortCut", { fg = "#FF7B72", bold = true })
  hl(0, "DashboardIcon",     { fg = "#3FB950" })
end

apply_dashboard_hl()

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("DashboardHighlight", { clear = true }),
  callback = apply_dashboard_hl,
})
