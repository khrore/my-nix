-- Personal autostart. This event runs only at startup, never on a normal reload.
-- NixOS starts Elephant with the graphical session.
hl.on("hyprland.start", function()
	hl.exec_cmd("uwsm-app -- walker --gapplication-service")
end)
