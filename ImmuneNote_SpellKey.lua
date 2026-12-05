-- Spell IDs differ per rank, but immunity doesn't, so spells are stored by name.
local ADDON, ns = ...

function ns.SpellName(spellId)
    if not spellId or ns.IsSecret(spellId) then return nil end
    if C_Spell and C_Spell.GetSpellName then
        local n = ns.SafeRead(C_Spell.GetSpellName, spellId)
        if n then return n end
    end
    if GetSpellInfo then
        return ns.SafeRead(GetSpellInfo, spellId)
    end
end
