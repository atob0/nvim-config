-- ============================================================
-- Tob Nvim — Custom commands
-- :Tob Sync
-- ============================================================

local repo = vim.fn.expand("~/nvim-config")
local config = vim.fn.stdpath("config")

local function run(args)
    local output = vim.fn.system(args)
    if vim.v.shell_error ~= 0 then
        error(output)
    end
    return output
end

vim.api.nvim_create_user_command("Tob", function(opts)
    if opts.args:lower() ~= "sync" then
        vim.notify("Usage: :Tob Sync", vim.log.levels.WARN)
        return
    end

    local ok, err = pcall(function()
        local remote = run({
            "git", "-C", repo, "remote", "get-url", "origin"
        }):gsub("%s+$", "")

        if not remote:match("github%.com[:/]atob0/nvim%-config") then
            error("Unexpected GitHub remote: " .. remote)
        end

        vim.notify("Tob: Pulling repository...", vim.log.levels.INFO)

        local pull = run({
            "git", "-C", repo, "pull", "--ff-only"
        })

        -- Backup local config before applying
        local backup_dir = vim.fn.stdpath("state") .. "/tob-backups"
        vim.fn.mkdir(backup_dir, "p")

        local backup = backup_dir .. "/nvim-" .. os.date("%Y%m%d-%H%M%S")
        run({ "cp", "-a", config, backup })

        -- Keep only the 3 newest backups
        local backups = vim.fn.glob(backup_dir .. "/nvim-*", false, true)
        table.sort(backups)

        while #backups > 3 do
            local old_backup = table.remove(backups, 1)
            vim.fn.delete(old_backup, "rf")
        end

        -- Apply tracked repository files
        run({
            "git", "-C", repo,
            "checkout-index", "--all", "--force",
            "--prefix=" .. config .. "/"
        })

        vim.notify(
            "Tob Sync completed!\n" .. pull ..
            "\nBackup: " .. backup ..
            "\nRestart Neovim to apply all changes.",
            vim.log.levels.INFO
        )
    end)

    if not ok then
        vim.notify("Tob Sync failed:\n" .. tostring(err), vim.log.levels.ERROR)
    end
end, {
    nargs = 1,
    desc = "Tob Nvim commands",
    complete = function()
        return { "Sync" }
    end,
})
