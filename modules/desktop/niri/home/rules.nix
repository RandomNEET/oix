[
  {
    layer-rule._children = [
      {
        match._props = {
          namespace = "^(noctalia-wallpaper)$";
        };
      }
      { place-within-backdrop = true; }
    ];
  }

  {
    window-rule._children = [
      {
        background-effect._children = [
          { blur = true; }
          { xray = false; }
        ];
      }
    ];
  }

  {
    window-rule._children = [
      {
        geometry-corner-radius._args = [
          20.0
          20.0
          20.0
          20.0
        ];
      }
      { clip-to-geometry = true; }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          app-id = "^(dev.noctalia.Noctalia)$";
        };
      }
      { open-floating = true; }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          app-id = "^(org.qutebrowser.qutebrowser)$";
        };
      }
      {
        match._props = {
          app-id = "^([Ff]irefox)$";
        };
      }
      { opacity = 1.0; }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          app-id = "^(com\\.mitchellh\\.ghostty|kitty|foot|footclient)$";
        };
      }
      {
        match._props = {
          app-id = "^(terminal\\.editor)$";
        };
      }
      {
        match._props = {
          app-id = "^(terminal\\.fileManager)$";
        };
      }
      {
        match._props = {
          app-id = "^(terminal\\.browser)$";
        };
      }
      {
        match._props = {
          app-id = "^(code)$";
        };
      }
      {
        match._props = {
          app-id = "^([Ss]potify)$";
        };
      }
      {
        match._props = {
          app-id = "^([Ss]team)$";
        };
      }
      {
        match._props = {
          app-id = "^(org.gnupg.pinentry-qt)$";
        };
      }
      { opacity = 0.8; }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          app-id = "^(terminal\\.filechooser)$";
        };
      }
      { opacity = 0.8; }
      { open-floating = true; }
    ];
  }
]
