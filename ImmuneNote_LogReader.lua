-- Reads the "immune" lines the game writes into the combat log chat tab.
-- Those lines carry hidden links:
--   |Hunit:<GUID>:...|h[name]|h     -> who (we want the mob, a Creature GUID)
--   |Hspell:<spellID>:...|h[name]|h -> which spell
-- Extra ":fields" inside a link are allowed, the client may add some.
-- So every immunity shown in the log (yours or your party's) goes into the database.
local ADDON, ns = ...

local IMMUNE_WORD = ((IMMUNE or "Immune")):lower()

local function MobFromLinks(msg)
    local mobKey, mobName
    for guid, rest, shown in msg:gmatch("|Hunit:([^:|]+)([^|]*)|h([^|]*)|h") do
        local kind, _, _, _, _, npcId = strsplit("-", guid)
        if (kind == "Creature" or kind == "Vehicle") and tonumber(npcId) then
            -- the name is the link's visible text, without brackets
            local name = shown:gsub("[%[%]]", "")
            if name == "" then name = rest:match("^:([^:]+)") end
            mobKey, mobName = "npc:" .. npcId, name -- last creature = the one hit
        end
    end
    return mobKey, mobName
end

local function SpellFromLinks(msg)
    local id, rest, shown = msg:match("|Hspell:(%d+)([^|]*)|h([^|]*)|h")
    if not id then return nil end
    -- skip aura / damage lines that only mention "immune" in passing
    if rest:find("_[%u_]+") and not rest:find("MISSED") then return nil end
    return ns.SpellName(tonumber(id)) or (shown:gsub("[%[%]]", ""))
end

local busy = false -- our own prints go through AddMessage too; don't read them back
local lastSecretNote = 0

local function OnLine(_, msg)
    if type(msg) ~= "string" then return end
    if ns.IsSecret(msg) then
        if ns.debug and GetTime() - lastSecretNote > 5 then
            lastSecretNote = GetTime()
            ns.Debug("a chat line is SECRET (addons can't read it)")
        end
        return
    end
    if not msg:lower():find(IMMUNE_WORD, 1, true) then return end
    ns.lastLogLine = msg
    ns.Debug("log: " .. msg:gsub("|", "||"))
    local mob, mobName = MobFromLinks(msg)
    local spell = SpellFromLinks(msg)
    if not mob or not spell then
        ns.Debug("immune line not understood: mob=" .. tostring(mob) .. " spell=" .. tostring(spell))
        return
    end
    if ns.AddImmune(mob, mobName, spell) then
        ns.Print((mobName or mob) .. " is immune to " .. spell .. ".")
    end
    ns.RefreshBars()
end

local function HookChatFrames()
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local cf = _G["ChatFrame" .. i]
        if cf and not cf.ImmuneNoteHooked then
            hooksecurefunc(cf, "AddMessage", function(...)
                if busy then return end
                busy = true
                pcall(OnLine, ...)
                busy = false
            end)
            cf.ImmuneNoteHooked = true
        end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", HookChatFrames)
