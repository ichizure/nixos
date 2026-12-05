{ inputs, ... }:
let
  inherit (inputs.settings) username;
in
{
  imports = [ ../modules/rename-user.nix ];

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    linger = true;
  };

  home-manager.users.${username} =
    {
      config,
      osConfig,
      lib,
      pkgs,
      inputs,
      ...
    }:
    let
      dotfile = config.lib.dotfiles.mkSymlink;
      hyprland = osConfig.modules.graphical == "hyprland";
    in
    {
      home.stateVersion = "26.05";

      programs.ghostty.enable = true;

      imports = [
        ../home-modules
        inputs.rex.homeManagerModules.default
      ];

      services.rex = {
        enable = true;
        tailscale = {
          enable = true;
          hostname = "ryu";
        };
      };

      home-modules.xdg.tidyUserDirs = hyprland;

      home-modules.editors.emacs.enable = true;
      home-modules.editors.neovim.enable = true;

      home-modules.languages.agda.enable = true;
      home-modules.languages.dafny.enable = true;
      # home-modules.languages.haskell.enable = false;
      home-modules.languages.lean.enable = true;
      home-modules.languages.lua.enable = true;
      home-modules.languages.nix.enable = true;
      home-modules.languages.ocaml.enable = true;
      home-modules.languages.python.enable = true;
      home-modules.languages.rust.enable = true;
      home-modules.languages.typescript.enable = true;
      home-modules.languages.uiua.enable = true;
      home-modules.languages.qml.enable = hyprland;

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          # Only offer keys you configured, never every key in the agent.
          # No IdentityFile here: a key offered to every server lets any of
          # them match it against github.com/<user>.keys.
          IdentitiesOnly = true;

          # Private keys live in 1Password; its agent signs on request.
          IdentityAgent = "~/.1password/agent.sock";

          # Never hand your agent or display to remote machines by default.
          ForwardAgent = false;
          ForwardX11 = false;

          # Host key verification.
          StrictHostKeyChecking = "ask";
          HashKnownHosts = true;
          UpdateHostKeys = true;

          # Prefer keys; avoid password prompts against unexpected servers.
          PreferredAuthentications = "publickey";

          # Survive NAT/Wi-Fi idle drops.
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
        };

        # No GitHub key here either: git picks one per repo (see programs.git
        # below), including when Nix fetches the private flake inputs.
      };

      # Which 1Password vaults the SSH agent serves keys from. Once this file
      # exists, only the vaults listed here are used (not Personal/Private).
      xdg.configFile."1Password/ssh/agent.toml".text = ''
        [[ssh-keys]]
        vault = "Dev"
      '';

      # No global identity: every repo sets user.name/user.email in its own
      # .git/config, and git refuses to commit where none is set.
      # Per-account rules (includeIf by remote URL) live in a private file
      # outside this repo, so account names never end up here. They also set
      # core.sshCommand, which picks the SSH key from 1Password for that
      # account. Git skips the include if the file is missing, and then the
      # private flake inputs can't be fetched.
      programs.git = {
        enable = true;
        settings.user.useConfigOnly = true;
        includes = [ { path = "~/.config/git/accounts"; } ];
      };

      programs.bash.enable = true;
      programs.starship.enable = true;

      programs.bat.enable = true;
      programs.eza.enable = true;
      programs.fd.enable = true;
      programs.fzf.enable = true;
      programs.ripgrep.enable = true;
      programs.zoxide.enable = true;

      programs.firefox.enable = true;
      programs.thunderbird.enable = true;

      home.packages = with pkgs; [
        antigravity-cli
        claude-code
        jujutsu
        nushell
        wl-clipboard
      ];

      fonts.fontconfig.enable = true;

      xdg.configFile."emacs".source = dotfile "emacs";
      xdg.configFile."ghostty".source = dotfile "ghostty";
      xdg.configFile."nushell".source = dotfile "nushell";
      xdg.configFile."nvim".source = dotfile "nvim";
      xdg.configFile."starship.toml".source = dotfile "starship.toml";

      xdg.configFile."hypr" = lib.mkIf hyprland {
        source = dotfile "hypr";
      };
    };
}
