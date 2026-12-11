{ mylib, ... }: {
  imports = mylib.fs.scanPaths ./. { };

  home = {
    preferXdgDirectories = true;
  };
}
