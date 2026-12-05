-- Tints action buttons red when your target is known to be immune to that spell.
-- Uses an overlay texture, so Blizzard's own button colouring is left alone.
local ADDON, ns = ...

local BARS = {
    "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton",
    "MultiBar5Button", "MultiBar6Button", "MultiBar7Button",
}

local function ButtonSlot(btn)
    local slot = btn.action
    if not slot and btn.GetAttribute then slot = btn:GetAttribute("action") end
    if type(slot) == "number" and slot > 0 then return slot end
end

local function SlotSpellName(slot)
    local kind, id = GetActionInfo(slot)
    if kind == "spell" then return ns.SpellName(id) end
    if kind == "macro" and GetMacroSpell then
        return ns.SpellName(ns.SafeRead(GetMacroSpell, id))
    end
end

local function Overlay(btn)
    if not btn.ImmuneNoteTint then
        local t = btn:CreateTexture(nil, "OVERLAY")
        t:SetAllPoints(btn.icon or btn)
        t:SetColorTexture(1, 0.1, 0.1, 0.5)
        t:Hide()
        btn.ImmuneNoteTint = t
    end
    return btn.ImmuneNoteTint
end

local function Mark(btn, mob, mobName)
    local slot = ButtonSlot(btn)
    local spell = slot and (mob or mobName) and SlotSpellName(slot)
    local red = spell ~= nil and ns.IsImmune(mob, spell, mobName)
    if red then ns.Debug("mark " .. btn:GetName() .. " (" .. spell .. ")") end
    if red then
        Overlay(btn):Show()
    elseif btn.ImmuneNoteTint then
        btn.ImmuneNoteTint:Hide()
    end
end

function ns.RefreshBars()
    local mob, mobName = ns.MobKey("target")
    for _, prefix in ipairs(BARS) do
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn then
                local ok, err = pcall(Mark, btn, mob, mobName)
                if not ok then ns.Debug("bar error " .. prefix .. i .. ": " .. tostring(err)) end
            end
        end
    end
end

-- for /imm status: how many buttons were found and what spells they hold
function ns.BarStatus()
    local found, spells, red = 0, {}, 0
    for _, prefix in ipairs(BARS) do
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn then
                found = found + 1
                local slot = ButtonSlot(btn)
                local ok, spell = pcall(function() return slot and SlotSpellName(slot) end)
                if ok and spell then spells[#spells + 1] = spell end
                if btn.ImmuneNoteTint and btn.ImmuneNoteTint:IsShown() then red = red + 1 end
            end
        end
    end
    return found, spells, red
end

-- for /imm test: tint every button for 3 seconds
function ns.TestTint()
    for _, prefix in ipairs(BARS) do
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn then Overlay(btn):Show() end
        end
    end
    C_Timer.After(3, ns.RefreshBars)
end

local f = CreateFrame("Frame")
for _, e in ipairs({
    "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "ACTIONBAR_SLOT_CHANGED",
    "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORM",
}) do
    f:RegisterEvent(e)
end
f:SetScript("OnEvent", function() ns.RefreshBars() end)
