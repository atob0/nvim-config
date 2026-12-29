-- ============================================================
-- completion.lua — Intellisense (autocomplete) for C/C++
-- Builtin LSP + omnifunc, no heavy plugins
-- ============================================================

vim.opt.completeopt = { "menuone", "noselect", "noinsert" }
vim.opt.complete = ".,w,b,u,t,i"

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then return end

        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        end

        vim.keymap.set("i", "<Tab>", function()
            if vim.fn.pumvisible() == 1 then return "<C-n>" end
            return "<Tab>"
        end, { expr = true, buffer = ev.buf })

        vim.keymap.set("i", "<S-Tab>", function()
            if vim.fn.pumvisible() == 1 then return "<C-p>" end
            return "<S-Tab>"
        end, { expr = true, buffer = ev.buf })

        vim.keymap.set("i", "<CR>", function()
            if vim.fn.pumvisible() == 1 then return "<C-y>" end
            return "<CR>"
        end, { expr = true, buffer = ev.buf })

        vim.keymap.set("i", "<C-Space>", function()
            vim.lsp.completion.trigger()
        end, { buffer = ev.buf, desc = "Trigger completion" })

        vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, { buffer = ev.buf })
    end,
})

if vim.fn.has("nvim-0.11") == 0 then
    vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp", "h", "hpp" },
        callback = function()
            vim.opt_local.omnifunc = "v:lua.vim.lsp.omnifunc"
        end,
    })
    vim.keymap.set("i", "<C-Space>", "<C-x><C-o>", { desc = "Omni completion" })
end

vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(
    vim.lsp.handlers.hover, { border = "rounded" }
)
vim.lsp.handlers["textDocument/signatureHelp"] = vim.lsp.with(
    vim.lsp.handlers.signature_help, { border = "rounded" }
)
