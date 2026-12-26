local RecoilControl = {}

local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local Config
local enabled = false
local firing = false
local conn = nil

function RecoilControl.Init(deps)
    Config = deps and deps.Config
    UIS.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then firing = true end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then firing = false end
    end)
end

function RecoilControl.Enable()
    if enabled then return end
    enabled = true
    conn = RunService.RenderStepped:Connect(function()
        if not enabled or not firing then return end
        local cfg = Config and Config.Current and Config.Current.RecoilControl
        if not cfg then return end
        local strength = (cfg.Strength or 50) / 100
        local cam = workspace.CurrentCamera
        if not cam then return end
        local pitch = strength * 0.004
        pcall(function()
            cam.CFrame = cam.CFrame * CFrame.Angles(-pitch, 0, 0)
        end)
    end)
end

function RecoilControl.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
end

function RecoilControl.Toggle()
    if enabled then RecoilControl.Disable() else RecoilControl.Enable() end
end

function RecoilControl.IsEnabled() return enabled end

return RecoilControl
