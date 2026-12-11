{
  osConfig,
  config,
  lib,
  autoclicker,
}:
let
  inherit (lib) optional;
  terminal = config.oix.defaults.resolved.terminal.exe;
  editor = config.oix.defaults.resolved.editor.launch;
  fileManager = config.oix.defaults.resolved.fileManager.launch;
  browser = config.oix.defaults.resolved.browser.launch;
in
{
  bind = [
    "SUPER+SHIFT,slash,spawn,noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet"

    "SUPER,q,killclient"
    "SUPER,w,togglefloating"
    "SUPER,g,toggleglobal"
    "SUPER,Tab,toggleoverview"
    "ALT,Return,togglefullscreen"
    "ALT+SHIFT,f,togglefakefullscreen"
    "ALT,Tab,focusstack,next"
    "SUPER,i,minimized"
    "SUPER+SHIFT,i,restore_minimized"
    "SUPER,o,toggleoverlay"
    "SUPER,s,toggle_scratchpad"
    "SUPER+CTRL,s,minimized"

    "SUPER,Return,spawn,${terminal}"
    "SUPER,Space,spawn,noctalia msg panel-toggle launcher"
    "SUPER,v,spawn,noctalia msg panel-toggle clipboard"
    "SUPER+SHIFT,a,spawn,noctalia msg panel-toggle control-center"
    "SUPER+SHIFT,q,spawn,noctalia msg panel-toggle control-center notifications"
    "SUPER+CTRL,q,spawn,noctalia msg notification-clear-history"
    "SUPER+ALT,q,spawn,noctalia msg notification-dnd-toggle"
    "SUPER+SHIFT,w,spawn,noctalia msg wallpaper-random"
    "SUPER+CTRL,w,spawn,noctalia msg panel-toggle wallpaper"
    "CTRL,Escape,spawn,noctalia msg bar-toggle"
    "SUPER+ALT,l,spawn,noctalia msg session lock"
    "SUPER,BackSpace,spawn,noctalia msg panel-toggle session"
    "SUPER,F10,spawn,${terminal} -e btop"
    "SUPER,F11,spawn,noctalia msg color-pick"
    "SUPER,F12,spawn_shell,kill $(cat /tmp/auto-clicker.pid) 2>/dev/null || ${autoclicker} --cps 40"

    "SUPER,Print,spawn,noctalia msg screenshot-region"
    "SUPER+SHIFT,Print,spawn,noctalia msg screenshot-fullscreen pick"
    "SUPER+CTRL,Print,spawn_shell,touch /tmp/noctalia-screenshot-ocr && noctalia msg screenshot-region"

    "SUPER,Left,focusdir,left"
    "SUPER,Right,focusdir,right"
    "SUPER,Up,focusdir,up"
    "SUPER,Down,focusdir,down"
    "SUPER,h,focusdir,left"
    "SUPER,l,focusdir,right"
    "SUPER,k,focusdir,up"
    "SUPER,j,focusdir,down"

    "SUPER+SHIFT,Left,exchange_client,left"
    "SUPER+SHIFT,Right,exchange_client,right"
    "SUPER+SHIFT,Up,exchange_client,up"
    "SUPER+SHIFT,Down,exchange_client,down"
    "SUPER+SHIFT,h,exchange_client,left"
    "SUPER+SHIFT,l,exchange_client,right"
    "SUPER+SHIFT,k,exchange_client,up"
    "SUPER+SHIFT,j,exchange_client,down"

    "SUPER+SHIFT+CTRL,h,resizewin,-30,0"
    "SUPER+SHIFT+CTRL,l,resizewin,30,0"
    "SUPER+SHIFT+CTRL,k,resizewin,0,-30"
    "SUPER+SHIFT+CTRL,j,resizewin,0,30"
    "SUPER+SHIFT+CTRL,Left,resizewin,-30,0"
    "SUPER+SHIFT+CTRL,Right,resizewin,30,0"
    "SUPER+SHIFT+CTRL,Up,resizewin,0,-30"
    "SUPER+SHIFT+CTRL,Down,resizewin,0,30"

    "SUPER,1,view,1,0"
    "SUPER,2,view,2,0"
    "SUPER,3,view,3,0"
    "SUPER,4,view,4,0"
    "SUPER,5,view,5,0"
    "SUPER,6,view,6,0"
    "SUPER,7,view,7,0"
    "SUPER,8,view,8,0"
    "SUPER,9,view,9,0"

    "SUPER+SHIFT,1,tag,1,0"
    "SUPER+SHIFT,2,tag,2,0"
    "SUPER+SHIFT,3,tag,3,0"
    "SUPER+SHIFT,4,tag,4,0"
    "SUPER+SHIFT,5,tag,5,0"
    "SUPER+SHIFT,6,tag,6,0"
    "SUPER+SHIFT,7,tag,7,0"
    "SUPER+SHIFT,8,tag,8,0"
    "SUPER+SHIFT,9,tag,9,0"

    "SUPER+CTRL,1,toggletag,1"
    "SUPER+CTRL,2,toggletag,2"
    "SUPER+CTRL,3,toggletag,3"
    "SUPER+CTRL,4,toggletag,4"
    "SUPER+CTRL,5,toggletag,5"
    "SUPER+CTRL,6,toggletag,6"
    "SUPER+CTRL,7,toggletag,7"
    "SUPER+CTRL,8,toggletag,8"
    "SUPER+CTRL,9,toggletag,9"

    "SUPER,Page_Up,viewtoleft,0"
    "SUPER,Page_Down,viewtoright,0"
    "SUPER+CTRL,Left,viewtoleft_have_client,0"
    "SUPER+CTRL,Right,viewtoright_have_client,0"

    "SUPER+CTRL+ALT,Left,tagtoleft,0"
    "SUPER+CTRL+ALT,Right,tagtoright,0"

    "ALT+SHIFT,Left,focusmon,left"
    "ALT+SHIFT,Right,focusmon,right"
    "SUPER+ALT,Left,tagmon,left"
    "SUPER+ALT,Right,tagmon,right"

    "ALT,e,set_proportion,1.0"
    "ALT,x,switch_proportion_preset"
    "ALT+SUPER+SHIFT,Left,scroller_stack,left"
    "ALT+SUPER+SHIFT,Right,scroller_stack,right"
    "ALT+SUPER+SHIFT,Up,scroller_stack,up"
    "ALT+SUPER+SHIFT,Down,scroller_stack,down"
    "ALT+SHIFT,Return,dwindle_toggle_split_direction"
    "SUPER,n,switch_layout"

    "ALT+SHIFT,x,incgaps,1"
    "ALT+SHIFT,z,incgaps,-1"
    "ALT+SHIFT,r,togglegaps"

    "none,XF86AudioMute,spawn,noctalia msg volume-mute"
    "none,XF86AudioMicMute,spawn,noctalia msg mic-mute"
    "none,XF86AudioNext,spawn,noctalia msg media next"
    "none,XF86AudioPrev,spawn,noctalia msg media previous"
    "none,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
    "none,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
    "none,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
    "none,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"

    "SUPER,m,setkeymode,mouse"
  ]
  ++ optional (fileManager != null) "SUPER,f,spawn,${fileManager}"
  ++ optional (editor != null) "SUPER,e,spawn,${editor}"
  ++ optional (browser != null) "SUPER,b,spawn,${browser}"
  ++ optional config.programs.tmux.enable "SUPER,t,spawn,${terminal} -e tmux"
  ++ optional config.programs.password-store.enable "SUPER+SHIFT,p,spawn,noctalia msg panel-toggle launcher /pass"
  ++ optional (osConfig.oix.gaming.enable or false
  ) "SUPER+CTRL,g,spawn,noctalia msg panel-toggle alexander/game-launcher:browser";

  # These symbols can share a physical keycode; keep their actions distinct.
  binds = [
    "none,XF86AudioPlay,spawn,noctalia msg media toggle"
    "none,XF86AudioPause,spawn,noctalia msg media stop"
  ];

  mousebind = [
    "SUPER,btn_left,moveresize,curmove"
    "SUPER,btn_right,moveresize,curresize"
  ];

  axisbind = [
    "SUPER,UP,viewtoleft_have_client"
    "SUPER,DOWN,viewtoright_have_client"
  ];

  key_mode = {
    mouse = {
      bind = [
        "NONE,H,spawn,wlrctl pointer move -10 0"
        "NONE,L,spawn,wlrctl pointer move 10 0"
        "NONE,K,spawn,wlrctl pointer move 0 -10"
        "NONE,J,spawn,wlrctl pointer move 0 10"

        "SHIFT,H,spawn,wlrctl pointer move -100 0"
        "SHIFT,L,spawn,wlrctl pointer move 100 0"
        "SHIFT,K,spawn,wlrctl pointer move 0 -100"
        "SHIFT,J,spawn,wlrctl pointer move 0 100"

        "NONE,N,spawn,wlrctl pointer scroll 30"
        "NONE,P,spawn,wlrctl pointer scroll -30"

        "NONE,comma,spawn,wlrctl pointer click left"
        "NONE,period,spawn,wlrctl pointer click right"

        "NONE,Escape,setkeymode,default"
        "NONE,Q,setkeymode,default"
      ];
    };
  };
}
