{ lib }:
{
  module = {
    # Load os and home aspects by meta.platform
    mkModule =
      moduleDir: meta:
      let
        resolveAspect =
          aspect:
          let
            file = moduleDir + "/${aspect}.nix";
            dirDefault = moduleDir + "/${aspect}/default.nix";
          in
          if builtins.pathExists file then
            [ file ]
          else if builtins.pathExists dirDefault then
            [ (moduleDir + "/${aspect}") ]
          else
            [ ];
        osModules = resolveAspect "os";
        hmModules = resolveAspect "home";
      in
      if meta.platform == "nixos" then
        {
          imports = osModules;
          home-manager.sharedModules = hmModules;
        }
      else if (meta.username or null) == null then
        {
          imports = osModules;
        }
      else
        {
          imports = hmModules;
        };
  };
}
