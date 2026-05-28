-- ################
-- ### MONITORS ###
-- ################

monitor("eDP-1, 1920x1080@60, 0x0, 1")
monitor("DP-1, 3440x1440@75, -3440x-240, 1")
-- monitor("DP-1, 5120x1440@60, 1920x0, 1")
monitor("DP-2, 1920x1080@75, 1920x0, 1")
monitor(", preferred, auto, 1")

-- ###################
-- ### MY PROGRAMS ###
-- ###################

local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "wofi --show drun --allow-images"
local lock        = "hyprlock"
local browser     = "firefox"
local chatGpt     = "google-chrome-stable --app=https://chatgpt.com --class=ChatGpt"
local claude      = "claude-desktop"

local mainMod     = "SUPER"
local screenshot  = "g=$(slurp -w 1) && sleep 0.1 && grim -c -g \"$g\" - | tee ~/Pictures/Screenshots/shot-$(date +%Y%m%d-%H%M%S).png | wl-copy"
local volRaise    = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && swayosd-client --output-volume raise"
local volLower    = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && swayosd-client --output-volume lower"
local brightRaise = "brightnessctl -e4 -n2 set 5%+ && swayosd-client --brightness raise"
local brightLower = "brightnessctl -e4 -n2 set 5%- && swayosd-client --brightness lower"

-- #############################
-- ### ENVIRONMENT VARIABLES ###
-- #############################

env("XCURSOR_THEME", "bibata-modern-classic")
env("XCURSOR_SIZE", "20")
env("HYPRCURSOR_SIZE", "24")

-- #################
-- ### AUTOSTART ###
-- #################

exec_once(terminal)
exec_once(browser)
exec_once("slack")
exec_once("systemctl --user start hypr-services.target")
exec_once("sleep 2 && awww img /home/marcy/Pictures/wpp/025-AI.gif")
exec_once("~/.config/hypr/scripts/window-history-daemon.sh")
exec_once("hyprctl setcursor bibata-modern-classic 20")

-- #####################
-- ### LOOK AND FEEL ###
-- #####################

general({
    gaps_in             = 3,
    gaps_out            = "0,5,5,5",
    border_size         = 2,
    ["col.active_border"]   = "rgb(db8204) rgb(d804db) 45deg",
    ["col.inactive_border"] = "rgb(350036)",
    resize_on_border    = false,
    allow_tearing       = false,
    layout              = "dwindle",
})

decoration({
    rounding        = 7,
    rounding_power  = 2,
    active_opacity  = 1.0,
    inactive_opacity = 0.80,
    shadow = {
        enabled      = true,
        range        = 4,
        render_power = 3,
        color        = "rgba(1a1a1aee)",
    },
    blur = {
        enabled   = true,
        size      = 3,
        passes    = 1,
        vibrancy  = 0.1696,
    },
})

layerrule("animation none", "match:namespace X")

animations({
    enabled = "yes, please :)",
    bezier = {
        { "easeOutQuint",   0.23, 1,    0.32, 1 },
        { "easeInOutCubic", 0.65, 0.05, 0.36, 1 },
        { "linear",         0,    0,    1,    1  },
        { "almostLinear",   0.5,  0.5,  0.75, 1  },
        { "quick",          0.15, 0,    0.1,  1  },
    },
    animation = {
        { "global",        1, 10,   "default"                    },
        { "border",        1, 5.39, "easeOutQuint"               },
        { "windows",       1, 4.79, "easeOutQuint"               },
        { "windowsIn",     1, 4.1,  "easeOutQuint", "popin 87%"  },
        { "windowsOut",    1, 1.49, "linear",        "popin 87%" },
        { "fadeIn",        1, 1.73, "almostLinear"               },
        { "fadeOut",       1, 1.46, "almostLinear"               },
        { "fade",          1, 3.03, "quick"                      },
        { "layers",        1, 3.81, "easeOutQuint"               },
        { "layersIn",      1, 4,    "easeOutQuint", "fade"       },
        { "layersOut",     1, 1.5,  "linear",        "fade"      },
        { "fadeLayersIn",  1, 1.79, "almostLinear"               },
        { "fadeLayersOut", 1, 1.39, "almostLinear"               },
        { "workspaces",    1, 1.94, "almostLinear", "fade"       },
        { "workspacesIn",  1, 1.21, "almostLinear", "fade"       },
        { "workspacesOut", 1, 1.94, "almostLinear", "fade"       },
        { "zoomFactor",    1, 7,    "quick"                      },
    },
})

-- ####################
-- ### WINDOW RULES ###
-- ####################

windowrule("float on",                     "match:class nm-connection-editor")
windowrule("float on",                     "match:class blueman-manager")
windowrule("float on",                     "match:class org.pulseaudio.pavucontrol")
windowrule("float on",                     "match:class org.gnome.Calendar")
windowrule("float on",                     "match:class ^claude$")
windowrule("size 750 850",                 "match:class ^claude$")
windowrule("match:class ^com-cburch-logisim-Main$, match:xwayland 1, match:float 1, center on", "")
windowrule("size 427 600",                 "match:class org.gnome.Calendar")
windowrule("move 1510 40",                 "match:class org.gnome.Calendar")
windowrule("float on",                     "match:class org.gnome.Calculator")
windowrule("float on",                     "match:class org.gnome.Nautilus")
windowrule("float on",                     "match:class org.gnome.TextEditor")
windowrule("float on",                     "match:title Bitwarden")
windowrule("suppress_event maximize",      "match:class .*")
windowrule("no_focus on",                  "match:class ^$, match:title ^$, match:xwayland 1, match:float 1, match:fullscreen 0, match:pin 0")

-- ###############
-- ### LAYOUTS ###
-- ###############

dwindle({
    preserve_split = true,
})

master({
    new_status = "master",
})

misc({
    force_default_wallpaper = -1,
    disable_hyprland_logo   = false,
})

-- #############
-- ### INPUT ###
-- #############

input({
    kb_layout   = "us",
    kb_variant  = "",
    kb_model    = "",
    kb_options  = "",
    kb_rules    = "",
    follow_mouse = 1,
    sensitivity  = 0,
    touchpad = {
        natural_scroll = true,
    },
})

gesture("3, horizontal, workspace")

device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- ###################
-- ### KEYBINDINGS ###
-- ###################

bind(mainMod, "T",    "exec",            terminal)
bind(mainMod, "W",    "killactive")
bind(mainMod, "K",    "exec",            "~/.config/hypr/scripts/toggle-opaque.sh")
bind(mainMod, "M",    "exit")
bind(mainMod, "F",    "exec",            fileManager)
bind(mainMod, "G",    "exec",            chatGpt)
bind(mainMod, "C",    "exec",            claude)
bind(mainMod, "N",    "exec",            "gnome-text-editor")
bind(mainMod, "V",    "togglefloating")
bind(mainMod, "R",    "exec",            menu)
bind(mainMod, "L",    "exec",            lock)
bind(mainMod, "P",    "pseudo")
bind(mainMod, "Y",    "pin")
bind(mainMod, "J",    "exec",            "hyprctl dispatch layoutmsg togglesplit")
bind(mainMod, "O",    "togglespecialworkspace", "magic")

bind(mainMod .. " SHIFT", "Z",    "exec",            menu)
bind(mainMod .. " SHIFT", "S",    "exec",            screenshot)
bind(mainMod .. " SHIFT", "TAB",  "fullscreen")
bind(mainMod .. " SHIFT", "O",    "movetoworkspace", "special:magic")
bind(mainMod .. " SHIFT", "T",    "exec",            "~/.config/hypr/scripts/reopen-window.sh")

bind(mainMod .. " ALT",  "Z",    "fullscreen")
bind(mainMod .. " ALT",  "Tab",  "cyclenext", "tiled")

bind(mainMod .. " CTRL", "TAB",  "fullscreenstate", "0 2")
bind(mainMod .. " CTRL", "Z",    "fullscreenstate", "0 2")

-- Move focus
bind(mainMod, "left",  "movefocus", "l")
bind(mainMod, "right", "movefocus", "r")
bind(mainMod, "up",    "movefocus", "u")
bind(mainMod, "down",  "movefocus", "d")

-- Switch workspaces
for i = 1, 9 do
    bind(mainMod, tostring(i), "workspace", tostring(i))
    bind(mainMod .. " SHIFT", tostring(i), "movetoworkspace", tostring(i))
end
bind(mainMod, "0", "workspace", "10")
bind(mainMod .. " SHIFT", "0", "movetoworkspace", "10")

-- Workspace scroll / cycle
bind(mainMod, "mouse_down", "workspace", "e+1")
bind(mainMod, "mouse_up",   "workspace", "e-1")
bind(mainMod .. " CTRL", "left",  "workspace", "e-1")
bind(mainMod .. " CTRL", "right", "workspace", "e+1")
bind(mainMod, "Tab", "cyclenext", "floating")

-- Move/resize with mouse
bindm(mainMod, "mouse:272", "movewindow")
bindm(mainMod, "mouse:273", "resizewindow")

-- Volume and brightness
bindel("", "XF86AudioRaiseVolume",  "exec", volRaise)
bindel("", "XF86AudioLowerVolume",  "exec", volLower)
bindel("", "XF86AudioMute",         "exec", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
bindel("", "XF86AudioMicMute",      "exec", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
bindel("", "XF86MonBrightnessUp",   "exec", brightRaise)
bindel("", "XF86MonBrightnessDown", "exec", brightLower)
bindel(mainMod .. " ALT", "up",    "exec", volRaise)
bindel(mainMod .. " ALT", "down",  "exec", volLower)
bindel(mainMod .. " ALT", "left",  "exec", brightLower)
bindel(mainMod .. " ALT", "right", "exec", brightRaise)

-- Media keys
bindl("", "XF86AudioNext",  "exec", "playerctl next")
bindl("", "XF86AudioPause", "exec", "playerctl play-pause")
bindl("", "XF86AudioPlay",  "exec", "playerctl play-pause")
bindl("", "XF86AudioPrev",  "exec", "playerctl previous")

-- Accented characters
bind("CTRL ALT",  "N", "exec", "wtype ñ")
bind("SHIFT ALT", "N", "exec", "wtype Ñ")
bind("CTRL ALT",  "C", "exec", "wtype ç")
bind("SHIFT ALT", "C", "exec", "wtype Ç")
