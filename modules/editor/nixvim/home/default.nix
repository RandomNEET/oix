{
  inputs,
  mylib,
  meta,
  ...
}:
{
  imports = [
    (
      if meta.channel == "unstable" then
        inputs.nixvim.homeModules.nixvim
      else
        inputs.nixvim-stable.homeModules.nixvim
    )
  ]
  ++ mylib.fs.scanPaths ./. { types = [ "directory" ]; };
}
