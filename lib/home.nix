{ lib }:
let
  users = config: config.home-manager.users or { };
  anyUser = pred: config: lib.any pred (lib.attrValues (users config));
in
{
  home = {
    inherit users anyUser;

    userNames = config: builtins.attrNames (users config);
    mapUsers = f: config: lib.mapAttrs f (users config);
    forEachUser = f: config: lib.mapAttrsToList f (users config);
    filterUsers = pred: config: lib.filterAttrs pred (users config);
    allUsers =
      pred: config:
      let
        vals = lib.attrValues (users config);
      in
      vals != [ ] && lib.all pred vals;

    # Check if any Home Manager user enables a program or service
    hasProgram = name: config: anyUser (u: u.programs.${name}.enable or false) config;
    hasService = name: config: anyUser (u: u.services.${name}.enable or false) config;

    # Install a generated Home Manager file as a writable copy on activation
    mkMutableFile =
      {
        config,
        hmLib,
        activationName,
        fileKey,
        targetPath,
        mode ? null,
      }:
      let
        homePrefix = "${config.home.homeDirectory}/";
        target =
          if lib.hasPrefix homePrefix targetPath then
            lib.removePrefix homePrefix targetPath
          else
            throw "mkMutableFile: targetPath must be inside ${config.home.homeDirectory}: ${targetPath}";
        # Store link target outside home directory to prevent backup conflicts
        sourcePath = "${config.xdg.stateHome}/home-manager/mutable-home-files/${target}";
        sourceTarget =
          if lib.hasPrefix homePrefix sourcePath then
            lib.removePrefix homePrefix sourcePath
          else
            throw "mkMutableFile: xdg.stateHome must be inside ${config.home.homeDirectory}: ${config.xdg.stateHome}";
      in
      {
        file."${fileKey}" = {
          force = lib.mkForce true;
          # Override target also defined by xdg.configFile
          target = lib.mkForce sourceTarget;
        };
        activation."${activationName}" = hmLib.dag.entryAfter [ "linkGeneration" ] ''
          source=${lib.escapeShellArg sourcePath}
          target=${lib.escapeShellArg targetPath}
          temporary="$target.home-manager-tmp"

          if [ -L "$source" ]; then
            run mkdir -p -- "$(dirname "$target")"
            run rm -f -- "$temporary"
            run touch -- "$temporary"
            run cp -L --no-preserve=mode -- "$source" "$temporary"
            ${lib.optionalString (mode != null) ''
              run chmod ${lib.escapeShellArg mode} -- "$temporary"
            ''}
            run mv -f -- "$temporary" "$target"
          fi
        '';
      };
  };
}
