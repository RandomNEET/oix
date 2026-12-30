{ mylib, ... }: { imports = mylib.fs.scanPaths ./. { types = [ "directory" ]; }; }
