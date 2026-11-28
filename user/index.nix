{
  pkgs,
  inputs,
  config,
  ...
}:
{
  imports = [
    ./desktop-environment.nix
    ./programs/vscode.nix
    ./programs/opencode.nix
    ./programs/nvim/index.nix
    inputs.noctalia.homeModules.default
  ];

  xdg.configFile."niri/config.kdl".force = true;

  fonts.fontconfig.enable = true;

  home = {
    username = "linkava";
    homeDirectory = "/home/linkava";
    stateVersion = "25.11";

    sessionVariables = {
      ENGY_API_KEY = "$(cat ~/nixos-config/secrets/apis/engy)";
    };
  };

  programs = {
    ssh = import ./programs/ssh.nix;
    zsh = import ./programs/zsh.nix;

    yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      keymap.mgr.prepend_keymap = [
        {
          on = [
            "c"
            "y"
          ];
          run = "shell -- [ -f %h ] && wl-copy < %h || true";
          desc = "copy contents of the file";
        }
      ];
    };

    rbw = {
      enable = true;

      settings = {
        email = "const.time.flow@gmail.com";
        pinentry = pkgs.pinentry-gnome3;
      };
    };

    ghostty = {
      enable = true;
      settings = {
        font-family = "VictorMono Nerd Font Mono";
        font-style = "Regular";

        font-size = 14;

        theme = "dark:Catppuccin Frappe,light:Catppuccin Latte";
        cursor-style = "bar";
        keybind = [
          "ctrl+shift+r=prompt_tab_title"
          "ctrl+shift+h=new_split:left"
          "ctrl+shift+j=new_split:down"
          "ctrl+shift+k=new_split:up"
          "ctrl+shift+l=new_split:right"
          "ctrl+alt+key_h=goto_split:left"
          "ctrl+alt+key_j=goto_split:down"
          "ctrl+alt+key_k=goto_split:up"
          "ctrl+alt+key_l=goto_split:right"
        ];
      };
    };

    git = {
      enable = true;

      settings = {
        user.name = "DanFromUkraine";
        user.email = "ovsannikovdana91@gmail.com";
      };
    };

    firefox = {
      enable = true;
      configPath = "${config.xdg.configHome}/mozilla/firefox";
    };

    nh = {
      enable = true;

      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };

      flake = "/home/linkava/nixos-config";
    };
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    home-manager.enable = true;
  };
}
