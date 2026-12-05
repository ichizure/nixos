{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.home-modules.languages.lean;
in
{
  options.home-modules.languages.lean.enable = lib.mkEnableOption "Lean";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [ elan ];
  };
}
