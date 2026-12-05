-- Shared helpers: chat output, secret-value guard, debug switch.
local ADDON, ns = ...

ns.debug = false

function ns.IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

-- Calls fn safely; returns nil if it errors or returns a secret value.
function ns.SafeRead(fn, ...)
    local ok, v = pcall(fn, ...)
    if not ok or v == nil or ns.IsSecret(v) then return nil end
    return v
end

function ns.Print(msg)
    print("|cffff6060ImmuneNote|r: " .. msg)
end

function ns.Debug(msg)
    if ns.debug then ns.Print("|cff999999" .. msg .. "|r") end
end
