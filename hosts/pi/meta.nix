{
  system = "aarch64-linux";
  platform = "nixos";
  systemBuilder = "nixos-raspberrypi";
  channel = "unstable";
  allowUnfree = true;
  stateVersion = "27.05";
  flake = "/home/howl/oix";
}
