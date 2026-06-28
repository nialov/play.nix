{
  description = "Gamescope wrapper utilities for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    {
      nixosModules = {
        play = import ./modules/nixos self;
        default = self.nixosModules.play;
      };

      homeManagerModules = {
        play = import ./modules/home {
          lib = nixpkgs.lib;
          flake = self;
        };
        default = self.homeManagerModules.play;
      };
    };
}
