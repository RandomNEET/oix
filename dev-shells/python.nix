{ pkgs, basePackages }:
pkgs.mkShell {
  packages =
    basePackages
    ++ (with pkgs; [
      python3
      uv
    ]);
  shellHook = ''
    if [ ! -e .venv ]; then
      uv venv --python ${pkgs.python3}/bin/python3 .venv
    fi

    if [ -f .venv/bin/activate ]; then
      source .venv/bin/activate
    fi

    export LD_LIBRARY_PATH="${
      pkgs.lib.makeLibraryPath [
        pkgs.stdenv.cc.cc
        pkgs.zlib
      ]
    }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  '';
}
