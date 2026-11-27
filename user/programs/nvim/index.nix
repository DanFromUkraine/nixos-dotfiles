{
  pkgs,
  ...
}:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;

    # home-manager writes its own $XDG_CONFIG_HOME/nvim/init.lua whenever
    # initLua is non-empty. It is never empty here: the wrapper always adds a
    # `package.path` block for plugin Lua deps (blink-cmp, plenary, ...).
    # sideloadInitLua keeps that generated content, but loads it through the
    # wrapper instead of writing the file, so our home.file symlink wins.
    sideloadInitLua = true;

    withNodeJs = false;
    withPerl = false;
    withPython3 = false;
    withRuby = false;

    plugins = with pkgs.vimPlugins; [
      catppuccin-nvim
      lualine-nvim
      bufferline-nvim
      neo-tree-nvim
      plenary-nvim
      nui-nvim
      nvim-web-devicons
      telescope-nvim
      which-key-nvim
      mini-basics
      mini-bracketed
      render-markdown-nvim
      vim-illuminate
      vim-matchup
      nvim-surround
      blink-cmp
      multicursor-nvim
      gitsigns-nvim
      codecompanion-nvim
      legendary-nvim
      nvim-treesitter.withAllGrammars
      (pkgs.vimUtils.buildVimPlugin {
        pname = "auto-reload";
        version = "1.0";

        src = pkgs.fetchFromGitHub {
          owner = "ycdzj";
          repo = "auto-reload.nvim";
          rev = "635e63d46bcad9c8dc0b0a8c483209e1f2aae465";
          hash = "sha256-JKKwi7tFIfF1UbD1F75zcurO6cmZPvxAT9i2nP5rQHo=";
        };
      })
    ];

    # arduino-language-server invokes arduino-cli and clangd itself, so they
    # must be visible on PATH, not only in this list.
    extraWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (pkgs.lib.makeBinPath [
        pkgs.arduino-cli
        pkgs.clang-tools
      ])
    ];

    extraPackages = with pkgs; [
      nixd
      nixfmt

      vscode-langservers-extracted
      emmet-language-server
      tailwindcss-language-server

      basedpyright
      vtsls
      clang-tools

      arduino-cli
      arduino-language-server

      git
      markitdown
    ];
  };

  home.file = {
    ".config/nvim/init.lua".source = ./init.lua;
    ".config/nvim/lua".source = ./lua;
  };
}
