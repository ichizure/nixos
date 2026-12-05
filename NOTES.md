# Notes

## Order

## Stack

* shutdown button
* autostart quickshell (systemd user unit, recommended) or Hyprland hook — see quickshell-roadmap.md Part 1 "Session startup"
* workspace count is duplicated: `hyprland.lua` binds workspaces 1–3, `quickshell/modules/Workspaces.qml` hardcodes `persistentSlots: 3`. Currently manually synced. Wanted: a shared file/directory in `dotfiles/` both configs read from, so changing the count only requires editing one place.
* workspace icons are defined in the bar: `Workspaces.qml` maps workspace names (`web`, `mail`) to icon names, while the names themselves come from `hypr/browser.lua` and `hypr/mail.lua`. Wanted: define them in a shared file in `dotfiles/` that both Hyprland (Lua) and the bar (QML) read, so adding a workspace only edits one place. Could be the same file as the workspace count above.
* add screensaver
* power profile switcher (Power Saver/Balanced/Performance bar widget via Quickshell's `PowerProfiles`) — needs `services.power-profiles-daemon.enable` in NixOS config (don't combine with TLP, not currently used). See quickshell-roadmap.md Part 2 "Popups".
* notification center: history list reading the `Notifications` singleton (roadmap says `Notifs.list`, but the actual code uses `Notifications` from `services/Notifications.qml`), with clear-all. Needs a trigger (keybind/tray click) decided. See quickshell-roadmap.md Part 2 "Larger panels".
* application launcher: keyboard focus (`WlrLayershell.keyboardFocus`), search, `DesktopEntries`. Needs a trigger (keybind) decided. See quickshell-roadmap.md Part 2 "Larger panels".
* network status widget (`Quickshell.Networking`, NetworkManager backend). See quickshell-roadmap.md Part 2 "Larger panels".
