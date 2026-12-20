{
  description = "All in Nix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-26.11";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-raspberrypi = {
      url = "github:nvmd/nixos-raspberrypi/main";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix-stable = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote-stable = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database-stable = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix-stable = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mangowm-stable = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    plasma-manager-stable = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs-stable";
      inputs.home-manager.follows = "home-manager-stable";
    };

    nixvim.url = "github:nix-community/nixvim";
    nixvim-stable.url = "github:nix-community/nixvim/nixos-26.11";

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix-stable = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      treefmt-nix,
      ...
    }:
    let
      inherit (self) outputs;
      inherit (builtins)
        attrNames
        filter
        pathExists
        readDir
        ;
      inherit (nixpkgs) lib;
      inherit (lib)
        concatMapAttrs
        concatMapStringsSep
        filterAttrs
        genAttrs
        mapAttrs
        mapAttrs'
        nameValuePair
        optional
        ;

      forAllSystems = genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];

      channels = {
        unstable = {
          inherit nixpkgs;
          inherit (inputs) home-manager;
        };
        stable = {
          nixpkgs = inputs.nixpkgs-stable;
          home-manager = inputs.home-manager-stable;
        };
      };

      subdirectories = path: attrNames (filterAttrs (_: type: type == "directory") (readDir path));
      existingModules = filter pathExists;

      readHost =
        dir:
        let
          path = ./hosts + "/${dir}";
          usersPath = path + "/users";
          meta = {
            hostname = dir;
            systemBuilder = "nixpkgs";
            flake = null;
          }
          // import (path + "/meta.nix");
          channel = channels.${meta.channel};
          mylib = import ./lib { inherit (channel.nixpkgs) lib; };
        in
        {
          inherit path meta channel;
          users = if pathExists usersPath then subdirectories usersPath else [ ];
          specialArgs = {
            inherit
              inputs
              outputs
              mylib
              meta
              ;
          };
          nixpkgsConfig = {
            overlays = import ./overlays { inherit inputs mylib; };
            config.allowUnfree = meta.allowUnfree;
          };
        };

      # Keep directory paths independent of output names
      hostDirs = filter (dir: pathExists (./hosts + "/${dir}/meta.nix")) (subdirectories ./hosts);
      hostsByName = builtins.groupBy (host: host.meta.hostname) (map readHost hostDirs);
      hosts = mapAttrs (
        hostname: matches:
        if builtins.length matches == 1 then
          builtins.head matches
        else
          throw "Duplicate hostname '${hostname}' in ${
            concatMapStringsSep ", " (host: baseNameOf host.path) matches
          }"
      ) hostsByName;

      # Standalone Home Manager also needs osConfig
      systemHosts = filterAttrs (
        _: host:
        builtins.elem host.meta.platform [
          "nixos"
          "home-manager"
        ]
      ) hosts;
      homeHosts = filterAttrs (_: host: host.meta.platform == "home-manager") hosts;
      homeUsers = concatMapAttrs (
        hostname: host:
        builtins.listToAttrs (
          map (username: nameValuePair "${username}@${hostname}" { inherit host username; }) host.users
        )
      ) homeHosts;

      userModules = host: username: existingModules [ (host.path + "/users/${username}/options.nix") ];

      mkUser = host: username: {
        home = {
          inherit username;
          homeDirectory = "/home/${username}";
          inherit (host.meta) stateVersion;
        };
        programs.home-manager.enable = true;
      };

      mkSystem =
        hostname: host:
        let
          inherit (host)
            path
            meta
            channel
            specialArgs
            ;
          builders = {
            nixpkgs = channel.nixpkgs.lib.nixosSystem;
            nixos-raspberrypi =
              args: inputs.nixos-raspberrypi.lib.nixosSystem (args // { inherit (channel) nixpkgs; });
          };
          build =
            builders.${meta.systemBuilder}
              or (throw "Unknown systemBuilder '${meta.systemBuilder}' for host '${hostname}'");
        in
        build {
          inherit (meta) system;
          inherit specialArgs;
          modules = [
            { nixpkgs = host.nixpkgsConfig; }
            { system.stateVersion = meta.stateVersion; }
            ./modules/core
            channel.home-manager.nixosModules.home-manager
          ]
          ++ existingModules [
            (path + "/imports.nix")
            (path + "/options.nix")
            (path + "/hardware-configuration.nix")
          ]
          ++ optional (meta.platform == "nixos") {
            home-manager = {
              extraSpecialArgs = specialArgs;
              users = genAttrs host.users (
                username: mkUser host username // { imports = userModules host username; }
              );
            };
          };
        };

      mkHome =
        _:
        { host, username }:
        let
          inherit (host) meta channel;
        in
        channel.home-manager.lib.homeManagerConfiguration {
          pkgs = import channel.nixpkgs (host.nixpkgsConfig // { inherit (meta) system; });
          extraSpecialArgs = host.specialArgs // {
            meta = meta // {
              inherit username;
            };
            osConfig = self.nixosConfigurations.${meta.hostname}.config;
          };
          modules = [
            ./modules/core
            (mkUser host username)
          ]
          ++ existingModules [ (host.path + "/imports.nix") ]
          ++ userModules host username;
        };

      treefmt = forAllSystems (
        system:
        (treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
          projectRootFile = "flake.nix";
          programs = {
            nixfmt.enable = true;
            prettier.enable = true;
            shfmt.enable = true;
            stylua.enable = true;
            taplo.enable = true;
            just.enable = true;
          };
          settings = {
            excludes = [
              "**/secrets.yaml"
              "**/package-lock.json"
            ];
            formatter.prettier.includes = [ ".jsonc" ];
          };
        }).config.build
      );
    in
    {
      nixosConfigurations = mapAttrs mkSystem systemHosts;
      homeConfigurations = mapAttrs mkHome homeUsers;

      devShells = forAllSystems (
        system:
        let
          mylib = import ./lib { inherit lib; };
          pkgs = import nixpkgs {
            inherit system;
            overlays = import ./overlays { inherit inputs mylib; };
          };
        in
        import ./dev-shells { inherit pkgs; }
      );

      formatter = forAllSystems (system: treefmt.${system}.wrapper);

      checks = forAllSystems (
        system:
        let
          systems = filterAttrs (
            _: host: host.meta.platform == "nixos" && host.meta.system == system
          ) systemHosts;
          homes = filterAttrs (_: user: user.host.meta.system == system) homeUsers;
        in
        mapAttrs' (
          name: _:
          nameValuePair "nixosConfigurations:${name}"
            self.nixosConfigurations.${name}.config.system.build.toplevel
        ) systems
        // mapAttrs' (
          name: _:
          nameValuePair "homeConfigurations:${name}" self.homeConfigurations.${name}.activationPackage
        ) homes
        // {
          formatting = treefmt.${system}.check self;
        }
      );
    };
}
