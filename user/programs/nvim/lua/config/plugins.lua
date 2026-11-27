-- Runs every plugin's setup in a fixed order.
--
-- Nix only puts plugins on runtimepath; nothing calls `.setup()` for us.
-- Order matters: colorscheme must be applied early, and blink-cmp must be
-- ready before config/lsp.lua reads its LSP capabilities.

local function setup(module, opts)
  local ok, plugin = pcall(require, module)
  if not ok then
    vim.notify(("plugin %q is missing from runtimepath"):format(module), vim.log.levels.ERROR)
    return
  end
  if opts ~= false and type(plugin.setup) == "function" then
    plugin.setup(opts or {})
  end
end

-- Colorscheme first, so everything drawn afterwards uses it.
setup("catppuccin")
vim.cmd.colorscheme("catppuccin")

setup("which-key")
setup("telescope")
setup("render-markdown", { file_types = { "markdown", "codecompanion" } })
setup("nvim-surround")
setup("neo-tree", { filesystem = { use_libuv_file_watcher = true } })
setup("multicursor-nvim")
setup("mini.bracketed")
setup("gitsigns")
setup("codecompanion", {
  strategies = {
    chat = { adapter = "opencode" },
    inline = { adapter = "opencode" },
  },
  adapters = {
    opencode = function()
      return require("codecompanion.adapters").extend("openai_compatible", {
        name = "opencode",
        env = {
          url = "https://api.engy.ai/v1",
          api_key = "OPENCODE_API_KEY",
        },
        schema = {
          model = { default = "deepseek-v4.1-flash" },
        },
      })
    end,
  },
})
setup("bufferline")
setup("blink-cmp")
setup("auto-reload")

setup("mini.basics", { mappings = { windows = true }, options = { extra_ui = true, move_with_alt = true } })

setup("lualine", {
  sections = {
    lualine_x = {
      { "%S", icon = "󰘳", padding = 1 },
      "encoding",
      "fileformat",
      "filetype",
    },
  },
})

-- Plugins without a setup() function of their own.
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
