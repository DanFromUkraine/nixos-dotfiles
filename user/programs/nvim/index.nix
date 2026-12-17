{
  pkgs,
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
      barbar-nvim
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
      # CLI-only mode does not need the bundled Copilot language server.
      (sidekick-nvim.overrideAttrs { runtimeDeps = [ ]; })
      vim-illuminate
      vim-matchup
      nvim-surround
      blink-cmp
      multicursor-nvim
      diffview-plus-nvim

      nvim-treesitter.withAllGrammars
      nvim-lspconfig
      obsidian-nvim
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
      lsof
      markitdown
      emmylua-ls
      zstd
      oniguruma
    ];
  };

  home.file = {
    ".config/nvim/init.lua".source = ./init.lua;
    ".config/nvim/lua".source = ./lua;
  };
}
