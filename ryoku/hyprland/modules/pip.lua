-- Browser Picture-in-Picture: the small video window Firefox and Chromium open
-- for a page's video always floats, and by default it is pinned, so it stays on
-- screen on every workspace. `ryoku-pip-pin` (a pin in the bar's tray, started
-- below) turns the pinning on or off; floating is always on.
--
-- Matched by title only, so it holds for Firefox ("Picture-in-Picture") and for
-- Chromium browsers ("Picture in picture") whatever their window class.
local PIP_TITLE = "^(Picture-in-Picture|Picture in picture)$"
local PIP_TITLES = { ["Picture-in-Picture"] = true, ["Picture in picture"] = true }

-- "off" turns the pinning off; no file means on. ryoku-pip-pin writes it.
local PIP_PIN_STATE = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state"))
    .. "/pip-pin/state"

local function pip_pin_wanted()
    local f = io.open(PIP_PIN_STATE, "r")
    if not f then return true end
    local value = f:read("l")
    f:close()
    return value ~= "off"
end

hl.window_rule({
    name  = "float-browser-pip",
    match = { title = PIP_TITLE },
    float = true,
})

local pip_pin_rule = hl.window_rule({
    name    = "pin-browser-pip",
    match   = { title = PIP_TITLE },
    pin     = true,
    enabled = pip_pin_wanted(),
})

-- Called by ryoku-pip-pin through `hyprctl eval` after it writes the state: the
-- rule follows it for new windows, and PiP windows already open are pinned or
-- unpinned at once. Global so the eval can reach it.
function pip_pin_apply()
    local on = pip_pin_wanted()
    pip_pin_rule:set_enabled(on)
    for _, w in ipairs(hl.get_windows()) do
        if PIP_TITLES[w.title] and w.floating and w.pinned ~= on then
            hl.dispatch(hl.dsp.window.pin({ action = on and "enable" or "disable", window = "address:" .. w.address }))
        end
    end
end

-- The tray pin. One instance per session: a second start exits quietly.
hl.on("hyprland.start", function()
    hl.exec_cmd("command -v ryoku-pip-pin >/dev/null 2>&1 && ryoku-pip-pin tray")
end)
