local Speed = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Config, CW
local enabled = false
local original = nil
local conn = nil

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function Speed.Init(deps)
    Config = deps and deps.Config
    CW = deps and deps.CharacterWatcher
    if CW then
        CW.OnAdded(function()
            if enabled then
                task.wait(0.1)
                Speed._apply()
            end
        end)
    end
end

function Speed._apply()
    if not enabled then return end
    local hum = getHum()
    if not hum then return end
    if original == nil then original = hum.WalkSpeed end
    local cfg = Config and Config.Current and Config.Current.Speed
    local target = cfg and cfg.Value or 32
    local ok = pcall(function() hum.WalkSpeed = target end)
    if not ok then
        conn = RunService.Heartbeat:Connect(function()
            if not enabled then return end
            local h = getHum()
            if h then pcall(function() h.WalkSpeed = target end) end
        end)
    end
end

function Speed._reset()
    if conn then conn:Disconnect() conn = nil end
    local hum = getHum()
    if hum and original ~= nil then
        pcall(function() hum.WalkSpeed = original end)
    end
    original = nil
end

function Speed.Enable()
    if enabled then return end
    enabled = true
    Speed._apply()
end

function Speed.Disable()
    if not enabled then return end
    enabled = false
    Speed._reset()
end

function Speed.Toggle()
    if enabled then Speed.Disable() else Speed.Enable() end
end

function Speed.SetValue(v)
    local hum = getHum()
    if hum and enabled then pcall(function() hum.WalkSpeed = v end) end
end

function Speed.SetSpeed(v) Speed.SetValue(v) end
function Speed.IsEnabled() return enabled end

return Speed
