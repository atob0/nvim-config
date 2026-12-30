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

-- ============================================================
-- Command-line IntelliSense
-- ============================================================

vim.opt.wildmenu = true
vim.opt.wildmode = "noselect:lastused,full"
vim.opt.wildoptions = "pum,fuzzy"
vim.opt.pumheight = 12

vim.api.nvim_create_autocmd("CmdlineChanged", {
    pattern = { ":", "/", "?" },
    callback = function()
        if vim.fn.exists("*wildtrigger") == 1 then
            vim.fn.wildtrigger()
        end
    end,
})

vim.keymap.set("c", "<Tab>", function()
    return vim.fn.wildmenumode() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Next command suggestion" })

vim.keymap.set("c", "<S-Tab>", function()
    return vim.fn.wildmenumode() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Previous command suggestion" })

vim.keymap.set("c", "<Up>", function()
    return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>"
end, { expr = true })

vim.keymap.set("c", "<Down>", function()
    return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>"
end, { expr = true })
