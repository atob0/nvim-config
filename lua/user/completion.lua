-- ============================================================
-- completion.lua — Native LSP Completion for C/C++
-- Neovim 0.11+
-- No heavy plugins required
-- ============================================================

-- ============================================================
-- Completion options
-- ============================================================

vim.opt.completeopt = {
    "menuone",
    "noselect",
    "noinsert",
}

vim.opt.complete = ".,w,b,u,t,i"

local cpp_ft = { "c", "cpp", "h", "hpp" }

-- ============================================================
-- LSP Completion
-- ============================================================

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then
            return
        end

        -- Enable native LSP completion
        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(
                true,
                client.id,
                ev.buf,
                { autotrigger = true }
            )
        end

        -- Tab: Next completion item
        vim.keymap.set("i", "<Tab>", function()
            if vim.fn.pumvisible() == 1 then
                return "<C-n>"
            end

            return "<Tab>"
        end, {
            expr = true,
            buffer = ev.buf,
            desc = "Next completion",
        })

        -- Shift-Tab: Previous completion item
        vim.keymap.set("i", "<S-Tab>", function()
            if vim.fn.pumvisible() == 1 then
                return "<C-p>"
            end

            return "<S-Tab>"
        end, {
            expr = true,
            buffer = ev.buf,
            desc = "Previous completion",
        })

        -- Enter: Accept completion
        vim.keymap.set("i", "<CR>", function()
            if vim.fn.pumvisible() == 1 then
                return "<C-y>"
            end

            return "<CR>"
        end, {
            expr = true,
            buffer = ev.buf,
            desc = "Accept completion",
        })

        -- Ctrl-Space: Trigger completion
        vim.keymap.set("i", "<C-Space>", function()
            vim.lsp.completion.trigger()
        end, {
            buffer = ev.buf,
            desc = "Trigger LSP completion",
        })

        -- Ctrl-K: Signature help
        vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, {
            buffer = ev.buf,
            desc = "Signature help",
        })
    end,
})

-- ============================================================
-- C/C++ Indentation
-- ============================================================

vim.api.nvim_create_autocmd("FileType", {
    pattern = cpp_ft,

    callback = function(ev)
        vim.opt_local.cindent = true
        vim.opt_local.smartindent = true

        -- Indentation settings
        vim.opt_local.expandtab = true
        vim.opt_local.shiftwidth = 4
        vim.opt_local.tabstop = 4
        vim.opt_local.softtabstop = 4
    end,
})
