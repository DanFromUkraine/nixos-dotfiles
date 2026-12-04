require("catppuccin").setup()
vim.cmd.colorscheme("catppuccin")

require("which-key").setup()
require("telescope").setup()
-- The sidebar result window has filetype "markdown.Avante" (compound), not "Avante",
-- so list "markdown" (the first part of the compound filetype) or "markdown.Avante".
require("render-markdown").setup({
    file_types = { "markdown", "markdown.Avante" },
    render = { diff = true }
})
require("nvim-surround").setup()
require("neo-tree").setup({ filesystem = { use_libuv_file_watcher = true } })
require("multicursor-nvim").setup()
require("mini.bracketed").setup()
require("gitsigns").setup()

require("bufferline").setup()
require("blink-cmp").setup()
require("auto-reload").setup()

require("mini.basics").setup({
    mappings = { windows = true, move_with_alt = true },
    options = { extra_ui = true }
})

require("snacks").setup({
    input = { enabled = true },
    picker = { enabled = true }
})

require("avante").setup({
    provider = "opencode",
    mode = "agentic",
    behaviour = {
        auto_set_keymaps = true,
        auto_approve_tool_permissions = false,
        auto_add_current_file = true
    },
    input = {
        provider = "snacks"
    },
    selector = {
        provider = "snacks"
    },
})

-- `sidebar_post_render` runs only when the sidebar is created, not when it is
-- reopened; rerender after every update of the result buffer instead.
vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("user_avante_rendermarkdown", { clear = true }),
    pattern = "AvanteViewBufferUpdated",
    callback = function()
        local sidebar = require("avante").get()
        render_avante_sidebar(sidebar)
    end
})

require("lualine").setup({
    sections = {
        lualine_x = {
            { "%S", icon = "󰘳", padding = 1 },
            "encoding",
            "fileformat",
            "filetype"
        }
    }
})

vim.g.obsidian_default_keymap = false
require("obsidian").setup({
    legacy_commands = false,
    daily_notes = {
        enabled = true,
        folder = "PLANNING/daily",
        template = "PLANNING/template1.md",
        default_tags = { "daily" },
        date_format = "YYYY/MM/DD"
    },
    workspaces = {
        {
            name = "personal",
            path = "~/Documents/main"
        }
    },
    ui = { enable = false }
})
require("illuminate").configure({})

-- Treesitter highlighting for every buffer that has a parser.
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
    callback = function ()
        pcall(vim.treesitter.start)
    end
})

-- `:Nt` is the short alias for `:Neotree`, available once neo-tree loaded.
vim.api.nvim_create_user_command("Nt", "Neotree <args>", { nargs = "*" })
