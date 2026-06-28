{ lib, ... }:
{
  flake.homeManagerModules.monitors = { config, ... }:
  {
    options.monitors = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          name = lib.mkOption {
            type = lib.types.str;
            description = "Monitor output name (e.g., DP-1, HDMI-A-1, eDP-1)";
            example = "DP-1";
          };

          primary = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Whether this is the primary monitor";
          };

          width = lib.mkOption {
            type = lib.types.int;
            description = "Horizontal resolution in pixels";
            example = 1920;
          };

          height = lib.mkOption {
            type = lib.types.int;
            description = "Vertical resolution in pixels";
            example = 1080;
          };

          refreshRate = lib.mkOption {
            type = lib.types.either lib.types.int lib.types.float;
            default = 60;
            description = "Refresh rate in Hz";
          };

          x = lib.mkOption {
            type = lib.types.int;
            default = 0;
            description = "X position in the combined display layout";
          };

          y = lib.mkOption {
            type = lib.types.int;
            default = 0;
            description = "Y position in the combined display layout";
          };

          scale = lib.mkOption {
            type = lib.types.number;
            default = 1.0;
            description = "Display scaling factor (1.0 = 100%)";
          };

          transform = lib.mkOption {
            type = lib.types.int;
            default = 0;
            description = "Display rotation (0=normal, 1=90°, 2=180°, 3=270°)";
          };

          enabled = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Whether the monitor is enabled";
          };

          hdr = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Enable HDR (High Dynamic Range)";
          };

          vrr = lib.mkOption {
            type = lib.types.either lib.types.bool (lib.types.enum [ "on-demand" ]);
            default = false;
            description = "Variable Refresh Rate (true/false or \"on-demand\")";
          };
        };
      });
      default = [ ];
      description = "List of monitor configurations";
    };

    config.assertions = [
      {
        assertion = (lib.length config.monitors == 0) || (lib.length (lib.filter (m: m.primary) config.monitors) == 1);
        message = "Exactly one monitor must be set as primary when monitors are defined.";
      }
    ];
  };
}
