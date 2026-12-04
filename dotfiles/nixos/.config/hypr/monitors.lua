-- Edit monitor rules here. desktop.monitor preserves their options when cycling scale.
-- Inspect available outputs with: hyprctl monitors
-- Toolkit scaling belongs in ~/.config/uwsm/env and takes effect at the next login.
desktop.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

-- Avoid NVIDIA HDR modeset failures and a magnified/frozen image on Hyprland 0.57.
-- https://github.com/hyprwm/Hyprland/discussions/16720
desktop.monitor({
	output = "desc:Acer Technologies RG241Y TLWEE0013900",
	mode = "highrr",
	position = "auto",
	scale = 1,
	supports_hdr = -1,
})

-- Example rotated output:
-- desktop.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
