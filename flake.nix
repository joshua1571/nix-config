{
  description = "JRH NixOS Flake";

  inputs = {
    # Latest stable branch of nixpkgs, used for version rollback
    # The current latest version is 26.11
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-26.11";
    };

    nixpkgs-unstable = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };

    nixvim-unstable = {
      url = "github:nix-community/nixvim";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix-unstable = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Rex terminal multiplexer (Superlogical). Packages the release binary;
    # update with `nix flake update rex`.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    };

  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      agenix,
      ...
    }:
    {
      nixosConfigurations = {
        laptop =
          let
            username = "jrh";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          inputs.nixpkgs-unstable.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/laptop/default.nix
              inputs.agenix-unstable.nixosModules.default
              inputs.home-manager-unstable.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs // { nixvim = inputs.nixvim-unstable; };
                  users = {
                    ${username} = import ./users/${username}/home/laptop.nix;
                    jrhassistant = import ./users/jrhassistant/home.nix;
                  };
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };

        desktop =
          let
            username = "jrh";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/desktop/default.nix
              agenix.nixosModules.default
              home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs;
                  users = {
                    ${username} = import ./users/${username}/home/desktop.nix;
                    jrhassistant = import ./users/jrhassistant/home.nix;
                  };
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };

        server =
          let
            username = "jrh";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/server/default.nix
              agenix.nixosModules.default
              home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs;
                  users = {
                    ${username} = import ./users/${username}/home/server.nix;
                    jrhassistant = import ./users/jrhassistant/home.nix;
                  };
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };

        admin =
          let
            # No personal `jrh` account here; agents log in as jrhassistant.
            username = "jrhassistant";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/admin/default.nix
              agenix.nixosModules.default
              home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs;
                  users.jrhassistant = import ./users/jrhassistant/home.nix;
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };

        node1 =
          let
            # No personal `jrh` account here; agents log in as jrhassistant.
            username = "jrhassistant";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/node1/default.nix
              agenix.nixosModules.default
              home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs;
                  users.jrhassistant = import ./users/jrhassistant/home.nix;
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };

        node2 =
          let
            # No personal `jrh` account here; agents log in as jrhassistant.
            username = "jrhassistant";
            system = "x86_64-linux";
            specialArgs = {
              inherit system;
              inherit inputs;
              inherit username;
            };
          in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;

            modules = [
              ./hosts/node2/default.nix
              agenix.nixosModules.default
              home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = inputs // specialArgs;
                  users.jrhassistant = import ./users/jrhassistant/home.nix;
                  backupFileExtension = "hm_backup";
                };
              }
            ];
          };
      };
    };
}
