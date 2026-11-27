-- LSP setup for Neovim 0.11+ (vim.lsp.config / vim.lsp.enable).
-- Server binaries come from programs.neovim.extraPackages in index.nix.

local enable = {
  "arduino_language_server",
  "basedpyright",
  "clangd",
  "cssls",
  "emmet_language_server",
  "eslint",
  "html",
  "jsonls",
  "nixd",
  "tailwindcss",
  "vtsls",
}

local function with_defaults(cfg)
  local base = { capabilities = require("blink-cmp").get_lsp_capabilities() }
  if cfg == nil then
    return base
  end
  return vim.tbl_extend("keep", cfg, base)
end

vim.lsp.config("arduino_language_server", with_defaults({
  cmd = {
    "arduino-language-server",
    "-cli",
    "arduino-cli",
    "-clangd",
    "clangd",
    "-fqbn",
    "arduino:renesas_uno:unor4wifi",
  },
  capabilities = {
    textDocument = { semanticTokens = vim.NIL },
    workspace = { semanticTokens = vim.NIL },
  },
}))

vim.lsp.config("nixd", with_defaults({
  settings = {
    nixd = { formatting = { command = { "nixfmt" } } },
  },
}))

for _, name in ipairs(enable) do
  if name ~= "arduino_language_server" and name ~= "nixd" then
    vim.lsp.config(name, with_defaults({}))
  end
  vim.lsp.enable(name)
end
