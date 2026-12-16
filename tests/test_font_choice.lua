-- The chosen font is always used, even when the game's check refuses it.
AzerothNihongoDB = { fontIndex = 1, fontListVersion = 5 }
FONTS_REFUSE = true
dofile(TEST_DIR .. "harness.lua")
assert(ns.fontIdx == 1 and ns.fontPath:find("ARHei", 1, true), tostring(ns.fontPath))
FONTS_REFUSE = false
print("font choice OK")
