---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- Range Forever's own lines in /rangef report: settings that differ from today's defaults. Feature keys rather than
-- their names, so the report reads the same in every locale.

---@param value any
---@return string
local function Show(value)
	if value == true then
		return "on"
	elseif value == false then
		return "off"
	end
	return tostring(value)
end

-- The report's Range Forever lines.
---@return string[]
function ns.ReportLines()
	local changed = {}
	for _, feature in ipairs(ns.features) do
		local key = feature.key
		local value = ns.db and ns.db[key]
		if value ~= nil and value ~= feature.default then
			changed[#changed + 1] = ("%s=%s"):format(key, Show(value))
		end
	end
	return {
		("Differs from default: %s"):format(changed[1] and table.concat(changed, ", ") or "none"),
	}
end
