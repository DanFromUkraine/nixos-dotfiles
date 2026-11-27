-- Neovim entry point.
--
-- Plugins are provided by Nix into runtimepath, so nothing here boots a
-- plugin manager. The directory this file lives in is on runtimepath, so
-- `require("a.b")` resolves to `lua/a/b.lua`.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.misc")
require("config.plugins")
require("config.lsp")
