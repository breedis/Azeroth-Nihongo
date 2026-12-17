# Changelog

## 1.11.2
- Typing practice, Words mode: a "Show" button picks how the word is shown: kana only
  (the default, easiest), kanji with the kana under it, or kanji only.

## 1.11.1
- Typing practice has the same buttons as the quiz: "Mode" (kana, kanji, words,
  symbols) and "Kana" (hiragana, katakana, both). Kana follow the quiz's settings for
  dakuten and combos.
- Symbols are now only punctuation (、。「」ー・〜！？). Small kana (ゃ, ぁ ...) are left
  out: on their own they look like the big ones, and they are typed inside words anyway.

## 1.11.0
- New: typing practice. Write Japanese with the keyboard the way it is typed on a
  computer: type romaji and it turns into kana as you type (ka か, kya きゃ, kka っか,
  nn ん, - ー, , 、). Choose hiragana, katakana, kanji (type a reading; any reading
  counts), words or symbols (、。「」ー・ and small kana). Wrong answers show the keys to
  press, and signs you get wrong come back more often.
- Open it with Ctrl+Shift-click on the JP button, `/jp type` (or `/jp type kanji` ...),
  "Typing practice" in the options or a key binding. Esc closes it.

## 1.10.17
- Kana quiz: when the sign has ゛ or ゜ (ば, ぺ, ぎゃ), all wrong answers have one too,
  and when it has none, none of them have. The answer can no longer be guessed from
  being the only "b" or the only plain sign. For the は row the other mark is often
  one of the answers (ぺ asked: べ offered).

## 1.10.16
- The addon always uses the font you chose. The game's font check is not reliable (it
  refused ARHei, which works), so it no longer makes the addon switch to another font.
- ARHei.ttf is the default again; saved settings move back to it once.
- Removed the font switching right after a window opened (1.10.10 to 1.10.13): it was
  aimed at the wrong cause and is not needed any more.

## 1.10.15
- Found the cause of the boxes after login (thanks to /jp fontcheck): the font check at
  login failed for every font, because the game had not loaded its fonts yet, and the
  addon was then left with no Japanese font until "Next font" was pressed. Now the
  chosen font is used anyway and checked again after the loading screen.

## 1.10.14
- The font is no longer loaded during the loading screen, but 3 seconds after it. A
  font asked for while loading may stay as boxes for the whole session.
- `/jp fontcheck` measures whether the Japanese font draws characters or boxes, and
  shows the font of the quiz question.

## 1.10.13
- Boxes in the first pop quiz: the redraw now does what pressing "Next font" did by
  hand. The text gets another Japanese font file for a moment and then its own font
  back; another size or style of the same font was not enough.
- Tests are now in the `tests` folder (run with `tests\run.ps1`, needs Docker).

## 1.10.12
- Boxes in the first pop quiz again: hiding the text while it was redrawn (1.10.11)
  stopped the redraw from working. The text now stays visible and switches for a
  moment to the same font without smoothing, which has the same size, so nothing
  jumps. Redraws run during the first minute after a window first opens.

## 1.10.11
- The text no longer jumps when the quiz or the writing window opens: the redraw is
  hidden while the size changes, and it only happens in the first seconds after each
  window first opens in a session (it ran on every new question before).

## 1.10.10
- Fixed boxes in the first pop quiz for real: the quiz and the writing window drew
  their text again after opening, but with the same font and text, which the game
  skips. They now switch the text to one size bigger for a moment and then back,
  so it is really drawn again.

## 1.10.9
- The default font is now the game's own ARHei.ttf. It comes with the game, so it is
  ready at once and does not show boxes while a font file loads. The bundled IPA font
  is still there: "Next font" or `/jp font` switches to it.

## 1.10.8
- Fixed boxes instead of Japanese when a pop quiz opened right after login:
  - the font is now loaded with text the game really draws (it was placed outside the
    screen, where nothing is drawn), with every kana in every size the windows use;
  - the writing window now draws its text again a few times after it opens, like the
    quiz, which now does it for up to 6 seconds;
  - no automatic pop quiz in the first minute after login.

## 1.10.7
- Turning the addon off (JP button, /jp or the key binding) now also stops pop
  quizzes until it is turned on again. "Pop quiz now" still works.

## 1.10.6
- Kana quiz: after answering a sign with dakuten or handakuten, the plain kana it is
  made from is shown too, e.g. "ぶ = ふ [fu] + ゛ dakuten".

## 1.10.5
- Fixed a box instead of the kana in the first pop quiz after login: the big question
  text (size 30) was not loaded in advance. All text sizes the windows use are now
  loaded at login, and the quiz draws its text once more after 1.5 seconds.

## 1.10.4
- Fixed boxes instead of Japanese in the windows after WoW Forever Japanese was
  removed: its font was still chosen. Fonts from addons that are not loaded are now
  skipped, and the addon falls back to its own font.

## 1.10.3
- The JP button and the options are set up first at login, so a problem in another
  part of the addon can no longer hide them. Such a problem is now shown in the chat.
- `/jp button reset` shows the JP button again and moves it back to the top middle.

## 1.10.2
- Signs with dakuten or handakuten (ざ, ぱ, ガ ...) show the plain kana they are made
  from ("Made from さ [sa] + ゛"), and the added marks are drawn in gold in the
  handwritten preview.

## 1.10.1
- The writing window shows each sign twice: printed (the font) and handwritten (drawn
  from the strokes). Some signs look different in print, e.g. り, さ, き, そ and ふ.

## 1.10.0
- New signs are written first: when the quiz is about to ask a kana you have never
  met, the writing window opens next to it (trace mode) and the question comes once
  you have written it. "Skip" goes straight to the question. The same can be turned
  on for the kanji of new words. Both are in the options.
- Pop quiz can ask you to write: "Pop quiz asks" has a new choice, "Writing". It uses
  the set and mode of the writing window.
- Fixed the settings pages being empty the first time they were opened after login
  or /reload.

## 1.9.1
- Fixed kana showing as boxes on the quiz buttons, mostly in the first pop quiz after
  starting the game. The font is now loaded at login, the buttons keep it when they
  are shown or hovered, and the quiz draws its text again a moment after each question.

## 1.9.0
- Writing practice: draw kana and kanji with the mouse, stroke by stroke. The box
  shows the strokes in grey with a number where each one starts. Every stroke is
  checked for its place, shape, direction and order, with a message when it is off.
  - Modes: trace, hints only (just the start of the next stroke) and from memory
    (a hint after two misses).
  - "Show order" draws the strokes one by one.
  - Characters you miss come back more often.
  - `/jp draw`, `/jp draw hira|kata|kanji`, `/jp draw 狼`, `/jp draw wolf`, "Write page"
    on the kana chart and "Write" for a kanji in the lexicon.
  - Stroke data for all kana and the 1165 kanji in the dictionary, from KanjiVG
    (CC BY-SA 3.0).

## 1.8.0
- Untranslated words: words in names you hover that have no Japanese yet are saved.
  `/jp missing` (or the button in the options) lists them with how often you saw them
  and an example name, ready to copy. Words that get added later drop off the list.
  You get one note in chat when 25 new ones have piled up. Can be turned off.

## 1.7.0
- Renamed from Japanese Hover to Azeroth Nihongo. `/jp` still works, and `/nihongo` is new.
- If you used Japanese Hover: key bindings must be set again under Azeroth Nihongo,
  and the old JapaneseHover folder in Interface\AddOns can be deleted.

## 1.6.1
- Speech no longer goes silent when you click quickly: the voice is never cut off
  (that left WoW's speech queue stuck), a click during a word waits for it to finish,
  and quick clicks only say the last word.
- `/jp ttsdebug` prints what the speech system does, to help find problems.

## 1.6.0
- Kana quiz: hiragana, katakana or both, optional dakuten and combos. Wrong answers
  include kana that look alike.
- Pop quizzes can ask kana only, or kana mixed with the normal quiz.
- Lexicon kana chart: colours show your quiz results, and "Practise page" quizzes the
  kana on the page.

## 1.5.1
- Removed two game fonts (2002.ttf, bLEI00D.ttf) that have no Japanese kana.

## 1.5.0
- Lexicon window with three tabs:
  - Kana: a kana chart.
  - Kanji: every kanji with its readings and words.
  - My words: right, wrong and undiscovered words, with search, sorting and practice.
- The quiz remembers your last answer to each word and when you were asked.

## 1.4.1
- Option to skip pop quizzes in dungeons, raids, battlegrounds and arenas.

## 1.4.0
- Words with more than one meaning; the context picks the right one.
- Clearer item questions that show the item type.

## 1.3.0 and earlier
- Hover translation, kanji breakdown, quiz, pop quiz, text-to-speech, bundled Japanese font.
