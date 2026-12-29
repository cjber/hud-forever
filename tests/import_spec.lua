-- The one-time copy of the moved options from Tweaks Forever (Core/Core.lua): the player's saved values are copied on
-- the first login with this addon, an absent Tweaks Forever is a no-op, and a later Tweaks Forever change is never
-- copied over the player's own setting. The strip itself is never copied and stays on.
local CHUNK = assert(loadfile("Core/Core.lua"))
local callbacks = {}

local function Load(source, saved, retail)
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
	if retail then
		setfenv(assert(loadfile("Core/Retail.lua")), env)("HUDForever", ns)
	end
	setfenv(CHUNK, env)("HUDForever", ns)
	local login = frames[#frames]
	assert(login and login.OnEvent, "Core.lua registers a login frame")
	login:OnEvent("PLAYER_LOGIN")
	return env.HUDForeverDB, ns
end

-- A player who used the range strip in Tweaks Forever keeps its options. Tweaks Forever saves every feature's
-- default, so its rangeStrip is false for nearly every player; that value is not a choice and is not copied.
local db = Load({
	rangeStrip = false,
	rangeStripLabel = true,
	rangeStripNames = false,
	pullWarning = false,
})
assert(db.rangeStrip == true, "a Tweaks rangeStrip of false leaves the strip on")
assert(db.rangeStripLabel == true, "Show band label is copied")
assert(db.rangeStripNames == false, "Show segment names is copied")
assert(db.pullWarning == false, "a saved Pull warning off is copied")
assert(db.importedFromTweaks == true, "the copy is marked as done")

-- Only the values Tweaks Forever holds are copied; the strip is never copied and a missing option keeps this
-- addon's default.
local partial = Load({ rangeStripLabel = false })
assert(partial.rangeStrip == true, "the strip is on without a copy")
assert(partial.rangeStripLabel == false, "the saved option is copied")
assert(partial.rangeStripNames == true, "the other option keeps its default")
assert(partial.pullWarning == true, "Pull warning keeps its default when Tweaks has no value")
assert(partial.importedFromTweaks == true, "the copy ran")

-- An absent Tweaks Forever is a no-op: the defaults stand and the flag waits for the addon to appear.
local absent = Load(nil)
assert(absent.rangeStrip == true, "the strip is on by default without Tweaks Forever")
assert(absent.rangeStripLabel == true and absent.rangeStripNames == true)
assert(absent.pullWarning == true, "Pull warning is on by default without Tweaks Forever")
assert(absent.importedFromTweaks == nil, "nothing was copied")

-- Later Tweaks Forever changes are the player's own and are not copied again.
local again = Load({
	rangeStrip = true,
	rangeStripLabel = false,
	rangeStripNames = true,
	pullWarning = true,
}, db)
assert(again == db, "the saved table is reused")
assert(again.rangeStrip == true, "a later Tweaks Forever change does not overwrite the player's strip")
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

-- A save from before the compact HUD that still holds the old 480 width default takes the new one; a width the player
-- chose stays, and once marked, a later 480 is the player's own.
local old = Load(nil, { hudWidth = 480, hudScale = 100 })
assert(old.hudWidth == 360 and old.hudScale == 100, "the old default width becomes the new default")
assert(old.compactDefaults == true, "the move to the new width is marked as done")
local chosen = Load(nil, { hudWidth = 300 })
assert(chosen.hudWidth == 300 and chosen.compactDefaults == true, "a chosen width is kept")
local later = Load(nil, { hudWidth = 480, compactDefaults = true })
assert(later.hudWidth == 480, "a 480 picked after the move is kept")
local fresh = Load(nil, nil)
assert(fresh.hudWidth == 360 and fresh.compactDefaults == true, "a new save starts at the new width, marked")

local retail, client = Load({ pullWarning = false, rangeStripNames = false }, { hudWidth = 480 }, true)
assert(client.isRetail and retail.hudWidth == 480 and not retail.compactDefaults)
assert(retail.pullWarning and retail.rangeStripNames and not retail.importedFromTweaks)
assert(retail.swingMainHand == nil and retail.swingOffHand == nil and retail.swingRanged == nil)
print("import: Forever settings copied once, Retail settings independent")
