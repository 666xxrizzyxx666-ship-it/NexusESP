local Triggerbot = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VIS = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local Utils, Config
local enabled = false
local conn = nil
local lastFire = 0

local function isAimingAtEnemy(cfg)
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local unitRay = cam:ScreenPointToRay(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local char = LP.Character
    local excl = {}
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(excl, d) end
        end
    end
    params.FilterDescendantsInstances = excl
    local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 2000, params)
    if not result then return false end
    local hit = result.Instance
    local model = hit:FindFirstAncestorOfClass("Model")
    if not model then return false end
    local player = Players:GetPlayerFromCharacter(model)
    if not player or player == LP then return false end
    if cfg.TeamCheck and Utils and Utils.IsSameTeam(player) then return false end
    return true
end

function Triggerbot.Init(deps)
    Utils = deps and deps.Utils
    Config = deps and deps.Config
end

function Triggerbot.Enable()
    if enabled then return end
    enabled = true
    conn = RunService.Heartbeat:Connect(function()
        if not enabled then return end
        local cfg = Config and Config.Current and Config.Current.Triggerbot or {}
        if isAimingAtEnemy(cfg) then
            local now = os.clock()
            if now - lastFire < (cfg.Delay or 0.05) then return end
            lastFire = now
            pcall(function()
                VIS:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            end)
            task.delay(0.02, function()
                pcall(function()
                    VIS:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                end)
            end)
        end
    end)
end

function Triggerbot.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
end

function Triggerbot.Toggle()
    if enabled then Triggerbot.Disable() else Triggerbot.Enable() end
end

function Triggerbot.IsEnabled() return enabled end

return Triggerbot
