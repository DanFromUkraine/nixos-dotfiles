-- Global keymaps.
--
-- vim.keymap.set(mode, keys, action, opts):
--   * string action   -> keys to feed to Neovim (Ex commands need <cmd>...<CR>)
--   * function action -> run Lua
--
-- require(...) inside functions is intentional: lazy-loaded plugins may not
-- be available yet when this file runs.

local map = vim.keymap.set

local function call_builtin(mod, field)
  return function()
    local fn = vim[mod] and vim[mod][field]
    if fn then
      return fn()
    end
    vim.notify(("vim.%s.%s is unavailable in this Neovim version"):format(mod, field), vim.log.levels.WARN)
  end
end

-- LSP
map("n", "<leader>f", call_builtin("lsp", "buf.format"), { desc = "Format buffer" })
map("n", "<leader>d", call_builtin("diagnostic", "open_float"), { desc = "Line diagnostics" })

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
map({ "n", "v" }, "<leader>ci", "<cmd>CodeCompanion<CR>", { desc = "CodeCompanion: inline prompt" })

-- Visual mode: do not prefix `:'<,'>`, Neovim adds the range itself.
map("v", "<leader>cs", ":CodeCompanion<CR>", { desc = "CodeCompanion: inline prompt on selection" })
map("v", "<leader>c+", ":CodeCompanionChat Add<CR>", { desc = "CodeCompanion: add selection to chat" })
map("v", "<leader>cx", ":CodeCompanion /complete<CR>", { desc = "CodeCompanion: complete function" })

-- `result` is the flake build output symlink: tracked and ignored, so code
-- review tries to read the nix store directory it points at as a text file.
-- `derivations` and `submodules` are ignored directories that code review
-- would otherwise offer to read as files too.
map(
  "n",
  "<leader>cr",
  "<cmd>CodeCompanionCodeReview override auto_accept={ 'result', 'derivations', 'submodules/**' }<CR>",
  { desc = "CodeCompanion: code review" }
)
map("n", "<leader>cm", "<cmd>checkhealth codecompanion<CR>", { desc = "CodeCompanion: health check" })
