{ lib }:
let
  hasPackage = name: packages: builtins.any (p: (lib.getName p) == name) packages;
in
{
  pkgs = {
    inherit hasPackage;

    hasAnyPackage = names: packages: builtins.any (p: builtins.elem (lib.getName p) names) packages;
    hasAllPackages = names: packages: builtins.all (name: hasPackage name packages) names;
    findPackage = name: packages: lib.findFirst (p: (lib.getName p) == name) null packages;
    getPackageNames = packages: map lib.getName packages;

    # Check packages installed via Home Manager or NixOS system configuration
    hasHomePackage = name: config: hasPackage name (config.home.packages or [ ]);
    hasSystemPackage = name: config: hasPackage name (config.environment.systemPackages or [ ]);
  };
}
