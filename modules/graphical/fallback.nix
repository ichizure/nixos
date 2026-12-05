{ lib, config, pkgs, ... }:
let
  greeter = lib.escapeShellArgs [
    (lib.getExe pkgs.tuigreet)
    "--time"
    "--remember"
    "--remember-session"
    "--cmd" "start-hyprland"
    "--sessions" "/run/current-system/sw/share/wayland-sessions"
  ];
in
{
  config = lib.mkIf (config.modules.graphical == "hyprland") {
    programs.hyprlock.enable = true;
    services.hypridle.enable = true;

    environment.etc."xdg/hypr/hypridle.conf".text = lib.mkDefault ''
      general {
          lock_cmd = pidof hyprlock || hyprlock
          before_sleep_cmd = loginctl lock-session
          inhibit_sleep = 3
      }

      listener {
          timeout = 180
          on-timeout = loginctl lock-session
      }

      listener {
          timeout = 300
          on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
          on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
      }
    '';

    services.greetd = {
      enable = true;
      settings.default_session = {
        command = lib.mkDefault greeter;
        user = lib.mkDefault "greeter";
      };
    };

    systemd.services.greetd.serviceConfig = lib.mapAttrs (_: lib.mkDefault) {
      Type = "idle";
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal";
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = true;
    };
  };
}
