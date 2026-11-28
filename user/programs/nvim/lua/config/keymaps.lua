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

-- CodeCompanion
map({ "n", "v" }, "<leader>cc", "<cmd>CodeCompanionChat Toggle<CR>", { desc = "CodeCompanion: toggle chat" })
map("n", "<leader>cn", "<cmd>CodeCompanionChat<CR>", { desc = "CodeCompanion: new chat" })
map({ "n", "v" }, "<leader>cA", "<cmd>CodeCompanionActions<CR>", { desc = "CodeCompanion: actions palette" })

-- Visual mode mappings use `:` (not <cmd>) so Neovim adds the `'<,'>` range.
map("n", "<leader>ci", "<cmd>CodeCompanion<CR>", { desc = "CodeCompanion: inline prompt" })
map("v", "<leader>ci", ":CodeCompanion<CR>", { desc = "CodeCompanion: inline prompt on selection" })
map("v", "<leader>cs", ":CodeCompanion<CR>", { desc = "CodeCompanion: inline prompt on selection" })
map("v", "<leader>c+", ":CodeCompanionChat Add<CR>", { desc = "CodeCompanion: add selection to chat" })
map("v", "<leader>cx", ":CodeCompanion /complete<CR>", { desc = "CodeCompanion: complete function" })

map("n", "<leader>cr", "<cmd>CodeCompanionCodeReview<CR>", { desc = "CodeCompanion: code review" })
map("n", "<leader>cm", "<cmd>checkhealth codecompanion<CR>", { desc = "CodeCompanion: health check" })
