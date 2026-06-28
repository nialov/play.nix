# Gamescope utility functions (no lib extension)
#
# Usage:
#   playLib = import ./lib { inherit lib; };
#
{ lib }:
let
  monitorLib = (import ./monitors.nix { inherit lib; }).monitors;
in
{
  # Re-export monitor utilities
  monitors = monitorLib;

  gamescope = {
    # Convert Nix attrs to gamescope CLI arguments
    toCliArgs =
      attrs:
      let
        argToString =
          name: value:
          if builtins.isBool value then if value then "--${name}" else "" else "--${name} ${toString value}";
        nonEmptyArgs = lib.filter (s: s != "") (lib.mapAttrsToList argToString attrs);
      in
      lib.concatStringsSep " " nonEmptyArgs;

    # Convert Nix attrs to fish 'set -x' commands
    toEnvCommands =
      attrs:
      lib.concatStringsSep "\n" (
        lib.mapAttrsToList (name: value: "set -x ${name} '${toString value}'") attrs
      );

    # Ensure value is integer, ceiling floats
    toInt = value: if builtins.isInt value then value else builtins.ceil value;

    # Get monitor defaults for gamescope (uppercase convention)
    getMonitorDefaults =
      monitors:
      let
        defaults = monitorLib.getDefaults monitors;
      in
        {
          WIDTH = defaults.width;
          HEIGHT = defaults.height;
          REFRESH_RATE = defaults.refreshRate;
          VRR = defaults.vrr;
          HDR = defaults.hdr;
        };
  };
}
