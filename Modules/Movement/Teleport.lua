local Teleport = {}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local function getRoot()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function Teleport.Init() end

function Teleport.ToPlayer(name, offset)
    offset = offset or Vector3.new(0, 0, 3)
    local target = Players:FindFirstChild(name)
    if not target then return false end
    local tc = target.Character
    if not tc then return false end
    local tr = tc:FindFirstChild("HumanoidRootPart")
    if not tr then return false end
    local root = getRoot()
    if not root then return false end
    local ok = pcall(function()
        root.CFrame = CFrame.new(tr.Position + offset) * tr.CFrame.Rotation
    end)
    return ok
end

function Teleport.ToPosition(pos)
    local root = getRoot()
    if not root then return false end
    local ok = pcall(function() root.CFrame = CFrame.new(pos) end)
    return ok
end

function Teleport.ToCursor()
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local uis = game:GetService("UserInputService")
    local mouse = uis:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mouse.X, mouse.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local char = LP.Character
    if char then
        local list = {}
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(list, d) end
        end
        params.FilterDescendantsInstances = list
    end
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if not result then return false end
    return Teleport.ToPosition(result.Position + Vector3.new(0, 3, 0))
end

function Teleport.Blink(distance)
    distance = distance or 20
    local root = getRoot()
    if not root then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local dir = cam.CFrame.LookVector
    local origin = root.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local char = LP.Character
    if char then
        local list = {}
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(list, d) end
        end
        params.FilterDescendantsInstances = list
    end
    local hit = workspace:Raycast(origin, dir * distance, params)
    local targetPos = hit and (hit.Position - dir * 2) or (origin + dir * distance)
    local ok = pcall(function() root.CFrame = CFrame.new(targetPos) end)
    return ok
end

return Teleport
