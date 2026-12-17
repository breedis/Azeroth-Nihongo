-- Typing practice: romaji -> kana like a Japanese keyboard, and the practice window.
dofile(TEST_DIR .. "harness.lua")
local R = ns.RomajiToKana
local cases = {
  { "ka", "か" }, { "shi", "し" }, { "si", "し" }, { "chi", "ち" }, { "tsu", "つ" }, { "fu", "ふ" },
  { "kya", "きゃ" }, { "sha", "しゃ" }, { "ja", "じゃ" }, { "jya", "じゃ" }, { "cho", "ちょ" },
  { "kka", "っか" }, { "matte", "まって" }, { "kitte", "きって" },
  { "konnichiha", "こんにちは" }, { "konnnichiha", "こんにちは" }, { "onna", "おんな" }, { "konna", "こんな" }, { "sannin", "さんにん" }, { "kanji", "かんじ" }, { "shinbun", "しんぶん" },
  { "hon'ya", "ほんや" }, { "tanin", "たにん" }, { "kon'ya", "こんや" },
  { "ra-men", "らーめん" }, { "wo", "を" }, { "xtu", "っ" }, { "xya", "ゃ" },
  { ",", "、" }, { ".", "。" }, { "[", "「" }, { "]", "」" }, { "/", "・" },
  { "vu", "ゔ" }, { "fa", "ふぁ" }, { "di", "ぢ" }, { "du", "づ" },
}
for _, c in ipairs(cases) do
  local k, rest = R(c[1], true)
  assert(k == c[2] and rest == "", ("%s -> %s (%s), want %s"):format(c[1], k, rest, c[2]))
end
-- not finished yet: the letters wait
local k, rest = R("ky", false); assert(k == "" and rest == "ky")
k, rest = R("kan", false); assert(k == "か" and rest == "n", k .. "|" .. rest)
k, rest = R("kan", true); assert(k == "かん")
-- the keys shown for a kana give that kana back: every quiz kana and every word
for _, kana in ipairs(ns.KanaPool("both", true, true)) do
  local typed = ns.KanaToKeys(kana)
  assert(R(typed, true) == ns.ToHira(kana), ("%s typed %s gives %s"):format(kana, typed, R(typed, true)))
end
local bad = {}
for key, e in pairs(ns.dict) do
  if e.kana then
    local want = ns.ToHira(e.kana:gsub("%s", ""))
    local typed = ns.KanaToKeys(e.kana)
    if R(typed, true) ~= want then bad[#bad + 1] = e.kana .. " -> " .. typed .. " -> " .. R(typed, true) end
  end
end
assert(#bad == 0, #bad .. " words cannot be typed, e.g. " .. table.concat(bad, "; ", 1, math.min(5, #bad)))
-- the window: every set opens and an answer can be typed
local box = _G.AzerothNihongoTypeBox
for _, set in ipairs({ "hira", "kata", "kanji", "words", "symbols" }) do
  ns.ToggleTyping(set)
  assert(ns.TypingIsShown(), set)
  for i = 1, 30 do
    local cur = find("Correct")
    -- type the hint romaji of the shown item by reading the feedback after Hint
    box:SetText("zzz")
    box._scripts.OnEnterPressed(box)
    assert(#find("Not quite") > 0, "wrong answer not marked in " .. set)
    box._scripts.OnEnterPressed(box) -- next
  end
  ns.ToggleTyping()
  assert(not ns.TypingIsShown())
end
local right = 0
for k, s in pairs(ns.DB.typing) do right = right + (s.w or 0) end
assert(right == 150, "wrong answers recorded: " .. right)
-- typing the right romaji answers every set
local function up(f, name) local i = 1 while true do local n, v = debug.getupvalue(f, i); if not n then return end; if n == name then return v end; i = i + 1 end end
local S = up(ns.ToggleTyping, "S")
local before = 0
for _, set in ipairs({ "hira", "kata", "kanji", "words", "symbols" }) do
  ns.ToggleTyping(set)
  for i = 1, 40 do
    local romaji = S.item.keys
    box:SetText(romaji)
    box._scripts.OnTextChanged(box, true)
    if not S.answered then box._scripts.OnEnterPressed(box) end
    assert(S.answered and #find("Correct!") > 0, ("%s: %s typed %s"):format(set, S.item.show, romaji))
    box._scripts.OnEnterPressed(box)
  end
  ns.ToggleTyping()
end
local r = 0
for _, s in pairs(ns.DB.typing) do r = r + (s.r or 0) end
assert(r == 200, "right answers recorded: " .. r)
-- Mode and Kana buttons; old saved data (typeSet, hira:/kata: stats) is moved over
ns.ToggleTyping("both"); assert(S.set == "both")
ns.ToggleTyping("kata"); assert(S.set == "kata" and ns.DB.typeMode == "kana" and ns.DB.typeKana == "kata")
ns.ToggleTyping("symbols"); assert(S.set == "symbols")
for i = 1, 20 do assert(not ns.KANA_BASE[S.key] and S.key ~= "ぁ" and S.key ~= "っ", "small kana in symbols"); ns.ToggleTyping("symbols") ; ns.ToggleTyping("symbols") end
ns.ToggleTyping()
ns.DB.typeSet = "hira"; ns.DB.typeMode = nil
ns.DB.typing["hira:か"] = { r = 2, w = 1 }; ns.DB.typing["kata:か"] = { r = 1 }
ns.ToggleTyping()
assert(ns.DB.typeMode == "kana" and ns.DB.typeKana == "hira" and ns.DB.typeSet == nil)
assert(ns.DB.typing["hira:か"] == nil and ns.DB.typing["kana:か"].r >= 3, "stats moved")
-- Words: shown as kana, kanji + kana or kanji
ns.ToggleTyping("words")
local kb
for _, f in ipairs({ "kana", "both", "kanji" }) do
  ns.DB.typeWords = f
  for i = 1, 30 do
    ns.ToggleTyping("words")
    local e = ns.dict[S.key]
    if f == "kana" then assert(S.item.show == e.kana, "kana only") end
    if f == "kanji" and e.kanji then assert(S.item.show == e.kanji) end
    if f == "both" and e.kanji then assert(S.item.show == e.kanji and S.item.sub:find(e.kana, 1, true)) end
  end
end
ns.ToggleTyping()
print("typing OK")
