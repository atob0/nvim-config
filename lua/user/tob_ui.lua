local M = {}

local config_file = vim.fn.stdpath("config") .. "/lua/user/options.lua"

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, { title = "Tob Nvim" })
end

local function tob(cmd)
    vim.cmd("Tob " .. cmd)
end

-- Update one setting directly in options.lua.
local function save_option(key, value)
    local lines = vim.fn.readfile(config_file)
    if vim.fn.filereadable(config_file) ~= 1 then
        notify("Cannot find options.lua", vim.log.levels.ERROR)
        return false
    end

    local prefix
    if key == "tob_theme" then
        prefix = "vim.g.tob_theme"
    else
        prefix = "vim.opt." .. key
    end

    local replacement = prefix .. " = " .. value
    local found = false

    for i, line in ipairs(lines) do
        if line:match("^%s*" .. prefix:gsub("%.", "%%.") .. "%s*=") then
            lines[i] = replacement
            found = true
            break
        end
    end

    if not found then
        table.insert(lines, "")
        table.insert(lines, replacement)
    end

    local result = vim.fn.writefile(lines, config_file)
    if result ~= 0 then
        notify("Cannot write options.lua", vim.log.levels.ERROR)
        return false
    end

    return true
end

local function save_boolean(key, value)
    local literal = value and "true" or "false"
    if save_option(key, literal) then
        notify(key .. " = " .. literal .. " (saved)")
    end
end

local function settings()
    vim.ui.select({
        "Tab width",
        "Line numbers",
        "Relative numbers",
        "Word wrap",
        "Theme",
    }, { prompt = "Editor Settings" }, function(choice)
        if not choice then return end

        if choice == "Tab width" then
            vim.ui.input({
                prompt = "Tab width (1-8): ",
                default = tostring(vim.bo.shiftwidth),
            }, function(value)
                if not value then return end

                local n = tonumber(value)
                if not n or n < 1 or n > 8 or n % 1 ~= 0 then
                    notify("Invalid tab width", vim.log.levels.WARN)
                    return
                end

                for _, key in ipairs({
                    "tabstop", "shiftwidth", "softtabstop"
                }) do
                    if not save_option(key, tostring(n)) then
                        return
                    end
                end

                vim.opt.tabstop = n
                vim.opt.shiftwidth = n
                vim.opt.softtabstop = n
                notify("Tab width " .. n .. " saved")
            end)

        elseif choice == "Line numbers" then
            local value = not vim.o.number
            vim.opt.number = value
            save_boolean("number", value)

        elseif choice == "Relative numbers" then
            local value = not vim.o.relativenumber
            vim.opt.relativenumber = value
            save_boolean("relativenumber", value)

        elseif choice == "Word wrap" then
            local value = not vim.o.wrap
            vim.opt.wrap = value
            save_boolean("wrap", value)

        elseif choice == "Theme" then
            vim.ui.select({
                "tokyonight-night",
                "tokyonight-storm",
                "tokyonight-moon",
                "tokyonight-day",
                "catppuccin-latte",
                "catppuccin-frappe",
                "catppuccin-macchiato",
                "catppuccin-mocha",
            }, { prompt = "Choose Theme" }, function(theme)
                if not theme then return end

                local flavour = theme:match("^catppuccin%-(.+)$")
                local colorscheme = flavour and "catppuccin" or theme

                local old_theme = vim.g.tob_theme
                vim.g.tob_theme = theme

                local ok, err = pcall(function()
                    if flavour then
                        require("catppuccin").setup({
                            flavour = flavour,
                        })
                        vim.o.background = flavour == "latte" and "light" or "dark"
                    end

                    vim.cmd.colorscheme(colorscheme)
                end)

                if not ok then
                    vim.g.tob_theme = old_theme
                    notify(
                        "Theme unavailable. Run :Lazy sync. " .. tostring(err),
                        vim.log.levels.ERROR
                    )
                    return
                end

                if save_option("tob_theme", string.format("%q", theme)) then
                    notify(theme .. " saved")
                end
            end)
        end
    end)
end

local function actions()
    local items = {
        { "Git Sync", function() tob("Sync") end },
        { "Repository Status", function() tob("Status") end },
        { "Create Backup", function() tob("Backup") end },
        { "Restore Backup", function() tob("Restore") end },
        { "Clean Backups", function() tob("Clean") end },
        { "Check Config", function() tob("Check") end },
        { "Update Plugins", function() tob("Update") end },
        { "Mason Packages", function() vim.cmd("Mason") end },
        { "Lazy Plugins", function() vim.cmd("Lazy") end },
        { "Health Check", function() tob("Health") end },
        { "Editor Settings", settings },
    }

    vim.ui.select(items, {
        prompt = "Tob Control Center",
        format_item = function(item) return item[1] end,
    }, function(item)
        if item then item[2]() end
    end)
end

function M.open()
    local buf = vim.api.nvim_create_buf(false, true)
    local lines = {
        "",
        "          TOB NVIM",
        "       CONTROL CENTER",
        "",
        "  Configuration Manager",
        "  TokyoNight + Catppuccin Edition",
        "",
        "  ENTER   Open action menu",
        "  S       Git Sync",
        "  B       Create Backup",
        "  P       Lazy Plugins",
        "  M       Mason Packages",
        "  C       Check Config",
        "  E       Editor Settings",
        "  H       Health Check",
        "",
        "  Q       Close",
        "",
        "  Termux Friendly | Native Lua UI",
    }

    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = "wipe"

    local width = math.min(44, vim.o.columns - 4)
    local height = math.min(#lines, vim.o.lines - 4)

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
        col = math.max(0, math.floor((vim.o.columns - width) / 2)),
        style = "minimal",
        border = "rounded",
        title = " Tob Nvim ",
        title_pos = "center",
    })

    vim.wo[win].winhl = "Normal:NormalFloat,FloatBorder:FloatBorder"
    vim.wo[win].cursorline = false

    local function close()
        if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
        end
    end

    local function action(fn)
        close()
        vim.schedule(fn)
    end

    local function map(key, fn)
        vim.keymap.set("n", key, fn, {
            buffer = buf,
            silent = true,
            nowait = true,
        })
    end

    map("q", close)
    map("<Esc>", close)
    map("<CR>", function() action(actions) end)
    map("s", function() action(function() tob("Sync") end) end)
    map("b", function() action(function() tob("Backup") end) end)
    map("p", function() action(function() vim.cmd("Lazy") end) end)
    map("m", function() action(function() vim.cmd("Mason") end) end)
    map("c", function() action(function() tob("Check") end) end)
    map("e", function() action(settings) end)
    map("h", function() action(function() tob("Health") end) end)
end

return M
