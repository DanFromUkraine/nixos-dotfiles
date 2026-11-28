-- Runs every plugin's setup in a fixed order.
--
-- Nix only puts plugins on runtimepath; nothing calls `.setup()` for us.
-- Order matters: the colorscheme must be applied before other UI plugins.

local function setup(module, opts)
  local ok, plugin = pcall(require, module)
  if not ok then
    vim.notify(("plugin %q failed to load: %s"):format(module, plugin), vim.log.levels.ERROR)
    return
  end
  if opts ~= false and type(plugin.setup) == "function" then
    local setup_ok, err = pcall(plugin.setup, opts or {})
    if not setup_ok then
      vim.notify(("plugin %q setup failed: %s"):format(module, err), vim.log.levels.ERROR)
    end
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
-- Engy speaks the OpenAI chat completions API, so talk to it directly.
-- `$ENGY_API_KEY` is set in user/index.nix. The default model is pinned;
-- the `/models` endpoint only fills the model picker.
--
-- Custom adapters must live under `adapters.http` in CodeCompanion v20.
-- A bare `adapters.engy` key is silently ignored, so resolving "engy" falls
-- back to the base `openai_compatible` adapter and its default
-- http://localhost:11434 URL.
setup("codecompanion", {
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
setup("bufferline")
setup("blink-cmp")
setup("auto-reload")

setup("mini.basics", {
  mappings = { windows = true, move_with_alt = true },
  options = { extra_ui = true },
})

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
