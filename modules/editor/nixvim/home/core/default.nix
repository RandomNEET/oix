{ mylib, ... }: { imports = mylib.fs.scanPaths ./. { types = [ "regular" ]; }; }
