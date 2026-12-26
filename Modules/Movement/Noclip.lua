local Noclip = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local CW
local enabled = false
local conn = nil
local originals = {}

local function getChar()
    return LP.Character
end

function Noclip.Init(deps)
    CW = deps and deps.CharacterWatcher
    if CW then
        CW.OnAdded(function()
            if enabled then Noclip._apply() end
        end)
        CW.OnRemoving(function()
            Noclip._reset()
        end)
    end
end

function Noclip._apply()
    if conn then conn:Disconnect() conn = nil end
    conn = RunService.Stepped:Connect(function()
        if not enabled then return end
        local char = getChar()
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if originals[part] == nil then
                    originals[part] = part.CanCollide
                end
                if part.CanCollide then
                    pcall(function() part.CanCollide = false end)
                end
            end
        end
    end)
end

function Noclip._reset()
    if conn then conn:Disconnect() conn = nil end
    for part, orig in pairs(originals) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    originals = {}
end

function Noclip.Enable()
    if enabled then return end
    enabled = true
    Noclip._apply()
end

function Noclip.Disable()
    if not enabled then return end
    enabled = false
    Noclip._reset()
end

function Noclip.Toggle()
    if enabled then Noclip.Disable() else Noclip.Enable() end
end

function Noclip.IsEnabled() return enabled end

return Noclip
