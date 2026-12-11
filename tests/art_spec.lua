-- UI/Art.lua: style C for every HUD bar, a 1 px black edge, a dark track and the game's Cooldown Manager bar texture
-- tinted for the bar, and square icons.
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

local parent = setmetatable({}, { __index = Frame })
local ns = {}
local env = { math = math }
setfenv(CHUNK, setmetatable(env, { __index = _G }))("HUDForever", ns)
local Art = ns.Art

local bar = Art.Bar(parent)
assert(#parent.textures == 3, "a bar is its edge, track and fill")
assert(bar.edge.colour[1] == 0 and bar.edge.colour[4] == 0.9, "a black edge at 0.9")
assert(bar.track.colour[1] == 0.12 and bar.track.colour[4] == 0.8, "a dark track at 0.8")
assert(bar.fill.atlas == "UI-HUD-CoolDownManager-Bar", "the Cooldown Manager bar fill")
assert(bar.fill.shown == false, "nothing fills before a fraction")

Art.Place(bar, 4, 0, 100, 15)
assert(bar.edge.points[1][4] == 4 and bar.edge.points[1][5] == 0, "placed from its parent's top left")
assert(bar.edge.width == 100 and bar.edge.height == 15, "the edge takes the whole bar")
assert(bar.track.points[1][4] == 1 and bar.track.points[1][5] == -1, "the track is inset 1")
assert(bar.track.width == 98 and bar.track.height == 13, "the track leaves the edge")
assert(bar.fill.width == 98 and bar.fill.shown, "the fill starts across the whole track")
assert(bar.fill.height == 13, "the fill is the track's height")

Art.Progress(bar, 0.5)
assert(bar.fill.width == 49 and bar.fill.shown, "half the track")
Art.Progress(bar, 0)
assert(bar.fill.shown == false, "an empty bar has no fill")

Art.Tint(bar, 0.45, 0.8, 0.45, 0.35)
assert(bar.fill.vertex[1] == 0.45 and bar.fill.vertex[4] == 0.35, "the fill takes the bar's tint and alpha")

local texture = setmetatable({}, { __index = Texture })
Art.Icon(texture, 135274, 17)
assert(texture.file == 135274 and texture.width == 17 and texture.height == 17, "a square icon at its file")
assert(texture.texcoord[1] == 0 and texture.texcoord[2] == 1, "a reused texture keeps no atlas crop")

local tile = Art.Tile(parent)
assert(tile.colour[1] == 0 and tile.colour[4] == 0.9, "the icon tile carries the style C edge")

print("art: ok")
