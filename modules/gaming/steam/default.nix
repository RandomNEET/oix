{ mylib, meta, ... }:
{
  imports = [
    (mylib.module.mkModule ./. meta)
    ../shared
  ];
}
