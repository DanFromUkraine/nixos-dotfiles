{ pkgs, ... }:

{
  home = {
    username = "linkava";
    homeDirectory = "/home/linkava";
    stateVersion = "25.11";
  };

  home.packages = with pkgs; [
    btop
    glow
    yazi
    zip
    iftop
    anki-bin
    chromium
    jetbrains-toolbox
    helix
    nixd
    powertop
    libreoffice-qt
    obsidian
    foliate
    tor-browser
    nodejs
    codex
    pnpm
    lsd
    arduino-ide
    gpu-screen-recorder
    gpu-screen-recorder-gtk
    zed-editor
    pass
     gnupg
    fuzzel
    wtype
    alejandra
  ];


  programs = {

  vscode = {
      enable = true;

      package = pkgs.vscode.fhsWithPackages (ps: with ps; [
        python3
        platformio-core
        gcc
      ]);

      extensions = with pkgs.vscode-extensions; [
        esbenp.prettier-vscode
        platformio.platformio-vscode-ide
        jnoortheen.nix-ide
        ms-vscode-remote.remote-containers
      ];
    };

    git = {
      enable = true;
      settings = {
        user.name = "DanFromUkraine";
        user.email = "ovsannikovdana91@gmail.com";
      };
    };

    firefox.enable = true;

    nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 4d --keep 3";
      flake = "/home/linkava/nixos-config";
    };

    home-manager.enable = true;
  };
}
