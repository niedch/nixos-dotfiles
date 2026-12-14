local mainMod     = "SUPER"
local ipc         = "noctalia msg "
local terminal    = "ghostty"
local fileManager = "nautilus"
local terminalClass = "com.mitchellh.ghostty"

local function copyPasteShortcut(key)
    return function()
        local w = hl.get_active_window()
        local mods = "CTRL"
        if w ~= nil and w.class == terminalClass then
            mods = "CTRL + SHIFT"
        end
        hl.dispatch(hl.dsp.send_shortcut({ mods = mods, key = key, window = "activewindow" }))
    end
end

-- Unbind any existing binding for `combo` before binding ours,
-- so this config reliably replaces rather than stacks on top of it.
local function bind(combo, dispatcher, opts)
    hl.unbind(combo)
    return hl.bind(combo, dispatcher, opts)
end

-- Apps & Window Management
bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
bind(mainMod .. " + W",      hl.dsp.window.close())
bind(mainMod .. " + L",         hl.dsp.window.float({ action = "toggle" }))
bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))
bind(mainMod .. " + C",         copyPasteShortcut("c"))
bind(mainMod .. " + V",         copyPasteShortcut("v"))
bind(mainMod .. " + F", function()
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
end)

-- Noctalia IPC
bind(mainMod .. " + Space",        hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
bind(mainMod .. " + S",            hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
bind(mainMod .. " + comma",        hl.dsp.exec_cmd(ipc .. "settings-toggle"))
bind("ALT + Tab",                  hl.dsp.exec_cmd(ipc .. "window-switcher hold"))
bind("ALT + SHIFT + Tab",          hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"))

-- Screenshots (Noctalia built-in)
bind("Print",                      hl.dsp.exec_cmd(ipc .. "screenshot-fullscreen"))
bind(mainMod .. " + SHIFT + S",    hl.dsp.exec_cmd(ipc .. "panel-toggle screenshot"))

-- Lock screen & Session power menu
bind(mainMod .. " + escape",        hl.dsp.exec_cmd(ipc .. "session lock"))
bind(mainMod .. " + SHIFT + L",     hl.dsp.exec_cmd(ipc .. "session lock"))
bind(mainMod .. " + SHIFT + Q",     hl.dsp.exec_cmd(ipc .. "panel-toggle session"))

-- AI Mirror kill switch
bind(mainMod .. " + SHIFT + escape", hl.dsp.exec_cmd("ai-mirror control off"))

-- Media & Brightness keys
bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(ipc .. "volume-up"),     { locked = true, repeating = true })
bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(ipc .. "volume-down"),   { locked = true, repeating = true })
bind("XF86AudioMute",         hl.dsp.exec_cmd(ipc .. "volume-mute"),   { locked = true, repeating = true })
bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(ipc .. "brightness-up"), { locked = true, repeating = true })
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"), { locked = true, repeating = true })

-- Focus navigation (arrows & hjkl)
bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))
bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }))

-- Move window (arrows & hjkl)
bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))
bind(mainMod .. " + SHIFT + H",     hl.dsp.window.move({ direction = "left" }))
bind(mainMod .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up" }))
bind(mainMod .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down" }))

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    bind(mainMod .. " + " .. key,               hl.dsp.focus({ workspace = i }))
    bind(mainMod .. " + SHIFT + " .. key,       hl.dsp.window.move({ workspace = i }))
    bind(mainMod .. " + SHIFT + ALT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Corne-keyboard workspace bindings (CTRL + ALT + Q/W/E/R/T/Y/U/I/O/P)
local corne_keys = { "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P" }
for i, key in ipairs(corne_keys) do
    bind("CTRL + ALT + " .. key,                      hl.dsp.focus({ workspace = i }))
    bind("CTRL + ALT + SHIFT + " .. key,              hl.dsp.window.move({ workspace = i }))
    bind("CTRL + ALT + SHIFT + " .. mainMod .. " + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Workspace-to-monitor moves
bind(mainMod .. " + Tab",                 hl.dsp.workspace.move({ monitor = "+1" }))
bind(mainMod .. " + SHIFT + Tab",         hl.dsp.workspace.move({ monitor = "-1" }))
bind("CTRL + ALT + Tab",                  hl.dsp.workspace.move({ monitor = "+1" }))
bind("CTRL + ALT + SHIFT + Tab",          hl.dsp.workspace.move({ monitor = "-1" }))

-- Workspace history and mouse wheel cycling
bind(mainMod .. " + CTRL + Tab",          hl.dsp.focus({ workspace = "previous" }))
bind(mainMod .. " + mouse_down",          hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + mouse_up",            hl.dsp.focus({ workspace = "e-1" }))

-- Special Workspaces (H & G)
bind("CTRL + ALT + H",                    hl.dsp.workspace.toggle_special("h-workspace"))
bind("CTRL + ALT + G",                    hl.dsp.workspace.toggle_special("g-workspace"))
bind(mainMod .. " + G",                   hl.dsp.workspace.toggle_special("g-workspace"))
bind("CTRL + ALT + SHIFT + H",            hl.dsp.window.move({ workspace = "special:h-workspace", follow = false }))
bind("CTRL + ALT + SHIFT + G",            hl.dsp.window.move({ workspace = "special:g-workspace", follow = false }))

-- Mouse dragging
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
