---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- Art at its native aspect (AGENTS.md: never stretch art). The HUD's bars are style C: a 1 px black edge, a dark
-- track, and the game's Cooldown Manager bar texture tinted for the bar, as the mocks draw them. The strip's only
-- file art is a spell or weapon icon, which is square.

---@class RFArtBar
---@field edge Texture
---@field track Texture
---@field fill Texture
---@field parent Frame
---@field width number
---@field height number

---@class RFArt
local Art = {}
ns.Art = Art

local EDGE_R, EDGE_G, EDGE_B, EDGE_A = 0, 0, 0, 0.9
local TRACK_R, TRACK_G, TRACK_B, TRACK_A = 0.12, 0.12, 0.12, 0.8
-- The game's own Cooldown Manager bar texture, stretched along the bar as the game stretches it.
local FILL_ATLAS = "UI-HUD-CoolDownManager-Bar"
local INSET = 1

-- A file icon, square as every one is, `size` across and whole: a texture that drew an atlas before keeps that
-- atlas's crop until it is reset.
---@param texture Texture
---@param file string|integer
---@param size number
function Art.Icon(texture, file, size)
	texture:SetTexCoord(0, 1, 0, 1)
	texture:SetTexture(file)
	texture:SetSize(size, size)
end

-- A tile behind an icon: the 1 px black edge of style C, with the icon inset 1 so the edge shows on every side.
---@param parent Frame
---@return Texture
function Art.Tile(parent)
	local tile = parent:CreateTexture(nil, "BACKGROUND")
	tile:SetColorTexture(EDGE_R, EDGE_G, EDGE_B, EDGE_A)
	return tile
end

-- One style C bar: the black edge across the whole bar, the dark track inset 1, and the tinted fill inside that.
---@param parent Frame
---@return RFArtBar
function Art.Bar(parent)
	local edge = parent:CreateTexture(nil, "BACKGROUND")
	edge:SetColorTexture(EDGE_R, EDGE_G, EDGE_B, EDGE_A)
	local track = parent:CreateTexture(nil, "BORDER")
	track:SetColorTexture(TRACK_R, TRACK_G, TRACK_B, TRACK_A)
	local fill = parent:CreateTexture(nil, "ARTWORK")
	-- art-ok: the game's Cooldown Manager bar texture, stretched along the bar as the game stretches its own
	fill:SetAtlas(FILL_ATLAS)
	fill:Hide()
	return {
		edge = edge,
		track = track,
		fill = fill,
		parent = parent,
		width = 0,
		height = 0,
	}
end

-- Place a bar at `left`, `top` from its parent's top left, `width` by `height`, and draw the fill at `fraction`.
---@param bar RFArtBar
---@param left number
---@param top number
---@param width number
---@param height number
---@param fraction? number
function Art.Place(bar, left, top, width, height, fraction)
	local parent = bar.parent
	bar.width, bar.height = width, height
	bar.edge:ClearAllPoints()
	bar.edge:SetPoint("TOPLEFT", parent, "TOPLEFT", left, top)
	bar.edge:SetSize(width, height)
	bar.track:ClearAllPoints()
	bar.track:SetPoint("TOPLEFT", bar.edge, "TOPLEFT", INSET, -INSET)
	bar.track:SetSize(math.max(0, width - 2 * INSET), math.max(0, height - 2 * INSET))
	bar.fill:ClearAllPoints()
	bar.fill:SetPoint("TOPLEFT", bar.track, "TOPLEFT", 0, 0)
	bar.fill:SetHeight(math.max(0, height - 2 * INSET))
	Art.Progress(bar, fraction or 1)
end

-- The fill's part of the track, from none to all.
---@param bar RFArtBar
---@param fraction number
function Art.Progress(bar, fraction)
	if fraction <= 0 then
		bar.fill:Hide()
		return
	end
	bar.fill:SetWidth(math.max(1, (bar.width - 2 * INSET) * math.min(fraction, 1)))
	bar.fill:Show()
end

-- Tint a bar's fill, the colour its own row uses.
---@param bar RFArtBar
---@param r number
---@param g number
---@param b number
---@param a? number
function Art.Tint(bar, r, g, b, a)
	bar.fill:SetVertexColor(r, g, b, a or 1)
end
