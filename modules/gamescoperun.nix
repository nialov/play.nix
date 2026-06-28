{ lib, ... }:
let
  playLib = import ../lib { inherit lib; };
in
{
  flake.homeManagerModules.gamescoperun = { config, pkgs, ... }:
  let
    cfg = config.play.gamescoperun;
    inherit (playLib.gamescope) toCliArgs getMonitorDefaults;

    monitorDefaults = getMonitorDefaults config.monitors;
    inherit (monitorDefaults) WIDTH HEIGHT REFRESH_RATE VRR HDR;

    finalHDR = if cfg.defaultHDR != null then cfg.defaultHDR else HDR;
    finalWSI = cfg.defaultWSI;

    gamescopePackages = {
      gamescope = cfg.gamescopePackage;
      gamescope-wsi = cfg.gamescopeWsiPackage;
    };

    defaultBaseOptions = {
      backend = "sdl";
      fade-out-duration = 200;
      fullscreen = true;
      immediate-flips = true;
      nested-refresh = REFRESH_RATE;
      output-height = HEIGHT;
      output-width = WIDTH;
      rt = true;
    } // lib.optionalAttrs (VRR != false) { adaptive-sync = true; };

    finalBaseOptions = defaultBaseOptions // cfg.baseOptions;

    defaultEnvironment = {
      AMD_VULKAN_ICD = "RADV";
      DISABLE_LAYER_AMD_SWITCHABLE_GRAPHICS_1 = 1;
      DISABLE_LAYER_NV_OPTIMUS_1 = 1;
      GAMESCOPE_WAYLAND_DISPLAY = "gamescope-0";
      PROTON_ADD_CONFIG = "sdlinput,wayland";
      PROTON_ENABLE_WAYLAND = 1;
      RADV_PERFTEST = "aco";
      SDL_VIDEODRIVER = "wayland";
    } // lib.optionalAttrs finalWSI { ENABLE_GAMESCOPE_WSI = 1; }
      // lib.optionalAttrs finalHDR { DXVK_HDR = 1; ENABLE_HDR_WSI = 1; PROTON_ENABLE_HDR = 1; };

    finalEnvironment = defaultEnvironment // cfg.environment;

    allEnvVars = lib.unique (
      lib.attrNames finalEnvironment
      ++ lib.attrNames cfg.environment
      ++ [ "GAMESCOPE_USE_HDR" "GAMESCOPE_USE_WSI" "GAMESCOPE_USE_SYSTEMD" "GAMESCOPE_WRAPPER_ENV" ]
    );

    gamescoperun = pkgs.writeScriptBin "gamescoperun" ''
      #!${lib.getExe pkgs.fish}

      function show_environment
          echo -e "\033[1;36m[gamescoperun]\033[0m Environment:"
          for var in ${lib.concatStringsSep " " allEnvVars}
              if set -q $var
                  set -l value (eval echo \$$var)
                  if test -n "$value"
                      echo -e "    \033[1;33m$var\033[0m=\033[0;35m$value\033[0m"
                  else
                      echo -e "    \033[1;33m$var\033[0m=\033[0;31m(empty)\033[0m"
                  end
              end
          end
      end

      argparse -i 'x/extra-args=' -- $argv
      if test $status -ne 0; exit 1; end

      if set -q GAMESCOPE_WAYLAND_DISPLAY
          echo -e "\033[1;33m[gamescoperun]\033[0m Already in Gamescope session, running directly..."
          exec $argv
      end

      if test (count $argv) -eq 0
          echo "Usage: gamescoperun [-x \"<options>\"] <command>"
          exit 1
      end

      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (name: value: "set -gx ${name} ${lib.escapeShellArg (toString value)}") finalEnvironment
      )}

      if set -q GAMESCOPE_WRAPPER_ENV
          for pair in (string split ';' -- "$GAMESCOPE_WRAPPER_ENV")
              if test -n "$pair"
                  set parts (string split -m 1 '=' -- "$pair")
                  if test (count $parts) -eq 2; set -gx $parts[1] "$parts[2]"; end
              end
          end
      end

      if set -q GAMESCOPE_USE_HDR
          if test "$GAMESCOPE_USE_HDR" = "true"
              set -gx ENABLE_HDR_WSI 1; set -gx DXVK_HDR 1; set -gx PROTON_ENABLE_HDR 1
          else
              set -gx ENABLE_HDR_WSI ""; set -gx DXVK_HDR ""; set -gx PROTON_ENABLE_HDR ""
          end
      end

      if set -q GAMESCOPE_USE_WSI
          if test "$GAMESCOPE_USE_WSI" = "true"; set -gx ENABLE_GAMESCOPE_WSI 1
          else; set -gx ENABLE_GAMESCOPE_WSI ""; end
      end

      set -l final_args ${toCliArgs finalBaseOptions}

      set -l add_hdr_flags false
      if set -q GAMESCOPE_USE_HDR
          if test "$GAMESCOPE_USE_HDR" = "true"; set add_hdr_flags true; end
      else if test "${if finalHDR then "true" else "false"}" = "true"
          set add_hdr_flags true
      end

      if test "$add_hdr_flags" = "true"
          set -a final_args --hdr-enabled --hdr-debug-force-output --hdr-debug-force-support
      end

      if set -q _flag_extra_args
          set -a final_args (string split ' ' -- $_flag_extra_args)
      end

      set -l use_systemd false
      if set -q GAMESCOPE_USE_SYSTEMD
          switch "$GAMESCOPE_USE_SYSTEMD"
              case "1" "true"; set use_systemd true
              case "0" "false"; set use_systemd false
          end
      else if test "${if cfg.defaultSystemd then "true" else "false"}" = "true"
          set use_systemd true
      end

      show_environment

      set -l gamescope_cmd ${lib.getExe gamescopePackages.gamescope}
      set -l child_cmd $argv

      if test "$use_systemd" = "true"
          exec systemd-run --user --quiet --same-dir --service-type=exec --setenv=DISPLAY --setenv=WAYLAND_DISPLAY $gamescope_cmd $final_args -- $child_cmd
      else
          exec $gamescope_cmd $final_args -- $child_cmd
      end
    '';
  in
  {
    options.play.gamescoperun = {
      enable = lib.mkEnableOption "gamescoperun wrapper";

      gamescopePackage = lib.mkOption {
        type = lib.types.package;
        default = pkgs.gamescope;
        description = "Gamescope package";
      };

      gamescopeWsiPackage = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = pkgs.gamescope-wsi or null;
        description = "Gamescope WSI layer package";
      };

      defaultSystemd = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Default systemd-run setting";
      };

      defaultHDR = lib.mkOption {
        type = lib.types.nullOr lib.types.bool;
        default = null;
        description = "Default HDR setting (null = auto-detect from monitor)";
      };

      defaultWSI = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Default WSI setting";
      };

      baseOptions = lib.mkOption {
        type = with lib.types; attrsOf (oneOf [ str int bool ]);
        default = { };
        description = "Base gamescope options";
      };

      environment = lib.mkOption {
        type = with lib.types; attrsOf (oneOf [ str int ]);
        default = { };
        description = "Environment variables";
      };

      package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        default = gamescoperun;
      };
    };

    config = lib.mkIf cfg.enable {
      home.packages = [ cfg.package gamescopePackages.gamescope ]
        ++ lib.optionals (gamescopePackages.gamescope-wsi != null) [ gamescopePackages.gamescope-wsi ];

      assertions = [
        {
          assertion = cfg.enable -> (lib.length config.monitors > 0);
          message = "play.gamescoperun requires monitors configured";
        }
        {
          assertion = cfg.enable -> (lib.length (lib.filter (m: m.primary) config.monitors) == 1);
          message = "play.gamescoperun requires exactly one primary monitor";
        }
      ];
    };
  };
}
