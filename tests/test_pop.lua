-- Pop quiz: none in the first minute after login, none while the addon is off.
dofile(TEST_DIR .. "harness.lua")
local now = 100
GetTime = function() return now end
ns.DB.quiz.writeNewKana = false
assert(ns.PopQuiz("timer") == false, "right at login")
now = 170
ns.DB.enabled = false
assert(ns.PopQuiz("quest") == false and ns.PopQuiz("timer") == false, "while off")
assert(ns.NextPopIn() == nil)
assert(ns.PopStatus():find("turned off"))
ns.DB.enabled = true
assert(ns.PopQuiz("timer") == true, "after a minute, on")
print("pop OK")
