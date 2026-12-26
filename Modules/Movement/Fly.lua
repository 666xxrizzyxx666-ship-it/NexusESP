local Fly = {}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Config, CW
local enabled = false
local conn, bv, bg = nil, nil, nil
local keys = { up = false, down = false }
local speedOverride = nil

local function getRoot()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function Fly.Init(deps)
    Config = deps and deps.Config
    CW = deps and deps.CharacterWatcher

    UIS.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.Space then keys.up = true end
        if inp.KeyCode == Enum.KeyCode.LeftControl then keys.down = true end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.Space then keys.up = false end
        if inp.KeyCode == Enum.KeyCode.LeftControl then keys.down = false end
    end)
    UIS.WindowFocusReleased:Connect(function()
        keys.up = false
        keys.down = false
    end)

    if CW then
        CW.OnAdded(function()
            if enabled then
                task.wait(0.1)
                Fly._start()
            end
        end)
    end
end

function Fly._start()
    local root = getRoot()
    if not root then return end
    local hum = getHum()
    if hum then hum.PlatformStand = true end

    pcall(function()
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = root
    end)
    pcall(function()
        bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
        bg.P = 1e4
        bg.CFrame = root.CFrame
        bg.Parent = root
    end)

    conn = RunService.Heartbeat:Connect(function()
        if not enabled then return end
        local cfg = Config and Config.Current and Config.Current.Fly
        local speed = speedOverride or (cfg and cfg.Speed) or 50
        local r = getRoot()
        if not r or not bv then return end

        local cam = workspace.CurrentCamera
        if not cam then return end
        local cf = cam.CFrame
        local vel = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then vel = vel + cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then vel = vel - cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - cf.Right
