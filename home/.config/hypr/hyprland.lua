-- Main Hyprland config
-- Split into modules for better organization

-- Core modules
require("modules.settings")
require("modules.monitors")
require("modules.keybinds")
require("modules.autostart")
require("modules.windowrules")

-- Optional modules (uncomment as needed)
-- require("modules.permissions")
require("modules.devices")

-- The programs module is imported by other modules
-- You can override program paths here if needed
