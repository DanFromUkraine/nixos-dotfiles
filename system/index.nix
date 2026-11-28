{
  pkgs,
  powerProfile,
  isGame,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./packages.nix
    inputs.noctalia.nixosModules.default
    inputs.hide-me.nixosModules.default
  ];
  system.stateVersion = "25.11";

  users.users = import ./users.nix { inherit pkgs; };
  boot = import ./boot.nix { inherit pkgs; };
  services = import ./services.nix { inherit powerProfile pkgs; };
  programs = import ./sys-programs.nix { inherit isGame pkgs; };

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";


  fonts.packages = with pkgs; [ nerd-fonts.caskaydia-cove ];
  nixpkgs.overlays = [ inputs.hide-me.overlays.default ];

  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  systemd.services.NetworkManager-wait-online.enable = false;

  virtualisation = {
    docker.enable = true;
    libvirtd = {
      enable = true;
      onShutdown = "shutdown";
      qemu.swtpm.enable = true;
    };
  };

  hardware = {
    bluetooth.enable = true;
    asus.battery.chargeUpto = 70;
  };

  networking = {
    hostName = "linkava";
    proxy.noProxy = "127.0.0.1,localhost,internal.domain";
    wireguard.enable = true;
    networkmanager = {
      enable = true;
      wifi.powersave = false;
    };
  };

  zramSwap = {
    enable = true;
    priority = 90;
    algorithm = "zstd";
  };

  security = {
    rtkit.enable = true;
  };
}
