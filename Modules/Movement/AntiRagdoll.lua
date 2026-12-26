local AntiRagdoll = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local CW
local enabled = false
local connR, connK = nil, nil
local threshold = 100

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function AntiRagdoll.Init(deps)
    CW = deps and deps.CharacterWatcher
    if CW then
        CW.OnAdded(function()
            if enabled then
                task.wait(0.5)
                AntiRagdoll._apply()
            end
        end)
    end
end

function AntiRagdoll._apply()
    AntiRagdoll._reset()
    local hum = getHum()
    if hum then
        connR = hum.StateChanged:Connect(function(_, new)
            if not enabled then return end
            if new == Enum.HumanoidStateType.Ragdoll
            or new == Enum.HumanoidStateType.FallingDown then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end)
    end
    connK = RunService.Heartbeat:Connect(function()
        if not enabled then return end
        local root = getRoot()
        if not root then return end
        local vel = root.AssemblyLinearVelocity
        if vel.Magnitude > threshold then
            pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, vel.Y, 0) end)
        end
    end)
end

function AntiRagdoll._reset()
    if connR then connR:Disconnect() connR = nil end
    if connK then connK:Disconnect() connK = nil end
end

function AntiRagdoll.Enable()
    if enabled then return end
    enabled = true
    AntiRagdoll._apply()
end

function AntiRagdoll.Disable()
    if not enabled then return end
    enabled = false
    AntiRagdoll._reset()
end

function AntiRagdoll.Toggle()
    if enabled then AntiRagdoll.Disable() else AntiRagdoll.Enable() end
end

function AntiRagdoll.SetThreshold(v) threshold = v end
function AntiRagdoll.IsEnabled() return enabled end

return AntiRagdoll
