local home = os.getenv("HOME")
-- session bindings
rex.mode("session_edit", { exclusive = true })
rex.bind("alt+F12", "client.mode.enter", { name = "session_edit" })
rex.bind("session_edit/o", "session.new")
rex.bind("session_edit/r", "session.rename")
rex.bind("session_edit/x", "session.close")
rex.bind("session_edit/c", "session.collapse")
rex.bind("session_edit/shift+c", "session.collapse_others")
rex.bind("session_edit/e", "session.expand")
rex.bind("session_edit/u", "session.undo_close")
rex.bind("session_edit/enter", "client.mode.exit")
rex.bind("ctrl+shift+n", "session.next")
rex.bind("ctrl+shift+p", "session.previous")

-- appearance bindings
rex.mode("appearance", { exclusive = true })
rex.bind("alt+F8", "client.mode.enter", { name = "appearance" })
rex.bind("appearance/t", "client.theme.change")
rex.bind("appearance/enter", "client.mode.exit")

-- tab bindings
rex.bind("cmd+t", "client.tab.new")
rex.bind("ctrl+a>x", "client.tab.close")
rex.mode("tab_edit", { exclusive = true })
rex.bind("alt+F11", "client.mode.enter", { name = "tab_edit" })
rex.bind("tab_edit/o", "client.tab.new")
rex.bind("tab_edit/p", "client.tab.move.backward")
rex.bind("tab_edit/n", "client.tab.move.forward")
rex.bind("tab_edit/r", "client.tab.rename")
rex.bind("tab_edit/t", "client.tab_style.toggle")
rex.bind("tab_edit/h", "client.sidebar.toggle")
rex.bind("tab_edit/enter", "client.mode.exit")

-- pane navigation bindings
rex.bind("ctrl+a>l", "pane.split", { direction = "right" })
rex.bind("ctrl+a>j", "pane.split", { direction = "down" })
rex.bind("ctrl+a>z", "pane.zoom")

-- Navigate between panes
rex.bind("alt+F1", "pane.focus", { direction = "right" })
rex.bind("alt+F2", "pane.focus", { direction = "left" })
rex.bind("alt+F3", "pane.focus", { direction = "up" })
rex.bind("alt+F4", "pane.focus", { direction = "down" })

rex.bind("ctrl+a>k", "pane.send_key", { key = "ctrl+l" })
rex.mode("pane_action", { exclusive = true })
rex.bind("alt+p", "client.mode.enter", { name = "pane_action" })

rex.bind("pane_action/h", "pane.focus", { direction = "left" })
rex.bind("pane_action/l", "pane.focus", { direction = "right" })
rex.bind("pane_action/k", "pane.focus", { direction = "up" })
rex.bind("pane_action/j", "pane.focus", { direction = "down" })
rex.bind("pane_action/x", "client.close")
rex.bind("pane_action/p", "pane.insert_path")
rex.bind("pane_action/f", "pane.insert_file")
rex.bind("pane_action/c", "pane.copy_id")
rex.bind("pane_action/s", "pane.select_all")
rex.bind("pane_action/y", "pane.copy")
rex.bind("pane_action/i", "pane.insert_photo")
rex.bind("pane_action/r", "pane.rename")
rex.bind("pane_action/n", "pane.new_floating")
rex.bind("pane_action/m", "pane.minimize_floating")
rex.bind("pane_action/a", "pane.minimize_all_floating")
rex.bind("pane_action/left", "pane.resize", { direction = "left" })
rex.bind("pane_action/right", "pane.resize", { direction = "right" })
rex.bind("pane_action/up", "pane.resize", { direction = "up" })
rex.bind("pane_action/down", "pane.resize", { direction = "down" })

-- Hold shift for bigger steps
rex.bind("pane_action/shift+left", "pane.resize", {
	direction = "left",
	amount = 15,
})
rex.bind("pane_action/shift+right", "pane.resize", {
	direction = "right",
	amount = 15,
})

rex.bind("pane_action/shift+0", "pane.balance")
rex.bind("pane_action/enter", "client.mode.exit")

-- pane movement bindings
rex.mode("move_pane", { exclusive = true })
rex.bind("alt+m", "client.mode.enter", { name = "move_pane" })

rex.bind("move_pane/h", "pane.move", { direction = "left" })
rex.bind("move_pane/l", "pane.move", { direction = "right" })
rex.bind("move_pane/k", "pane.move", { direction = "up" })
rex.bind("move_pane/j", "pane.move", { direction = "down" })
rex.bind("move_pane/t", "pane.move_to_tab")
rex.bind("move_pane/n", "pane.move_to_new_tab")
rex.bind("move_pane/f", "pane.float")
rex.bind("move_pane/enter", "client.mode.exit")

-- scroll terminal
rex.mode("scroll_term", { exclusive = true })
rex.bind("alt+F9", "client.mode.enter", { name = "scroll_term" })
rex.bind("scroll_term/k", "client.scroll.lines", { count = -5 })
rex.bind("scroll_term/j", "client.scroll.lines", { count = 5 })
rex.bind("scroll_term/n", "client.scroll.lines", { count = 1 })
rex.bind("scroll_term/p", "client.scroll.lines", { count = -1 })
rex.bind("scroll_term/shift+k", "client.scroll.page_up")
rex.bind("scroll_term/shift+j", "client.scroll.page_down")
rex.bind("scroll_term/g", "client.scroll.top")
rex.bind("scroll_term/shift+g", "client.scroll.bottom")
rex.bind("scroll_term/enter", "client.mode.exit")

-- custom ui

-- Open project picker
rex.action({
	name = "open_project",
	title = "Open Project",
	category = "Projects",

	run = function(ctx, args)
		local dir, why = rex.ui.pick({
			title = "Open project",
			placeholder = "Filter projects",
			items = {
				{
					id = home .. "/.dotfiles/.config/rex",
					title = "rex",
					subtitle = "~/.dotfiles/.config/rex",
					icon = "folder",
				},
			},
		})

		if dir == nil then
			return
		end

		local window, err = rex.session.new_window({
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				options = { cwd = dir },
			}),
		})

		if err ~= nil then
			error(err, 0)
		end
	end,
})

-- Action Keybinding
rex.bind("alt+F10", "open_project")
