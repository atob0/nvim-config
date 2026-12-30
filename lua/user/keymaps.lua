-- ============================================================
-- keymaps.lua — Global keymaps
-- ============================================================

local map = vim.keymap.set

map("n", "<leader>w", ":w<CR>", { desc = "Save" })
map("n", "<leader>q", ":qa<CR>", { desc = "Quit all" })
map("n", "<leader>h", ":nohlsearch<CR>", { desc = "Clear search" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Diagnostic float" })


-- GDB quick launch
map("n", "<leader>d", function()
    local file = vim.fn.expand("%:p")
    if file == "" then
        vim.notify("No file to debug", vim.log.levels.WARN)
        return
    end
    vim.cmd("split | terminal gdb " .. vim.fn.fnameescape(file))
end, { desc = "Debug with gdb" })


-- ============================================================
-- Bufferline and Nvim-tree
-- ============================================================

-- Nvim-tree
map("n", "<leader>nt", "<cmd>NvimTreeToggle<cr>", {
    desc = "Toggle File Explorer",
})
map("n", "<leader>nf", "<cmd>NvimTreeFocus<cr>", {
    desc = "Focus File Explorer",
})

-- Bufferline
map("n", "<leader>bn", "<cmd>BufferLineCycleNext<cr>", {
    desc = "Next Buffer",
})
map("n", "<leader>bp", "<cmd>BufferLineCyclePrev<cr>", {
    desc = "Previous Buffer",
})
map("n", "<leader>bx", "<cmd>bdelete<cr>", {
    desc = "Close Buffer",
})

for i = 1, 9 do
    map("n", "<leader>" .. i,
        "<cmd>BufferLineGoToBuffer " .. i .. "<cr>", {
            desc = "Go to Buffer " .. i,
        })
end
