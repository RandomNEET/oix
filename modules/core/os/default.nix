{ mylib, meta, ... }:
{
  imports = mylib.fs.scanPaths ./. { };
  config.meta = meta;
}
