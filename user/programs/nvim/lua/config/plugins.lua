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
    chat = { adapter = "engy" },
    inline = { adapter = "engy" },
  },
  adapters = {
    http = {
      engy = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          name = "engy",
          formatted_name = "Engy",
          env = {
            url = "https://api.engy.ai/v1",
            chat_url = "/chat/completions",
            models_endpoint = "/models",
            api_key = "ENGY_API_KEY",
          },
          schema = {
            model = {
              default = "deepseek-v4.1-flash",
              choices = function(self)
                local openai_compatible = require("codecompanion.adapters.http.openai_compatible")
                local models = openai_compatible.schema.model.choices(self) or {}
                if vim.tbl_isempty(models) then
                  return { "deepseek-v4.1-flash" }
                end
                return models
              end,
            },
            reasoning_effort = {
              order = 2,
              mapping = "parameters",
              type = "string",
              optional = true,
              default = "high", -- або nil, щоб не надсилати і лишити дефолт Engy
              desc = "Engy reasoning effort. none/minimal disable thinking.",
              choices = { "none", "low", "high", "xhigh", "max" },
            },
          },
        })
      end,
    },
  },
})

require("bufferline").setup()
require("blink-cmp").setup()
require("auto-reload").setup()

require("mini.basics").setup({
  mappings = { windows = true, move_with_alt = true },
  options = { extra_ui = true },
})

require("lualine").setup({
  sections = {
    lualine_x = {
      { "%S", icon = "󰘳", padding = 1 },
      "encoding",
      "fileformat",
      "filetype",
    },
  },
})

require("illuminate").configure({})

-- Treesitter highlighting for every buffer that has a parser.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- `:Nt` is the short alias for `:Neotree`, available once neo-tree loaded.
vim.api.nvim_create_user_command("Nt", "Neotree <args>", { nargs = "*" })
