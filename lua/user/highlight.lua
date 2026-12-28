-- ============================================================
-- highlight.lua — Treesitter builtin fallback
-- ============================================================

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp", "h", "hpp", "cc", "cxx" },
    callback = function()
        pcall(vim.treesitter.start)
    end,
})
