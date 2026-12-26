local PhantomForces = {}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Notify, Utils

local function getTeamFolder() return LP.Team end

function PhantomForces.GetEnemies()
    local enemies = {}
    local myTeam = LP.Team
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local sameTeam = myTeam and player.Team == myTeam
            if not sameTeam then
                local char = player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        table.insert(enemies, player)
                    end
                end
            end
        end
    end
    return enemies
end

function PhantomForces.IsVisible(part, targetChar)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local origin = cam.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excl = {}
    local char = LP.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(excl, d) end
        end
    end
    local effects = workspace:FindFirstChild("Effects")
    if effects then
        for _, d in ipairs(effects:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(excl, d) end
        end
    end
    params.FilterDescendantsInstances = excl
    local dir = part.Position - origin
    local result = workspace:Raycast(origin, dir, params)
    if not result then return true end
    if targetChar and result.Instance:IsDescendantOf(targetChar) then return true end
    return false
end

local chamBoxes = {}

function PhantomForces.EnableChams(color)
    color = color or Color3.fromRGB(255, 60, 60)
    PhantomForces.DisableChams()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local box = Instance.new("SelectionBox")
                box.Adornee = root
                box.Color3 = color
                box.SurfaceColor3 = Color3.fromRGB(60, 60, 255)
                box.SurfaceTransparency = 0.6
                box.LineThickness = 0.02
                box.Parent = workspace
                table.insert(chamBoxes, box)
            end
        end
    end
end

function PhantomForces.DisableChams()
    for _, box in ipairs(chamBoxes) do
        pcall(function() box:Destroy() end)
    end
    chamBoxes = {}
end

function PhantomForces.InfiniteAmmo()
    local pChar = LP.Character
    if not pChar then return false end
    for _, v in ipairs(pChar:GetDescendants()) do
        if v:IsA("NumberValue") and (v.Name:lower():find("ammo") or v.Name:lower():find("mag")) then
            pcall(function() v.Value = 999 end)
        end
    end
    return true
end

function PhantomForces.NoSpread()
    local pChar = LP.Character
    if not pChar then return end
    for _, v in ipairs(pChar:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("spread") then
            pcall(function() v.Value = 0 end)
        end
    end
end

function PhantomForces.GetAllPositions()
    local positions = {}
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                table.insert(positions, {
                    name = player.Name,
                    position = root.Position,
                    dist = myRoot and (myRoot.Position - root.Position).Magnitude or 0,
                    team = player.Team and player.Team.Name or "None",
                })
            end
        end
    end
    return positions
end

function PhantomForces.Init(deps)
    Notify = deps and deps.Notifications
    Utils = deps and deps.Utils
end

function PhantomForces.Enable() end
function PhantomForces.Disable() PhantomForces.DisableChams() end
function PhantomForces.Toggle()
    if PhantomForces._on then PhantomForces.Disable()
    else PhantomForces.Enable() end
end
function PhantomForces.IsEnabled() return PhantomForces._on == true end

return PhantomForces
