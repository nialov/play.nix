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
        play-nix.nixosModules.play
      ];
    };
  };
}
```

For Home Manager modules, ensure `inputs` is available:

```nix
{
  imports = [ inputs.play-nix.homeManagerModules.play ];
}
```

## Configuration

### NixOS

```nix
play.amd.enable = true;  # AMD GPU optimization with LACT
```

### Home Manager

```nix
{
  config,
  osConfig,
  lib,
  pkgs,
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

    # Global defaults (can be overridden per-wrapper)
    defaultHDR = null;      # null = auto-detect monitor HDR
    defaultWSI = true;
    defaultSystemd = false;

    # Optional: override base gamescope options
    baseOptions."fsr-upscaling" = true;
  };

  play.wrappers = {
    steam-gamescope = {
      enable = true;
      command = "${lib.getExe osConfig.programs.steam.package} -bigpicture -tenfoot";
      useHDR = true;
      useSystemd = true;
      extraOptions."steam" = true;
    };

    heroic-gamescope = {
      enable = true;
      package = pkgs.heroic;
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

### Using gamescope_git from chaotic/nyx

Add nyx input and use `gamescope_git`:

```nix
{
  inputs = {
    play-nix.url = "github:yourusername/play.nix";
    nyx.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs = { play-nix, nyx, ... }: {
    # In your home-manager config:
    play.gamescoperun = {
      enable = true;
      gamescopePackage = nyx.packages.${pkgs.system}.gamescope_git;
      gamescopeWsiPackage = nyx.packages.${pkgs.system}.gamescope_git.wsi;
    };
  };
}
```

## Requirements

- NixOS with Home Manager (as NixOS module)
- Wayland desktop
- Fish shell (used internally by wrappers)
