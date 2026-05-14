-- ~/.config/wezterm/wezterm.lua
local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- 1. Load Persistent State
local function get_state()
	local success, state = pcall(require, "state")
	if success then
		return state
	end
	return { color_scheme = "Solarized Dark (Gogh)", tint_color = "#002b36" }
end

local state = get_state()

-- 2. Environment & Rendering
config.default_domain = "WSL:Debian"
config.front_end = "OpenGL"
config.prefer_egl = true
-- This boosts the intensity of every color in your terminal
config.foreground_text_hsb = {
	saturation = 1.4, -- Makes colors (Red, Green, Blue, etc.) 40% more vivid
	brightness = 1.3, -- Makes all text colors 30% brighter
	hue = 1.0, -- Keeps the colors exactly as they are (no shifting)
}

-- Ensure the font is thick enough to show these hard colors clearly
config.font = wezterm.font_with_fallback({
	{ family = "JetBrains Mono", weight = "Bold" },
	{ family = "Fira Code", weight = "Bold" },
	"Monospace",
})
-- 3. Colors & Theme
config.color_scheme = state.color_scheme

-- ─────────────────────────────────────────────
-- 🖼️ BACKGROUND IMAGE CONFIGURATION
-- ─────────────────────────────────────────────
-- Define the path once so we use the exact same one in both places
local MY_IMAGE_PATH = "\\\\wsl.localhost\\Debian\\home\\Bekam\\pictures\\dark_image.png"

config.window_background_opacity = 0
config.window_frame = {
	-- Make the overall container line behind the tabs transparent
	active_titlebar_bg = "#002b36",
	inactive_titlebar_bg = "rgba(0, 0, 0, 0)",
}

config.colors = {
	tab_bar = {
		-- Make the empty spaces on the tab bar strip completely clear
		background = "rgba(0, 0, 0, 0)",

		-- Adjust the behavior of individual tabs
		active_tab = {
			bg_color = "#002b36", -- Clear background for active tab
			fg_color = "#ffffff", -- White text color so you can read it
			italic = false,
		},
		inactive_tab = {
			bg_color = "rgba(0, 0, 0, 0)", -- Clear background for resting tabs
			fg_color = "#888888", -- Dimmed grey text for inactive tabs
		},
		new_tab = {
			bg_color = "rgba(0, 0, 0, 0)", -- Clear background for the [+] button
			fg_color = "#888888",
		},
	},
}

config.background = {
	{
		source = { File = MY_IMAGE_PATH },
		width = "100%",
		height = "100%",
		opacity = 1.0, -- Kept at full opacity as requested
		attachment = "Fixed",
	},
	{
		source = { Color = state.tint_color },
		width = "100%",
		height = "100%",
		opacity = 0.5,
	},
}

-- ─────────────────────────────────────────────
-- 🔤 FONT & UI
-- ─────────────────────────────────────────────
config.font = wezterm.font_with_fallback({
	{ family = "JetBrains Mono", weight = "Regular" },
	{ family = "Fira Code", weight = "Regular" },
	"Monospace",
})
config.font_size = 13.0
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
config.window_decorations = "RESIZE"
-- config.window_padding = { left = 10, right = 10, top = 10, bottom = 10 }

-- ─────────────────────────────────────────────
-- ⌨️ KEY BINDINGS & PERSISTENCE LOGIC
-- ─────────────────────────────────────────────
config.keys = {
	{
		key = "E",
		mods = "CTRL|SHIFT",
		action = wezterm.action.InputSelector({
			title = "🎨 Select Color Scheme",
			fuzzy = true,
			choices = (function()
				local choices = {}
				local schemes = wezterm.color.get_builtin_schemes()
				for name, scheme_data in pairs(schemes) do
					local bg_color = scheme_data.background or "#000000"
					table.insert(choices, {
						label = wezterm.format({
							{ Foreground = { Color = "silver" } },
							{ Text = string.format(" %-45s ", name) },
							{ Background = { Color = bg_color } },
							{ Text = "  " },
						}),
						id = name,
					})
				end
				table.sort(choices, function(a, b)
					return a.id < b.id
				end)
				return choices
			end)(),
			action = wezterm.action_callback(function(window, pane, id, label)
				if id then
					local schemes = wezterm.color.get_builtin_schemes()
					local selected_scheme = schemes[id]
					local new_bg = selected_scheme.background or "#000000"

					window:set_config_overrides({
						color_scheme = id,
						background = {
							-- Layer 1: EXACT same image settings as main config
							{
								source = { File = MY_IMAGE_PATH },
								width = "100%",
								height = "100%",
								opacity = 1.0,
								attachment = "Fixed",
							},
							-- Layer 2: New color, but original 0.3 opacity
							{
								source = { Color = new_bg },
								width = "100%",
								height = "100%",
								opacity = 0.5,
							},
						},
					})
				end
			end),
		}),
	},
}

return config
