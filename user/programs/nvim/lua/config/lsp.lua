-- LSP setup for Neovim 0.11+ (vim.lsp.config / vim.lsp.enable).
-- Server definitions come from nvim-lspconfig (its runtime `lsp/*.lua` files);
-- server binaries come from programs.neovim.extraPackages in index.nix.
--
-- blink.cmp registers its LSP capabilities for every server via
-- vim.lsp.config("*"), so there is no need to copy them per server here.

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

-- nvim-lspconfig already sets filetypes = { "arduino" } and a root_dir that
-- looks for *.ino, so this server no longer starts in every buffer.
vim.lsp.config("arduino_language_server", {
  cmd = {
    "arduino-language-server",
    "-cli",
    "arduino-cli",
    "-clangd",
    "clangd",
    "-fqbn",
    "arduino:renesas_uno:unor4wifi",
  },
})

-- Use the git flake rather than the plain path: a path flake copies the whole
-- directory (including ignored submodules and secrets) into the Nix store and
-- can fail on root-owned files in submodules/.
local flake = "git+file:///home/linkava/nixos-config"

vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      formatting = { command = { "nixfmt" } },
      nixpkgs = { expr = '(builtins.getFlake "' .. flake .. '").inputs.nixpkgs.legacyPackages.x86_64-linux' },
      options = {
        nixos = { expr = '(builtins.getFlake "' .. flake .. '").nixosConfigurations.linkava.options' },
        -- No homeConfigurations output exists in this flake. Add one to
        -- flake.nix first if Home Manager option completion is needed.
      },
    },
  },
})

vim.lsp.enable(enable)
