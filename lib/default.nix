# Extend nixpkgs lib with gamescope utilities
#
# Usage:
#   lib = nixpkgs.lib.extend (import ./lib);
#
baseLib:
baseLib.extend (
  final: _: {
    desktop = {
      monitors = (import ./monitors.nix { lib = final; }).monitors;
    };

    gamescope = {
      # Helper to convert Nix attrs to gamescope command-line arguments
      toCliArgs =
        attrs:
        let
          argToString =
            name: value:
            if builtins.isBool value then if value then "--${name}" else "" else "--${name} ${toString value}";

          nonEmptyArgs = final.filter (s: s != "") (final.mapAttrsToList argToString attrs);
        in
        final.concatStringsSep " " nonEmptyArgs;

      # Helper to convert Nix attrs to fish 'set -x' commands
      toEnvCommands =
        attrs:
        final.concatStringsSep "\n" (
          final.mapAttrsToList (name: value: "set -x ${name} '${toString value}'") attrs
        );

      # Ensure a value is an integer, ceiling floats
      toInt = value: if builtins.isInt value then value else builtins.ceil value;

      # Get monitor defaults for gamescope (uppercase convention)
      getMonitorDefaults =
        monitors:
        let
          defaults = final.desktop.monitors.getDefaults monitors;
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
)
