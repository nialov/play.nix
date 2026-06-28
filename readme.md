# play.nix

> Gamescope wrapper utilities for NixOS.

Fork of [TophC7/play.nix](https://github.com/TophC7/play.nix) trimmed to essentials.

## Features

- **Gamescope Integration**: Intelligent wrapper with monitor-aware defaults (HDR, VRR, resolution)
- **Application Wrappers**: Create custom game launchers that run through Gamescope
- **AMD GPU Support**: LACT daemon and performance optimizations
- **Custom Gamescope Builds**: Use gamescope_git from chaotic/nyx or any other package

## Installation

Add to your `flake.nix`:

```nix
{
  inputs.play-nix.url = "github:yourusername/play.nix";

  outputs = { play-nix, ... }: {
    nixosConfigurations.yourhostname = nixpkgs.lib.nixosSystem {
      modules = [
        play-nix.nixosModules.amd
      ];
    };
  };
}
```

For Home Manager modules:

```nix
{
  imports = [ inputs.play-nix.homeManagerModules.gamescoperun ];
}
```

## Configuration

### NixOS

```nix
# AMD GPU optimization with LACT
imports = [ inputs.play-nix.nixosModules.amd ];
```

### Home Manager

```nix
{
  config,
  osConfig,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # Configure monitors for automatic gamescope settings
  monitors = [
    {
      name = "DP-1";
      primary = true;
      width = 2560;
      height = 1440;
      refreshRate = 144;
      hdr = true;
      vrr = true;
    }
  ];

  play.gamescoperun = {
    enable = true;

    # Use gamescope_git from chaotic/nyx
    gamescopePackage = inputs.nyx.packages.${pkgs.system}.gamescope_git;
    gamescopeWsiPackage = inputs.nyx.packages.${pkgs.system}.gamescope_git.wsi;

    # Global defaults
    defaultHDR = null;      # null = auto-detect monitor HDR
    defaultWSI = true;
    defaultSystemd = false;

    baseOptions."fsr-upscaling" = true;
  };

  play.wrappers = {
    steam-gamescope = {
      enable = true;
      command = "${lib.getExe osConfig.programs.steam.package} -bigpicture -tenfoot";
      useHDR = true;
      useSystemd = true;
      extraOptions."steam" = true;
      environment = {
        STEAM_FORCE_DESKTOPUI_SCALING = 1;
        STEAM_GAMEPADUI = 1;
      };
    };

    heroic-gamescope = {
      enable = true;
      package = pkgs.heroic;
      extraOptions."fsr-upscaling" = true;
    };
  };
}
```

## Usage

```bash
# Run through gamescope wrapper
gamescoperun heroic

# With extra options
gamescoperun -x "--fsr-upscaling-sharpness 5" steam

# Environment overrides for single run
GAMESCOPE_USE_HDR=true gamescoperun steam
```

## Module Structure

| Module | Description |
|--------|-------------|
| `nixosModules.amd` | AMD GPU configuration with LACT daemon |
| `homeManagerModules.monitors` | Monitor configuration option |
| `homeManagerModules.gamescoperun` | Gamescope wrapper script |
| `homeManagerModules.wrappers` | Application wrapper generator |

## Requirements

- NixOS with Home Manager (as NixOS module)
- Wayland desktop
- Fish shell (used internally by wrappers)
