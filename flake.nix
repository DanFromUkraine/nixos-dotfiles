{
  description = "NixOS config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pwndbg = {
      url = "github:pwndbg/pwndbg";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iets = {
      url = "github:numtide/iets";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kimi-code = {
      url = "github:noosxe/kimi-code";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    avante-nvim = {
      url = "github:avante-corp/avante.nvim";
      # They still didn't bring support for modern nixpkgs, so we have to follow their line their
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      powerProfile = "performance"; # performance or eco
      isGame = true;
    in
    {
      nixosConfigurations.linkava = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs powerProfile isGame; };

        modules = [
          ./system/index.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs powerProfile isGame; };
            home-manager.users.linkava = import ./user/index.nix;
          }

          inputs.nixos-hardware.nixosModules.asus-battery
        ];
      };
    };
}
