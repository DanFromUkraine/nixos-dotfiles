-- hello
-- Global keymaps.
--
-- vim.keymap.set(mode, keys, action, opts):
--   * string action   -> keys to feed to Neovim (Ex commands need <cmd>...<CR>)
--   * function action -> run Lua
--
-- require(...) inside functions is intentional: lazy-loaded plugins may not
-- be available yet when this file runs.

local map = vim.keymap.set

-- LSP
local function format_buffer()
  local clients = vim.tbl_filter(function(client)
    return client:supports_method("textDocument/formatting")
  end, vim.lsp.get_clients({ bufnr = 0 }))

  if #clients == 0 then
    vim.notify("No LSP client with formatting support", vim.log.levels.WARN)
    return
  end

  vim.lsp.buf.format({
    async = true,
    filter = function(client)
      return client:supports_method("textDocument/formatting")
    end,
  })
end

map("n", "<leader>f", format_buffer, { desc = "Format buffer" })
map("n", "<leader>d", function() vim.diagnostic.open_float() end, { desc = "Line diagnostics" })

-- Buffers
map("n", "<C-j>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<C-k>", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Diagnostics
map("n", "]d", function()
  if vim.diagnostic.jump then
    vim.diagnostic.jump({ count = 1, float = true })
  else
    vim.diagnostic.goto_next({ float = true })
  end
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  if vim.diagnostic.jump then
    vim.diagnostic.jump({ count = -1, float = true })
  else
    vim.diagnostic.goto_prev({ float = true })
  end
end, { desc = "Previous diagnostic" })

-- Git hunks
map("n", "]c", function() require("gitsigns").nav_hunk("next") end, { desc = "Next git hunk" })
map("n", "[c", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous git hunk" })

-- Telescope
map("n", "<leader>tf", function() require("telescope.builtin").find_files() end, { desc = "Telescope: find files" })
map("n", "<leader>tg", function() require("telescope.builtin").live_grep() end, { desc = "Telescope: live grep" })
map("n", "<leader>tw", function() require("telescope.builtin").grep_string() end, { desc = "Telescope: grep word under cursor" })
map("n", "<leader>tb", function() require("telescope.builtin").buffers() end, { desc = "Telescope: buffers" })
map("n", "<leader>tr", function() require("telescope.builtin").resume() end, { desc = "Telescope: resume last picker" })
map("n", "<leader>tt", function() require("telescope.builtin").builtin() end, { desc = "Telescope: pickers" })

