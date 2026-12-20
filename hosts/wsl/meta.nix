{
  hostname = "nixos-wsl";
  system = "x86_64-linux";
  platform = "nixos";
  systemBuilder = "nixpkgs";
  channel = "unstable";
  allowUnfree = true;
  stateVersion = "27.05";
  flake = "/home/howl/oix";
}
