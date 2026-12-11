{ mylib, ... }:
{
  home.shellAliases = {
    "_" = "sudo ";
    diff = "diff -u --color";
  };

  imports = mylib.fs.scanPaths ./. { types = [ "regular" ]; };
}
