-- /imm            list what your current target is immune to
-- /imm all        list every mob in the database
-- /imm forget     forget everything about your current target's mob type
-- /imm clear      wipe the whole database
-- /imm debug      print casts, combat reports and raw "immune" chat lines (to check detection)
-- /imm status     what the addon sees: database size, target, action buttons
-- /imm add Spell  mark your target's mob type immune to Spell by hand
-- /imm test       tint every action button red for 3 seconds
local ADDON, ns = ...

local function SpellList(m)
    local t = {}
    for s in pairs(m.spells) do t[#t + 1] = s end
    table.sort(t)
    return table.concat(t, ", ")
end

local function ShowTarget()
    local mob, name = ns.MobKey("target")
    if not mob then ns.Print("No readable mob targeted.") return end
    ns.Debug("target key " .. mob)
    local m = ns.FindMob(mob, name)
    if not m then ns.Print((name or mob) .. ": no immunities known.") return end
    ns.Print((m.name or mob) .. " is immune to: " .. SpellList(m))
end

local function ShowAll()
    local n = 0
    for key, m in pairs(ns.AllMobs()) do
        n = n + 1
        ns.Print((m.name or key) .. ": " .. SpellList(m))
    end
    if n == 0 then ns.Print("Database is empty.") end
end

local function Status()
    local n = 0
    for _ in pairs(ns.AllMobs()) do n = n + 1 end
    ns.Print("Database: " .. n .. " mob type(s).")
    local mob, name = ns.MobKey("target")
    ns.Print("Target: " .. (mob and ((name or "?") .. " (" .. mob .. ")") or "none / not readable"))
    local found, spells, red = ns.BarStatus()
    ns.Print("Action buttons found: " .. found .. ", tinted now: " .. red .. ".")
    ns.Print("Spells on them: " .. (#spells > 0 and table.concat(spells, ", ") or "none read"))
    if ns.lastLogLine then
        ns.Print("Last immune chat line: " .. ns.lastLogLine:gsub("|", "||"))
    else
        ns.Print("No readable immune chat line seen since login.")
    end
end

local function AddByHand(spell)
    local mob, name = ns.MobKey("target")
    if not mob then ns.Print("Target a mob first.") return end
    if spell == "" then ns.Print("Usage: /imm add Hammer of Justice") return end
    ns.AddImmune(mob, name, spell)
    ns.Print((name or mob) .. " marked immune to " .. spell .. ".")
    ns.RefreshBars()
end

SLASH_IMMUNENOTE1 = "/imm"
SLASH_IMMUNENOTE2 = "/immunenote"
SLASH_IMMUNENOTE3 = "/im"
SlashCmdList.IMMUNENOTE = function(msg)
    local word, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    msg = (word or ""):lower()
    if msg == "status" then
        Status()
    elseif msg == "add" then
        AddByHand(rest or "")
    elseif msg == "test" then
        ns.TestTint()
        ns.Print("All action buttons tinted for 3 seconds.")
    elseif msg == "all" then
        ShowAll()
    elseif msg == "forget" then
        local mob = ns.MobKey("target")
        ns.Print(mob and ns.ForgetMob(mob) and "Forgotten." or "Nothing to forget.")
        ns.RefreshBars()
    elseif msg == "clear" then
        ns.ClearAll()
        ns.RefreshBars()
        ns.Print("Database cleared.")
    elseif msg == "debug" then
        ns.debug = not ns.debug
        ns.Print("Debug " .. (ns.debug and "on" or "off") .. ".")
    else
        ShowTarget()
    end
end
