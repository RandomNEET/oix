{ pkgs }:
let
  basePackages = with pkgs; [
    zsh
    git
    neovim
    just
  ];
  shellArgs = { inherit pkgs basePackages; };
in
{
  default = pkgs.mkShell { packages = basePackages; };
  fhs = (import ./fhs.nix shellArgs).env;
  c-cpp = import ./c-cpp.nix shellArgs;
  python = import ./python.nix shellArgs;
}
