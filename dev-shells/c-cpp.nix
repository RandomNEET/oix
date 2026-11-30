{ pkgs, basePackages }:
pkgs.mkShell {
  packages = basePackages;
  nativeBuildInputs = with pkgs; [
    gnumake
    cmake
    gdb
    pkg-config
    clang-tools
  ];
  buildInputs = with pkgs; [ zlib ];
  shellHook = ''
    echo "C/C++ Dev Environment Loaded"
    echo "Compiler: $(gcc --version | head -n1)"
  '';
}
