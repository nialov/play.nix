{
  description = "Gamescope wrapper utilities for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      lib = nixpkgs.lib.extend (import ./lib);
    in
    {
      inherit lib;

      nixosModules = {
        play = import ./modules/nixos self;
        default = self.nixosModules.play;
      };

      homeManagerModules = {
        play = import ./modules/home {
          inherit lib;
          flake = self;
        };
        default = self.homeManagerModules.play;
      };
    };
}
