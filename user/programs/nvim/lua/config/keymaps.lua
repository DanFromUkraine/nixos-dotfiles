local map = vim.keymap.set

-- LSP
map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, { desc = "Format buffer" })

map("n", "<leader>d", function() vim.diagnostic.open_float() end, { desc = "Line diagnostics" })

-- Sidekick (OpenCode)
map("n", "<leader>aa", function() require("sidekick.cli").toggle({ name = "opencode" }) end, { desc = "Sidekick: toggle OpenCode" })
map("n", "<leader>af", function() require("sidekick.cli").send({ name = "opencode", msg = "{file}" }) end, { desc = "Sidekick: send file" })
map("x", "<leader>as", function() require("sidekick.cli").send({ name = "opencode", msg = "{position}\n\n{selection}" }) end, { desc = "Sidekick: send selection" })

-- Buffers (barbar)
map("n", "<C-j>", "<cmd>BufferPrevious<CR>", { desc = "Barbar: Previous tab" })
map("n", "<C-k>", "<cmd>BufferNext<CR>", { desc = "Barbar: Next tab" })
map("n", "<A-Left>", "<cmd>BufferMovePrevious<CR>", { desc = "Barbar: Move tab left" })
map("n", "<A-Right>", "<cmd>BufferMoveNext<CR>", { desc = "Barbar: Move tab right" })
map("n", "<A-0>", "<cmd>BufferLast<CR>", { desc = "Barbar: Go to last tab" })
for i = 1, 9 do
  map("n", "<A-" .. i .. ">", "<cmd>BufferGoto " .. i .. "<CR>", { desc = "Barbar: Go to tab " .. i })
end
map("n", "<A-p>", "<cmd>BufferPin<CR>", { desc = "Barbar: Pin/unpin tab" })
map("n", "<A-c>", "<cmd>BufferClose!<CR>", { desc = "Barbar: Close tab" })
map("n", "<A-r>", "<cmd>BufferRestore<CR>", { desc = "Barbar: Restore closed tab" })
map("n", "<C-p>", "<cmd>BufferPick<CR>", { desc = "Barbar: Pick tab" })
map("n", "<C-S-p>", "<cmd>BufferPickDelete<CR>", { desc = "Barbar: Pick tab to close" })
map("n", "<leader>bb", "<cmd>BufferOrderByBufferNumber<CR>", { desc = "Barbar: Sort tabs by buffer number" })
map("n", "<leader>bn", "<cmd>BufferOrderByName<CR>", { desc = "Barbar: Sort tabs by name" })
map("n", "<leader>bd", "<cmd>BufferOrderByDirectory<CR>", { desc = "Barbar: Sort tabs by directory" })
map("n", "<leader>bl", "<cmd>BufferOrderByLanguage<CR>", { desc = "Barbar: Sort tabs by language" })
map("n", "<leader>bw", "<cmd>BufferOrderByWindowNumber<CR>", { desc = "Barbar: Sort tabs by window number" })

-- Diffview
map("n", "<leader>dv", "<cmd>DiffviewToggle<CR>", { desc = "Diffview: Toggle" })

-- Telescope
map("n", "<leader>tf", function() require("telescope.builtin").find_files() end, { desc = "Telescope: find files" })
map("n", "<leader>tg", function() require("telescope.builtin").live_grep() end, { desc = "Telescope: live grep" })
map("n", "<leader>tw", function() require("telescope.builtin").grep_string() end, { desc = "Telescope: grep word under cursor" })
map("n", "<leader>tb", function() require("telescope.builtin").buffers() end, { desc = "Telescope: buffers" })
map("n", "<leader>tr", function() require("telescope.builtin").resume() end, { desc = "Telescope: resume last picker" })
map("n", "<leader>tt", function() require("telescope.builtin").builtin() end, { desc = "Telescope: pickers" })
