local _, ns = ...

-- The client refuses to load this addon when ForeverCore is absent (## OptionalDeps keeps this addon loading so it
-- can say what is missing). ForeverCore's interface version stays at 1 while it adds members, so a core is out of
-- date when a member this addon calls is missing, never because of a version comparison. Everything here came with
-- API 1: Register, OpenSettingsPanel and its Attach/SafeCall. The warning itself is Core/ForeverRequire.lua, shared by
-- every Forever addon: one line on screen, never a chat message, naming the addon to update and never ForeverCore.
local ready = ForeverCore ~= nil
	and type(ForeverCore.Register) == "function"
	and type(ForeverCore.OpenSettingsPanel) == "function"

-- UI/Settings.lua's slash words; the pin gate (forever_tools.require_slash) keeps the two lists equal. A stopped
-- addon still answers them with the line that names the fix, as its addon compartment entry does.
ns.Slash = { key = "RANGEFOREVER", "/rangef", "/rangeforever" }

ns.ForeverRequire(ready, ns.Slash)
