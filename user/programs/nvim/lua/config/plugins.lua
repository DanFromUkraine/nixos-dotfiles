require("catppuccin").setup()
vim.cmd.colorscheme("catppuccin")

require("which-key").setup()
require("telescope").setup()
require("render-markdown").setup({ file_types = { "markdown", "codecompanion" } })
require("nvim-surround").setup()
require("neo-tree").setup({ filesystem = { use_libuv_file_watcher = true } })
require("multicursor-nvim").setup()
require("mini.bracketed").setup()
require("gitsigns").setup()

require("codecompanion").setup({
    interactions = {
        chat = { adapter = "opencode" },
        inline = { adapter = "opencode" }
    }
})

require("bufferline").setup()
require("blink-cmp").setup()
require("auto-reload").setup()

require("mini.basics").setup({
    mappings = { windows = true, move_with_alt = true },
    options = { extra_ui = true }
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
    }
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
