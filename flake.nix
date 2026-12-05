{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    settings.url = "git+ssh://git@github.com/ichizure/settings.git?ref=main";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    assets = {
      url = "git+ssh://git@github.com/ichizure/assets.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mujo = {
      url = "git+ssh://git@github.com/ichizure/mujo.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, settings, ... }@inputs:
    let
      inherit (settings) hostname;
    in
    {
      nixosConfigurations = {
        ${hostname} = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            {
              nixpkgs.overlays = [
                inputs.rust-overlay.overlays.default
                inputs.quickshell.overlays.default
              ];
            }
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
            ./host
            ./home/user.nix
          ];
        };
      };
    };
}
