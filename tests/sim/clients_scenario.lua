-- luacheck: read globals scenario ADDON
---@diagnostic disable: undefined-global
local function Namespace(sim)
	for _, entry in ipairs(sim.loader.addons) do
		if entry.name == ADDON then
			assert((entry.ns.isRetail == true) == (sim.flavor == "retail"))
			return entry.ns
		end
	end
	error("HUD Forever did not load")
end

local function Text(frame, index)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			index = index - 1
			if index == 0 then
				return region
			end
		end
	end
	error("missing text")
end

-- Synthetic book entries exercise two ranges without assuming a class's spell IDs.
local function RetailSpells(sim)
	local G = sim.G
	local answers = { false, true }
	sim.impl["C_SpellBook.GetNumSpellBookSkillLines"] = function()
		return 1
	end
	sim.impl["C_SpellBook.GetSpellBookSkillLineInfo"] = function()
		return { itemIndexOffset = 0, numSpellBookItems = 2, shouldHide = false }
	end
	sim.impl["C_SpellBook.GetSpellBookItemInfo"] = function(slot)
		return { itemType = G.Enum.SpellBookItemType.Spell, spellID = slot, isPassive = false, isOffSpec = false }
	end
	sim.impl["C_SpellBook.IsSpellKnownOrInSpellBook"] = function()
		return true
	end
	sim.impl["C_Spell.IsSpellHarmful"] = sim.impl["C_SpellBook.IsSpellKnownOrInSpellBook"]
	sim.impl["C_Spell.GetSpellInfo"] = function(id)
		return { name = id == 1 and "Near" or "Far", minRange = 0, maxRange = id * 10 }
	end
	sim.impl["C_Spell.IsSpellInRange"] = function(id)
		return answers[id]
	end
	sim:event("SPELLS_CHANGED")
	return answers
end

local function Walk(sim)
	sim:foreverCore()
	sim.impl["C_SettingsUtil.OpenSettingsPanel"] = function(id, element)
		assert(not sim.G.InCombatLockdown(), "opening settings during combat")
		return sim.G.SettingsPanel:OpenToCategory(id, element)
	end
	sim.world.player.classFile, sim.world.player.className = "HUNTER", "Hunter"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local ns, G = Namespace(sim), sim.G
	local retail, block = ns.isRetail, ns.HUD.Block
	local function Set(key, value)
		G.Settings.GetSetting(ns.SettingVariable(key)):SetValue(value)
		assert(ns.db[key] == value, key)
	end
	assert(not ns.Active("threatBar") and ns.Active("pullWarning") and ns.Active("rangeStrip"))
	for _, key in ipairs({ "swingMainHand", "swingOffHand", "swingRanged" }) do
		assert((G.Settings.GetSetting("HUDForever_" .. key) == nil) == (retail == true), key)
	end
	for _, feature in ipairs(ns.features) do
		if feature.key == "threatBar" or feature.key == "pullWarning" then
			assert((feature.tooltip == feature.retailTooltip) == (retail == true), feature.key)
		end
	end
	Set("threatBar", true)

	local answers
	if retail then
		answers = RetailSpells(sim)
	else
		sim.impl.UnitAttackSpeed = function()
			return 2.6, nil, 2.9
		end
		G.IsPlayerSpell = function(id)
			return id == 75
		end
		sim.impl["C_Spell.GetSpellInfo"] = function(id)
			if id == 75 then
				return { minRange = 8, maxRange = 35 }
			end
		end
		sim.impl["C_Spell.GetSpellName"] = function()
			return "Auto Shot"
		end
		sim.impl["C_Spell.IsSpellInRange"] = function()
			return true
		end
		sim.impl["C_SwingTimer.IsTargetWithinSwingRange"] = function()
			return false
		end
		sim:event("SPELLS_CHANGED")
	end

	local state, restricted = 0, false
	sim.impl.IsInGroup = function()
		return true
	end
	sim.impl.UnitThreatSituation = function()
		return state
	end
	sim.impl.UnitDetailedThreatSituation = function()
		return false, state, 83, 92
	end
	sim.impl["C_Secrets.ShouldUnitThreatValuesBeSecret"] = function()
		return restricted
	end
	sim.impl["C_Secrets.ShouldUnitThreatStateBeSecret"] = function()
		return false
	end
	sim:event("PLAYER_TARGET_CHANGED")
	sim:enterCombat()
	sim:slash("/hud")
	assert(not G.SettingsPanel:IsShown())
	sim:advance(0.3)
	local strip, bar = ns.HUD.Row("rangeStrip"), ns.HUD.Row("threatBar")
	assert(block:IsShown() and strip:IsShown() and bar:IsShown())
	assert(Text(bar, 2):GetText() == "83%", "use scaled threat")
	if retail then
		assert(not ns.HUD.Row("swingMainHand") and not ns.RangeCheck)
		assert(Text(strip, 1):GetText() == "Far" and Text(strip, 2):GetText() == "Near")
		answers[1] = true
		sim:advance(0.3)
		assert(Text(strip, 1):GetText() == "Near", "walking into the shorter range")
		answers[1], answers[2] = sim.secret.wrap(false), false
		sim:advance(0.3)
		assert(Text(strip, 1):GetText() == "Out of range" and Text(strip, 2):GetText() == "Far")
		answers[2] = nil
		sim:advance(0.3)
		assert(not strip:IsShown(), "no readable answers")
		answers[2] = true
		sim:event("UNIT_TARGETABLE_CHANGED", "target")
		assert(strip:IsShown() and Text(strip, 1):GetText() == "Far")
		local function Drop()
			return strip:GetTop() - bar:GetTop()
		end
		local labelled = Drop()
		Set("rangeStripLabel", false)
		assert(Drop() < labelled, "the threat bar moves up without the band label")
		Set("rangeStripLabel", true)
		assert(Drop() == labelled, "the threat bar moves down for the band label")
	else
		assert(ns.HUD.Row("swingMainHand"):IsShown() and ns.HUD.Row("swingRanged"):IsShown())
		assert(Text(strip, 2):GetText() == "Melee" and Text(strip, 3):GetText() == "Dead zone")
	end

	restricted = true
	sim:event("UNIT_THREAT_LIST_UPDATE", "target")
	if retail then
		assert(not bar:IsShown() and not bar:GetScript("OnUpdate"), "hide restricted numbers")
	else
		assert(bar:IsShown() and Text(bar, 2):GetText() == "?")
	end
	local before = {}
	for _, child in ipairs({ G.UIParent:GetChildren() }) do
		before[child] = true
	end
	state = 1
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	sim:event("UNIT_THREAT_LIST_UPDATE", "target")
	local banner
	for _, child in ipairs({ G.UIParent:GetChildren() }) do
		if not before[child] and child.GetSortedMessages then
			banner = child
		end
	end
	assert(banner and banner:IsShown() and banner:GetActiveMessageCount() == 1, "one independent pull warning")
	local expected = retail and "You are close to pulling your target."
		or "You are about to pull your target off the tank."
	assert(banner:GetSortedMessages()[1]:GetText() == expected, "omit the private target name")
	sim:leaveCombat()
	sim:slash("/hud")
	assert(G.SettingsPanel:IsShown() and G.SettingsPanel:GetCurrentCategory():GetName() == "HUD Forever")
	Set("hudUnlock", true)
	block:ClearAllPoints()
	block:SetPoint("CENTER", G.UIParent, "CENTER", 30, -40)
	Set("hudUnlock", false)
	assert(ns.db.hudPosition.x == 30 and ns.db.hudPosition.y == -40)
	ns.HUD.ResetPosition()
	assert(not ns.db.hudPosition and select(5, block:GetPoint()) == 400)
	Set("rangeStripLabel", false)
	Set("rangeStripNames", false)
	assert(not Text(strip, 1):IsShown() and not Text(strip, 2):IsShown(), "bars only")
	if retail then
		Set("threatBar", false)
	end
	Set("rangeStrip", false)
	assert(not strip:IsShown())
	if retail then
		assert(not block:IsShown())
		Set("rangeStrip", true)
		assert(strip:IsVisible(), "the first row must show its parent again")
	end
	sim:pressEscape()
	assert(not G.SettingsPanel:IsShown(), "Escape closes the settings page")
	sim:expectNoErrors()
end

local selected = os.getenv("FOREVER_SIM_FLAVOR")
for _, flavor in ipairs(selected and { selected } or { "forever", "retail" }) do
	scenario(flavor .. " settings, movement, range, threat and pull warning", { flavor = flavor }, Walk)
end
