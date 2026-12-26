local Aimbot = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local Config, Utils
local enabled = false
local conn = nil

local opt = {
    Smoothness = 10, FOV = 120, Prediction = 0,
    Bone = "Head", TeamCheck = true, WallCheck = false,
    HoldKey = true,
}

local function getCenter()
    local cam = workspace.CurrentCamera
    if not cam then return Vector2.zero end
    return Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
end

local function getBestTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local center = getCenter()
    local best, bestDist = nil, math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local sameTeam = opt.TeamCheck and Utils and Utils.IsSameTeam(player)
                    if not sameTeam then
                        local bone = char:FindFirstChild(opt.Bone)
                            or char:FindFirstChild("HumanoidRootPart")
                        if bone then
                            local pass = true
                            if opt.WallCheck and Utils then
                                pass = Utils.IsVisible(bone, char)
                            end
                            if pass then
                                local sp, on, z = cam:WorldToViewportPoint(bone.Position)
                                if on and z > 0 then
                                    local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                    if dist <= opt.FOV and dist < bestDist then
                                        bestDist = dist
                                        best = { bone = bone, char = char }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function onRender()
    if not enabled then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local holding = not opt.HoldKey or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    if not holding then return end
    local t = getBestTarget()
    if not t then return end
    local pos = t.bone.Position
    if opt.Prediction > 0 then
        local ok, vel = pcall(function() return t.bone.AssemblyLinearVelocity end)
        if ok and vel then
            local ping = Utils and Utils.GetPing() or 0
            pos = pos + vel * (ping/1000) * (opt.Prediction/50)
        end
    end
    local camCF = cam.CFrame
    local targetCF = CFrame.new(camCF.Position, pos)
    local smooth = math.max(1, opt.Smoothness)
    cam.CFrame = camCF:Lerp(targetCF, 1 / smooth)
end

function Aimbot.Init(deps)
    Config = deps and deps.Config
    Utils = deps and deps.Utils
end

function Aimbot.Enable()
    if conn then return end
    enabled = true
    conn = RunService.RenderStepped:Connect(onRender)
end

function Aimbot.Disable()
    enabled = false
    if conn then conn:Disconnect() conn = nil end
end

function Aimbot.Toggle()
    if enabled then Aimbot.Disable() else Aimbot.Enable() end
end

function Aimbot.IsEnabled() return enabled end
function Aimbot.SetOption(k, v) opt[k] = v end
function Aimbot.GetOption(k) return opt[k] end

return Aimbot
