-- ~/.config/rex/init.lua
-- Run `rex config check` then `rex config reload` after editing.

-- ======================== Pane Navigation (Matches VS Code) ========================
rex.bind("ctrl+shift+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+shift+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+shift+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+shift+j", "pane.focus", { direction = "down" })

-- ======================== Splits & Zoom / Fullscreen ========================
-- Matches workbench.action.splitEditor / splitEditorRight / splitEditorLeft
rex.bind("shift+cmd+backspace", "pane.split", { direction = "right" })
rex.bind("cmd+k>cmd+'", "pane.split", { direction = "right" })
rex.bind("cmd+k>cmd+;", "pane.split", { direction = "left" })

-- Matches workbench.action.toggleMaximizedPanel (ctrl+shift+d)
rex.bind("ctrl+shift+d", "pane.zoom")

-- Matches workbench.action.toggleFullScreen (ctrl+f)
rex.bind("ctrl+f", "client.window.fullscreen.toggle")

-- ======================== Tabs (Matches Terminal Management) ========================
-- Matches workbench.action.terminal.new (cmd+shift+,)
rex.bind("shift+cmd+,", "client.tab.new")

-- Matches workbench.action.terminal.focusNext / focusPrevious
rex.bind("shift+cmd+/", "client.tab.next")
rex.bind("shift+cmd+.", "client.tab.previous")

-- Matches quickOpenPrevious / LeastRecentlyUsedEditorInGroup
rex.bind("cmd+'", "client.tab.previous")
rex.bind("cmd+[", "client.tab.next")

-- ======================== Resize Panes (Matches decrease/increaseViewSize) ========================
rex.bind("shift+ctrl+[", "pane.resize", { direction = "left", amount = 5 })
rex.bind("shift+ctrl+]", "pane.resize", { direction = "right", amount = 5 })

-- ======================== New Window & Command Palette ========================
-- Matches workbench.action.newWindow (ctrl+shift+n)
rex.bind("ctrl+shift+n", "client.window.new")

-- Matches Cmd+O Quick Open -> Rex Command Palette
rex.bind("cmd+o", "client.palette.toggle")

-- ======================== Close Pane ========================
-- Kept from your snippet, though ctrl+z normally suspends jobs in Zsh/Vim.
-- Uncomment if you intentionally want to override suspend:
-- rex.bind("ctrl+z", "pane.close")
