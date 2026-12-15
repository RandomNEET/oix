{ pkgs, ... }:
{
  home = {
    packages = with pkgs; [ just ];
    shellAliases = {
      j = "just";
      jl = "just --list";
      jch = "just --choose";
    };
  };
}
