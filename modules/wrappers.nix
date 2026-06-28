{ lib, ... }:
let
  playLib = import ../lib { inherit lib; };
in
{
  flake.homeManagerModules.wrappers = { config, pkgs, ... }:
  let
    cfg = config.play.wrappers;
    inherit (playLib.gamescope) toCliArgs;

    mkWrapper = name: wrapperCfg:
    let
      baseCommand = if wrapperCfg.command != null then wrapperCfg.command else lib.getExe wrapperCfg.package;
    in
      pkgs.writeScriptBin name ''
        #!${lib.getExe pkgs.fish}
        set -gx WRAPPER_NAME "${name}"
        ${lib.optionalString (wrapperCfg.useHDR != null) ''set -gx GAMESCOPE_USE_HDR "${if wrapperCfg.useHDR then "true" else "false"}"''}
        ${lib.optionalString (wrapperCfg.useWSI != null) ''set -gx GAMESCOPE_USE_WSI "${if wrapperCfg.useWSI then "true" else "false"}"''}
        ${lib.optionalString (wrapperCfg.useSystemd != null) ''set -gx GAMESCOPE_USE_SYSTEMD "${lib.boolToString wrapperCfg.useSystemd}"''}
        ${lib.optionalString (wrapperCfg.environment != { }) (
          let envList = lib.mapAttrsToList (n: v: "${n}=${toString v}") wrapperCfg.environment;
          in ''set -gx GAMESCOPE_WRAPPER_ENV "${lib.concatStringsSep ";" envList}"''
        )}
        exec ${lib.getExe config.play.gamescoperun.package} ${
          lib.optionalString (wrapperCfg.extraOptions != { }) ''-x "${toCliArgs wrapperCfg.extraOptions}"''
        } ${baseCommand} $argv
      '';
  in
  {
    options.play.wrappers = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({ name, ... }: {
        options = {
          enable = lib.mkEnableOption "wrapper";

          package = lib.mkOption {
            type = lib.types.nullOr lib.types.package;
            default = null;
          };

          command = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };

          extraOptions = lib.mkOption {
            type = with lib.types; attrsOf (oneOf [ str int bool ]);
            default = { };
          };

          environment = lib.mkOption {
            type = with lib.types; attrsOf (oneOf [ str int ]);
            default = { };
          };

          useSystemd = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
          };

          useHDR = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
          };

          useWSI = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
          };

          wrappedPackage = lib.mkOption {
            type = lib.types.package;
            readOnly = true;
            default = mkWrapper name config.play.wrappers.${name};
          };
        };
      }));
      default = { };
    };

    config = {
      home.packages = lib.mapAttrsToList mkWrapper (lib.filterAttrs (_: w: w.enable) cfg);

      play.gamescoperun.enable = lib.mkIf (lib.length (lib.attrNames (lib.filterAttrs (_: w: w.enable) cfg)) > 0) true;

      assertions = lib.mapAttrsToList (name: w: {
        assertion = w.enable -> (w.command != null || w.package != null);
        message = "play.wrappers.${name}: 'command' or 'package' required";
      }) cfg;
    };
  };
}
