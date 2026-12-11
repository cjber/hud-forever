-- Threat bar (UI/RangeStrip.lua): UnitDetailedThreatSituation's scaled percentage, rounded and held between empty and
-- full for the bar, and nil whenever the client gives no threat situation or keeps the answer secret.
local CHUNK = assert(loadfile("UI/RangeStrip.lua"))

local features = {}
local ns = {
	L = setmetatable({}, {
		__index = function(_, key)
			return key
		end,
	}),
	Feature = function(feature)
		features[feature.key] = feature
	end,
	Init = function() end,
}

local SECRET = {}
local status, scaled = 1, 42.4
local env = setmetatable({
	canaccessvalue = function(value)
		return value ~= SECRET
	end,
	UnitDetailedThreatSituation = function(unit, mob)
		assert(unit == "player" and mob == "target", "threat reads the player's threat on the target")
		if status == nil then
			return nil
		end
		return false, status, scaled, scaled, 0
	end,
}, { __index = _G })
setfenv(CHUNK, env)("HUDForever", ns)

-- A secret value is the client keeping the answer; Core/Secret.lua's Readable returns nil for it.
local readable = assert(loadfile("Core/Secret.lua"))
setfenv(readable, env)("HUDForever", ns)
local M = ns.RangeStrip

local feature = features.threatBar
assert(feature and feature.default == false, "the threat bar starts off")
assert(feature.category == "HUD Forever", "on the HUD Forever page")

-- The bar's value mapping: whole percentages, empty below zero and full past 100.
assert(M.ThreatPercent(0) == 0, "an empty bar")
assert(M.ThreatPercent(37.4) == 37, "rounded down below the half")
assert(M.ThreatPercent(37.5) == 38, "rounded up at the half")
assert(M.ThreatPercent(100) == 100, "level with the tank is full")
assert(M.ThreatPercent(150) == 100, "past the tank is still full")
assert(M.ThreatPercent(-3) == 0, "a negative answer is empty")
assert(M.ThreatPercent(0 / 0) == 0, "a non-number is empty")

-- The client's scaled percentage becomes the bar's whole percent.
scaled = 42.4
assert(M.Threat() == 42, "the client's scaled percentage, rounded")
scaled = 150
assert(M.Threat() == 100, "a value past the tank fills the bar")

-- No threat situation, or a secret one, hides the bar.
status = nil
assert(M.Threat() == nil, "no threat situation")
status, scaled = 1, SECRET
assert(M.Threat() == nil, "a secret percentage")
status, scaled = SECRET, 42
assert(M.Threat() == nil, "a secret situation")
status, scaled = 1, "42"
assert(M.Threat() == nil, "an answer that is not a number")

print("threatbar_spec: ok")
