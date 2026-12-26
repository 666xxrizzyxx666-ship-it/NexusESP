local InfiniteJump = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local enabled = false
local conn = nil
local holding = false
local lastJump = 0

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function InfiniteJump.Init()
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

function InfiniteJump.Enable()
    if enabled then return end
    enabled = true
    conn = RunService.Heartbeat:Connect(function()
        if not enabled or not holding then return end
        local hum = getHum()
        if not hum then return end
        local now = os.clock()
        if now - lastJump < 0.08 then return end
        if hum.FloorMaterial == Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            lastJump = now
        end
    end)
end

function InfiniteJump.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
    holding = false
end

function InfiniteJump.Toggle()
    if enabled then InfiniteJump.Disable() else InfiniteJump.Enable() end
end

function InfiniteJump.IsEnabled() return enabled end

return InfiniteJump
