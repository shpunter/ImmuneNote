-- Learns immunities during play, without the combat log (blocked on this client).
-- 1. When you finish a cast, remember the spell and which kind of mob you targeted.
-- 2. When the game reports "IMMUNE" on that same kind of mob shortly after, store it.
local ADDON, ns = ...

local WINDOW = 1.5 -- seconds between your cast and the "Immune" report

local lastCast -- { spell = name, mob = key, mobName = name, time = t, used = bool }

local WATCHED = { target = true, focus = true, mouseover = true }
local function Watched(unit)
    return WATCHED[unit] or (unit and unit:find("^nameplate%d") ~= nil)
end

local function OnCast(unit, spellId)
    if unit ~= "player" then return end
    local spell = ns.SpellName(spellId)
    if not spell then return end
    local mob, mobName = ns.MobKey("target")
    lastCast = { spell = spell, mob = mob, mobName = mobName, time = GetTime() }
    ns.Debug("cast " .. spell .. " on " .. tostring(mob))
end

local function OnUnitCombat(unit, action)
    if ns.IsSecret(action) then
        ns.Debug("UNIT_COMBAT " .. tostring(unit) .. ": action is SECRET")
        return
    end
    if ns.debug and action ~= "WOUND" then
        ns.Debug("UNIT_COMBAT " .. tostring(unit) .. " " .. tostring(action))
    end
    if not Watched(unit) then return end
    if action ~= "IMMUNE" then return end
    local c = lastCast
    if not c or c.used or not c.mob then return end
    if GetTime() - c.time > WINDOW then return end
    local mob, mobName = ns.MobKey(unit)
    if mob ~= c.mob then return end
    c.used = true
    if ns.AddImmune(mob, mobName or c.mobName, c.spell) then
        ns.Print((mobName or c.mobName or mob) .. " is immune to " .. c.spell .. ".")
    end
    ns.RefreshBars()
end

local f = CreateFrame("Frame")
f:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
f:RegisterEvent("UNIT_COMBAT")
f:SetScript("OnEvent", function(_, event, unit, a, b)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        OnCast(unit, b)       -- args: unit, castGUID, spellID
    else
        OnUnitCombat(unit, a) -- args: unit, action, flagText, amount, school
    end
end)
