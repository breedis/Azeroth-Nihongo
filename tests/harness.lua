-- Minimal WoW API stubs for running the addon in plain Lua 5.1 (see tests/README.txt).
ALLFS = {}
local handlers = {}
HANDLERS = handlers
local frames = {}
local function Obj(name)
  local o = { _shown = true, _scripts = {}, _name = name }
  setmetatable(o, { __index = function(t, k)
    return function(self, ...) return self end
  end })
  o.SetText = function(self, s) self._text = s end
  o.GetText = function(self) return rawget(self, "_text") end
  o.SetFont = function() if FONTS_REFUSE then return false end return true end
  o.GetFont = function() return nil end
  o.GetAlpha = function() return 1 end
  o.Show = function(self) local was = self._shown; self._shown = true; if rawget(self._scripts, "OnShow") then self._scripts.OnShow(self) end end
  o.Hide = function(self) local was = self._shown; self._shown = false; if was and rawget(self._scripts, "OnHide") then self._scripts.OnHide(self) end end
  o.IsShown = function(self) return self._shown end
  o.SetShown = function(self, v) if v then self:Show() else self:Hide() end end
  o.SetScript = function(self, k, f) self._scripts[k] = f end
  o.GetScript = function(self, k) return rawget(self._scripts, k) end
  o.HookScript = function(self, k, f) local old = rawget(self._scripts, k); self._scripts[k] = function(...) if old then old(...) end f(...) end end
  o.CreateFontString = function() local f = Obj("fs"); ALLFS[#ALLFS + 1] = f; return f end
  o.CreateTexture = function() return Obj("tex") end
  o.CreateLine = function() return Obj("line") end
  o.GetFontString = function(self) local f = rawget(self, "_fs") or Obj("fs"); rawset(self, "_fs", f); return f end
  o.GetTextColor = function() return 1, 1, 1 end
  o.GetThumbTexture = function() return Obj("thumb") end
  o.RegisterEvent = function(self, e) handlers[e] = handlers[e] or {}; table.insert(handlers[e], self) end
  o.GetChecked = function() return false end
  o.GetPoint = function() return "CENTER", nil, "CENTER", 0, 0 end
  o.GetEffectiveScale = function() return 1 end
  o.GetLeft = function() return 0 end
  o.GetTop = function() return 0 end
  o.GetStringWidth = function() return 10 end
  o.SetMinMaxValues = function(self, a, b) self._min, self._max = a, b end
  o.SetValue = function(self, v) v = math.max(self._min or 0, math.min(self._max or v, v)); self._v = v; if rawget(self._scripts, "OnValueChanged") then self._scripts.OnValueChanged(self, v) end end
  o.Click = function(self, b) self._scripts.OnClick(self, b or "LeftButton") end
  return o
end
function CreateFrame(_, name) local f = Obj(name); f._shown = true; frames[#frames + 1] = f; if name then _G[name] = f end return f end
function CreateFont() return Obj("font") end
UIParent = Obj("UIParent"); GameTooltip = Obj("tt"); UISpecialFrames = {}
tinsert = table.insert; unpack = unpack or table.unpack
function GetTime() return 100 end
function time() return 1000000 end
function IsShiftKeyDown() return false end; function IsControlKeyDown() return false end; function IsAltKeyDown() return false end
function InCombatLockdown() return false end
function UnitAffectingCombat() return false end
function IsInInstance() return false, "none" end
function GetCursorPosition() return 0, 0 end
function PlaySound() end
function GetItemInfo() return nil end
function GetContainerNumSlots() return 0 end
function GetContainerItemID() return nil end
C_Item = { RequestLoadItemDataByID = function() end }
SlashCmdList = {}
C_VoiceChat = { GetTtsVoices = function() return {} end }
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
ns = {}
for _, f in ipairs{"Kana.lua","Dictionary.lua","Dictionary_Items.lua","Dictionary_Senses.lua","Furigana.lua","Core.lua","Options.lua","Quiz.lua","PopQuiz.lua","Lexicon.lua","Missing.lua","Strokes.lua","Draw.lua","Type.lua"} do
  assert(loadfile(ADDON_DIR .. f))("AzerothNihongo", ns)
end
-- windows start hidden, as in the game
if _G.AzerothNihongoLexicon then _G.AzerothNihongoLexicon:Hide() end
if _G.AzerothNihongoQuiz then _G.AzerothNihongoQuiz:Hide() end
if _G.AzerothNihongoDraw then _G.AzerothNihongoDraw:Hide() end
if _G.AzerothNihongoType then _G.AzerothNihongoType:Hide() end
for _, f in ipairs(handlers.ADDON_LOADED) do f._scripts.OnEvent(f, "ADDON_LOADED", "AzerothNihongo") end
function strip(s) if type(s) ~= "string" then return "" end return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
function find(pat) local out = {} for _, f in ipairs(ALLFS) do if rawget(f, "_text") and strip(f._text):find(pat) then out[#out + 1] = strip(f._text) end end return out end
-- the quiz's current question (upvalue 'cur' of ShowQuestion)
function ns.QuizCurrent()
  local function up(f, name) local i = 1 while true do local n, v = debug.getupvalue(f, i); if not n then return end; if n == name then return v end; i = i + 1 end end
  return up(up(ns.QuizNext, "ShowQuestion"), "cur")
end
