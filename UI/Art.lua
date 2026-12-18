---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- Art at its native aspect (AGENTS.md: never stretch art). Every HUD bar is the client's own stat bar, as the game's
-- ColoredProgressBarTemplate draws one: the "common-stat-bar-BG" frame stretches across the whole bar, its tinted
-- "common-stat-bar-white" fill is cropped to the shown part and shaped at the ends by a frame-sized
-- "common-stat-bar-Mask", so a bar reads like the game's own progress bars. The sizes follow the native bar, a 29-high
-- frame with a 6 inset at each end and a 15-high fill; a shorter bar keeps that look by scaling both.

---@class RFArtBar
---@field bg Texture the frame's atlas across the whole bar
---@field fill Texture the tinted fill, cropped to the shown part
---@field mask MaskTexture the frame-sized mask that shapes the fill's ends
---@field parent Frame
---@field width number
---@field height number
---@field inset number the fill's clear at each end, from the bar's height
---@field fillHeight number the fill's height, from the bar's height

---@class RFArt
local Art = {}
ns.Art = Art

-- The client's native stat bar: a 29-high frame with its fill 6 inside each end and 15 high. The frame's atlas
-- paints a visible rim 22 high, measured from a real capture, leaving a transparent 3.5-unit margin on every side.
local FRAME_HEIGHT, FILL_HEIGHT, BAR_INSET = 29, 15, 6
local RIM_HEIGHT = 22

-- The frame's ends are slices the client draws at their native width, so the transparent margin at each end stays
-- this wide at any bar height. Art that lines up with a bar's visible ends uses it.
Art.END_MARGIN = (FRAME_HEIGHT - RIM_HEIGHT) / 2

-- The transparent margin the frame's atlas leaves above and below its visible rim at a bar `height` high: 3.5 at the
-- native 29, scaling with the height. Art that lines up with the visible bar, rather than the frame, uses this.
---@param height number
---@return number
function Art.Margin(height)
	return height * (FRAME_HEIGHT - RIM_HEIGHT) / 2 / FRAME_HEIGHT
end

-- One stat bar: the frame across the whole bar, the tinted fill cropped inside it, and the mask that shapes the fill's
-- ends to the frame's rim.
---@param parent Frame
---@return RFArtBar
function Art.Bar(parent)
	local bg = parent:CreateTexture(nil, "BACKGROUND")
	bg:SetAtlas("common-stat-bar-BG") -- art-ok: the native bar frame stretches across the bar as the client draws it
	local fill = parent:CreateTexture(nil, "ARTWORK")
	fill:SetAtlas("common-stat-bar-white") -- art-ok: the native bar fill is cropped and masked to its shown part
	fill:Hide()
	local mask = parent:CreateMaskTexture()
	mask:SetAtlas("common-stat-bar-Mask") -- art-ok: the native bar mask stretches with the bar's own frame
	fill:AddMaskTexture(mask)
	return {
		bg = bg,
		fill = fill,
		mask = mask,
		parent = parent,
		width = 0,
		height = 0,
		inset = 0,
		fillHeight = 0,
	}
end

-- Place a bar at `left`, `top` from its parent's top left, `width` by `height`, and draw the fill at `fraction`. The
-- fill's height and its clear at each end keep the native bar's proportions at any bar height.
---@param bar RFArtBar
---@param left number
---@param top number
---@param width number
---@param height number
---@param fraction? number
function Art.Place(bar, left, top, width, height, fraction)
	local parent = bar.parent
	bar.width, bar.height = width, height
	bar.inset = height * BAR_INSET / FRAME_HEIGHT
	bar.fillHeight = height * FILL_HEIGHT / FRAME_HEIGHT
	bar.bg:ClearAllPoints()
	bar.bg:SetPoint("TOPLEFT", parent, "TOPLEFT", left, top)
	bar.bg:SetSize(width, height)
	bar.mask:ClearAllPoints()
	bar.mask:SetPoint("TOPLEFT", bar.bg, "TOPLEFT", 0, 0)
	bar.mask:SetSize(width, height)
	bar.fill:ClearAllPoints()
	bar.fill:SetPoint("LEFT", bar.bg, "LEFT", bar.inset, 0)
	bar.fill:SetHeight(bar.fillHeight)
	Art.Progress(bar, fraction or 1)
end

-- The fill's part of the bar, from none to all. The fill is cropped to the same fraction it is wide, as the client's
-- own progress bar crops its atlas, so the art keeps its shape instead of stretching.
---@param bar RFArtBar
---@param fraction number
function Art.Progress(bar, fraction)
	fraction = math.min(1, math.max(0, fraction))
	if fraction <= 0 then
		bar.fill:Hide()
		return
	end
	bar.fill:SetSize(math.max(0, bar.width - 2 * bar.inset) * fraction, bar.fillHeight)
	bar.fill:SetTexCoord(0, fraction, 1, 0)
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
