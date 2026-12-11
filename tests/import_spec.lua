-- The one-time copy of the moved options from Tweaks Forever (Core/Core.lua): the player's saved values are copied on
-- the first login with this addon, an absent Tweaks Forever is a no-op, and a later Tweaks Forever change is never
-- copied over the player's own setting. The strip itself is never copied and stays on.
local CHUNK = assert(loadfile("Core/Core.lua"))
local callbacks = {}

local function Load(source, saved)
	local frames = {}
	local ns = {
		L = setmetatable({}, {
			__index = function(_, key)
				return key
			end,
		}),
	}
	local env = setmetatable({
		ForeverCore = {
			Register = function()
				return {
					Attach = function() end,
					SafeCall = function(_, fn, ...)
						return fn(...)
					end,
				}
			end,
		},
		CreateFrame = function()
			local frame = {}
			function frame.RegisterEvent() end
			function frame:SetScript(script, fn)
				self[script] = fn
			end
			frames[#frames + 1] = frame
			return frame
		end,
		Settings = {
			SetOnValueChangedCallback = function(variable, callback)
				callbacks[variable] = callback
			end,
		},
		HUDForeverDB = saved,
		TweaksForeverDB = source,
		print = function() end,
	}, { __index = _G })
	setfenv(CHUNK, env)("HUDForever", ns)
	local login = frames[#frames]
	assert(login and login.OnEvent, "Core.lua registers a login frame")
	login:OnEvent("PLAYER_LOGIN")
	return env.HUDForeverDB, ns
end

-- A player who used the range strip in Tweaks Forever keeps its three options. Tweaks Forever saves every feature's
-- default, so its rangeStrip is false for nearly every player; that value is not a choice and is not copied.
local db = Load({
	rangeStrip = false,
	rangeStripIcons = false,
	rangeStripLabel = true,
	rangeStripNames = false,
	pullWarning = false,
})
assert(db.rangeStrip == true, "a Tweaks rangeStrip of false leaves the strip on")
assert(db.rangeStripIcons == false, "Show icons is copied")
assert(db.rangeStripLabel == true, "Show band label is copied")
assert(db.rangeStripNames == false, "Show segment names is copied")
assert(db.pullWarning == false, "a saved Pull warning off is copied")
assert(db.importedFromTweaks == true, "the copy is marked as done")

-- Only the values Tweaks Forever holds are copied; the strip is never copied and a missing option keeps this
-- addon's default.
local partial = Load({ rangeStripIcons = false })
assert(partial.rangeStrip == true, "the strip is on without a copy")
assert(partial.rangeStripIcons == false, "the saved option is copied")
assert(partial.rangeStripLabel == true and partial.rangeStripNames == true, "the other options keep their defaults")
assert(partial.pullWarning == true, "Pull warning keeps its default when Tweaks has no value")
assert(partial.importedFromTweaks == true, "the copy ran")

-- An absent Tweaks Forever is a no-op: the defaults stand and the flag waits for the addon to appear.
local absent = Load(nil)
assert(absent.rangeStrip == true, "the strip is on by default without Tweaks Forever")
assert(absent.rangeStripIcons == true and absent.rangeStripLabel == true and absent.rangeStripNames == true)
assert(absent.pullWarning == true, "Pull warning is on by default without Tweaks Forever")
assert(absent.importedFromTweaks == nil, "nothing was copied")

-- Later Tweaks Forever changes are the player's own and are not copied again.
local again = Load({
	rangeStrip = true,
	rangeStripIcons = true,
	rangeStripLabel = false,
	rangeStripNames = true,
	pullWarning = true,
}, db)
assert(again == db, "the saved table is reused")
assert(again.rangeStrip == true, "a later Tweaks Forever change does not overwrite the player's strip")
assert(again.rangeStripIcons == false, "a later Tweaks Forever change does not overwrite the player's icons")
assert(again.rangeStripLabel == true, "a later Tweaks Forever change does not overwrite the player's label")
assert(again.rangeStripNames == false, "a later Tweaks Forever change does not overwrite the player's names")
assert(again.pullWarning == false, "a later Tweaks Forever change does not overwrite the player's Pull warning")

-- A setting callback gets the new value, not the owner id and setting the game passes first.
local _, core = Load(nil)
local got
core.Feature({ key = "hudUnlock", default = false })
core.OnSettingChanged("hudUnlock", function(value)
	got = value
end)
callbacks[core.SettingVariable("hudUnlock")](451, { variable = "setting" }, true)
assert(got == true, "OnSettingChanged hands the callback the value")

print("import: ok")
