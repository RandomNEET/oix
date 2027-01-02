_: _final: prev: {
  # TEMPFIX libzen 0.4.42 BufferUnderRun accessor until nixpkgs#609797
  libmediainfo = prev.libmediainfo.overrideAttrs (
    old:
    prev.lib.optionalAttrs (old.version == "26.10" && prev.libzen.version == "0.4.42") {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace ../../../Source/MediaInfo/File__Analyze.cpp \
          ../../../Source/MediaInfo/Video/File_Ffv1.cpp \
          --replace-fail 'BS->BufferUnderRun' 'BS->BufferUnderRun()'
      '';
    }
  );
}
