-- Font choice: old saved data moves to ARHei (1.10.16); fonts of addons that are not loaded are skipped.
AzerothNihongoDB = { fontIndex = 2, fontListVersion = 3 }
IsAddOnLoaded = function(n) return n == "AzerothNihongo" end
dofile(TEST_DIR .. "harness.lua")
assert(ns.fontPath:find("ARHei", 1, true), "start: " .. tostring(ns.fontPath))
assert(ns.fontIdx == 1)
ns.CycleFont(); assert(ns.fontIdx == 2, "bundled font")
ns.CycleFont(); assert(ns.fontIdx == 4, "skips the missing addon's font")
ns.CycleFont(); assert(ns.fontIdx == 1)
ns.FontCheck()
assert(ns.QuizFontInfo():find("Quiz question"))
print("fonts OK")
