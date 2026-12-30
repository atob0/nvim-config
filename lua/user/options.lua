-- ============================================================
-- options.lua — Editor options
-- ============================================================

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

-- Tab = 4 spaces
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smarttab = true

-- Auto indent (C/C++ style)
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.cindent = true
vim.opt.copyindent = true
vim.opt.preserveindent = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true

-- Misc
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.g.mapleader = " "

-- Clipboard: use the provider available on this system.

vim.g.tob_theme = "tokyonight-moon"

-- ============================================================
-- Command-line completion
-- ============================================================

vim.opt.wildmenu = true
vim.opt.wildmode = {
    "longest:full",
    "full",
}
vim.opt.wildoptions = "pum"
vim.opt.pumheight = 12
vim.opt.pumblend = 5

-- Tab navigation in command-line completion.
vim.keymap.set("c", "<Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, {
    expr = true,
    desc = "Next command completion",
})

vim.keymap.set("c", "<S-Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, {
    expr = true,
    desc = "Previous command completion",
})
