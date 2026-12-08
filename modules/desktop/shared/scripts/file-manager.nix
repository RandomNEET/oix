{ config, pkgs }:
let
  terminal = import ./terminal.nix { inherit config; };
  args = terminal.classArg "terminal.fileManager";
in
pkgs.writeShellScriptBin "file-manager" ''
  case "$1" in
    yazi) exec ${terminal.exe} ${args} -e yazi ;;
    superfile) exec ${terminal.exe} ${args} -e superfile ;;
    thunar) exec thunar ;;
  esac
''
