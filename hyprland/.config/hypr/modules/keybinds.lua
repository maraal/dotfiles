local term_entry, term_bin = "foot.desktop", "foot"

local function app(cmd)
    return hl.dsp.exec_cmd("uwsm app -- " .. cmd)
end

local function term(cmd)
    return app(cmd and (term_bin .. " -e " .. cmd) or term_entry)
end


local mainMod = "SUPER"
local mainModShift = mainMod .. " + SHIFT"
local mainModControl = mainMod .. " + CONTROL"

local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + Return", term())

hl.bind(mainModShift.. " + M", hl.dsp.exec_cmd("uwsm stop"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainModShift .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Navigation
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy"))

-- Shortcuts
hl.bind(mainMod .. " + B", term("bluetuith"))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("fuzzel --launch-prefix='uwsm app -- '"))
hl.bind(mainMod .. " + E", app("thunar.desktop"))
hl.bind(mainMod .. " + W", app("zen.desktop"))
hl.bind(mainModShift .. " + W", app("zen.desktop:new-blank-window"))
hl.bind(mainModControl .. " + W", app("zen.desktop:new-private-window"))
hl.bind(mainMod .. " + R", app("zen.desktop:new-blank-window http://localhost:8080/"))
hl.bind(mainModShift .. " + P", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mainModShift .. " + R", hl.dsp.exec_cmd("systemctl reboot"))

-- Screenshots
hl.bind("Print", hl.dsp.exec_cmd("hyprcap shot region -c -w"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("hyprcap shot monitor:active -c -w"))
hl.bind(mainModShift .. " + Print", hl.dsp.exec_cmd("hyprcap shot window:active -c -w"))

-- Lockscreen
hl.bind(mainModShift .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Volume (Fn+F1/F2/F3 no Nitro ANV15-52)
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%-"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+"))
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

-- Brilho (requer: sudo pacman -S brightnessctl)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-"))
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 10%+"))

-- Controles de mídia (Fn+F5/F6/F7 ou teclas dedicadas)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

