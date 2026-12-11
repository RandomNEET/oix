{ lib }:
let
  normalUsers = config: lib.filterAttrs (_: u: u.isNormalUser or false) (config.users.users or { });
in
{
  users = {
    inherit normalUsers;

    normalUserNames = config: builtins.attrNames (normalUsers config);
    mapNormalUsers = f: config: lib.mapAttrs f (normalUsers config);
    forEachNormalUser = f: config: lib.mapAttrsToList f (normalUsers config);
    anyNormalUser = pred: config: lib.any pred (lib.attrValues (normalUsers config));
    allNormalUsers =
      pred: config:
      let
        vals = lib.attrValues (normalUsers config);
      in
      vals != [ ] && lib.all pred vals;
  };
}
