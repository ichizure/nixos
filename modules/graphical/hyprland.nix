{ lib, config, pkgs, ... }:
{
  config = lib.mkIf (config.modules.graphical == "hyprland" ) {
    programs.hyprland.enable = true;

    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    environment.systemPackages = with pkgs; [
      brightnessctl
      dbus
      grim
      playerctl
      slurp
    ];

    systemd.user.targets.hyprland-session = {
      description = "Hyprland compositor session";
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
      # Logging out ends the graphical session, even if the user manager
      # outlives it (a quick re-login).
      unitConfig.PropagatesStopTo = [ "graphical-session.target" ];
    };

    systemd.user.services.hyprpolkitagent = {
      description = "Hyprland polkit authentication agent";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
        Restart = "on-failure";
        RestartSec = 1;
      };
    };
  };
}
