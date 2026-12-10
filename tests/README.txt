Tests run the addon's Lua files in plain Lua 5.1 with stubs for the WoW API
(harness.lua). They check logic, not how things look in the game.

  powershell -ExecutionPolicy Bypass -File tests\run.ps1

Needs Docker (image nickblah/lua:5.1). Not part of the addon zip.
