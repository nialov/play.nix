# play.nix

> Gamescope wrapper utilities for NixOS.

## Installation

```nix
{
  inputs.play-nix.url = "github:yourusername/play.nix";

  outputs = { play-nix, ... }: {
    nixosConfigurations.yourhost = nixpkgs.lib.nixosSystem {
      modules = [ play-nix.nixosModules.amd ];
    };
  };
}
```

## Usage

```nix
{
  inputs = {
    play-nix.url = "github:yourusername/play.nix";
    nyx.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs = { play-nix, nyx, ... }:
  {
    nixosConfigurations.yourhost = nixpkgs.lib.nixosSystem {
      modules = [
        play-nix.nixosModules.amd

        home-manager.nixosModules.home-manager
        {
          home-manager.sharedModules = [
            play-nix.homeManagerModules.monitors
            play-nix.homeManagerModules.gamescoperun
            play-nix.homeManagerModules.wrappers
          ];

          home-manager.users.youruser = {
            monitors = [{
              name = "DP-1";
              primary = true;
              width = 2560;
              height = 1440;
              refreshRate = 144;
              hdr = true;
              vrr = true;
            }];

            play.gamescoperun = {
              enable = true;
              gamescopePackage = nyx.packages.x86_64-linux.gamescope_git;
            };

            play.wrappers.steam-gamescope = {
              enable = true;
              command = "${pkgs.steam}/bin/steam -bigpicture";
              extraOptions."steam" = true;
            };
          };
        }
      ];
    };
  };
}
```

## Outputs

| Output | Description |
|--------|-------------|
| `nixosModules.amd` | AMD GPU + LACT daemon |
| `homeManagerModules.monitors` | Monitor configuration option |
| `homeManagerModules.gamescoperun` | Gamescope wrapper script |
| `homeManagerModules.wrappers` | Application wrapper generator |

## lib

Exported as `flake.lib`:

```nix
playLib = inputs.play-nix.lib;
inherit (playLib.gamescope) toCliArgs getMonitorDefaults;
inherit (playLib.monitors) getDefaults findPrimary;
```
