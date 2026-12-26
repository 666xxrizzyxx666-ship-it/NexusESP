local ESP = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Utils, DrawingPool, Config
local opt = {
    Enabled = false, Box = false, BoxStyle = "Box",
    Skeleton = false, Tracers = false, Name = false,
    Health = false, Distance = false, Weapon = false,
    Chams = false, ChamsStyle = "Outline", TeamCheck = false,
    EnemyColor = Color3.fromRGB(255,60,60),
    TeamColor = Color3.fromRGB(60,255,120),
    MaxDist = 500,
}

local playerData = {}
local conn = nil

local BONES_R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"LowerTorso","LeftUpperLeg"},{"LowerTorso","RightUpperLeg"},
    {"LeftUpperLeg","LeftLowerLeg"},{"RightUpperLeg","RightLowerLeg"},
    {"LeftLowerLeg","LeftFoot"},{"RightLowerLeg","RightFoot"},
    {"UpperTorso","LeftUpperArm"},{"UpperTorso","RightUpperArm"},
    {"LeftUpperArm","LeftLowerArm"},{"RightUpperArm","RightLowerArm"},
    {"LeftLowerArm","LeftHand"},{"RightLowerArm","RightHand"},
}
local BONES_R6 = {
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
    {"Torso","Left Leg"},{"Torso","Right Leg"},
}
local MAX_BONES = #BONES_R15

local function mkLine()
    return DrawingPool and DrawingPool.Create("Line", "ESP") or Drawing.new("Line")
end
local function mkText()
    return DrawingPool and DrawingPool.Create("Text", "ESP") or Drawing.new("Text")
end

local function createDrawings()
    local box = {}
    for i = 1, 4 do
        local l = mkLine()
        l.Visible = false
        box[i] = l
    end
    local cor = {}
    for i = 1, 8 do
        local l = mkLine()
        l.Visible = false
        cor[i] = l
    end
    local sk = {}
    for i = 1, MAX_BONES do
        local l = mkLine()
        l.Visible = false
        sk[i] = l
    end
    local tr = mkLine()
    tr.Visible = false
    local name = mkText()
    name.Visible = false
    name.Center = true
    name.Outline = true
    name.Size = 13
    name.Font = Drawing.Fonts.Plex
    local dist = mkText()
    dist.Visible = false
    dist.Center = true
    dist.Outline = true
    dist.Size = 13
    dist.Font = Drawing.Fonts.Plex
    local weap = mkText()
    weap.Visible = false
    weap.Center = true
    weap.Outline = true
    weap.Size = 11
    weap.Font = Drawing.Fonts.Plex
    local hbar = mkLine()
    hbar.Visible = false
    return { box = box, cor = cor, sk = sk, tr = tr, name = name, dist = dist, weap = weap, hbar = hbar, highlight = nil }
end

local function hide(d)
    if not d then return end
    for i = 1, 4 do d.box[i].Visible = false end
    for i = 1, 8 do d.cor[i].Visible = false end
    for i = 1, MAX_BONES do d.sk[i].Visible = false end
    d.tr.Visible = false
    d.name.Visible = false
    d.dist.Visible = false
    d.weap.Visible = false
    d.hbar.Visible = false
    if d.highlight then d.highlight.Enabled = false end
end

local function remove(d)
    if not d then return end
    for i = 1, 4 do pcall(function() d.box[i]:Remove() end) end
    for i = 1, 8 do pcall(function() d.cor[i]:Remove() end) end
    for i = 1, MAX_BONES do pcall(function() d.sk[i]:Remove() end) end
    pcall(function() d.tr:Remove() end)
    pcall(function() d.name:Remove() end)
    pcall(function() d.dist:Remove() end)
    pcall(function() d.weap:Remove() end)
    pcall(function() d.hbar:Remove() end)
    if d.highlight then pcall(function() d.highlight:Destroy() end) end
end

local function getColor(player)
    if opt.TeamCheck and Utils and Utils.IsSameTeam(player) then
        return nil
    end
    if Utils and Utils.IsSameTeam(player) then
        return opt.TeamColor
    end
    return opt.EnemyColor
end

local function drawBox(d, bb, col)
    local x, y, w, h = bb.x, bb.y, bb.width, bb.height
    d.box[1].From = Vector2.new(x, y)       d.box[1].To = Vector2.new(x+w, y)
    d.box[2].From = Vector2.new(x, y+h)     d.box[2].To = Vector2.new(x+w, y+h)
    d.box[3].From = Vector2.new(x, y)       d.box[3].To = Vector2.new(x, y+h)
    d.box[4].From = Vector2.new(x+w, y)     d.box[4].To = Vector2.new(x+w, y+h)
    for i = 1, 4 do
        d.box[i].Color = col
        d.box[i].Thickness = 1
        d.box[i].Visible = true
    end
    for i = 1, 8 do d.cor[i].Visible = false end
end

local function drawCorner(d, bb, col)
    local x, y, w, h = bb.x, bb.y, bb.width, bb.height
    local cw, ch = w * 0.28, h * 0.28
    d.cor[1].From = Vector2.new(x, y)          d.cor[1].To = Vector2.new(x+cw, y)
    d.cor[2].From = Vector2.new(x, y)          d.cor[2].To = Vector2.new(x, y+ch)
    d.cor[3].From = Vector2.new(x+w-cw, y)     d.cor[3].To = Vector2.new(x+w, y)
    d.cor[4].From = Vector2.new(x+w, y)        d.cor[4].To = Vector2.new(x+w, y+ch)
    d.cor[5].From = Vector2.new(x, y+h-ch)     d.cor[5].To = Vector2.new(x, y+h)
    d.cor[6].From = Vector2.new(x, y+h)        d.cor[6].To = Vector2.new(x+cw, y+h)
    d.cor[7].From = Vector2.new(x+w, y+h-ch)   d.cor[7].To = Vector2.new(x+w, y+h)
    d.cor[8].From = Vector2.new(x+w-cw, y+h)   d.cor[8].To = Vector2.new(x+w, y+h)
    for i = 1, 8 do
        d.cor[i].Color = col
        d.cor[i].Thickness = 1
        d.cor[i].Visible = true
    end
    for i = 1, 4 do d.box[i].Visible = false end
end

local function drawSkeleton(d, char, col)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local isR15 = char:FindFirstChild("UpperTorso") ~= nil
    local bones = isR15 and BONES_R15 or BONES_R6
    for i = 1, MAX_BONES do
        local line = d.sk[i]
        local bone = bones[i]
        if bone then
            local pA = char:FindFirstChild(bone[1])
            local pB = char:FindFirstChild(bone[2])
            if pA and pB then
                local sA, _, zA = cam:WorldToViewportPoint(pA.Position)
                local sB, _, zB = cam:WorldToViewportPoint(pB.Position)
                if zA > 0 and zB > 0 then
                    line.From = Vector2.new(sA.X, sA.Y)
                    line.To = Vector2.new(sB.X, sB.Y)
                    line.Color = col
                    line.Thickness = 1
                    line.Visible = true
                else
                    line.Visible = false
                end
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end

local function drawTracer(d, bb, col)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    d.tr.From = Vector2.new(vp.X/2, vp.Y)
    d.tr.To = Vector2.new(bb.cx, bb.botY)
    d.tr.Color = col
    d.tr.Thickness = 1
    d.tr.Visible = true
end

local function drawHealth(d, bb, hum)
    local maxHp = hum.MaxHealth
    local hp = hum.Health
    if maxHp <= 0 then maxHp = 100 end
    if hp < 0 then hp = 0 end
    local pct = hp / maxHp
    local col = Utils and Utils.GetHealthColor(pct) or Color3.fromRGB(74,222,128)
    local x = bb.x - 4
    d.hbar.From = Vector2.new(x, bb.botY)
    d.hbar.To = Vector2.new(x, bb.botY - bb.height * pct)
    d.hbar.Color = col
    d.hbar.Thickness = 3
    d.hbar.Visible = true
end

local function updateChams(d, player, col)
    local char = player.Character
    if not char then
        if d.highlight then d.highlight.Enabled = false end
        return
    end
    if not d.highlight then
        pcall(function()
            local h = Instance.new("Highlight")
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.FillTransparency = 1
            h.OutlineTransparency = 0
            h.Parent = char
            d.highlight = h
        end)
    else
        if d.highlight.Parent ~= char then
            pcall(function() d.highlight.Parent = char end)
        end
    end
    if d.highlight then
        if opt.ChamsStyle == "Filled" then
            d.highlight.FillTransparency = 0.5
        else
            d.highlight.FillTransparency = 1
        end
        d.highlight.FillColor = col
        d.highlight.OutlineColor = col
        d.highlight.Enabled = true
    end
end

local function renderPlayer(player, d)
    if DrawingPool and not DrawingPool.ShouldDraw() then
        hide(d)
        return
    end
    local char = player.Character
    if not char then hide(d) return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then hide(d) return end
    local cam = workspace.CurrentCamera
    if not cam then hide(d) return end
    local sp, on, z = cam:WorldToViewportPoint(root.Position)
    if not on or z <= 0 then hide(d) return end

    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local dist = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or 9999
    if dist > opt.MaxDist then hide(d) return end

    local col = getColor(player)
    if not col then hide(d) return end

    local bb = Utils and Utils.GetBoundingBox(char) or nil
    if not bb then hide(d) return end

    if opt.Box then
        if opt.BoxStyle == "CornerBox" then drawCorner(d, bb, col)
        else drawBox(d, bb, col) end
    else
        for i = 1, 4 do d.box[i].Visible = false end
        for i = 1, 8 do d.cor[i].Visible = false end
    end

    if opt.Skeleton then drawSkeleton(d, char, col)
    else for i = 1, MAX_BONES do d.sk[i].Visible = false end end

    if opt.Tracers then drawTracer(d, bb, col)
    else d.tr.Visible = false end

    if opt.Name then
        d.name.Text = player.DisplayName
        d.name.Color = col
        d.name.Position = Vector2.new(bb.cx, bb.y - 16)
        d.name.Visible = true
    else
        d.name.Visible = false
    end

    if opt.Health then drawHealth(d, bb, hum)
    else d.hbar.Visible = false end

    if opt.Distance then
        d.dist.Text = dist .. "m"
        d.dist.Color = col
        d.dist.Position = Vector2.new(bb.cx, bb.botY + 3)
        d.dist.Visible = true
    else
        d.dist.Visible = false
    end

    if opt.Weapon then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            d.weap.Text = "[" .. tool.Name .. "]"
            d.weap.Color = col
            d.weap.Position = Vector2.new(bb.cx, bb.botY + (opt.Distance and 18 or 3))
            d.weap.Visible = true
        else
            d.weap.Visible = false
        end
    else
        d.weap.Visible = false
    end

    if opt.Chams then updateChams(d, player, col)
    else
        if d.highlight then d.highlight.Enabled = false end
    end
end

local function anyEnabled()
    return opt.Box or opt.Skeleton or opt.Tracers or opt.Name or opt.Health or opt.Distance or opt.Weapon or opt.Chams
end

local function onRender()
    if not opt.Enabled or not anyEnabled() then return end
    for player, d in pairs(playerData) do
        if not player or not player.Parent then
            remove(d)
            playerData[player] = nil
        else
            pcall(renderPlayer, player, d)
        end
    end
end

local function addPlayer(p)
    if playerData[p] then return end
    playerData[p] = createDrawings()
    p.CharacterRemoving:Connect(function()
        if playerData[p] then hide(playerData[p]) end
    end)
end

local function removePlayer(p)
    if playerData[p] then
        remove(playerData[p])
        playerData[p] = nil
    end
end

function ESP.Init(deps)
    Utils = deps and deps.Utils
    DrawingPool = deps and deps.DrawingPool
    Config = deps and deps.Config
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then addPlayer(p) end
    end
    Players.PlayerAdded:Connect(function(p)
        if p ~= LP then addPlayer(p) end
    end)
    Players.PlayerRemoving:Connect(removePlayer)
end

function ESP.Enable()
    opt.Enabled = true
    if not conn then
        conn = RunService.RenderStepped:Connect(onRender)
    end
end

function ESP.Disable()
    opt.Enabled = false
    for _, d in pairs(playerData) do hide(d) end
    if conn then conn:Disconnect() conn = nil end
end

function ESP.Toggle()
    if opt.Enabled then ESP.Disable() else ESP.Enable() end
end

function ESP.SetOption(k, v)
    opt[k] = v
    if k == "Enabled" and not v then
        for _, d in pairs(playerData) do hide(d) end
    end
end

function ESP.GetOption(k) return opt[k] end
function ESP.IsEnabled() return opt.Enabled end

return ESP
