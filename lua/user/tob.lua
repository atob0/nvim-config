-- ============================================================
-- Tob Nvim — Cross-platform configuration manager
-- ============================================================

local uv = vim.uv or vim.loop
local config = vim.fn.stdpath("config")
local backup_dir = vim.fn.stdpath("state") .. "/tob-backups"

local function detect_repo()
    local env = vim.env.TOB_NVIM_REPO
    if env and env ~= "" then
        return vim.fn.expand(env)
    end

    local source = debug.getinfo(1, "S").source:gsub("^@", "")
    source = vim.fn.resolve(source)

    local root = vim.fs.dirname(
        vim.fs.dirname(
            vim.fs.dirname(source)
        )
    )

    if vim.fn.isdirectory(root .. "/.git") == 1 then
        return root
    end

    return vim.fn.expand("~/nvim-config")
end

local repo = detect_repo()

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, {
        title = "Tob Nvim",
    })
end

local function run(args)
    local output = vim.fn.system(args)
    if vim.v.shell_error ~= 0 then
        error(output)
    end
    return output
end

-- Recursive copy using Neovim's libuv API.
local function copy_tree(src, dst)
    local stat = uv.fs_lstat(src)
    if not stat then
        error("Source does not exist: " .. src)
    end

    if stat.type == "link" then
        local target = uv.fs_readlink(src)
        if not target then
            error("Cannot read symlink: " .. src)
        end
        local ok, err = uv.fs_symlink(target, dst)
        if not ok then error(err) end
        return
    end

    if stat.type == "directory" then
        vim.fn.mkdir(dst, "p")

        local handle = uv.fs_scandir(src)
        if not handle then
            error("Cannot read directory: " .. src)
        end

        while true do
            local name = uv.fs_scandir_next(handle)
            if not name then break end
            copy_tree(
                src .. "/" .. name,
                dst .. "/" .. name
            )
        end

        return
    end

    local ok, err = uv.fs_copyfile(src, dst)
    if not ok then error(err or "File copy failed: " .. src) end
end

local function make_backup()
    if vim.fn.isdirectory(config) ~= 1 then
        error("Config directory does not exist: " .. config)
    end

    vim.fn.mkdir(backup_dir, "p")

    local name = "nvim-" .. os.date("%Y%m%d-%H%M%S")
    local backup = backup_dir .. "/" .. name
    local suffix = 1

    while vim.fn.isdirectory(backup) == 1 do
        backup = backup_dir .. "/" .. name .. "-" .. suffix
        suffix = suffix + 1
    end

    copy_tree(config, backup)
    return backup
end

local function get_backups()
    local backups = vim.fn.glob(backup_dir .. "/nvim-*", false, true)
    table.sort(backups)
    return backups
end

local function clean_backups(keep)
    local backups = get_backups()
    local removed = 0

    while #backups > keep do
        local old = table.remove(backups, 1)
        vim.fn.delete(old, "rf")
        removed = removed + 1
    end

    return removed
end

local function check_repo()
    if vim.fn.isdirectory(repo .. "/.git") ~= 1 then
        error("Git repository not found: " .. repo ..
            "\nSet TOB_NVIM_REPO to your repository path.")
    end
end

local commands = {}

commands.Sync = function()
    check_repo()

    local remote = run({
        "git", "-C", repo, "remote", "get-url", "origin"
    }):gsub("%s+$", "")

    if not remote:match("github%.com[:/]atob0/nvim%-config") then
        error("Unexpected GitHub remote: " .. remote)
    end

    notify("Pulling repository...")
    local pull = run({ "git", "-C", repo, "pull", "--ff-only" })

    local backup = make_backup()

    run({
        "git", "-C", repo,
        "checkout-index", "--all", "--force",
        "--prefix=" .. config .. "/"
    })

    local removed = clean_backups(3)

    notify(
        "Sync completed!\n" .. pull ..
        "\nBackup: " .. backup ..
        "\nOld backups removed: " .. removed ..
        "\nRestart Neovim to apply changes."
    )
end

commands.Status = function()
    check_repo()

    local branch = run({
        "git", "-C", repo, "status", "--short", "--branch"
    })

    local commit = run({
        "git", "-C", repo, "log", "-1", "--oneline"
    })

    notify(
        "Repository: " .. repo ..
        "\nConfig: " .. config ..
        "\n\nGit status:\n" .. branch ..
        "\nLatest commit: " .. commit ..
        "\nBackups: " .. #get_backups()
    )
end

commands.Backup = function()
    notify("Backup created:\n" .. make_backup())
end

commands.Restore = function()
    local backups = get_backups()

    if #backups == 0 then
        notify("No backups found.", vim.log.levels.WARN)
        return
    end

    vim.ui.select(backups, {
        prompt = "Select backup to restore:",
        format_item = function(path)
            return vim.fn.fnamemodify(path, ":t")
        end,
    }, function(selected)
        if not selected then
            notify("Restore cancelled.", vim.log.levels.WARN)
            return
        end

        local ok, err = pcall(function()
            local safety_backup = make_backup()

            local result = vim.fn.delete(config, "rf")
            if result ~= 0 then
                error("Cannot remove current config directory")
            end

            copy_tree(selected, config)

            notify(
                "Restore completed!\nSelected: " .. selected ..
                "\nSafety backup: " .. safety_backup ..
                "\nRestart Neovim to apply."
            )
        end)

        if not ok then
            notify(
                "Restore failed:\n" .. tostring(err),
                vim.log.levels.ERROR
            )
        end
    end)
end

commands.Clean = function()
    local removed = clean_backups(3)
    notify("Clean completed. Removed " .. removed ..
        " old backup(s). Kept the 3 newest.")
end

commands.Check = function()
    local files = { config .. "/init.lua" }
    local lua_files = vim.fn.globpath(
        config .. "/lua", "**/*.lua", false, true
    )

    vim.list_extend(files, lua_files)

    local errors = {}

    for _, file in ipairs(files) do
        if vim.fn.filereadable(file) == 1 then
            local chunk, err = loadfile(file)
            if not chunk then
                table.insert(errors, file .. "\n" .. tostring(err))
            end
        end
    end

    if #errors > 0 then
        notify(
            "Lua syntax errors:\n\n" .. table.concat(errors, "\n\n"),
            vim.log.levels.ERROR
        )
    else
        notify("Check passed. " .. #files .. " Lua file(s) checked.")
    end
end

commands.Update = function()
    if vim.fn.exists(":Lazy") ~= 2 then
        notify("Lazy.nvim command not found.", vim.log.levels.ERROR)
        return
    end
    vim.cmd("Lazy update")
end

commands.Health = function()
    vim.cmd("checkhealth")
end

commands.Help = function()
    notify(table.concat({
        "Tob Nvim commands:",
        ":Tob Sync     - Pull and apply repo config",
        ":Tob Status   - Show repository status",
        ":Tob Backup   - Create a manual backup",
        ":Tob Restore  - Restore a selected backup",
        ":Tob Clean    - Keep the 3 newest backups",
        ":Tob Check    - Check Lua syntax",
        ":Tob Update   - Update Lazy plugins",
        ":Tob Health   - Run Neovim health checks",
        ":Tob UI       - Open Control Center",
        ":Tob Help     - Show this help",
    }, "\n"))
end

commands.UI = function()
    require("user.tob_ui").open()
end

vim.api.nvim_create_user_command("Tob", function(opts)
    local name = opts.args:gsub("^%s+", ""):gsub("%s+$", ""):lower()

    if name == "" then
        commands.Help()
        return
    end

    local command
    for key, callback in pairs(commands) do
        if key:lower() == name then
            command = callback
            break
        end
    end

    if not command then
        notify("Unknown command. Use :Tob Help", vim.log.levels.WARN)
        return
    end

    local ok, err = pcall(command)
    if not ok then
        notify(name .. " failed:\n" .. tostring(err), vim.log.levels.ERROR)
    end
end, {
    nargs = "?",
    desc = "Tob Nvim commands",
    complete = function()
        return {
            "Sync", "Status", "Backup", "Restore",
            "Clean", "Check", "Update", "Health", "UI", "Help",
        }
    end,
})
