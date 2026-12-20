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
    inputs:
    let
      inherit (inputs)
        self
        nixpkgs
        nixpkgs-stable
        home-manager
        home-manager-stable
        treefmt-nix
        ;
      inherit (self) outputs;

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      # Import hosts/<hostname>/meta.nix and inject hostname into the result
      readHostMeta =
        hostname:
        {
          systemBuilder = "nixpkgs";
          flake = null;
        }
        // import (./hosts + "/${hostname}/meta.nix")
        // {
          inherit hostname;
        };

      # All host directory names that contain a meta.nix file
      allHosts = builtins.filter (
        hostname:
        let
          hostDir = ./hosts + "/${hostname}";
        in
        (builtins.readDir ./hosts).${hostname} == "directory" && builtins.pathExists (hostDir + "/meta.nix")
      ) (builtins.attrNames (builtins.readDir ./hosts));

      # Usernames declared under hosts/<hostname>/users
      usersForHost =
        hostPath:
        let
          usersDir = hostPath + "/users";
        in
        if builtins.pathExists usersDir then
          builtins.filter (u: (builtins.readDir usersDir).${u} == "directory") (
            builtins.attrNames (builtins.readDir usersDir)
          )
        else
          [ ];

      # Split hosts by platform
      nixosHosts = builtins.filter (
        h:
        (builtins.elem (readHostMeta h).platform [
          "nixos"
          "home-manager"
        ])
      ) allHosts;
      hmHosts = builtins.filter (h: (readHostMeta h).platform == "home-manager") allHosts;

      # User slots scoped to home-manager-only hosts
      hmUserSlots = nixpkgs.lib.concatLists (
        map (
          hostname:
          let
            hostPath = ./hosts + "/${hostname}";
          in
          map (username: { inherit hostname username; }) (usersForHost hostPath)
        ) hmHosts
      );

      # Select the appropriate nixpkgs, home-manager lib and module by channel
      selectNixpkgs = meta: if meta.channel == "unstable" then nixpkgs else nixpkgs-stable;
      selectHmLib =
        meta: if meta.channel == "unstable" then home-manager.lib else home-manager-stable.lib;
      selectHmModule =
        meta:
        if meta.channel == "unstable" then
          home-manager.nixosModules.home-manager
        else
          home-manager-stable.nixosModules.home-manager;

      coreModulePath = ./modules/core;

      mkTreefmtEval =
        system:
        treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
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
            formatter = {
              prettier.includes = [ ".jsonc" ];
            };
          };
        };

      mkNixosConfig =
        hostname:
        let
          hostPath = ./hosts + "/${hostname}";
          meta = readHostMeta hostname;
          channel = selectNixpkgs meta;
          lib = channel.lib;
          inherit (lib) genAttrs nixosSystem optional;
          mylib = import ./lib { inherit lib; };
          hostUsers = usersForHost hostPath;
          isNixOS = meta.platform == "nixos";
          mkSystem =
            if meta.systemBuilder == "nixos-raspberrypi" then
              args: inputs.nixos-raspberrypi.lib.nixosSystem (args // { nixpkgs = channel; })
            else if meta.systemBuilder == "nixpkgs" then
              nixosSystem
            else
              throw "Unknown systemBuilder '${meta.systemBuilder}' for host '${hostname}'";
        in
        {
          name = hostname;
          value = mkSystem {
            system = meta.system;
            specialArgs = {
              inherit
                inputs
                outputs
                mylib
                meta
                ;
            };
            modules = [
              {
                nixpkgs = {
                  overlays = import ./overlays { inherit inputs mylib; };
                  config.allowUnfree = meta.allowUnfree;
                };
              }
              { system.stateVersion = meta.stateVersion; }
              coreModulePath
              (selectHmModule meta)
            ]
            ++ optional (builtins.pathExists (hostPath + "/imports.nix")) (hostPath + "/imports.nix")
            ++ optional (builtins.pathExists (hostPath + "/options.nix")) (hostPath + "/options.nix")
            ++ optional (builtins.pathExists (hostPath + "/hardware-configuration.nix")) (
              hostPath + "/hardware-configuration.nix"
            )
            ++ optional isNixOS {
              home-manager = {
                users = genAttrs hostUsers (
                  username:
                  let
                    userPath = hostPath + "/users/${username}";
                  in
                  {
                    imports = optional (builtins.pathExists (userPath + "/options.nix")) (userPath + "/options.nix");

                    home = {
                      username = username;
                      homeDirectory = "/home/${username}";
                      stateVersion = meta.stateVersion;
                    };
                    programs.home-manager.enable = true;
                  }
                );
                extraSpecialArgs = {
                  inherit
                    inputs
                    outputs
                    mylib
                    meta
                    ;
                };
              };
            };
          };
        };

      mkHomeConfig =
        { hostname, username }:
        let
          hostPath = ./hosts + "/${hostname}";
          userPath = hostPath + "/users/${username}";
          meta = readHostMeta hostname // {
            inherit username;
          };
          channel = selectNixpkgs meta;
          lib = channel.lib;
          inherit (lib) optional;
          mylib = import ./lib { inherit lib; };
          pkgs = import channel {
            inherit (meta) system;
            overlays = import ./overlays { inherit inputs mylib; };
            config.allowUnfree = meta.allowUnfree;
          };
          osConfig = outputs.nixosConfigurations.${hostname}.config;
        in
        {
          name = "${username}@${hostname}";
          value = (selectHmLib meta).homeManagerConfiguration {
            inherit pkgs;
            extraSpecialArgs = {
              inherit
                inputs
                outputs
                osConfig
                mylib
                meta
                ;
            };
            modules = [
              coreModulePath
              {
                home = {
                  inherit username;
                  homeDirectory = "/home/${username}";
                  stateVersion = meta.stateVersion;
                };
                programs.home-manager.enable = true;
              }
            ]
            ++ optional (builtins.pathExists (hostPath + "/imports.nix")) (hostPath + "/imports.nix")
            ++ optional (builtins.pathExists (userPath + "/options.nix")) (userPath + "/options.nix");
          };
        };

      mkDevShells =
        system:
        let
          mylib = import ./lib { inherit (nixpkgs) lib; };
          pkgs = import nixpkgs {
            inherit system;
            overlays = import ./overlays { inherit inputs mylib; };
          };
        in
        import ./dev-shells { inherit pkgs; };

      mkFormatter = system: (mkTreefmtEval system).config.build.wrapper;

      mkChecks =
        system:
        let
          hostsForSystem = builtins.filter (
            h: (readHostMeta h).system == system && (readHostMeta h).platform == "nixos"
          ) nixosHosts;
          slotsForSystem = builtins.filter (s: (readHostMeta s.hostname).system == system) hmUserSlots;
          treefmtEval = mkTreefmtEval system;
        in
        nixpkgs.lib.listToAttrs (
          map (hostname: {
            name = "nixosConfigurations:${hostname}";
            value = self.nixosConfigurations.${hostname}.config.system.build.toplevel;
          }) hostsForSystem
        )
        // nixpkgs.lib.listToAttrs (
          map (slot: {
            name = "homeConfigurations:${slot.username}@${slot.hostname}";
            value = self.homeConfigurations."${slot.username}@${slot.hostname}".activationPackage;
          }) slotsForSystem
        )
        // {
          formatting = treefmtEval.config.build.check self;
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.listToAttrs (map mkNixosConfig nixosHosts);
      homeConfigurations = nixpkgs.lib.listToAttrs (map mkHomeConfig hmUserSlots);
      devShells = forAllSystems mkDevShells;
      formatter = forAllSystems mkFormatter;
      checks = forAllSystems mkChecks;
    };
}
