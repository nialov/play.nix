{ lib, config, ... }:
{
  options.flake.nixosModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
  };

  config.flake.nixosModules = lib.mapAttrs
    (_: v: { imports = [ v ]; })
    (config.flake.modules.nixos or { });
}
