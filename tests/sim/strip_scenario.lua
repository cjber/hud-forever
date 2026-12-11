-- luacheck: read globals scenario ADDON
-- Core flow: the strip's segments come from the client's own range answers, with Melee, Dead zone and at most one
-- ranged segment.
---@diagnostic disable: undefined-global
local function Namespace(sim)
	local ns
	for _, entry in ipairs(sim.loader.addons) do
		if entry.name == ADDON then
			ns = entry.ns
		end
	end
	return assert(ns, "HUD Forever loaded")
end

-- The strip's font strings in the order it made them: the band label first, then one name per segment.
local function Texts(strip)
	local texts = {}
	for _, region in ipairs({ strip:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			texts[#texts + 1] = region
		end
	end
	return texts
end

local function Names(strip)
	local texts, names = Texts(strip), {}
	for index = 2, #texts do
		names[#names + 1] = texts[index]
	end
	return names
end

local function Labels(strip)
	local labels = {}
	for _, name in ipairs(Names(strip)) do
		labels[#labels + 1] = name:GetText()
	end
	return table.concat(labels, " | ")
end

scenario("a hunter's reach bands come from the client's answers", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "HUNTER", "Hunter"
	sim.world.knownSpells[75] = true
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	G.C_Spell.GetSpellInfo = function(spell)
		if spell == 75 then
			return { minRange = 8, maxRange = 35 }
		end
	end
	G.C_Spell.GetSpellName = function(spell)
		if spell == 75 then
			return "Auto Shot"
		end
	end
	G.C_Spell.IsSpellInRange = function()
		return false
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	G.IsPlayerSpell = function(spell)
		return spell == 75
	end
	sim:event("SPELLS_CHANGED")
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)

	local ns = Namespace(sim)
	assert(ns.Active("rangeStrip"), "the strip is on by default")
	local reach = { key = "autoshot", spell = 75, spells = { 75 }, min = 8, max = 35, check = true }
	local bands = ns.RangeStrip.Bands(false, { reach }, function()
		return nil
	end)
	assert(#bands == 1 and bands[1] == "autoshot", "the reach that answers names the band")

	local strip = assert(ns.HUD.Row("rangeStrip"), "the strip is a row of the HUD block")
	assert(ns.HUD.Block:GetWidth() == 480, "the block is the default 480 wide")
	assert(strip:GetHeight() == 56, "36-high segments and a 20-high band label")
	local texts = Texts(strip)
	assert(#texts == 4, "the band label and three segment names")
	for _, text in ipairs(Names(strip)) do
		assert(not text:IsTruncated(), text:GetText() .. " fits its segment")
	end
	assert(Labels(strip) == "Melee | Dead zone | Auto Shot", "the hunter's three segments")
	sim:expectNoErrors(ADDON)
end)

scenario("a warrior's ranged segment names the reach the target is in", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "WARRIOR", "Warrior"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	local distance = 20
	G.GetInventoryItemID = function()
		return 2504
	end
	G.C_Item.GetItemInfoInstant = function(id)
		return id, "Weapon", "Bow", "INVTYPE_RANGED", 135274, 2, 2
	end
	G.C_Spell.GetSpellInfo = function(spell)
		if spell == 100 then
			return { minRange = 8, maxRange = 25 }
		elseif spell == 2480 then
			return { minRange = 8, maxRange = 30 }
		end
	end
	G.C_Spell.GetSpellName = function(spell)
		if spell == 100 then
			return "Charge"
		elseif spell == 2480 then
			return "Shoot Bow"
		end
	end
	G.C_Spell.IsSpellInRange = function(spell)
		if spell == 100 then
			return distance >= 8 and distance <= 25
		elseif spell == 2480 then
			return distance >= 8 and distance <= 30
		end
		return false
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	G.IsPlayerSpell = function(spell)
		return spell == 100 or spell == 2480
	end
	local ns = Namespace(sim)
	sim:event("PLAYER_EQUIPMENT_CHANGED")
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)

	local strip = assert(ns.HUD.Row("rangeStrip"), "the strip is a row of the HUD block")
	local texts = Texts(strip)
	assert(#texts == 4, "Melee, Dead zone and one ranged segment")
	for _, text in ipairs(Names(strip)) do
		assert(not text:IsTruncated(), text:GetText() .. " fits its segment")
	end
	assert(Labels(strip) == "Melee | Dead zone | Charge", "20 yards: the ranged segment names Charge")
	assert(texts[1]:GetText() == "Charge", "the band label names Charge")

	distance = 28
	sim:advance(0.3)
	assert(Labels(strip) == "Melee | Dead zone | Shoot Bow", "28 yards: the ranged segment names Shoot Bow")
	assert(texts[1]:GetText() == "Shoot Bow", "the band label names Shoot Bow")
	sim:expectNoErrors(ADDON)
end)

scenario("a mage's three spells share one ranged segment", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "MAGE", "Mage"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	G.C_Spell.GetSpellInfo = function(spell)
		if spell == 2136 then
			return { minRange = 0, maxRange = 20 }
		elseif spell == 116 then
			return { minRange = 0, maxRange = 30 }
		elseif spell == 133 then
			return { minRange = 0, maxRange = 35 }
		end
	end
	G.C_Spell.GetSpellName = function(spell)
		if spell == 2136 then
			return "Fire Blast"
		elseif spell == 116 then
			return "Frostbolt"
		elseif spell == 133 then
			return "Fireball"
		end
	end
	G.C_Spell.IsSpellInRange = function()
		return true
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	G.IsPlayerSpell = function(spell)
		return spell == 2136 or spell == 116 or spell == 133
	end
	local ns = Namespace(sim)
	sim:event("SPELLS_CHANGED")
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)

	local strip = assert(ns.HUD.Row("rangeStrip"), "the strip is a row of the HUD block")
	local texts = Texts(strip)
	assert(#texts == 3, "the band label, Melee and one ranged segment")
	assert(Labels(strip) == "Melee | Fire Blast", "the nearest reach names the ranged segment")
	sim:expectNoErrors(ADDON)
end)

scenario("a rogue without a ranged weapon shows no strip", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "ROGUE", "Rogue"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)

	local ns = Namespace(sim)
	local strip = assert(ns.HUD.Row("rangeStrip"), "the strip is a row of the HUD block")
	assert(not strip:IsShown(), "Melee alone shows no strip")
	sim:expectNoErrors(ADDON)
end)
