local _R = "aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tLzY2Nnh4cml6enl4eDY2Ni1zaGlwLWl0L05leHVzRVNQL3JlZnMvaGVhZHMvbWFpbi8="
local function _D(s)
    local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local r, i = {}, 1
    s = s:gsub("[^"..b.."=]", "")
    while i <= #s do
        local a, c, d, e = s:byte(i), s:byte(i+1), s:byte(i+2), s:byte(i+3)
        local n = (b:find(string.char(a), 1, true) - 1) * 262144
            + ((c and c ~= 61) and (b:find(string.char(c), 1, true) - 1) * 4096 or 0)
            + ((d and d ~= 61) and (b:find(string.char(d), 1, true) - 1) * 64 or 0)
            + ((e and e ~= 61) and (b:find(string.char(e), 1, true) - 1) or 0)
        r[#r+1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
        if d and d ~= 61 then r[#r+1] = string.char(bit32.band(bit32.rshift(n, 8), 255)) end
        if e and e ~= 61 then r[#r+1] = string.char(bit32.band(n, 255)) end
        i = i + 4
    end
    return table.concat(r)
end
local _U = _D(_R)
local _S = game:HttpGet(_U .. "Core/Init.lua")
local _F = loadstring(_S, "c")
if _F then
    local _I = _F()
    _I.Run()
end
