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

        -- Native LSP completion (Neovim 0.11+)
        if vim.fn.has("nvim-0.11") == 1
            and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(
                true,
                client.id,
                ev.buf,
                { autotrigger = true }
            )
        end

        -- Tab: Next completion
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

        -- Shift-Tab: Previous completion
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

        -- Enter: Accept completion; otherwise insert newline.
        -- Smart Enter for braces is defined in the C/C++ FileType autocmd below.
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
            if vim.fn.has("nvim-0.11") == 1 then
                vim.lsp.completion.trigger()
            else
                return "<C-x><C-o>"
            end
        end, {
            expr = vim.fn.has("nvim-0.11") == 0,
            buffer = ev.buf,
            desc = "Trigger completion",
        })

        -- Ctrl-K: Signature help
        vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, {
            buffer = ev.buf,
            desc = "Signature help",
        })
    end,
})

-- ============================================================
-- C/C++ FileType settings and Smart Enter
-- ============================================================

vim.api.nvim_create_autocmd("FileType", {
    pattern = cpp_ft,
    callback = function(ev)
        -- Indentation
        vim.opt_local.cindent = true
        vim.opt_local.smartindent = true
        vim.opt_local.expandtab = true
        vim.opt_local.shiftwidth = 4
        vim.opt_local.tabstop = 4
        vim.opt_local.softtabstop = 4

        -- Omni completion fallback for older Neovim
        if vim.fn.has("nvim-0.11") == 0 then
            vim.opt_local.omnifunc = "v:lua.vim.lsp.omnifunc"
            vim.keymap.set("i", "<C-Space>", "<C-x><C-o>", {
                buffer = ev.buf,
                desc = "Omni completion",
            })
        end

        -- Smart Enter:
        -- { | }  ->  {
        --              |
        --            }
        vim.keymap.set("i", "<CR>", function()
            -- Accept the selected completion item first.
            if vim.fn.pumvisible() == 1 then
                return "<C-y>"
            end

            local col = vim.fn.col(".")
            local line = vim.api.nvim_get_current_line()

            local before = line:sub(1, col - 1)
            local after = line:sub(col)

            -- Only expand when the cursor is directly between { and }.
            if before:match("{%s*$") and after:match("^%s*}") then
                return "<CR><C-o>O"
            end

            return "<CR>"
        end, {
            expr = true,
            buffer = ev.buf,
            desc = "Smart Enter between braces",
        })
    end,
})
