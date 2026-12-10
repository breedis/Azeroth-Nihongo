-- Redraw: another font file for a moment, then the real one; only in the first minute.
local timers = {}
C_Timer = { After = function(d, f) timers[#timers + 1] = { d, f } end }
dofile(TEST_DIR .. "harness.lua")
local now = 100
GetTime = function() return now end
ns.DB.quiz.writeNewKana = false; ns.DB.quiz.mode = "kana"
local log = {}
local fs = { _t = "ピ" }
function fs:SetFont(p, s) log[#log + 1] = (p:find("japanese") and "ipa" or p:find("ARHei") and "arhei" or p) .. "/" .. s; return true end
function fs:SetText(t) self._t = t end
function fs:GetText() return self._t end
ns.ReflowText({ { fs, 30 } })
timers[#timers][2]()
assert(log[1] == "ipa/30" and log[2] == "arhei/30" and fs._t == "ピ", table.concat(log, ","))
timers = {}
ns.ToggleQuiz(); ns.QuizNext()
assert(#timers >= 5, "first open")
for _, t in ipairs(timers) do t[2]() end
now = 150; timers = {}; ns.QuizNext(); assert(#timers >= 5, "within the first minute")
now = 200; timers = {}; ns.QuizNext(); assert(#timers == 0, "after a minute")
-- writing window
timers = {}; ns.WriteChar("ヲ"); assert(ns.WritingIsShown())
for _, t in ipairs(timers) do t[2]() end
print("reflow OK")
