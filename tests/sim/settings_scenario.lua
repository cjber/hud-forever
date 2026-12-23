-- luacheck: read globals scenario ADDON
-- Core flow: opening the settings page from /hud does not taint the panel, and lands on HUD Forever's page.
---@diagnostic disable: undefined-global
scenario("the settings page opens without tainting the panel", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.impl["C_SettingsUtil.OpenSettingsPanel"] = function(id, element)
		return sim.G.SettingsPanel:OpenToCategory(id, element)
	end
	sim:runAs(
		"OtherAddon",
		'local c = Settings.RegisterCanvasLayoutCategory(CreateFrame("Frame"), "Other") Settings.RegisterAddOnCategory(c)'
	)
	sim:login()
	local G = sim.G
	local calls, recorded = 0, nil
	local focus = G.SettingsPanel.FocusContainer
	G.SettingsPanel.FocusContainer = function(self, ...)
		calls = calls + 1
		recorded = recorded or sim.taint.current
		return focus(self, ...)
	end
	sim:slash("/hud")
	assert(G.SettingsPanel:IsShown(), "the settings panel is shown")
	local current = assert(G.SettingsPanel:GetCurrentCategory(), "the panel has a current category")
	assert(current:GetName() == "HUD Forever", "the panel shows HUD Forever's page")
	assert(calls > 0, "the panel focused its container")
	assert(recorded == nil, "the panel focused its container untainted, got " .. tostring(recorded))
	sim:expectNoErrors(ADDON)
end)
