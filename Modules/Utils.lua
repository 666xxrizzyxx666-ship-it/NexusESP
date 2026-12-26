local Utils = {}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local function getCamera()
    return workspace.CurrentCamera
end

function Utils.Init() end

function Utils.GetCharacter() return LP and LP.Character end

function Utils.GetRootPart(char)
    char = char or Utils.GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

function Utils.GetHumanoid(char)
    char = char or Utils.GetCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

function Utils.GetCamera() return getCamera() end

function Utils.WorldToScreen(pos)
    local cam = getCamera()
    if not cam then return Vector2.zero, false, 0 end
    local sp, on = cam:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on, sp.Z
end

function Utils.GetDistance(pos)
    local root = Utils.GetRootPart()
    if not root then return 9999 end
    return math.floor((root.Position - pos).Magnitude)
end

function Utils.GetBoundingBox(char)
    if not char then return nil end
    local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
    if not ok or not cf or not size then return nil end
    local cam = getCamera()
    if not cam then return nil end

    local corners = {
        cf * Vector3.new(-size.X/2,  size.Y/2, -size.Z/2),
        cf * Vector3.new( size.X/2,  size.Y/2, -size.Z/2),
        cf * Vector3.new(-size.X/2,  size.Y/2,  size.Z/2),
        cf * Vector3.new( size.X/2,  size.Y/2,  size.Z/2),
        cf * Vector3.new(-size.X/2, -size.Y/2, -size.Z/2),
        cf * Vector3.new( size.X/2, -size.Y/2, -size.Z/2),
        cf * Vector3.new(-size.X/2, -size.Y/2,  size.Z/2),
        cf * Vector3.new( size.X/2, -size.Y/2,  size.Z/2),
    }
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    local anyFront = false
    for _, p in ipairs(corners) do
        local sp, on, z = cam:WorldToViewportPoint(p)
        if z > 0 then anyFront = true end
        if z > 0 then
            if sp.X < minX then minX = sp.X end
            if sp.Y < minY then minY = sp.Y end
            if sp.X > maxX then maxX = sp.X end
            if sp.Y > maxY then maxY = sp.Y end
        end
    end
    if not anyFront then return nil end
    local w = maxX - minX
    local h = maxY - minY
    if h < 5 then return nil end
    return {
        x = minX, y = minY, width = w, height = h,
        cx = (minX + maxX)/2, cy = (minY + maxY)/2,
        topY = minY, botY = maxY,
        headPos = cf * Vector3.new(0, size.Y/2, 0),
    }
end

function Utils.IsVisible(part, targetChar)
    if not part then return false end
    local cam = getCamera()
    if not cam then return false end
    local origin = cam.CFrame.Position
    local dir = part.Position - origin
    if dir.Magnitude < 0.01 then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excl = { cam }
    local char = Utils.GetCharacter()
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(excl, d) end
        end
    end
    params.FilterDescendantsInstances = excl

    local result = workspace:Raycast(origin, dir, params)
    if not result then return true end
    if targetChar and result.Instance:IsDescendantOf(targetChar) then return true end
    return false
end

function Utils.IsSameTeam(player)
    if not player then return false end
    if not LP.Team or not player.Team then return false end
    return LP.Team == player.Team
end

function Utils.GetHealth(char)
    local hum = Utils.GetHumanoid(char)
    if not hum then return 0, 100 end
    return hum.Health, hum.MaxHealth
end

function Utils.GetHealthPct(char)
    local hp, max = Utils.GetHealth(char)
    if max == 0 then return 0 end
    return hp / max
end

function Utils.GetHealthColor(pct)
    if pct > 0.6 then return Color3.fromRGB(74,222,128)
    elseif pct > 0.3 then return Color3.fromRGB(251,191,36)
    else return Color3.fromRGB(248,113,113) end
end

function Utils.GetWeapon(char)
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    return tool and tool.Name or nil
end

function Utils.GetPing()
    local ok, p = pcall(function() return math.floor(LP:GetNetworkPing() * 1000) end)
    return ok and p or 0
end

function Utils.GetAngleFromCenter(pos)
    local cam = getCamera()
    if not cam then return 9999 end
    local sp, on, z = cam:WorldToViewportPoint(pos)
    if not on or z <= 0 then return 9999 end
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    return (Vector2.new(sp.X, sp.Y) - center).Magnitude
end

function Utils.GetLookDirection(char)
    local root = Utils.GetRootPart(char)
    return root and root.CFrame.LookVector or nil
end

function Utils.PredictPosition(part, ping, mult)
    if not part or not part:IsA("BasePart") then return nil end
    mult = mult or 1
    local vel = part.AssemblyLinearVelocity
    return part.Position + vel * (ping/1000) * mult
end

function Utils.IsAlive(char)
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    return hum.Health > 0
end

function Utils.GetBone(char, bone)
    if not char then return nil end
    local p = char:FindFirstChild(bone)
    if p then return p.Position end
    local root = char:FindFirstChild("HumanoidRootPart")
    return root and root.Position or nil
end

function Utils.FormatNum(n)
    if type(n) ~= "number" then return "0" end
    if n >= 1000 then return string.format("%.1fk", n/1000) end
    return tostring(math.floor(n))
end

function Utils.LerpColor(c1, c2, t)
    return Color3.new(
        c1.R + (c2.R - c1.R) * t,
        c1.G + (c2.G - c1.G) * t,
        c1.B + (c2.B - c1.B) * t
    )
end

return Utils
