{ pkgs, basePackages }:
let
  runtimeLibs =
    with pkgs;
    map lib.getLib [
      curl
      icu
      libffi
      libxml2
      ncurses
      openssl
      readline
      sqlite
      util-linux
      zlib
      zstd
    ];
in
pkgs.buildFHSEnv {
  name = "fhs";
  targetPkgs = _: basePackages ++ runtimeLibs;
}
