-- Edit monitor rules here. desktop.monitor preserves their options when cycling scale.
-- Inspect available outputs with: hyprctl monitors
-- Toolkit scaling belongs in ~/.config/uwsm/env and takes effect at the next login.

-- Use the desktop preset unless a fullscreen app requests HDR.
hl.config({ render = { cm_enabled = true, cm_auto_hdr = 1 } })
desktop.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

-- highrr picks 1440p at 144 Hz over HDMI. Keep the same workspace size at native 4K.
desktop.monitor({
	output = "desc:Acer Technologies XV275K V 94320349C2X00",
	mode = "3840x2160@120",
	position = "auto",
	scale = 1.5,
	bitdepth = 10,
	cm = "srgb",
	sdrbrightness = 1.0,
	sdr_max_luminance = 417,
	sdrsaturation = 1.0,
	vrr = 2, -- Fullscreen only, when supported by the link.
})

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
