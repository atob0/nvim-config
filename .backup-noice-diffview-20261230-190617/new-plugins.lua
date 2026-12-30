    -- Noice: enhanced Neovim UI
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
        },
        opts = {
            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                lsp_doc_border = true,
            },
        },
    },

    -- Diffview: Git diff and file history
    {
        "sindrets/diffview.nvim",
        cmd = {
            "DiffviewOpen",
            "DiffviewClose",
            "DiffviewFileHistory",
        },
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        keys = {
            {
                "<leader>gd",
                "<cmd>DiffviewOpen<cr>",
                desc = "Git Diff",
            },
            {
                "<leader>gD",
                "<cmd>DiffviewClose<cr>",
                desc = "Close Git Diff",
            },
            {
                "<leader>gh",
                "<cmd>DiffviewFileHistory %<cr>",
                desc = "File Git History",
            },
        },
    },

