-- Import programs
local progs = require("modules.programs")



-- Autostart
hl.on("hyprland.start", function() 
    -- Notification daemon
    hl.exec_cmd("mako")
    
    -- Status bar
    hl.exec_cmd("waybar")
    
    -- Wallpaper daemon
    hl.exec_cmd("swww-daemon")
    hl.exec_cmd("swww img ~/.config/hypr/wallpapers/default.jpg")
    
    -- Authentication agent
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    
    -- Network manager applet
    hl.exec_cmd("nm-applet")
    
    -- Clipboard manager
    hl.exec_cmd("wl-clipboard-history -t")
    
    -- Idle management
    hl.exec_cmd("hypridle")

    -- waybar
    hl.dsp.exec_cmd("waybar &")

    hl.exec_cmd("hyprpaper")
    
    -- Your favorite apps
    -- hl.exec_cmd(progs.browser)
end)
