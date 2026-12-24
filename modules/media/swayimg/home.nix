{
  osConfig,
  config,
  lib,
  ...
}:
let
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
  hex = c: builtins.substring 1 6 c;
in
{
  programs.swayimg = {
    enable = true;
    initLua = ''
      -- General settings

      swayimg.mode = "viewer"
      swayimg.overlay = true
      swayimg.antialiasing = true
      swayimg.exif_orientation = true
      swayimg.decoration = true

      -- Viewer / Slideshow appearance

      swayimg.viewer.default_scale = "optimal"
      swayimg.viewer.default_position = "center"
      swayimg.slideshow.default_scale = "fit"

      -- Info overlay

      swayimg.viewer.text = {
        topleft = {
          "+{name}",
          "+{format}",
          "+{sizehr}",
          "+{frame.width}x{frame.height}",
          "+{meta.Exif.Photo.DateTimeOriginal}",
        },
        topright = { "{list.index} of {list.total}" },
        bottomleft = { "{scale}", "{frame.index} of {frame.total}" },
        bottomright = {},
      }
      swayimg.slideshow.text = { topleft = {}, topright = {}, bottomleft = {}, bottomright = { "{dir}" } }
      swayimg.gallery.text = { topleft = {}, topright = {}, bottomleft = {}, bottomright = { "{name}" } }

      -- Helper functions

      local function toggle_antialiasing()
        swayimg.antialiasing = not swayimg.antialiasing
        swayimg.text.status = "Anti-aliasing: " .. (swayimg.antialiasing and "on" or "off")
      end
      local function toggle_info()
        swayimg.text.visible = not swayimg.text.visible
      end
      local slideshow_timeout = swayimg.slideshow.timeout
      local function toggle_slideshow_pause()
        local pause = swayimg.slideshow.timeout > 0
        swayimg.slideshow.timeout = pause and 0 or slideshow_timeout
        -- Reset the active timer
        swayimg.slideshow.reload()
        swayimg.text.status = pause and "Slideshow: paused" or "Slideshow: resumed"
      end
      local function show_help()
        local help = {
          viewer = "hjkl:pan | n/p:file | i/o:zoom | Space:animation | m:info | D:delete | Y:copy",
          gallery = "hjkl:move | n/p:page | =/-:size | Return:view | m:info | D:delete | Y:copy",
          slideshow = "n/p:file | Space:pause/resume | f:fullscreen | i:info | Return:view",
        }
        swayimg.text.status = help[swayimg.mode] .. " | q:quit"
      end
      local function current_path()
        local image = swayimg[swayimg.mode].get_image()
        if image and image.path:sub(1, 1) == "/" then
          return image.path
        end
        swayimg.text.status = "No local file selected"
      end
      local function delete_image()
        local path = current_path()
        if not path then return end
        local ok, err = os.remove(path)
        if not ok then
          swayimg.text.status = "Delete failed: " .. err
          return
        end
        swayimg.text.status = "File removed: " .. path
        if swayimg.mode == "gallery" then
          swayimg.gallery.select("down")
        end
      end
      local function copy_image()
        local path = current_path()
        if not path then return end
        local quoted = "'" .. path:gsub("'", "'\"'\"'") .. "'"
        local ok = os.execute('cp -- ' .. quoted .. ' "$HOME/tmp/"')
        swayimg.text.status = (ok == true or ok == 0) and "Copied: " .. path or "Copy failed: " .. path
      end

      -- Gallery mode key bindings

      swayimg.gallery.on_key("Escape", function()
      	swayimg.exit()
      end)
      swayimg.gallery.on_key("q", function()
      	swayimg.exit()
      end)
      -- Mode switching
      swayimg.gallery.on_key("Return", function()
      	swayimg.mode = "viewer"
      end)
      swayimg.gallery.on_key("s", function()
      	swayimg.mode = "slideshow"
      end)
      -- Thumbnail size
      swayimg.gallery.on_key("Equal", function()
      	swayimg.gallery.thumb_size = swayimg.gallery.thumb_size + 10
      end)
      swayimg.gallery.on_key("Minus", function()
      	swayimg.gallery.thumb_size = math.max(10, swayimg.gallery.thumb_size - 10)
      end)
      -- Mouse click -> viewer
      swayimg.gallery.on_mouse("MouseLeft", function()
      	swayimg.mode = "viewer"
      end)
      -- Keyboard navigation
      swayimg.gallery.on_key("h", function()
      	swayimg.gallery.select("left")
      end)
      swayimg.gallery.on_key("j", function()
      	swayimg.gallery.select("down")
      end)
      swayimg.gallery.on_key("k", function()
      	swayimg.gallery.select("up")
      end)
      swayimg.gallery.on_key("l", function()
      	swayimg.gallery.select("right")
      end)
      swayimg.gallery.on_key("g", function()
      	swayimg.gallery.select("first")
      end)
      swayimg.gallery.on_key("Shift-g", function()
      	swayimg.gallery.select("last")
      end)
      swayimg.gallery.on_key("n", function()
      	swayimg.gallery.select("pgdown")
      end)
      swayimg.gallery.on_key("p", function()
      	swayimg.gallery.select("pgup")
      end)
      -- Mouse wheel navigation
      swayimg.gallery.on_scroll(function(mods, x, y)
        if mods == "Ctrl" and y ~= 0 then
          local delta = y > 0 and -20 or 20
          swayimg.gallery.thumb_size = math.max(10, swayimg.gallery.thumb_size + delta)
        elseif mods == "" then
          if x ~= 0 then
            swayimg.gallery.select(x > 0 and "left" or "right")
          end
          if y ~= 0 then
            swayimg.gallery.select(y > 0 and "down" or "up")
          end
        end
      end)
      -- Skip file
      swayimg.gallery.on_key("c", function()
      	swayimg.gallery.select("down")
      end)
      swayimg.gallery.on_key("Shift-d", delete_image)
      swayimg.gallery.on_key("Shift-y", copy_image)
      -- Misc
      swayimg.gallery.on_key("r", function()
      	swayimg.gallery.reload()
      end)
      swayimg.gallery.on_key("m", toggle_info)
      swayimg.gallery.on_key("Shift-a", toggle_antialiasing)
      swayimg.gallery.on_key("Shift-?", show_help)

      -- Slideshow mode key bindings

      swayimg.slideshow.on_key("Escape", function()
      	swayimg.mode = "viewer"
      end)
      swayimg.slideshow.on_key("q", function()
      	swayimg.exit()
      end)
      swayimg.slideshow.on_key("Return", function()
      	swayimg.mode = "viewer"
      end)
      swayimg.slideshow.on_key("n", function()
      	swayimg.slideshow.open("next")
      end)
      swayimg.slideshow.on_key("p", function()
      	swayimg.slideshow.open("prev")
      end)
      swayimg.slideshow.on_key("g", function()
      	swayimg.slideshow.open("first")
      end)
      swayimg.slideshow.on_key("Shift-g", function()
      	swayimg.slideshow.open("last")
      end)
      swayimg.slideshow.on_key("Shift-n", function()
      	swayimg.slideshow.open("next_dir")
      end)
      swayimg.slideshow.on_key("Shift-p", function()
      	swayimg.slideshow.open("prev_dir")
      end)
      swayimg.slideshow.on_key("Shift-r", function()
      	swayimg.slideshow.open("random")
      end)
      swayimg.slideshow.on_key("Space", toggle_slideshow_pause)
      swayimg.slideshow.on_key("f", function()
      	swayimg.fullscreen = not swayimg.fullscreen
      end)
      swayimg.slideshow.on_key("i", toggle_info)
      swayimg.slideshow.on_key("Shift-?", show_help)

      -- Viewer mode key bindings

      swayimg.viewer.on_key("Escape", function()
      	swayimg.mode = "gallery"
      end)
      swayimg.viewer.on_key("q", function()
      	swayimg.exit()
      end)
      swayimg.viewer.on_key("Return", function()
      	swayimg.mode = "gallery"
      end)
      swayimg.viewer.on_key("s", function()
      	swayimg.mode = "slideshow"
      end)
      -- Pan: h/j/k/l = 10px, Shift = 1px, d/u = 100px
      local function pan(dx, dy)
      	local pos = swayimg.viewer.get_position()
      	swayimg.viewer.set_abs_position(pos.x + dx, pos.y + dy)
      end
      swayimg.viewer.on_key("h", function()
      	pan(-10, 0)
      end)
      swayimg.viewer.on_key("j", function()
      	pan(0, 10)
      end)
      swayimg.viewer.on_key("k", function()
      	pan(0, -10)
      end)
      swayimg.viewer.on_key("l", function()
      	pan(10, 0)
      end)
      swayimg.viewer.on_key("Shift-h", function()
      	pan(-1, 0)
      end)
      swayimg.viewer.on_key("Shift-j", function()
      	pan(0, 1)
      end)
      swayimg.viewer.on_key("Shift-k", function()
      	pan(0, -1)
      end)
      swayimg.viewer.on_key("Shift-l", function()
      	pan(1, 0)
      end)
      swayimg.viewer.on_key("d", function()
      	pan(0, 100)
      end)
      swayimg.viewer.on_key("u", function()
      	pan(0, -100)
      end)
      swayimg.viewer.on_scroll(function(mods, x, y)
        if mods == "" then
          if x ~= 0 then
            pan(x > 0 and -5 or 5, 0)
          end
          if y ~= 0 then
            pan(0, y > 0 and 5 or -5)
          end
        elseif y == 0 then
          return
        elseif mods == "Shift" then
          swayimg.viewer.open(y > 0 and "next" or "prev")
        elseif mods == "Alt" then
          local frame = swayimg.viewer.frame
          swayimg.viewer.frame = math.max(0, frame + (y > 0 and 1 or -1))
        elseif mods == "Ctrl" then
          local m = swayimg.get_mouse_pos()
          local factor = y > 0 and 1 / 1.1 or 1.1
          swayimg.viewer.set_abs_scale(swayimg.viewer.scale * factor, m.x, m.y)
        end
      end)
      -- File navigation
      swayimg.viewer.on_key("n", function()
      	swayimg.viewer.open("next")
      end)
      swayimg.viewer.on_key("p", function()
      	swayimg.viewer.open("prev")
      end)
      swayimg.viewer.on_key("g", function()
      	swayimg.viewer.open("first")
      end)
      swayimg.viewer.on_key("Shift-g", function()
      	swayimg.viewer.open("last")
      end)
      swayimg.viewer.on_key("c", function()
      	swayimg.viewer.open("next")
      end)
      swayimg.viewer.on_key("Shift-n", function()
      	swayimg.viewer.open("next_dir")
      end)
      swayimg.viewer.on_key("Shift-p", function()
      	swayimg.viewer.open("prev_dir")
      end)
      swayimg.viewer.on_key("Shift-r", function()
      	swayimg.viewer.open("random")
      end)
      -- Frame navigation
      swayimg.viewer.on_key(",", function()
      	local frame = swayimg.viewer.frame
      	if frame > 0 then
      		swayimg.viewer.frame = frame - 1
      	end
      end)
      swayimg.viewer.on_key(".", function()
      	swayimg.viewer.frame = swayimg.viewer.frame + 1
      end)
      -- Animation toggle
      swayimg.viewer.on_key("Space", function()
      	swayimg.viewer.animation = not swayimg.viewer.animation
      end)
      -- Fixed scale
      swayimg.viewer.on_key("0", function()
      	swayimg.viewer.set_fix_scale("real")
      end)
      swayimg.viewer.on_key("BackSpace", function()
      	swayimg.viewer.set_fix_scale("optimal")
      end)
      swayimg.viewer.on_key("f", function()
      	swayimg.viewer.set_fix_scale("fill")
      end)
      swayimg.viewer.on_key("w", function()
      	swayimg.viewer.set_fix_scale("width")
      end)
      swayimg.viewer.on_key("z", function()
      	swayimg.viewer.set_fix_scale("fit")
      end)
      -- Relative zoom (window center)
      swayimg.viewer.on_key("i", function()
      	swayimg.viewer.set_abs_scale(swayimg.viewer.scale * 1.1)
      end)
      swayimg.viewer.on_key("o", function()
      	swayimg.viewer.set_abs_scale(swayimg.viewer.scale / 1.1)
      end)
      swayimg.viewer.on_key("Equal", function()
      	swayimg.viewer.set_abs_scale(swayimg.viewer.scale * 1.1)
      end)
      swayimg.viewer.on_key({ "Plus", "Shift-Plus" }, function()
      	swayimg.viewer.set_abs_scale(swayimg.viewer.scale * 1.1)
      end)
      swayimg.viewer.on_key("Minus", function()
      	swayimg.viewer.set_abs_scale(swayimg.viewer.scale / 1.1)
      end)
      -- Rotate / Flip
      swayimg.viewer.on_key("r", function()
      	swayimg.viewer.rotate(270)
      end)
      swayimg.viewer.on_key("Ctrl-r", function()
      	swayimg.viewer.rotate(90)
      end)
      swayimg.viewer.on_key("v", function()
      	swayimg.viewer.flip_vertical()
      end)
      swayimg.viewer.on_key("x", function()
      	swayimg.viewer.flip_horizontal()
      end)
      swayimg.viewer.on_key("Shift-d", delete_image)
      swayimg.viewer.on_key("Shift-y", copy_image)
      -- Misc
      swayimg.viewer.on_key("Shift-Ctrl-r", function()
      	swayimg.viewer.reload()
      end)
      swayimg.viewer.on_key("m", toggle_info)
      swayimg.viewer.on_key("Shift-a", toggle_antialiasing)
      swayimg.viewer.on_key("Shift-?", show_help)
    ''
    + lib.optionalString themesEnabled ''
      -- Theme settings (overrides defaults above)
      ${lib.optionalString ((osConfig.oix.appearance.fonts.monospace or [ ]) != [ ]) ''
        swayimg.text.font = "${(builtins.head osConfig.oix.appearance.fonts.monospace).name}"
      ''}
      swayimg.text.size = 12
      swayimg.text.color = 0xff${hex colors.base05}
      swayimg.text.background = 0x00${hex colors.base00}
      swayimg.text.shadow = 0xd0${hex colors.base00}
      swayimg.viewer.set_window_background(0x80${hex colors.base00})
      swayimg.gallery.window_color = 0x80${hex colors.base00}
    '';
  };
}
