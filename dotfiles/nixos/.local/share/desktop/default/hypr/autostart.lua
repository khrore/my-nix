-- Polkit is already started by UWSM/XDG-autostart.
-- UWSM owns propagation of the session environment to D-Bus and systemd.
hl.on("hyprland.start", function()
	for _, command in ipairs({
		"theme-set-browser",
		"theme-set-zed",
		"theme-set-zellij",
		"theme-set-codex",
		"theme-set-throne",
		[[uwsm-app -- swaybg -i "${DESKTOP_ROOT:-${LINUX_SESSION_ROOT:-$HOME/.local/share/desktop}}/current/background" -m fill]],
	}) do
		hl.exec_cmd(command)
	end
end)
