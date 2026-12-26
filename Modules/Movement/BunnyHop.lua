local BunnyHop = {}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local enabled = false
local conn = nil
local holding = false
local lastJump = 0

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function BunnyHop.Init()
    UIS.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.Space then holding = true end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.Space then holding = false end
    end)
    UIS.WindowFocusReleased:Connect(function()
        holding = false
    end)
end

function BunnyHop.Enable()
    if enabled then return end
    enabled = true
    conn = RunService.Heartbeat:Connect(function()
        if not enabled or not holding then return end
        local hum = getHum()
        if not hum then return end
        local now = os.clock()
        if now - lastJump < 0.1 then return end
        if hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            lastJump = now
        end
    end)
end

function BunnyHop.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
    holding = false
end

function BunnyHop.Toggle()
    if enabled then BunnyHop.Disable() else BunnyHop.Enable() end
end

function BunnyHop.IsEnabled() return enabled end

return BunnyHop
