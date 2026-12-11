{ lib }:
{
  fs = {
    # Scan directory entries by type, extension, and depth
    scanPaths =
      path:
      {
        types ? [
          "regular"
          "directory"
        ],
        exclude ? [ "default.nix" ],
        extension ? ".nix",
        depth ? 1,
      }:
      let
        scan =
          currentPath: currentDepth:
          let
            content = builtins.readDir currentPath;
            filtered = lib.filterAttrs (name: _: !(builtins.elem name exclude)) content;
            matches = lib.mapAttrsToList (
              name: type:
              let
                fullPath = currentPath + "/${name}";
                isMatchDir = type == "directory" && builtins.elem "directory" types;
                isMatchFile =
                  type == "regular"
                  && builtins.elem "regular" types
                  && (extension == null || lib.hasSuffix extension name);
                isMatchSymlink = type == "symlink" && builtins.elem "symlink" types;
              in
              if (isMatchDir || isMatchFile || isMatchSymlink) then fullPath else null
            ) filtered;
            currentLevelItems = builtins.filter (x: x != null) matches;
            dirsToRecurse = lib.mapAttrsToList (
              name: type: if type == "directory" then currentPath + "/${name}" else null
            ) filtered;
            validDirs = builtins.filter (x: x != null) dirsToRecurse;
            subItems =
              if currentDepth < depth then
                builtins.concatLists (builtins.map (d: scan d (currentDepth + 1)) validDirs)
              else
                [ ];
          in
          currentLevelItems ++ subItems;
      in
      scan path 1;
  };
}
