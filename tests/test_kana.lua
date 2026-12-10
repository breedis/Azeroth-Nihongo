-- Dakuten signs: base kana have the right number of strokes; the quiz names the base.
dofile(TEST_DIR .. "harness.lua")
local n = 0
for k, v in pairs(ns.KANA_BASE) do
  n = n + 1
  local a, b = ns.DecodeStrokes(k), ns.DecodeStrokes(v.base)
  assert(a and b and #a.strokes - #b.strokes == (v.mark == "dakuten" and 2 or 1), k)
end
assert(n == 52, "pairs " .. n)
ns.DB.quiz.writeNewKana = false; ns.DB.quiz.mode = "kana"; ns.DB.quiz.kanaDakuten = true
ns.ToggleQuiz()
local seen = 0
for i = 1, 300 do
  ns.QuizNext()
  local q = ns.QuizCurrent()
  if q and q.kana and ns.KANA_BASE[q.target:sub(1, 3)] then
    ns.QuizAnswer(q.correct)
    for _, l in ipairs(find("dakuten")) do if l:find(" = ") and l:find("%[") then seen = seen + 1 end end
  end
end
assert(seen > 0, "no base line in the feedback")
print("kana OK")
