-- ============================================================
-- lsp.lua — clangd builtin LSP + keymaps
-- ============================================================

local capabilities = vim.lsp.protocol.make_client_capabilities()

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp", "h", "hpp", "cc", "cxx" },
    callback = function(args)
        if vim.fn.executable("clangd") == 0 then return end
        vim.lsp.start({
            name = "clangd",
            cmd = { "clangd", "--background-index", "--clang-tidy" },
            root_dir = vim.fs.root(args.buf, {
                ".git", "Makefile", "CMakeLists.txt",
                "compile_commands.json", "compile_flags.txt",
            }) or vim.fn.getcwd(),
            capabilities = capabilities,
            init_options = { fallbackFlags = { "-std=c++17" } },
        })
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local o = { buffer = ev.buf }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, o)
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, o)
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, o)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, o)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, o)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, o)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, o)
        vim.keymap.set("n", "<leader>f", function()
            vim.lsp.buf.format({ async = true })
        end, o)
        vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, o)
        vim.keymap.set("n", "]d", vim.diagnostic.goto_next, o)
    end,
})

-- Autocomplete
vim.opt.completeopt = { "menuone", "noselect", "noinsert" }
vim.opt.complete = ".,w,b,u,t"

if vim.fn.has("nvim-0.11") == 1 then
    vim.keymap.set("i", "<C-Space>", function()
        vim.lsp.completion.trigger()
    end, { desc = "Trigger LSP completion" })
else
    vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp", "h", "hpp" },
        callback = function()
            vim.opt_local.omnifunc = "v:lua.vim.lsp.omnifunc"
        end,
    })
    vim.keymap.set("i", "<C-Space>", "<C-x><C-o>", { desc = "Omni completion" })
end

-- Diagnostic
vim.diagnostic.config({
    virtual_text = { prefix = "●", spacing = 4 },
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})
