---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- Art at its native aspect (AGENTS.md: never stretch art). The strip's only file art is a spell or weapon icon,
-- which is square; the bar art it stretches is the game's own swing timer art, drawn as the game draws its bars.

---@class RFArt
local Art = {}
ns.Art = Art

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
