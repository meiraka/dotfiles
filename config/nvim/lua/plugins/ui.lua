local package_files = function()
    local ret = { title = "Package Files", dirs = {}, exclude = {}, formatters = { file = { filename_only = true } } }
    local path = vim.fn.expand("%:.")
    local dir = vim.fs.dirname(path)
    local java = { "java", "groovy" }
    for _, src_lang in ipairs(java) do
        if path:match("%." .. src_lang .. "$") then
            local main = (string.gsub(dir, "src/main", "src/test"))
            local test = (string.gsub(dir, "src/test", "src/main"))
            for _, dst_lang in ipairs(java) do
                table.insert(ret.dirs, (string.gsub(main, src_lang, dst_lang)))
                table.insert(ret.dirs, (string.gsub(test, src_lang, dst_lang)))
                -- exclude subdir
                table.insert(ret.exclude, (string.gsub(main, src_lang, dst_lang)) .. "/*/*")
                table.insert(ret.exclude, (string.gsub(test, src_lang, dst_lang)) .. "/*/*")
            end
            return ret
        end
    end
    table.insert(ret.dirs, dir)
    table.insert(ret.exclude, dir .. "/*/*")
    return ret
end

local cache = { git_url = {} }


return {
    {
        'sainnhe/gruvbox-material',
        lazy = false,
        priority = 1000,
        config = function()
            -- Optionally configure and load the colorscheme
            -- directly inside the plugin declaration.
            vim.g.gruvbox_material_sign_column_background = 'linenr'
            vim.g.gruvbox_material_background = 'hard'
            vim.g.gruvbox_material_disable_terminal_colors = '1'
            -- https://github.com/sainnhe/gruvbox-material/issues/243
            vim.g.gruvbox_material_float_style = "dim"

            vim.cmd.colorscheme('gruvbox-material')
        end,
    },
    -- {
    --     'rebelot/kanagawa.nvim',
    --     lazy = false,
    --     priority = 1000,
    --     config = function()
    --         require('kanagawa').setup({
    --             compile = false,
    --             keywordStyle = { italic = false },
    --             background = { dark = "dragon" },
    --         })
    --         vim.cmd.colorscheme('kanagawa')
    --     end
    -- },
    {
        "echasnovski/mini.icons",
        opts = {
            filetype = {
                codecompanion = { glyph = "󰭻", hl = 'MiniIconsPurple' },
            },
        },
        lazy = false,
        specs = {
            { "nvim-tree/nvim-web-devicons", enabled = false, optional = true },
        },
        init = function()
            package.preload["nvim-web-devicons"] = function()
                require("mini.icons").mock_nvim_web_devicons()
                return package.loaded["nvim-web-devicons"]
            end
        end,
    },
    {
        'nvim-lualine/lualine.nvim',
        opts = {
            options = {
                globalstatus = true,
                theme = 'auto',
                section_separators = { left = ' ', right = '' },
                component_separators = { left = '', right = '' },
                always_divide_middle = false,
            },
            sections = {
                lualine_a = {
                    'mode',
                    {
                        -- set vim.opt.showmode = false
                        function() return require("noice").api.status.mode.get() end,
                        cond = function() return require("noice").api.status.mode.has() end,
                    },
                },
                lualine_b = {
                    { 'filetype', icon_only = true, padding = {}, separator = '' },
                    { 'filename', symbols = { modified = '', readonly = '' }, path = 1, padding = { right = 1 }, separator = '' },
                    { 'codecompanion' },
                },
                lualine_c = {
                    {
                        'diff',
                        symbols = { added = ' ', modified = ' ', removed = ' ' },
                        source = function()
                            local gitsigns = vim.b.gitsigns_status_dict
                            if gitsigns then
                                return {
                                    added = gitsigns.added,
                                    modified = gitsigns.changed,
                                    removed = gitsigns.removed
                                }
                            end
                        end
                    },
                    { 'diagnostics' },
                    {
                        (function()
                            local spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
                            local spinner_len = 10
                            local spinner_index = 0
                            return function()
                                local neotest = require('neotest')
                                if neotest.statusline.running then
                                    spinner_index = (spinner_index + 1) % spinner_len
                                    return spinner[spinner_index + 1] .. " " .. neotest.statusline.lualine
                                end
                                return neotest.statusline.lualine
                            end
                        end)(),
                        cond = function() return package.loaded['neotest'] ~= nil end,
                    },
                },
                lualine_x = {
                    {
                        function() return require("noice").api.status.search.get():gsub("%s+", " ") end,
                        cond = function() return require("noice").api.status.search.has() end,
                    },
                },
                lualine_y = {
                    function()
                        local cwd = vim.fn.getcwd()

                        if cache.git_url[cwd] ~= nil then
                            return cache.git_url[cwd]
                        end
                        local result = vim.system({ 'git', 'config', '--get', 'remote.origin.url' }):wait(1000)
                        local out = vim.trim(result.stdout):gsub("^ssh://", ""):gsub("^git@", ""):gsub("%.git$", ""):gsub(":", "/")
                        if not out then
                            cache.git_url[cwd] = ""
                            return ""
                        end

                        cache.git_url[cwd] = out
                        return out
                    end,
                    function()
                        local root = vim.b.gitsigns_status_dict.root
                        if root == "" then
                            return ""
                        end
                        local cwd = vim.fn.getcwd()
                        if root == cwd then
                            return ""
                        end
                        return string.sub(cwd, string.len(root) + 2, -1)
                    end,
                },
                lualine_z = {
                    { 'b:gitsigns_head' },
                    { 'branch',         icons_enabled = false, cond = function() return vim.b.gitsigns_head == nil end },
                },
            },
        },
    },
    {
        'b0o/incline.nvim',
        opts = {
            window = {
                placement = { vertical = "bottom" },
                overlap = { borders = true },
                padding = 0,
                margin = { horizontal = 0 },
            },
            render = function(props)
                if props.focused then
                    return {}
                end
                local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
                if filename == '' then
                    filename = '[No Name]'
                end

                local ft_icon, ft_color = require('nvim-web-devicons').get_icon_color(filename)
                return {
                    ft_icon and
                    { ' ', ft_icon, ' ', guibg = ft_color, guifg = require('incline.helpers').contrast_color(ft_color) } or
                    '',
                    ' ',
                    { filename },
                    ' ',
                }
            end,
        },
        event = 'VeryLazy',
    },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            win = {
                no_overlap = true,
                width = 0.2,
                height = -6,
                col = -2,
                border = "rounded",
            },
            spec = {
                { "<leader>g", group = "Git" },
                { "<leader>f", group = "Find" },
                { "<leader>x", group = "List" },
                { "<leader>l", group = "LSP" },
                { "<leader>o", group = "Text Objects" },
                { "<leader>c", group = "File" },
            },
        },
        keys = {
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps (which-key)",
            },
        },
    },
    {
        "folke/snacks.nvim",
        lazy = false,
        priority = 1000,
        build = function()
            if vim.fn.executable('rg') == 0 then
                if vim.fn.executable('cargo') == 1 then
                    vim.notify("install ripgrep", vim.log.levels.INFO)
                    vim.system({ 'cargo', 'install', 'ripgrep' }):wait()
                end
            end
            if vim.fn.executable('ghq') == 0 then
                if vim.fn.executable('go') == 1 then
                    vim.notify("install ghq", vim.log.levels.INFO)
                    vim.system({ "go", "install", "github.com/x-motemen/ghq@latest" }):wait()
                end
            end
        end,
        opts = {
            styles = {
                snacks_image = {
                    relative = "editor",
                    col = -1,
                },
            },
            explorer = {
                enabled = true,
                replace_netrw = true,
            },
            image = {
                enabled = true,
                doc = {
                    enabled = true,
                },
            },
            indent = {
                enabled = true,
                animate = { enabled = false },
                chunk = {
                    enabled = true,
                    char = { corner_top = "╭", corner_bottom = "╰", },
                },
            },
            input = { enabled = true },
            picker = { enabled = true },
            notifier = { enabled = true },
            quickfile = { enabled = true },
            scope = { enabled = true },
            statuscolumn = { enabled = true },
            terminal = {
                enabled = true,
                win = {
                    position = 'float',
                    border = 'rounded',
                },
                start_insert = false,
                auto_insert = false,
            },
            words = { enabled = true },
        },
        keys = {
            { "<M-Space>",       function() Snacks.terminal() end,                                       desc = "Terminal",                   mode = { "n", "t" } },
            { "<M-Esc>",         "<C-\\><C-n>",                                                          desc = "Normal mode",                mode = { "t" } },
            -- Top Pickers & Explorer
            { "<leader><space>", function() Snacks.picker.smart({ filter = { cwd = true } }) end,        desc = "Smart Find Files" },
            { "<leader>,",       function() Snacks.picker.buffers() end,                                 desc = "List Buffers" },
            { "<leader>/",       function() Snacks.picker.grep() end,                                    desc = "Grep Files" },
            { "<leader>:",       function() Snacks.picker.command_history() end,                         desc = "Command History" },
            { "<leader>e",       function() Snacks.explorer() end,                                       desc = "File Explorer" },

            -- find
            { "<leader>fb",      function() Snacks.picker.buffers() end,                                 desc = "Buffers" },
            { "<leader>fc",      function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
            { "<leader>ff",      function() Snacks.picker.files() end,                                   desc = "Find Files" },
            { "<leader>fg",      function() Snacks.picker.git_files() end,                               desc = "Find Git Files" },
            { "<leader>fr",      function() Snacks.picker.recent() end,                                  desc = "Recent" },
            { "<leader>fp",      function() Snacks.picker.files(package_files()) end,                    desc = "Find Package File" },
            -- git
            { "<leader>gb",      function() Snacks.picker.git_branches() end,                            desc = "Git Branches" },
            { "<leader>gl",      function() Snacks.picker.git_log() end,                                 desc = "Git Log" },
            { "<leader>gL",      function() Snacks.picker.git_log_line() end,                            desc = "Git Log Line" },
            { "<leader>gs",      function() Snacks.picker.git_status() end,                              desc = "Git Status" },
            { "<leader>gS",      function() Snacks.picker.git_stash() end,                               desc = "Git Stash" },
            { "<leader>gf",      function() Snacks.picker.git_log_file() end,                            desc = "Git Log File" },
            -- github
            { "<leader>gi",      function() Snacks.picker.gh_issue() end,                                desc = "GitHub Issues (open)" },
            { "<leader>gI",      function() Snacks.picker.gh_issue({ state = "all" }) end,               desc = "GitHub Issues (all)" },
            { "<leader>gp",      function() Snacks.picker.gh_pr() end,                                   desc = "GitHub Pull Requests (open)" },
            { "<leader>gP",      function() Snacks.picker.gh_pr({ state = "all" }) end,                  desc = "GitHub Pull Requests (all)" },
            -- LSP
            { "<leader>ld",      function() Snacks.picker.lsp_definitions() end,                         desc = "LSP Definition" },
            { "<leader>lD",      function() Snacks.picker.lsp_declarations() end,                        desc = "LSP Declaration" },
            { "<leader>lr",      function() Snacks.picker.lsp_references() end,                          nowait = true,                       desc = "LSP References" },
            { "<leader>li",      function() Snacks.picker.lsp_implementations() end,                     desc = "LSP Implementation" },
            { "<leader>lt",      function() Snacks.picker.lsp_type_definitions() end,                    desc = "LSP Type Definition" },
            { "<leader>ls",      function() Snacks.picker.lsp_symbols() end,                             desc = "LSP Symbols" },
            { "<leader>lS",      function() Snacks.picker.lsp_workspace_symbols() end,                   desc = "LSP Workspace Symbols" },
            { "<leader>lai",     function() Snacks.picker.lsp_incoming_calls() end,                      desc = "LSP Incoming Calls" },
            { "<leader>lao",     function() Snacks.picker.lsp_outgoing_calls() end,                      desc = "LSP Outgoing Calls" },
            -- Other
            { "<leader>cR",      function() Snacks.rename.rename_file() end,                             desc = "Rename File" },
            { "<leader>n",       function() Snacks.notifier.show_history() end,                          desc = "Notification history" },
            { "<leader>un",      function() Snacks.notifier.hide() end,                                  desc = "Dismiss All Notifications" },
            { "]]",              function() Snacks.words.jump(vim.v.count1) end,                         desc = "Next Reference",             mode = { "n", "t" } },
            { "[[",              function() Snacks.words.jump(-vim.v.count1) end,                        desc = "Prev Reference",             mode = { "n", "t" } },


            {
                "<leader>p",
                function()
                    Snacks.picker({
                        title = "Projects",
                        finder = "proc",
                        cmd = "ghq",
                        args = { "list", "--full-path" },
                        transform = function(item)
                            item.file = item.text
                            item.dir = true
                        end,
                        confirm = function(picker, item)
                            if item then
                                picker:close()
                                vim.cmd.cd(Snacks.picker.util.dir(item))
                                vim.cmd.enew()
                                vim.cmd.only()
                            end
                        end
                    })
                end,
                desc = "Projects"
            },
        },
    },
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        opts = {
            presets = { command_palette = true },
            views = {
                cmdline_popup = { position = { row = 17.5, col = "50%" } },
                cmdline_popupmenu = {
                    position = { row = 19.5, col = "50%" },
                    border = { style = { "├", "─", "┤", "│", "╯", "─", "╰", "│" } },
                },
            },
            lsp = {
                override = {
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                    ["cmp.entry.get_documentation"] = true, -- requires hrsh7th/nvim-cmp
                },
            },

            routes = {
                { view = "popup", filter = { event = "msg_show", cmdline = "Git status.*" }, },
                { view = "popup", filter = { event = "msg_show", cmdline = "G status.*" }, },
                { view = "mini",  filter = { event = "msg_show", cmdline = "Git .*" }, },
                { view = "mini",  filter = { event = "msg_show", cmdline = "G .*" }, },
                { view = "mini",  filter = { event = "msg_show", cmdline = ".*fugitive#.*" }, },
                { view = "popup", filter = { event = "msg_show", min_height = 2 }, },
            },
            -- format = { notify = { "{level} ", "{event}", "{kind}", "{cmdline} ", "{title} ", "{message}", } },
        },
        dependencies = {
            "MunifTanjim/nui.nvim",
        },
    },
    {
        'folke/trouble.nvim',
        opts = {
            auto_close = true,
            preview = {
                type = "float",
                relative = "editor",
                border = "rounded",
                position = { 0, -2 },
                size = { width = 0.3, height = 0.7 },
                zindex = 200,
            },
            win = { type = "split", size = 0.3, },
            modes = {
                lsp_base = { focus = true },
            },
        },
        cmd = "Trouble",
        keys = {
            { "<leader>xx",   "<cmd>Trouble diagnostics toggle<cr>",              desc = "Diagnostics", },
            { "<leader>xX",   "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics/Buffer", },
            { "<leader>xl",   "<cmd>Trouble loclist toggle<cr>",                  desc = "Location List", },
            { "<leader>xq",   "<cmd>Trouble qflist toggle<cr>",                   desc = "Quickfix List", },
            { "<leader>lld",  "<cmd>Trouble lsp_definitions toggle<cr>",          desc = "LSP Definition List", },
            { "<leader>llD",  "<cmd>Trouble lsp_declarations toggle<cr>",         desc = "LSP Declaration List", },
            { "<leader>llr",  "<cmd>Trouble lsp_references toggle<cr>",           desc = "LSP Reference List", },
            { "<leader>lli",  "<cmd>Trouble lsp_implementations toggle<cr>",      desc = "LSP Implementation List", },
            { "<leader>llt",  "<cmd>Trouble lsp_type_definitions toggle<cr>",     desc = "LSP Type Definition List", },
            { "<leader>lls",  "<cmd>Trouble lsp_document_symbols toggle<cr>",     desc = "LSP Symbol List", },
            { "<leader>llai", "<cmd>Trouble lsp_incoming_calls toggle<cr>",       desc = "LSP Incoming Call List" },
            { "<leader>llao", "<cmd>Trouble lsp_outgoing_calls toggle<cr>",       desc = "LSP Outgoing Call List" },
        },
    },
    {
        "rachartier/tiny-inline-diagnostic.nvim",
        event = "VeryLazy",
        priority = 1000,
        opts = {
            preset = "classic",
            transparent_bg = true,
            options = {
                use_icons_from_diagnostic = true,
                show_source = { enabled = true },
                multilines = {
                    enabled = true,
                    always_show = true,
                },
            },
        },
        config = function(_, opts)
            require("tiny-inline-diagnostic").setup(opts)
            vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
        end,
    },
    {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim", },
        opts = {},
        event = "BufReadPre",
        keys = {
            { "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "TODO", },
        },
    },
    {
        'nvim-treesitter/nvim-treesitter-context',
        opts = { max_lines = 1 },
    },
    { "meznaric/key-analyzer.nvim", opts = {}, cmd = { "KeyAnalyzer" } },
}
