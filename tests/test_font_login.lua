-- At login the game refuses every font (not loaded yet): the saved font must still be
-- used, and it is checked again after the loading screen.
AzerothNihongoDB = { fontIndex = 2, fontListVersion = 4 }
local timers = {}
C_Timer = { After = function(d, f) timers[#timers + 1] = { d, f } end }
FONTS_REFUSE = true
dofile(TEST_DIR .. "harness.lua")
assert(ns.fontPath and ns.fontPath:find("japanese", 1, true), "font at login: " .. tostring(ns.fontPath))
assert(ns.fontUnconfirmed == true)
FONTS_REFUSE = false
for _, f in ipairs(HANDLERS.PLAYER_ENTERING_WORLD or {}) do f._scripts.OnEvent(f, "PLAYER_ENTERING_WORLD") end
for _, t in ipairs(timers) do t[2]() end
assert(ns.fontUnconfirmed == false, "checked again after loading")
assert(ns.fontPath:find("japanese", 1, true))
print("font login OK")
