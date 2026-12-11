-- Swayimg configuration (new property-based Lua API)
-- Place at: $HOME/.config/swayimg/init.lua

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

-- Quote a string for safe use in a POSIX shell command
local function sh_quote(s)
	return "'" .. string.gsub(s, "'", "'\\''") .. "'"
end

-- Step to the next/previous animation frame, wrapping around
-- (same behavior as swayimg's built-in frame navigation)
local function step_frame(mode, forward)
	local img = mode.get_image()
	if not img or img.frames <= 1 then
		return
	end
	local frame = mode.frame
	if forward then
		frame = (frame + 1 < img.frames) and frame + 1 or 0
	else
		frame = (frame > 0) and frame - 1 or img.frames - 1
	end
	mode.frame = frame -- setting the frame also stops the animation
end

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
swayimg.mode = "viewer"
swayimg.antialiasing = true
swayimg.decoration = false
swayimg.overlay = false
swayimg.exif_orientation = true

--------------------------------------------------------------------------------
-- Image list
--------------------------------------------------------------------------------
swayimg.imagelist.order = "alpha"
swayimg.imagelist.reverse = false
swayimg.imagelist.recursive = false
swayimg.imagelist.adjacent = false
swayimg.imagelist.fsmon = true

--------------------------------------------------------------------------------
-- Font / text overlay
--------------------------------------------------------------------------------
swayimg.text.font = "monospace"
swayimg.text.size = 8
swayimg.text.padding = 10
swayimg.text.color = 0xffcad3f5
swayimg.text.shadow = 0xd0181926
swayimg.text.background = 0x00181926
swayimg.text.timeout = 0 -- 0 = never auto-hide the text layer
swayimg.text.status_timeout = 3

--------------------------------------------------------------------------------
-- Viewer mode
--------------------------------------------------------------------------------
swayimg.viewer.default_scale = "optimal"
swayimg.viewer.default_position = "center"
swayimg.viewer.drag_button = "MouseLeft"
swayimg.viewer.autopos = "center" -- replaces enable_centering(true)
swayimg.viewer.loop = true
swayimg.viewer.preload = 1
swayimg.viewer.history = 1
swayimg.viewer.set_window_background(0x00181926)
swayimg.viewer.set_image_chessboard(20, 0xff333333, 0xff4c4c4c)

-- Empty blocks are listed explicitly so the built-in defaults are cleared
swayimg.viewer.text = {
	topleft = {},
	topright = {},
	bottomleft = { "{list.index} of {list.total}", "{scale}", "{frame.index} of {frame.total}" },
	bottomright = { "{name}", "{status}" },
}

--------------------------------------------------------------------------------
-- Viewer keybindings
--------------------------------------------------------------------------------

-- Navigation
swayimg.viewer.on_key("p", function()
	swayimg.viewer.open("prev")
end)
swayimg.viewer.on_key("n", function()
	swayimg.viewer.open("next")
end)
swayimg.viewer.on_key("Space", function()
	swayimg.viewer.open("next")
end)
swayimg.viewer.on_key("Shift+r", function()
	swayimg.viewer.open("random")
end)
-- NOTE: Shift+d (prev_dir) removed here: it was overridden by the
-- delete-file binding further down anyway.
swayimg.viewer.on_key("d", function()
	swayimg.viewer.open("next_dir")
end)
swayimg.viewer.on_key("g", function()
	swayimg.viewer.open("first")
end)
swayimg.viewer.on_key("Shift+g", function()
	swayimg.viewer.open("last")
end)

-- Frames
swayimg.viewer.on_key("Shift+o", function()
	step_frame(swayimg.viewer, false)
end)
swayimg.viewer.on_key("o", function()
	step_frame(swayimg.viewer, true)
end)

-- Mode switches
swayimg.viewer.on_key("s", function()
	swayimg.mode = "slideshow"
end)
swayimg.viewer.on_key("Return", function()
	swayimg.mode = "gallery"
end)

-- Fullscreen / misc
swayimg.viewer.on_key("f", function()
	swayimg.fullscreen = not swayimg.fullscreen
end)
swayimg.viewer.on_key("r", function()
	swayimg.viewer.reload()
end)
swayimg.viewer.on_key("c", function()
	local image = swayimg.viewer.get_image()
	if image then
		swayimg.imagelist.remove(image.path)
	end
end)

-- Pan (1/10 of window per keypress, matching the INI `step_left/right/up/down 10`)
swayimg.viewer.on_key("h", function()
	local wnd = swayimg.get_window_size()
	local pos = swayimg.viewer.get_position()
	swayimg.viewer.set_abs_position(math.floor(pos.x + wnd.width / 10), pos.y)
end)
swayimg.viewer.on_key("l", function()
	local wnd = swayimg.get_window_size()
	local pos = swayimg.viewer.get_position()
	swayimg.viewer.set_abs_position(math.floor(pos.x - wnd.width / 10), pos.y)
end)
swayimg.viewer.on_key("k", function()
	local wnd = swayimg.get_window_size()
	local pos = swayimg.viewer.get_position()
	swayimg.viewer.set_abs_position(pos.x, math.floor(pos.y + wnd.height / 10))
end)
swayimg.viewer.on_key("j", function()
	local wnd = swayimg.get_window_size()
	local pos = swayimg.viewer.get_position()
	swayimg.viewer.set_abs_position(pos.x, math.floor(pos.y - wnd.height / 10))
end)

-- Zoom (+/- 10% of current scale)
swayimg.viewer.on_key("Equal", function()
	local s = swayimg.viewer.scale
	swayimg.viewer.set_abs_scale(s + s * 0.1)
end)
swayimg.viewer.on_key("Plus", function()
	local s = swayimg.viewer.scale
	swayimg.viewer.set_abs_scale(s + s * 0.1)
end)
swayimg.viewer.on_key("Minus", function()
	local s = swayimg.viewer.scale
	swayimg.viewer.set_abs_scale(s - s * 0.1)
end)
swayimg.viewer.on_key("w", function()
	swayimg.viewer.set_fix_scale("width")
end)
swayimg.viewer.on_key("Shift+w", function()
	swayimg.viewer.set_fix_scale("height")
end)
swayimg.viewer.on_key("z", function()
	swayimg.viewer.set_fix_scale("fit")
end)
swayimg.viewer.on_key("Shift+z", function()
	swayimg.viewer.set_fix_scale("fill")
end)
swayimg.viewer.on_key("0", function()
	swayimg.viewer.set_fix_scale("real")
end)
swayimg.viewer.on_key("BackSpace", function()
	swayimg.viewer.set_fix_scale("optimal")
end)
swayimg.viewer.on_key("i", function()
	swayimg.viewer.set_fix_scale("keep")
end)

-- Transform
swayimg.viewer.on_key("bracketright", function()
	swayimg.viewer.rotate(90)
end)
swayimg.viewer.on_key("bracketleft", function()
	swayimg.viewer.rotate(270)
end)
swayimg.viewer.on_key("m", function()
	swayimg.viewer.flip_vertical()
end)
swayimg.viewer.on_key("Shift+m", function()
	swayimg.viewer.flip_horizontal()
end)

-- Exit
swayimg.viewer.on_key("Escape", function()
	swayimg.exit()
end)
swayimg.viewer.on_key("q", function()
	swayimg.exit()
end)

-- Custom exec bindings
swayimg.viewer.on_key("Ctrl+w", function()
	local image = swayimg.viewer.get_image()
	if image then
		os.execute("/home/chris/.local/bin/setbg " .. sh_quote(image.path))
	end
end)
swayimg.viewer.on_key("Ctrl+r", function()
	local image = swayimg.viewer.get_image()
	if image then
		local p = sh_quote(image.path)
		os.execute("magick " .. p .. " -rotate 90 " .. p)
	end
end)
swayimg.viewer.on_key("Ctrl+c", function()
	local image = swayimg.viewer.get_image()
	if image then
		os.execute("wl-copy --type image/png < " .. sh_quote(image.path))
	end
end)
swayimg.viewer.on_key("Ctrl+g", function()
	local image = swayimg.viewer.get_image()
	if image then
		os.execute("gimp " .. sh_quote(image.path))
	end
end)
-- Delete file
swayimg.viewer.on_key("Shift+d", function()
	local image = swayimg.viewer.get_image()
	if image then
		os.execute(
			"rm -f " .. sh_quote(image.path) .. " && notify-send " .. sh_quote("❌ File removed: " .. image.path)
		)
		swayimg.imagelist.remove(image.path)
	end
end)

-- Scroll (ScrollUp/Down/Left/Right were removed from on_mouse; use on_scroll)
-- Deltas: vertical > 0 = scroll down, horizontal > 0 = scroll right.
swayimg.viewer.on_scroll(function(kmods, horizontal, vertical)
	if kmods == "" then
		-- pan 1/20 of window per scroll event
		local wnd = swayimg.get_window_size()
		local pos = swayimg.viewer.get_position()
		local x, y = pos.x, pos.y
		if horizontal < 0 then
			x = math.floor(x - wnd.width / 20)
		elseif horizontal > 0 then
			x = math.floor(x + wnd.width / 20)
		end
		if vertical < 0 then
			y = math.floor(y + wnd.height / 20)
		elseif vertical > 0 then
			y = math.floor(y - wnd.height / 20)
		end
		swayimg.viewer.set_abs_position(x, y)
	elseif kmods == "Ctrl" then
		-- zoom at mouse pointer
		local pos = swayimg.get_mouse_pos()
		local s = swayimg.viewer.scale
		if vertical < 0 then
			swayimg.viewer.set_abs_scale(s + s / 10, pos.x, pos.y)
		elseif vertical > 0 then
			swayimg.viewer.set_abs_scale(s - s / 10, pos.x, pos.y)
		end
	elseif kmods == "Shift" then
		if vertical < 0 then
			swayimg.viewer.open("prev")
		elseif vertical > 0 then
			swayimg.viewer.open("next")
		end
	elseif kmods == "Alt" then
		if vertical < 0 then
			step_frame(swayimg.viewer, false)
		elseif vertical > 0 then
			step_frame(swayimg.viewer, true)
		end
	end
end)

-- Mouse buttons
swayimg.viewer.on_mouse("MouseSide", function()
	swayimg.viewer.open("prev")
end)
swayimg.viewer.on_mouse("MouseExtra", function()
	swayimg.viewer.open("next")
end)

--------------------------------------------------------------------------------
-- Slideshow mode
--------------------------------------------------------------------------------
swayimg.slideshow.timeout = 3
swayimg.slideshow.default_scale = "fit"
swayimg.slideshow.set_window_background("auto")
swayimg.slideshow.history = 0

swayimg.slideshow.text = {
	topleft = {},
	topright = {},
	bottomleft = {},
	bottomright = { "{dir}", "{status}" },
}

swayimg.slideshow.on_key("g", function()
	swayimg.slideshow.open("first")
end)
swayimg.slideshow.on_key("Shift+g", function()
	swayimg.slideshow.open("last")
end)
swayimg.slideshow.on_key("h", function()
	swayimg.slideshow.open("prev")
end)
swayimg.slideshow.on_key("l", function()
	swayimg.slideshow.open("next")
end)
swayimg.slideshow.on_key("Shift+r", function()
	swayimg.slideshow.open("random")
end)
swayimg.slideshow.on_key("Shift+d", function()
	swayimg.slideshow.open("prev_dir")
end)
swayimg.slideshow.on_key("d", function()
	swayimg.slideshow.open("next_dir")
end)
swayimg.slideshow.on_key("f", function()
	swayimg.fullscreen = not swayimg.fullscreen
end)
swayimg.slideshow.on_key("Return", function()
	swayimg.mode = "viewer"
end)
swayimg.slideshow.on_key("Escape", function()
	swayimg.exit()
end)
swayimg.slideshow.on_key("q", function()
	swayimg.exit()
end)

--------------------------------------------------------------------------------
-- Gallery mode
--------------------------------------------------------------------------------
swayimg.gallery.aspect = "fill"
swayimg.gallery.thumb_size = 150
swayimg.gallery.padding_size = 10
swayimg.gallery.border_size = 5
swayimg.gallery.border_color = 0xffee99a0
swayimg.gallery.selected_scale = 1.15
swayimg.gallery.selected_color = 0xff24273a
swayimg.gallery.unselected_color = 0xff24273a
swayimg.gallery.window_color = 0xff181926
swayimg.gallery.cache = 100
swayimg.gallery.preload = false
swayimg.gallery.pstore = false

swayimg.gallery.text = {
	topleft = {},
	topright = {},
	bottomleft = { "{list.index} of {list.total}" },
	bottomright = { "{name}", "{status}" },
}

swayimg.gallery.on_key("g", function()
	swayimg.gallery.select("first")
end)
swayimg.gallery.on_key("Shift+g", function()
	swayimg.gallery.select("last")
end)
swayimg.gallery.on_key("h", function()
	swayimg.gallery.select("left")
end)
swayimg.gallery.on_key("l", function()
	swayimg.gallery.select("right")
end)
swayimg.gallery.on_key("k", function()
	swayimg.gallery.select("up")
end)
swayimg.gallery.on_key("j", function()
	swayimg.gallery.select("down")
end)
swayimg.gallery.on_key("Ctrl+u", function()
	swayimg.gallery.select("pgup")
end)
swayimg.gallery.on_key("Ctrl+d", function()
	swayimg.gallery.select("pgdown")
end)
swayimg.gallery.on_key("s", function()
	swayimg.mode = "slideshow"
end)
swayimg.gallery.on_key("f", function()
	swayimg.fullscreen = not swayimg.fullscreen
end)
swayimg.gallery.on_key("Return", function()
	swayimg.mode = "viewer"
end)
swayimg.gallery.on_key("r", function()
	swayimg.gallery.reload()
end)
swayimg.gallery.on_key("Equal", function()
	swayimg.gallery.thumb_size = swayimg.gallery.thumb_size + 20
end)
swayimg.gallery.on_key("Plus", function()
	swayimg.gallery.thumb_size = swayimg.gallery.thumb_size + 20
end)
swayimg.gallery.on_key("Minus", function()
	swayimg.gallery.thumb_size = math.max(20, swayimg.gallery.thumb_size - 20)
end)
swayimg.gallery.on_key("Escape", function()
	swayimg.exit()
end)
swayimg.gallery.on_key("q", function()
	swayimg.exit()
end)

-- Gallery custom exec bindings
swayimg.gallery.on_key("Ctrl+w", function()
	local image = swayimg.gallery.get_image()
	if image then
		os.execute("/home/chris/.local/bin/setbg " .. sh_quote(image.path))
	end
end)
swayimg.gallery.on_key("Ctrl+r", function()
	local image = swayimg.gallery.get_image()
	if image then
		local p = sh_quote(image.path)
		os.execute("magick " .. p .. " -rotate 90 " .. p)
	end
end)
swayimg.gallery.on_key("Ctrl+c", function()
	local image = swayimg.gallery.get_image()
	if image then
		os.execute("wl-copy --type image/png < " .. sh_quote(image.path))
	end
end)
swayimg.gallery.on_key("Shift+d", function()
	local image = swayimg.gallery.get_image()
	if image then
		os.execute(
			"rm -f " .. sh_quote(image.path) .. " && notify-send " .. sh_quote("❌ File removed: " .. image.path)
		)
		swayimg.imagelist.remove(image.path)
	end
end)
swayimg.gallery.on_key("Ctrl+g", function()
	local image = swayimg.gallery.get_image()
	if image then
		os.execute("gimp " .. sh_quote(image.path))
	end
end)

-- Gallery scroll (your original mapping: horizontal scroll is inverted)
swayimg.gallery.on_scroll(function(kmods, horizontal, vertical)
	if kmods == "" then
		if horizontal < 0 then
			swayimg.gallery.select("right")
		elseif horizontal > 0 then
			swayimg.gallery.select("left")
		end
		if vertical < 0 then
			swayimg.gallery.select("up")
		elseif vertical > 0 then
			swayimg.gallery.select("down")
		end
	elseif kmods == "Ctrl" then
		if vertical < 0 then
			swayimg.gallery.thumb_size = swayimg.gallery.thumb_size + 20
		elseif vertical > 0 then
			swayimg.gallery.thumb_size = math.max(20, swayimg.gallery.thumb_size - 20)
		end
	end
end)

swayimg.gallery.on_mouse("MouseLeft", function()
	swayimg.mode = "viewer"
end)

--------------------------------------------------------------------------------
-- Window resize: force scale for tiling compositors
--------------------------------------------------------------------------------
-- viewer functions raise "Required mode is not active" outside viewer mode
swayimg.on_window_resize(function()
	if swayimg.mode == "viewer" then
		swayimg.viewer.set_fix_scale("optimal")
	end
end)
