-- UI/Art.lua: every HUD bar is the client's own stat bar, a "common-stat-bar-BG" frame with a tinted
-- "common-stat-bar-white" fill cropped inside it and shaped by a "common-stat-bar-Mask", and square icons in the
-- client's WhiteIconFrame border.
local CHUNK = assert(loadfile("UI/Art.lua"))

local Texture = {}
function Texture:ClearAllPoints()
	self.points = {}
end
function Texture:SetPoint(point, relative, relativePoint, x, y)
	table.insert(self.points, { point, relative, relativePoint, x, y })
end
function Texture:SetSize(width, height)
	self.width, self.height = width, height
end
function Texture:SetWidth(width)
	self.width = width
end
function Texture:SetHeight(height)
	self.height = height
end
function Texture:SetColorTexture(r, g, b, a)
	self.colour = { r, g, b, a }
end
function Texture:SetAtlas(atlas)
	self.atlas = atlas
end
function Texture:SetVertexColor(r, g, b, a)
	self.vertex = { r, g, b, a }
end
function Texture:SetTexture(file)
	self.file = file
end
function Texture:SetTexCoord(left, right, top, bottom)
	self.texcoord = { left, right, top, bottom }
end
function Texture:AddMaskTexture(mask)
	self.mask = mask
end
function Texture:Show()
	self.shown = true
end
function Texture:Hide()
	self.shown = false
end

local Frame = {}
function Frame:CreateTexture()
	local texture = setmetatable({ shown = true, points = {} }, { __index = Texture })
	self.textures = self.textures or {}
	table.insert(self.textures, texture)
	return texture
end
function Frame:CreateMaskTexture()
	local mask = setmetatable({ points = {} }, { __index = Texture })
	self.masks = self.masks or {}
	table.insert(self.masks, mask)
	return mask
end

local parent = setmetatable({}, { __index = Frame })
local ns = {}
local env = { math = math }
setfenv(CHUNK, setmetatable(env, { __index = _G }))("HUDForever", ns)
local Art = ns.Art

local bar = Art.Bar(parent)
assert(#parent.textures == 2, "a bar is its frame and its fill")
assert(#parent.masks == 1, "and one mask")
assert(bar.bg.atlas == "common-stat-bar-BG", "the client's stat bar frame")
assert(bar.fill.atlas == "common-stat-bar-white", "the client's stat bar fill")
assert(bar.fill.mask == bar.mask, "the fill is masked")
assert(bar.mask.atlas == "common-stat-bar-Mask", "by the client's stat bar mask")
assert(bar.fill.shown == false, "nothing fills before a fraction")

-- The native proportions: at the client's 29-high bar the fill is 15 high, 6 inside each end.
Art.Place(bar, 4, 0, 100, 29)
assert(bar.bg.points[1][4] == 4 and bar.bg.points[1][5] == 0, "placed from its parent's top left")
assert(bar.bg.width == 100 and bar.bg.height == 29, "the frame takes the whole bar")
assert(bar.mask.width == 100 and bar.mask.height == 29, "the mask takes the frame")
assert(bar.fill.points[1][1] == "LEFT" and bar.fill.points[1][4] == 6, "the fill is inset 6")
assert(bar.fill.height == 15, "the fill is 15 high")
assert(bar.fill.width == 88 and bar.fill.shown, "the fill starts across the whole frame")
assert(bar.fill.texcoord[1] == 0 and bar.fill.texcoord[2] == 1, "whole at a full bar")

Art.Progress(bar, 0.5)
assert(bar.fill.width == 44 and bar.fill.shown, "half the frame")
assert(bar.fill.texcoord[2] == 0.5 and bar.fill.texcoord[3] == 1 and bar.fill.texcoord[4] == 0, "cropped to its half")
Art.Progress(bar, 0)
assert(bar.fill.shown == false, "an empty bar has no fill")

-- A shorter bar keeps the look: both the fill and its inset scale with the height.
Art.Place(bar, 0, 0, 100, 24)
assert(math.abs(bar.inset - 24 * 6 / 29) < 1e-9 and math.abs(bar.fill.height - 24 * 15 / 29) < 1e-9)
assert(math.abs(bar.fill.width - (100 - 2 * bar.inset)) < 1e-9, "the fill starts across the whole frame")

-- The frame's atlas paints a 22-high visible rim inside its 29-high frame, so the transparent margin is 3.5 at the
-- native height and scales with any bar.
assert(math.abs(Art.Margin(29) - 3.5) < 1e-9, "the native frame's transparent margin")
assert(math.abs(Art.Margin(36) - 36 * 3.5 / 29) < 1e-9, "the margin scales with the bar's height")

Art.Tint(bar, 0.45, 0.8, 0.45, 0.35)
assert(bar.fill.vertex[1] == 0.45 and bar.fill.vertex[4] == 0.35, "the fill takes the bar's tint and alpha")

local texture = setmetatable({}, { __index = Texture })
Art.Icon(texture, 135274, 24)
assert(texture.file == 135274 and texture.width == 24 and texture.height == 24, "a square icon at its file")
assert(texture.texcoord[1] == 0 and texture.texcoord[2] == 1, "a reused texture keeps no atlas crop")

local border = Art.Tile(parent)
assert(border.file == "Interface\\Common\\WhiteIconFrame", "the client's square icon border")

print("art: ok")
