{ mylib, ... }: { imports = mylib.fs.scanPaths ./. { }; }
