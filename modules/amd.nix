{ lib, ... }:
{
  flake.modules.nixos.amd = { pkgs, config, ... }:
  let
    cfg = config.play.amd;
  in
  {
    options.play.amd.enable = lib.mkEnableOption "AMD GPU configuration with LACT";

    config = lib.mkIf cfg.enable {
      hardware.graphics = {
        enable = lib.mkDefault true;
        enable32Bit = lib.mkDefault true;
      };

      environment.systemPackages = [ pkgs.lact ];

      systemd = {
        packages = [ pkgs.lact ];
        services.lactd.wantedBy = [ "multi-user.target" ];
      };
    };
  };
}
