{
  pkgs,
  inputs,
  ...
}:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;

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
      snacks-nvim
      mini-basics
      mini-bracketed
      render-markdown-nvim
      (inputs.avante-nvim.packages.${pkgs.stdenv.hostPlatform.system}.avante-nvim)
      vim-illuminate
      vim-matchup
      nvim-surround
      blink-cmp
      multicursor-nvim
      gitsigns-nvim

      nvim-treesitter.withAllGrammars
      nvim-lspconfig
      obsidian-nvim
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
      emmylua-ls
    ];
  };

  home.file = {
    ".config/nvim/init.lua".source = ./init.lua;
    ".config/nvim/lua".source = ./lua;
  };
}
