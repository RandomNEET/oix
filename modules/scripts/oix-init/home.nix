{
  lib,
  pkgs,
  meta,
  ...
}:
lib.mkIf (meta.platform == "home-manager" && meta.flake != null) {
  home.packages = [ (import ./pkg.nix { inherit pkgs meta; }) ];
}
