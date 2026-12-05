-- Saved data: ImmuneNoteDB.mobs[mobKey] = { name = "Mob", spells = { ["Spell"] = count } }
local ADDON, ns = ...

local function DB()
    ImmuneNoteDB = ImmuneNoteDB or {}
    ImmuneNoteDB.mobs = ImmuneNoteDB.mobs or {}
    return ImmuneNoteDB
end

function ns.AddImmune(mobKey, mobName, spellName)
    local mobs = DB().mobs
    local m = mobs[mobKey] or { spells = {} }
    mobs[mobKey] = m
    if mobName then m.name = mobName end
    local isNew = m.spells[spellName] == nil
    m.spells[spellName] = (m.spells[spellName] or 0) + 1
    return isNew
end

-- Finds the mob entry by key; if that fails, by name (the same mob can be stored
-- as "npc:<id>" from the combat log but read as "name:<name>" when its GUID is hidden).
function ns.FindMob(mobKey, mobName)
    local mobs = DB().mobs
    if mobKey and mobs[mobKey] then return mobs[mobKey] end
    if mobName then
        if mobs["name:" .. mobName] then return mobs["name:" .. mobName] end
        for _, m in pairs(mobs) do
            if m.name == mobName then return m end
        end
    end
end

function ns.IsImmune(mobKey, spellName, mobName)
    if not spellName then return false end
    local m = ns.FindMob(mobKey, mobName)
    return m ~= nil and m.spells[spellName] ~= nil
end

function ns.ForgetMob(mobKey)
    local mobs = DB().mobs
    local had = mobs[mobKey] ~= nil
    mobs[mobKey] = nil
    return had
end

function ns.ClearAll()
    DB().mobs = {}
end

function ns.AllMobs()
    return DB().mobs
end
