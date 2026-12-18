local wezterm = require("wezterm")

local config = wezterm.config_builder()

-- Carbonfox (from nightfox.nvim, built into wezterm): neutral charcoal, no blue tint
config.color_scheme = "carbonfox"
-- The default (fancy) tab bar ignores the scheme's tab colors: the active tab came out
-- near-black and the inactive ones a lighter grey, so the selected tab looked like the
-- unselected one. Inactive tabs now sink into the bar and the active one is lifted.
config.window_frame = {
	active_titlebar_bg = "#0c0c0c",
	inactive_titlebar_bg = "#0c0c0c",
}
config.colors = {
	tab_bar = {
		inactive_tab_edge = "#0c0c0c",
		active_tab = { bg_color = "#525252", fg_color = "#ffffff", intensity = "Bold" },
		inactive_tab = { bg_color = "#0c0c0c", fg_color = "#828385" },
		inactive_tab_hover = { bg_color = "#252525", fg_color = "#f2f4f8" },
		new_tab = { bg_color = "#0c0c0c", fg_color = "#828385" },
		new_tab_hover = { bg_color = "#252525", fg_color = "#f2f4f8" },
	},
}
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 15.0
config.line_height = 1.15  -- packed lines are harder to scan than small glyphs are to read
config.window_background_opacity = 1
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = "RESIZE"

config.keys = {
	-- Copy the whole pane, scrollback included (wezterm only copies selections by default)
	{
		key = "a",
		mods = "CMD|SHIFT",
		action = wezterm.action_callback(function(window, pane)
			local text = pane:get_lines_as_text(pane:get_dimensions().scrollback_rows)
			window:copy_to_clipboard(text)
			window:toast_notification("wezterm", ("copied %d chars"):format(#text), nil, 2000)
		end),
	},
}

return config
