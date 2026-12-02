{
  pkgs,
  inputs,
  ...
}:

let
  basePackages = with pkgs; [
    anki-bin
    chromium
    libreoffice-qt
    obsidian
    foliate
    localsend
    affine
    qbittorrent
    vlc
    tor-browser
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.freesmlauncher
    file
    sqlite
    ripgrep
    markitdown
    victor-mono
  ];

  programmingTools = with pkgs; [
    podman-compose
    lazygit
    gh
    nodejs
    codex
    pnpm
    lsd
    arduino-ide
    nixfmt
    helix
    nixd
    powertop
    glow
    zip
    distrobox
    platformio
    nmap
    yt-dlp
    clang-tools
    arduino-cli
    iw
    yarn
    lazydocker
    bat
    jq
    nix-prefetch-git
    gcc
    inputs.pwndbg.packages.${pkgs.stdenv.hostPlatform.system}.default
    (pkgs.python3.withPackages (python-pkgs: [
    ]))
    umu-launcher
    msitools
    wineWow64Packages.stable
    winetricks
  ];

  systemTools = with pkgs; [
    brightnessctl
    playerctl
    wl-clipboard
    wtype
    rofi
    rofi-rbw
    gamescope
    btop
    zathura
    kdePackages.dolphin
    wiremix
    imagemagick
    hide-me
    scx-loader
    fzf
  ];
in
{
  environment.systemPackages = basePackages ++ programmingTools ++ systemTools;
}
