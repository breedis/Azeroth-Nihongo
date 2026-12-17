-- Typing practice: write Japanese with the keyboard, the way it is typed on a computer.
-- You type romaji and it turns into kana as you type (ka -> か, kya -> きゃ, kka -> っか,
-- nn -> ん, - -> ー, , -> 、). Sets: hiragana, katakana, kanji (type a reading), words
-- and symbols (punctuation and small kana).
-- Open: Ctrl+Shift-click the JP button, /jp type, or the options. Esc closes.
local _, ns = ...

local DEFAULT_FONT = "Fonts\\FRIZQT__.TTF"
-- Like the quiz: a mode, and for kana which kana.
local MODES = { "kana", "kanji", "words", "symbols" }
local MODE_LABEL = { kana = "Kana", kanji = "Kanji", words = "Words", symbols = "Symbols" }
local KANAS = { "hira", "kata", "both" }
local KANA_LABEL = { hira = "Hiragana", kata = "Katakana", both = "Both" }
-- How a word is shown in Words mode: kana only (easiest), kanji with kana, or kanji.
local SHOWS = { "kana", "both", "kanji" }
local SHOW_LABEL = { kana = "Kana", both = "Kanji + kana", kanji = "Kanji" }
local function IsKanaSet(set) return set == "hira" or set == "kata" or set == "both" end

---------------------------------------------------------------------------
-- Romaji -> kana, like a Japanese keyboard (IME)
---------------------------------------------------------------------------
local R2K = {}
local function Add(list)
  for i = 1, #list, 2 do R2K[list[i]] = list[i + 1] end
end
Add({
  "a","あ", "i","い", "u","う", "e","え", "o","お",
  "ka","か", "ki","き", "ku","く", "ke","け", "ko","こ",
  "sa","さ", "si","し", "shi","し", "su","す", "se","せ", "so","そ",
  "ta","た", "ti","ち", "chi","ち", "tu","つ", "tsu","つ", "te","て", "to","と",
  "na","な", "ni","に", "nu","ぬ", "ne","ね", "no","の",
  "ha","は", "hi","ひ", "hu","ふ", "fu","ふ", "he","へ", "ho","ほ",
  "ma","ま", "mi","み", "mu","む", "me","め", "mo","も",
  "ya","や", "yu","ゆ", "yo","よ",
  "ra","ら", "ri","り", "ru","る", "re","れ", "ro","ろ",
  "la","ら", "li","り", "lu","る", "le","れ", "lo","ろ",
  "wa","わ", "wi","うぃ", "we","うぇ", "wo","を",
  "ga","が", "gi","ぎ", "gu","ぐ", "ge","げ", "go","ご",
  "za","ざ", "zi","じ", "ji","じ", "zu","ず", "ze","ぜ", "zo","ぞ",
  "da","だ", "di","ぢ", "du","づ", "de","で", "do","ど",
  "ba","ば", "bi","び", "bu","ぶ", "be","べ", "bo","ぼ",
  "pa","ぱ", "pi","ぴ", "pu","ぷ", "pe","ぺ", "po","ぽ",
  "va","ゔぁ", "vi","ゔぃ", "vu","ゔ", "ve","ゔぇ", "vo","ゔぉ",
  "fa","ふぁ", "fi","ふぃ", "fe","ふぇ", "fo","ふぉ",
  "je","じぇ", "che","ちぇ", "she","しぇ", "ye","いぇ",
  "thi","てぃ", "dhi","でぃ", "twu","とぅ", "dwu","どぅ", "who","うぉ",
  "thu","てゅ", "dhu","でゅ",
  "xa","ぁ", "xi","ぃ", "xu","ぅ", "xe","ぇ", "xo","ぉ",
  "xya","ゃ", "xyu","ゅ", "xyo","ょ", "xtu","っ", "xtsu","っ", "xwa","ゎ",
  "lya","ゃ", "lyu","ゅ", "lyo","ょ", "ltu","っ", "ltsu","っ",
  "nn","ん", "n'","ん",
})
-- ky + a -> きゃ, sh + a -> しゃ ...
local YOON = {
  ky = "き", gy = "ぎ", sy = "し", sh = "し", zy = "じ", jy = "じ", j = "じ",
  ty = "ち", cy = "ち", ch = "ち", dy = "ぢ", ny = "に", hy = "ひ", by = "び",
  py = "ぴ", my = "み", ry = "り", ly = "り",
}
local SMALL = { a = "ゃ", u = "ゅ", o = "ょ" }
for c, k in pairs(YOON) do
  for v, s in pairs(SMALL) do
    if not R2K[c .. v] then R2K[c .. v] = k .. s end
  end
end
local SYMBOL_KEYS = {
  ["-"] = "ー", [","] = "、", ["."] = "。", ["["] = "「", ["]"] = "」",
  ["/"] = "・", ["~"] = "〜", ["!"] = "！", ["?"] = "？",
}
-- Every start of a key, to tell "not finished yet" from "not a kana".
local PREFIX = {}
for k in pairs(R2K) do
  for i = 1, #k - 1 do PREFIX[k:sub(1, i)] = true end
end

local function IsVowel(c) return c:find("^[aeiou]$") ~= nil end

-- Turns typed romaji into hiragana. Returns the kana and what is left over (letters
-- that do not make a kana yet). With final = true a last "n" becomes ん.
function ns.RomajiToKana(s, final)
  s = (s or ""):lower():gsub("%s", "")
  local out, i = {}, 1
  while i <= #s do
    local c = s:sub(i, i)
    local nxt = s:sub(i + 1, i + 1)
    if SYMBOL_KEYS[c] then
      out[#out + 1] = SYMBOL_KEYS[c]; i = i + 1
    elseif c == "n" and nxt ~= "" and nxt ~= "n" and nxt ~= "'" and not IsVowel(nxt) and nxt ~= "y" then
      out[#out + 1] = "ん"; i = i + 1
    elseif c == "n" and nxt == "n" and (IsVowel(s:sub(i + 2, i + 2)) or s:sub(i + 2, i + 2) == "y") then
      -- "konnichiha": the first n is ん, the second starts に (as most keyboards do it)
      out[#out + 1] = "ん"; i = i + 1
    elseif c:find("^[bcdfghjklmpqrstvwxyz]$") and nxt == c and c ~= "n" then
      out[#out + 1] = "っ"; i = i + 1
    else
      local hit
      for len = 4, 1, -1 do
        local k = s:sub(i, i + len - 1)
        if #k == len and R2K[k] then hit = k break end
      end
      if hit then
        out[#out + 1] = R2K[hit]; i = i + #hit
      elseif PREFIX[s:sub(i)] or s:sub(i) == "n" then
        -- not finished yet
        if final and s:sub(i) == "n" then out[#out + 1] = "ん"; i = #s + 1
        else return table.concat(out), s:sub(i) end
      else
        out[#out + 1] = c; i = i + 1
      end
    end
  end
  return table.concat(out), ""
end

-- The keys to press for some kana (the reverse of the above): ー is "-", ん is "nn",
-- っ doubles the next consonant, ぢ/づ are "di"/"du".
local KEY_SPECIAL = { ["ぢ"] = "di", ["づ"] = "du", ["を"] = "wo", ["ー"] = "-", ["ゔ"] = "vu",
  ["、"] = ",", ["。"] = ".", ["「"] = "[", ["」"] = "]", ["・"] = "/", ["〜"] = "~",
  ["ぁ"] = "xa", ["ぃ"] = "xi", ["ぅ"] = "xu", ["ぇ"] = "xe", ["ぉ"] = "xo",
  ["ゃ"] = "xya", ["ゅ"] = "xyu", ["ょ"] = "xyo",
  ["てぃ"] = "thi", ["でぃ"] = "dhi", ["とぅ"] = "twu", ["どぅ"] = "dwu", ["うぃ"] = "wi",
  ["うぇ"] = "we", ["うぉ"] = "who", ["いぇ"] = "ye", ["じぇ"] = "je", ["ちぇ"] = "che", ["しぇ"] = "she",
  ["ぢゃ"] = "dya", ["ぢゅ"] = "dyu", ["ぢょ"] = "dyo", ["ふぁ"] = "fa", ["ふぃ"] = "fi",
  ["ふぇ"] = "fe", ["ふぉ"] = "fo", ["てゅ"] = "thu", ["でゅ"] = "dhu" }
-- Signs that never join a following small kana.
local NO_JOIN = { ["ー"] = true, ["、"] = true, ["。"] = true, ["「"] = true, ["」"] = true,
  ["・"] = true, ["〜"] = true, ["っ"] = true, ["ん"] = true }
local SMALL_AFTER = { ["ゃ"] = true, ["ゅ"] = true, ["ょ"] = true, ["ぁ"] = true, ["ぃ"] = true,
  ["ぅ"] = true, ["ぇ"] = true, ["ぉ"] = true }
function ns.KanaToKeys(kana)
  local chars = {}
  for ch in ns.ToHira(kana or ""):gsub("%s", ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    chars[#chars + 1] = ch
  end
  local out, i, double = {}, 1, false
  while i <= #chars do
    local ch, unit = chars[i], chars[i]
    if SMALL_AFTER[chars[i + 1] or ""] and not NO_JOIN[ch] and not SMALL_AFTER[ch] then unit = ch .. chars[i + 1] end
    local keys
    if ch == "っ" then
      double = true
    elseif ch == "ん" then
      -- before a vowel or y it must be n' (パンや is pan'ya, not pannya = ぱんにゃ),
      -- at the end nn, before a consonant one n is enough
      local nextKeys = chars[i + 1] and (KEY_SPECIAL[chars[i + 1]] or ns.ToRomaji(chars[i + 1])) or ""
      if nextKeys == "" then keys = "nn"
      elseif nextKeys:find("^[aeiouy]") then keys = "n'"
      else keys = "n" end
    else
      keys = KEY_SPECIAL[unit] or ns.ToRomaji(unit)
    end
    if keys then
      if double then keys = keys:sub(1, 1) .. keys; double = false end
      out[#out + 1] = keys
    end
    i = i + (unit == ch and 1 or 2)
  end
  if double then out[#out + 1] = "xtu" end
  return table.concat(out)
end

---------------------------------------------------------------------------
-- What to type
---------------------------------------------------------------------------
-- Symbols: Japanese punctuation, with the keys that type them. (Small kana like ゃ and
-- ぁ are left out: alone they look like big ones, and they are typed inside words anyway.)
local SYMBOLS = {
  { "、", "comma" }, { "。", "full stop" }, { "「", "opening quote" }, { "」", "closing quote" },
  { "ー", "long vowel mark (in katakana words, e.g. ラーメン)" },
  { "・", "middle dot (between foreign words)" },
  { "〜", "wave dash (from ... to, or a drawn-out sound)" }, { "！", "exclamation mark" },
  { "？", "question mark" },
}
local SYMBOL_NOTE = {}
for _, s in ipairs(SYMBOLS) do SYMBOL_NOTE[s[1]] = s[2] end
local SYMBOL_TYPE = {
  ["、"] = ",", ["。"] = ".", ["「"] = "[", ["」"] = "]", ["ー"] = "-", ["・"] = "/",
  ["〜"] = "~", ["！"] = "!", ["？"] = "?", ["っ"] = "xtu", ["ゃ"] = "xya", ["ゅ"] = "xyu",
  ["ょ"] = "xyo", ["ぁ"] = "xa", ["ぃ"] = "xi", ["ぅ"] = "xu", ["ぇ"] = "xe", ["ぉ"] = "xo",
}

local function IsKanji(ch) return (ch:byte(1) or 0) >= 0xE4 end

local pools = {}
local function Pool(set)
  -- kana follow the quiz's kana settings (dakuten, combos), so they are not kept
  if IsKanaSet(set) then return ns.KanaPool(set, ns.DB.quiz.kanaDakuten, ns.DB.quiz.kanaCombos) end
  if pools[set] then return pools[set] end
  local list = {}
  if set == "kanji" then
    for ch in pairs(ns.STROKES or {}) do
      if IsKanji(ch) and #(ns.KanjiReadings(ch) or {}) > 0 then list[#list + 1] = ch end
    end
    table.sort(list)
  elseif set == "words" then
    for k, e in pairs(ns.dict) do
      if e.kana and e.kana ~= "" then list[#list + 1] = k end
    end
    table.sort(list)
  elseif set == "symbols" then
    for _, s in ipairs(SYMBOLS) do list[#list + 1] = s[1] end
  end
  pools[set] = list
  return list
end

local function Clean(s) return ns.ToHira((s or ""):gsub("%s", "")) end

-- The item to show, the answers that count (as hiragana), the answer to show and
-- whether the typing should show as katakana.
local function Item(set, key)
  if IsKanaSet(set) then
    return { show = key, answers = { Clean(key) }, answer = key, kata = ns.IsKatakana(key),
      romaji = ns.KanaRomaji(key), keys = ns.KanaToKeys(key) }
  elseif set == "kanji" then
    local answers = {}
    for _, r in ipairs(ns.KanjiReadings(key) or {}) do answers[#answers + 1] = Clean(r) end
    local reads = ns.KanjiReadings(key) or {}
    return { show = key, answers = answers, answer = table.concat(reads, ", "),
      romaji = ns.ToRomaji(reads[1] or ""), keys = ns.KanaToKeys(reads[1] or ""),
      sub = ns.KanjiMeaning and ns.KanjiMeaning(key), many = #reads > 1 }
  elseif set == "words" then
    local e = ns.dict[key]
    local how = ns.DB.typeWords or "kana"
    local show, sub = e.kana, ns.Label(key)
    if e.kanji and how == "kanji" then
      show = e.kanji
    elseif e.kanji and how == "both" then
      show = e.kanji
      sub = "|cffffd100" .. e.kana .. "|r  " .. sub
    end
    return { show = show, answers = { Clean(e.kana) }, answer = e.kana,
      kata = ns.IsKatakana(e.kana), romaji = ns.Romaji and ns.Romaji(key) or ns.ToRomaji(e.kana),
      keys = ns.KanaToKeys(e.kana), sub = sub }
  else
    return { show = key, answers = { key }, answer = key, symbol = true,
      romaji = SYMBOL_TYPE[key], keys = SYMBOL_TYPE[key], sub = SYMBOL_NOTE[key] }
  end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
local W = CreateFrame("Frame", "AzerothNihongoType", UIParent,
  BackdropTemplateMixin and "BackdropTemplate" or nil)
W:SetSize(440, 350)
W:SetPoint("CENTER", 0, 80)
W:SetFrameStrata("DIALOG")
W:SetClampedToScreen(true)
W:SetMovable(true)
W:EnableMouse(true)
W:RegisterForDrag("LeftButton")
W:SetScript("OnDragStart", W.StartMoving)
W:SetScript("OnDragStop", W.StopMovingOrSizing)
W:Hide()
if W.SetBackdrop then
  W:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
end
tinsert(UISpecialFrames, "AzerothNihongoType") -- Esc closes

local closeBtn = CreateFrame("Button", nil, W, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -6, -6)

local jpFonts = {}
local function SetJP(fs, size)
  if fs:SetFont(ns.fontPath or DEFAULT_FONT, size, "") == false then fs:SetFont(DEFAULT_FONT, size, "") end
end
local function Text(size, justify)
  local fs = W:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  jpFonts[#jpFonts + 1] = { fs, size }
  SetJP(fs, size)
  fs:SetJustifyH(justify or "CENTER")
  return fs
end

local title = Text(18)
title:SetPoint("TOP", 0, -20)

local function Button(label, w)
  local b = CreateFrame("Button", nil, W, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(label)
  return b
end
-- Mode and kana buttons, as in the quiz
local modeBtn = Button("", 160)
modeBtn:SetPoint("TOPRIGHT", W, "TOP", -4, -46)
local kanaBtn = Button("", 160)
kanaBtn:SetPoint("TOPLEFT", W, "TOP", 4, -46)
local score = Text(11)
score:SetPoint("TOP", 0, -74)

local shown = Text(40)
shown:SetPoint("TOP", 0, -100)
local sub = Text(13)
sub:SetPoint("TOP", shown, "BOTTOM", 0, -6)
sub:SetWidth(400)

local box = CreateFrame("EditBox", "AzerothNihongoTypeBox", W, "InputBoxTemplate")
box:SetSize(260, 26)
box:SetPoint("TOP", 0, -200)
box:SetAutoFocus(false)
box:SetMaxLetters(40)
if box.SetJustifyH then box:SetJustifyH("CENTER") end

local preview = Text(22)
preview:SetPoint("TOP", box, "BOTTOM", 0, -8)
local feedback = Text(13)
feedback:SetPoint("TOP", preview, "BOTTOM", 0, -6)
feedback:SetWidth(400)

local help = Text(11)
help:SetPoint("BOTTOM", 0, 48)
help:SetWidth(400)
help:SetText("|cff999999Type romaji, it turns into kana:  ka か  kya きゃ  kka っか  nn ん  - ー  , 、  . 。|r")

local hintBtn = Button("Hint", 100)
hintBtn:SetPoint("BOTTOMLEFT", 22, 18)
local sayBtn = Button("Say it", 100)
sayBtn:SetPoint("BOTTOM", 0, 18)
local nextBtn = Button("Next  >", 100)
nextBtn:SetPoint("BOTTOMRIGHT", -22, 18)

---------------------------------------------------------------------------
-- Practice
---------------------------------------------------------------------------
local S = { set = "hira" } -- set (what is asked now), key, item, answered, last
local function Stats() return ns.DB.typing end
local function StatGroup(set) return IsKanaSet(set) and "kana" or set end
local function StatKey(set, key) return StatGroup(set) .. ":" .. key end

-- The set asked now, from the saved mode and kana choice.
local function CurrentSet()
  local mode = ns.DB.typeMode
  if not MODE_LABEL[mode] then mode = "kana" end
  if mode == "kana" then
    local k = ns.DB.typeKana
    return KANA_LABEL[k] and k or "both"
  end
  return mode
end

-- Older versions kept one "typeSet" and counted hiragana and katakana apart.
local function Migrate()
  local db = ns.DB
  if db.typeSet then
    if db.typeSet == "hira" or db.typeSet == "kata" then
      db.typeMode, db.typeKana = "kana", db.typeSet
    elseif MODE_LABEL[db.typeSet] then
      db.typeMode = db.typeSet
    end
    db.typeSet = nil
  end
  local moved = {}
  for k, s in pairs(db.typing) do
    local kana = k:match("^hira:(.*)") or k:match("^kata:(.*)")
    if kana then moved[k] = kana end
  end
  for old, kana in pairs(moved) do
    local s, t = db.typing[old], db.typing["kana:" .. kana] or {}
    t.r, t.w, t.t = (t.r or 0) + (s.r or 0), (t.w or 0) + (s.w or 0), math.max(t.t or 0, s.t or 0)
    db.typing["kana:" .. kana], db.typing[old] = t, nil
  end
end

local function Pick()
  local list = Pool(S.set)
  if #list == 0 then return nil end
  local total, weights = 0, {}
  for i, k in ipairs(list) do
    local s = Stats()[StatKey(S.set, k)]
    local w = 2
    if s then w = math.max(1, 1 + 3 * (s.w or 0) - (s.r or 0)) end
    if k == S.last and #list > 1 then w = 0 end
    weights[i] = w
    total = total + w
  end
  local r = math.random() * total
  for i, w in ipairs(weights) do
    r = r - w
    if r <= 0 and w > 0 then return list[i] end
  end
  return list[#list]
end

local function UpdateScore()
  local right, all = 0, 0
  for k, s in pairs(Stats()) do
    if k:find("^" .. StatGroup(S.set) .. ":") then
      right = right + (s.r or 0); all = all + (s.r or 0) + (s.w or 0)
    end
  end
  score:SetText(("|cffbbbbbbRight: %d / %d|r"):format(right, all))
end

local function ShowNext()
  local key = Pick()
  if not key then return end
  S.key, S.last, S.answered, S.hint = key, key, false, false
  S.item = Item(S.set, key)
  for _, f in ipairs(jpFonts) do SetJP(f[1], f[2]) end
  title:SetText("打つ  |cffccccccTyping practice|r")
  local mode = IsKanaSet(S.set) and "kana" or S.set
  modeBtn:SetText("Mode: " .. MODE_LABEL[mode])
  -- the second button: which kana in Kana mode, how words are shown in Words mode
  if mode == "words" then
    kanaBtn:SetText("Show: " .. SHOW_LABEL[ns.DB.typeWords or "kana"])
  else
    kanaBtn:SetText("Kana: " .. KANA_LABEL[ns.DB.typeKana or "both"])
  end
  if mode == "kana" or mode == "words" then kanaBtn:Enable() else kanaBtn:Disable() end
  shown:SetText("|cffffffff" .. S.item.show .. "|r")
  local note = S.item.sub or ""
  if S.set == "kanji" and S.item.many then note = note .. "  |cff999999(any reading counts)|r" end
  sub:SetText("|cffbbbbbb" .. note .. "|r")
  feedback:SetText("")
  preview:SetText("")
  box:SetText("")
  box:SetFocus()
  nextBtn:SetText("Skip  >")
  UpdateScore()
end

local function Record(ok)
  local k = StatKey(S.set, S.key)
  local s = Stats()[k] or {}
  Stats()[k] = s
  if ok then s.r = (s.r or 0) + 1 else s.w = (s.w or 0) + 1 end
  s.t = time and time() or 0
end

local function Typed(final)
  local kana, rest = ns.RomajiToKana(box:GetText(), final)
  return kana, rest
end

local function Matches(kana)
  local k = Clean(kana)
  for _, a in ipairs(S.item.answers) do
    if k == a then return true end
  end
  return false
end

-- True if what is typed so far is the start of an answer.
local function OnTrack(kana)
  local k = Clean(kana)
  if k == "" then return true end
  for _, a in ipairs(S.item.answers) do
    if a:sub(1, #k) == k then return true end
  end
  return false
end

local function Say()
  if not S.item then return end
  if S.set == "words" then
    if ns.Speak then ns.Speak(S.key) end
  elseif ns.SpeakKana and not S.item.symbol then
    local say = S.set == "kanji" and (ns.KanjiReadings(S.key) or {})[1] or S.item.answer
    ns.SpeakKana(say)
  end
end

local function Done(ok)
  S.answered = true
  Record(ok)
  nextBtn:SetText("Next  >")
  local answer = S.item.answer
  if ok then
    feedback:SetText("|cff40ff40Correct!|r  " .. answer .. "  |cff80c0ff[" .. (S.item.romaji or "") .. "]|r")
    if ns.DB.quiz.speak then Say() end
    if C_Timer then
      local key = S.key
      C_Timer.After(1.2, function() if W:IsShown() and S.key == key and S.answered then ShowNext() end end)
    end
  else
    feedback:SetText("|cffff5050Not quite.|r  The answer: |cffffd100" .. answer .. "|r  |cff80c0ff[type: "
      .. (S.item.keys or "") .. "]|r\n|cff999999Press Enter for the next one.|r")
  end
  UpdateScore()
end

local function Refresh()
  if not S.item or S.answered then return end
  local kana, rest = Typed(false)
  local shownKana = S.item.kata and ns.ToKata(kana) or kana
  local color = OnTrack(kana) and "|cffffffff" or "|cffff7070"
  preview:SetText(color .. shownKana .. "|r|cff999999" .. rest .. "|r")
  if rest == "" and kana ~= "" and Matches(kana) then Done(true) end
end

box:SetScript("OnTextChanged", function(_, user)
  if user ~= false then Refresh() end
end)
box:SetScript("OnEnterPressed", function()
  if not S.item then return end
  if S.answered then ShowNext() return end
  local kana = Typed(true)
  if kana == "" then return end
  Done(Matches(kana))
end)
box:SetScript("OnEscapePressed", function() W:Hide() end)

local function Cycle(list, cur)
  for i, v in ipairs(list) do
    if v == cur then return list[i % #list + 1] end
  end
  return list[1]
end
modeBtn:SetScript("OnClick", function()
  ns.DB.typeMode = Cycle(MODES, ns.DB.typeMode or "kana")
  S.set, S.last = CurrentSet(), nil
  ShowNext()
end)
kanaBtn:SetScript("OnClick", function()
  if ns.DB.typeMode == "words" then
    ns.DB.typeWords = Cycle(SHOWS, ns.DB.typeWords or "kana")
    S.last = nil
    ShowNext()
    return
  end
  ns.DB.typeKana = Cycle(KANAS, ns.DB.typeKana or "both")
  S.set, S.last = CurrentSet(), nil
  ShowNext()
end)
hintBtn:SetScript("OnClick", function()
  if not S.item or S.answered then return end
  S.hint = true
  feedback:SetText("|cff999999Type:|r |cff80c0ff" .. (S.item.keys or "") .. "|r")
  box:SetFocus()
end)
sayBtn:SetScript("OnClick", function() Say(); box:SetFocus() end)
nextBtn:SetScript("OnClick", function() ShowNext() end)

W:SetScript("OnShow", function()
  Migrate()
  S.set = CurrentSet()
  ShowNext()
end)
W:SetScript("OnHide", function() box:ClearFocus() end)

-- set: nil, "hira", "kata", "both" (kana) or "kanji", "words", "symbols"
function ns.ToggleTyping(set)
  if not ns.DB then return end
  if set and (KANA_LABEL[set] or MODE_LABEL[set]) then
    if KANA_LABEL[set] then ns.DB.typeMode, ns.DB.typeKana = "kana", set else ns.DB.typeMode = set end
    if W:IsShown() then S.set, S.last = CurrentSet(), nil; ShowNext() return end
  end
  if W:IsShown() then W:Hide() else W:Show() end
end
AzerothNihongo_ToggleTyping = ns.ToggleTyping

function ns.TypingIsShown() return W:IsShown() end
