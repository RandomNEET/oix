{ config }:
let
  isGhostty = config.oix.defaults.terminal == "ghostty";
  isFoot = config.oix.defaults.terminal == "foot";
in
{
  exe =
    if (isFoot && config.programs.foot.server.enable) then
      "footclient"
    else
      config.oix.defaults.terminal;
  classArg =
    appId:
    if isGhostty then "--class=${appId}" else "${if isFoot then "--app-id" else "--class"} ${appId}";
  desktop =
    if isGhostty then "com.mitchellh.ghostty.desktop" else "${config.oix.defaults.terminal}.desktop";
}
