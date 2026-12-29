---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- Only the standard client loads this file.
ns.isRetail = true

-- SpellBookItemInfo.spellID includes the active override. Future spells and other
-- specialisations also have book slots, but cannot represent the player's reach.
local function AddSpell(groups, slot)
	local item = ns.Readable(C_SpellBook.GetSpellBookItemInfo(slot, Enum.SpellBookSpellBank.Player))
	if
		not item
		or ns.Readable(item.itemType) ~= Enum.SpellBookItemType.Spell
		or ns.Readable(item.isPassive) ~= false
		or ns.Readable(item.isOffSpec) ~= false
	then
		return
	end
	local id = ns.Readable(item.spellID)
	if
		not id
		-- A talent's replacement spell sits in the book without counting as known.
		or not ns.Readable(C_SpellBook.IsSpellKnownOrInSpellBook(id))
		or not ns.Readable(C_Spell.IsSpellHarmful(id))
	then
		return
	end
	local info = ns.Readable(C_Spell.GetSpellInfo(id))
	if not info then
		return
	end
	local name = ns.Readable(info.name)
	local min, max = ns.Readable(info.minRange), ns.Readable(info.maxRange)
	if not name or name == "" or not min or not max or max <= 0 then
		return
	end

	local spell = { id = id, name = name }
	for _, group in ipairs(groups) do
		if group.min == min and group.max == max then
			table.insert(group.spells, spell)
			return
		end
	end
	table.insert(groups, { min = min, max = max, spells = { spell } })
end

---@class RFSpellRange
---@field min number
---@field max number
---@field spells {id: number, name: string}[]

-- Keep spellbook order within a range. The target decides which of those spells
-- can actually be checked. No class, weapon slot or distance is assumed.
---@return RFSpellRange[]
function ns.SpellRanges()
	---@type RFSpellRange[]
	local groups = {}
	local count = ns.Readable(C_SpellBook.GetNumSpellBookSkillLines())
	if not count then
		return groups
	end
	for index = 1, count do
		local line = ns.Readable(C_SpellBook.GetSpellBookSkillLineInfo(index))
		if line and ns.Readable(line.shouldHide) == false then
			local offset, size = ns.Readable(line.itemIndexOffset), ns.Readable(line.numSpellBookItems)
			if offset and size then
				for slot = offset + 1, offset + size do
					AddSpell(groups, slot)
				end
			end
		end
	end
	table.sort(groups, function(a, b)
		if a.max == b.max then
			return a.min < b.min
		end
		return a.max < b.max
	end)
	return groups
end
