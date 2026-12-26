local NoFog = {}

local Lighting = game:GetService("Lighting")
local enabled = false
local original = {}

function NoFog.Init() end

function NoFog.Enable()
    if enabled then return end
    enabled = true
    original = { FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart }
    pcall(function()
        Lighting.FogEnd = 100000
        Lighting.FogStart = 99999
    end)
end

function NoFog.Disable()
    if not enabled then return end
    enabled = false
    if original.FogEnd ~= nil then
        pcall(function() Lighting.FogEnd = original.FogEnd end)
    end
    if original.FogStart ~= nil then
        pcall(function() Lighting.FogStart = original.FogStart end)
    end
end

function NoFog.Toggle()
    if enabled then NoFog.Disable() else NoFog.Enable() end
end

function NoFog.IsEnabled() return enabled end

return NoFog
