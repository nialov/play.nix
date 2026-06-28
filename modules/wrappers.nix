{ lib, config, ... }:
let
  playLib = import ../lib { inherit lib; };
in
{
  flake.modules.homeManager.wrappers = { config, pkgs, ... }:
  let
    cfg = config.play.wrappers;
    inherit (playLib.gamescope) toCliArgs;

    mkWrapper = name: wrapperCfg:
    let
      baseCommand = if wrapperCfg.command != null then wrapperCfg.command else lib.getExe wrapperCfg.package;

      wrapperScript = pkgs.writeScriptBin name ''
        #!${lib.getExe pkgs.fish}

        set -gx WRAPPER_NAME "${name}"
        ${lib.optionalString (wrapperCfg.useHDR != null) ''
          set -gx GAMESCOPE_USE_HDR "${if wrapperCfg.useHDR then "true" else "false"}"
        ''}
        ${lib.optionalString (wrapperCfg.useWSI != null) ''
          set -gx GAMESCOPE_USE_WSI "${if wrapperCfg.useWSI then "true" else "false"}"
        ''}
        ${lib.optionalString (wrapperCfg.useSystemd != null) ''
          set -gx GAMESCOPE_USE_SYSTEMD "${lib.boolToString wrapperCfg.useSystemd}"
        ''}

        ${lib.optionalString (wrapperCfg.environment != { }) (
          let envList = lib.mapAttrsToList (name: value: "${name}=${toString value}") wrapperCfg.environment;
          in ''set -gx GAMESCOPE_WRAPPER_ENV "${lib.concatStringsSep ";" envList}"''
        )}

        exec ${lib.getExe config.play.gamescoperun.package} ${
          lib.optionalString (wrapperCfg.extraOptions != { }) ''-x "${toCliArgs wrapperCfg.extraOptions}"''
        } ${baseCommand} $argv
      '';
    in
      wrapperScript;
  in
  {
    options.play.wrappers = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({ name, ... }: {
        options = {
          enable = lib.mkEnableOption "wrapper for this application";

          package = lib.mkOption {
            type = lib.types.nullOr lib.types.package;
            default = null;
            description = "The package to wrap (used with lib.getExe if command is not specified)";
          };

          command = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            example = "\${lib.getExe osConfig.programs.steam.package} -tenfoot -bigpicture";
            description = "The exact command to execute. Takes precedence over package option.";
          };

          extraOptions = lib.mkOption {
            type = with lib.types; attrsOf (oneOf [ str int bool ]);
            default = { };
            example = { "fsr-upscaling" = true; "force-windows-fullscreen" = true; };
            description = "Additional gamescope options for this wrapper (passed via -x flag).";
          };

          environment = lib.mkOption {
            type = with lib.types; attrsOf (oneOf [ str int ]);
            default = { };
            example = { STEAM_FORCE_DESKTOPUI_SCALING = 1; STEAM_GAMEPADUI = 1; };
            description = "Additional environment variables for this wrapper";
          };

          useSystemd = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable systemd-run for this wrapper. If null, uses global defaultSystemd.";
          };

          useHDR = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable/disable HDR for this wrapper. If null, uses global defaultHDR.";
          };

          useWSI = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable/disable WSI for this wrapper. If null, uses global defaultWSI.";
          };

          wrappedPackage = lib.mkOption {
            type = lib.types.package;
            readOnly = true;
            default = mkWrapper name config.play.wrappers.${name};
            description = "The configured wrapper package";
          };
        };
      }));
      default = { };
      description = "Application wrappers that run through gamescoperun";
    };

    config = {
      home.packages = lib.mapAttrsToList mkWrapper (
        lib.filterAttrs (name: wrapperCfg: wrapperCfg.enable) cfg
      );

      play.gamescoperun.enable = lib.mkIf (
        lib.length (lib.attrNames (lib.filterAttrs (name: wrapperCfg: wrapperCfg.enable) cfg)) > 0
      ) true;

      assertions = lib.mapAttrsToList (name: wrapperCfg: {
        assertion = wrapperCfg.enable -> (wrapperCfg.command != null || wrapperCfg.package != null);
        message = "play.wrappers.${name}: Either 'command' or 'package' must be specified when enabled";
      }) cfg;
    };
  };
}
