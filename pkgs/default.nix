{
  lib,
  pkgs,
}:
lib.mergeAttrsList [
  { csakura = pkgs.callPackage ./csakura { }; }
  {
    obsidianPlugins = {
      trash-explorer = pkgs.callPackage ./obsidian-plugins/trash-explorer { };
    };
  }
]
