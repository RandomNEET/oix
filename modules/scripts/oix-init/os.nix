{
  lib,
  pkgs,
  meta,
  ...
}:
{
  environment.systemPackages = lib.optional (meta.flake != null) (
    import ./pkg.nix { inherit pkgs meta; }
  );
}
