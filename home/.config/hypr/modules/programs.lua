-- Define your programs here
local terminal    = "kitty"
local fileManager = "nautilus -w"
local menu        = "rofi -show drun -show-icons"
local browser     = "google-chrome-stable"
local launcher    = "rofi -show drun"

-- Export them for other files to use
return {
    terminal    = terminal,
    fileManager = fileManager,
    menu        = menu,
    browser     = browser,
    launcher    = launcher,
}
