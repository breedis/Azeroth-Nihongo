-- Kana quiz: the wrong answers have ゛/゜ exactly when the asked sign has one.
dofile(TEST_DIR .. "harness.lua")
ns.DB.quiz.writeNewKana = false; ns.DB.quiz.mode = "kana"; ns.DB.quiz.kanaDakuten = true
local function Marked(k) return ns.KANA_BASE[k:sub(1, 3)] ~= nil end
for _, set in ipairs({ "hira", "kata", "both" }) do
  for _, combos in ipairs({ false, true }) do
    ns.DB.quiz.kanaSet, ns.DB.quiz.kanaCombos = set, combos
    if not ns.QuizIsShown() then ns.ToggleQuiz() end
    local marked, pairsSeen = 0, 0
    for i = 1, 400 do
      ns.QuizNext()
      local q = ns.QuizCurrent()
      assert(q and q.kana and #q.options == 4, "four options")
      local m = Marked(q.target)
      if m then marked = marked + 1 end
      local seen = {}
      for _, o in ipairs(q.options) do
        assert(Marked(o) == m, ("%s asked, %s offered"):format(q.target, o))
        assert(ns.IsKatakana(o) == ns.IsKatakana(q.target), "same script")
        local r = ns.KanaRomaji(o)
        assert(not seen[r], "two options read " .. r); seen[r] = true
      end
      -- ぺ asked: べ is among the answers
      local tb = ns.KANA_BASE[q.target:sub(1, 3)]
      if tb and tb.base:find("[はひふへほハヒフヘホ]") then
        for _, o in ipairs(q.options) do
          local ob = ns.KANA_BASE[o:sub(1, 3)]
          if ob and ob.base == tb.base and ob.mark ~= tb.mark then pairsSeen = pairsSeen + 1 end
        end
      end
    end
    assert(marked > 0, "no marked sign asked in " .. set)
    assert(pairsSeen > 0, "no ば/ぱ pair seen in " .. set)
  end
end
print("kana options OK")
