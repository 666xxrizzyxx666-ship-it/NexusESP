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
