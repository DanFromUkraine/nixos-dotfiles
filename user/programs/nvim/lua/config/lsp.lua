
local enable = {
    "arduino_language_server", "basedpyright", "clangd", "cssls", "emmet_language_server", "eslint", "html", "jsonls",
    "nixd", "tailwindcss", "vtsls", "emmylua_ls"
}

vim.lsp.config("arduino_language_server", {
    cmd = {
        "arduino-language-server",
        "-cli",
        "arduino-cli",
        "-clangd",
        "clangd",
        "-fqbn",
        "arduino:renesas_uno:unor4wifi"
    }
})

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
                nixos = { expr = '(builtins.getFlake "' .. flake .. '").nixosConfigurations.linkava.options' }
            }
        }
    }
})

vim.lsp.config("emmylua_ls", {
    cmd = { "emmylua_ls" },
    filetypes = { "lua" },
    root_markers = { { ".emmyrc.json", ".luarc.json" }, ".git" },
    settings = {
        emmylua = {
            runtime = { version = "LuaJIT" },
            -- `vim` is a Neovim global, not a standard Lua one
            diagnostics = { globals = { "vim" } },
            -- makes emmylua_ls read the `vim.*` type annotations from $VIMRUNTIME
            workspace = { library = { vim.env.VIMRUNTIME } }
        }
    }
})

vim.lsp.enable(enable)
