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
        if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then vel = vel + cf.RightVector end
        if keys.up then vel = vel + Vector3.new(0,1,0) end
        if keys.down then vel = vel - Vector3.new(0,1,0) end

        if vel.Magnitude > 0 then vel = vel.Unit * speed end
        bv.Velocity = vel

        if bg then
            local yaw = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
            bg.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, yaw, 0)
        end
    end)
end

function Fly._stop()
    if conn then conn:Disconnect() conn = nil end
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

function Fly.Enable()
    if enabled then return end
    enabled = true
    Fly._start()
end

function Fly.Disable()
    if not enabled then return end
    enabled = false
    Fly._stop()
    keys.up = false
    keys.down = false
end

function Fly.Toggle()
    if enabled then Fly.Disable() else Fly.Enable() end
end

function Fly.IsEnabled() return enabled end

function Fly.SetSpeed(v)
    speedOverride = v
end

return Fly
