-- ============================================================
-- keymaps.lua — Global keymaps
-- ============================================================

local map = vim.keymap.set

map("n", "<leader>w", ":w<CR>", { desc = "Save" })
map("n", "<leader>q", ":qa<CR>", { desc = "Quit all" })
map("n", "<leader>h", ":nohlsearch<CR>", { desc = "Clear search" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Diagnostic float" })

-- Terminal
map("n", "<leader>t", function()
    vim.cmd("split | terminal")
end, { desc = "Open terminal" })

-- GDB quick launch
map("n", "<leader>d", function()
    local file = vim.fn.expand("%:p")
    if file == "" then
        vim.notify("No file to debug", vim.log.levels.WARN)
        return
    end
    vim.cmd("split | terminal gdb " .. vim.fn.fnameescape(file))
end, { desc = "Debug with gdb" })
