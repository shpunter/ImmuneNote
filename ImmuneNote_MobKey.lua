-- Turns a unit into a stable key for "this kind of mob".
-- Prefers the NPC ID from the GUID (same for every mob of that type),
-- falls back to the mob's name when the GUID is hidden.
local ADDON, ns = ...

local function NpcIdFromGuid(guid)
    local kind, _, _, _, _, npcId = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" then
        return tonumber(npcId)
    end
end

-- Returns key, displayName (either may be nil when everything is secret).
function ns.MobKey(unit)
    if not ns.SafeRead(UnitExists, unit) then return nil end
    if ns.SafeRead(UnitIsPlayer, unit) then return nil end
    local name = ns.SafeRead(UnitName, unit)
    local guid = ns.SafeRead(UnitGUID, unit)
    if guid then
        local ok, id = pcall(NpcIdFromGuid, guid)
        if ok and id then return "npc:" .. id, name end
    end
    if name then return "name:" .. name, name end
end
