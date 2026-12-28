-- ============================================================
-- keymaps.lua — Global keymaps
-- ============================================================

local map = vim.keymap.set

map("n", "<leader>w", ":w<CR>", { desc = "Save" })
map("n", "<leader>q", ":qa<CR>", { desc = "Quit all" })
map("n", "<leader>h", ":nohlsearch<CR>", { desc = "Clear search" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Diagnostic float" })
