{
  description = "NixOS from Scratch";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
    };
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    rime-cantonese = {
      url = "github:rime/rime-cantonese";
      flake = false;
    };
    rime-loengfan = {
      url = "github:CanCLID/rime-loengfan";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, nix-doom-emacs-unstraightened, ... }@inputs: {
    nixosConfigurations = {

      # Laptop
      laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/laptop/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.ramo = import ./home.nix;
              backupFileExtension = "backup";
            };
          }
        ];
      };

      # Desktop
      desktop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/desktop/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.ramo = import ./home.nix;
              backupFileExtension = "backup";
            };
          }
        ];
      };

    };
  };
}
