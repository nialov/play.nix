{ lib, config, ... }:
{
  options.flake.homeManagerModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
  };

  config.flake.homeManagerModules = lib.mapAttrs
    (_: v: { imports = [ v ]; })
    (config.flake.modules.homeManager or { });
}
