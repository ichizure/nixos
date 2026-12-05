# Renames the login account when `username` changes in the settings flake.
#
# NixOS can't rename users: it would delete the old account and create an
# empty new one. This runs just before that step and renames the account that
# owns the pinned UID instead, so password, files and UID carry over.
#
# usermod refuses while the user is logged in, so this only works at boot:
# change the username, then `nixos-rebuild boot` and reboot.
{ config, pkgs, inputs, ... }:
let
  inherit (inputs.settings) username;
  user = config.users.users.${username};
in
{
  system.activationScripts.renameUser = ''
    IFS=: read -r old _ _ _ _ oldHome _ \
      < <(${pkgs.gawk}/bin/awk -F: '$3 == ${toString user.uid}' /etc/passwd) || true
    if [ -n "$old" ] && [ "$old" != ${username} ]; then
      echo "rename-user: $old -> ${username}"
      rc=0
      ${pkgs.shadow}/bin/usermod -l ${username} -d ${user.home} -m "$old" || rc=$?
      if [ $rc -eq 0 ]; then
        ln -sn ${user.home} "$oldHome"  # keep old paths working
        rm -f "/var/lib/systemd/linger/$old"
      elif [ $rc -eq 8 ]; then
        # Logged in (live switch): stop before `users` deletes the account.
        echo "rename-user: $old is logged in; reboot into this generation to finish" >&2
        exit 1
      else
        # Failed: unlist the old account as declarative so `users` keeps it.
        echo "rename-user: usermod failed ($rc); keeping $old" >&2
        sed -i -E "s/(^| )$old( |$)/\1\2/" /var/lib/nixos/declarative-users
        _localstatus=$rc
      fi
    fi
  '';

  system.activationScripts.users.deps = [ "renameUser" ];
}
