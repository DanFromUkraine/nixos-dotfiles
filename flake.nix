{
  description = "NixOS config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    avante-nvim = {
      url = "github:avante-corp/avante.nvim";
      inputs.nixpkgs.follows = "avante-nixpkgs";
    };
    avante-nixpkgs.url = "github:NixOS/nixpkgs/0bb2eedc20e4739f29e8045034f2828ad7054f8f";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    freesmlauncher = {
      url = "github:FreesmTeam/FreesmLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hide-me = {
      url = "path:./derivations/hide.me";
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
