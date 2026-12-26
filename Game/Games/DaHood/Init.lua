local DaHood = {}

local Players = game:GetService("Players")
local RunSvc = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RepS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local Utils, Speed, Fly, Noclip, DrawingPool
local enabled = false
local renderConn = nil
local labels = {}
local blipPool = {}

local Remotes, Network, MainEvent, MainRF
local ok, r = pcall(function() return RepS:WaitForChild("Remotes", 5) end)
if ok and r then
    Remotes = r
    Network = Remotes:FindFirstChild("Network")
end
MainEvent = RepS:FindFirstChild("MainEvent")
MainRF = RepS:FindFirstChild("MainRemoteFunction")

local opt = {
    MoneyESP = false, WantedESP = false, OfficerESP = false,
    WeaponESP = false, StatsESP = false, BoxingESP = false,
    InfiniteAmmo = false, OneShot = false, RapidFire = false, InfiniteRange = false,
    AutoShoot = false, AutoParry = false,
    Speed = false, SpeedVal = 32, Fly = false, FlySpeed = 50, Noclip = false,
    GodMode = false, AntiWanted = false, AutoTask = false, AutoTapBall = false,
    CasinoAuto = false, SpamBounty = false,
}

local function getDFValue(p, n)
    local df = p:FindFirstChild("DataFolder")
    local v = df and df:FindFirstChild(n)
    return v and v.Value or nil
end
local getCash = function(p) return getDFValue(p, "Currency") end
local getBank = function(p) return getDFValue(p, "BankDeposit") end
local getWanted = function(p) return getDFValue(p, "Wanted") or 0 end
local isOfficer = function(p) return getDFValue(p, "Officer") == 1 end
local getBoxing = function(p) return getDFValue(p, "BoxingValue") or 0 end
local getTask = function(p) return getDFValue(p, "TaskInfo") or "" end

local function T(sz, col)
    local t = DrawingPool and DrawingPool.Create("Text", "DH") or Drawing.new("Text")
    t.Visible = false
    t.Outline = true
    t.Center = true
    t.Font = Drawing.Fonts.Plex
    t.Size = sz or 11
    t.Color = col or Color3.new(1, 1, 1)
    return t
end

local function getLbl(p)
    if not labels[p] then
        labels[p] = {
            cash = T(11, Color3.fromRGB(80, 255, 120)),
            bank = T(10, Color3.fromRGB(60, 200, 255)),
            wanted = T(12, Color3.fromRGB(255, 60, 60)),
            officer = T(12, Color3.fromRGB(80, 140, 255)),
            weapon = T(10, Color3.fromRGB(255, 220, 80)),
            boxing = T(10, Color3.fromRGB(200, 100, 255)),
            task = T(9, Color3.fromRGB(180, 180, 180)),
        }
    end
    return labels[p]
end

local function hideLbl(p)
    local l = labels[p]
    if not l then return end
    for _, v in pairs(l) do v.Visible = false end
end

local function removeLbl(p)
    local l = labels[p]
    if not l then return end
    for _, v in pairs(l) do pcall(function() v:Remove() end) end
    labels[p] = nil
end

local function getAllGuns()
    local guns = {}
    local sources = { LP.Character, LP:FindFirstChild("Backpack") }
    for _, source in ipairs(sources) do
        if source then
            for _, tool in ipairs(source:GetChildren()) do
                if tool:IsA("Tool") then
                    if tool:FindFirstChild("Ammo") or tool:FindFirstChild("ShootingCooldown") then
                        table.insert(guns, tool)
                    end
                end
            end
        end
    end
    return guns
end

local function setGunValue(tool, name, value)
    local v = tool:FindFirstChild(name)
    if v then pcall(function() v.Value = value end) end
end

local function applyGunMods(tool)
    if not tool then return end
    if opt.InfiniteAmmo then
        setGunValue(tool, "Ammo", 999)
        setGunValue(tool, "MaxAmmo", 999)
    end
    if opt.OneShot then setGunValue(tool, "Damage", 9999) end
    if opt.RapidFire then setGunValue(tool, "ShootingCooldown", 0.001) end
    if opt.InfiniteRange then setGunValue(tool, "Range", 9999) end
end

local function applyAllGuns()
    for _, gun in ipairs(getAllGuns()) do
        applyGunMods(gun)
    end
end

local function renderESP()
    local cam = workspace.CurrentCamera
    if not cam then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local l = getLbl(p)
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then
                hideLbl(p)
            else
                local sp, on, z = cam:WorldToViewportPoint(root.Position)
                if not on or z <= 0 then
                    hideLbl(p)
                else
                    local x, y, off = sp.X, sp.Y - 30, 0
                    local function show(lbl, txt)
                        lbl.Text = txt
                        lbl.Position = Vector2.new(x, y - off)
                        lbl.Visible = true
                        off = off + 14
                    end
                    if opt.MoneyESP then
                        local c = getCash(p)
                        if c then show(l.cash, "$" .. c) else l.cash.Visible = false end
                        local b = getBank(p)
                        if b and b > 0 then show(l.bank, "$" .. b) else l.bank.Visible = false end
                    else
                        l.cash.Visible = false
                        l.bank.Visible = false
                    end
                    if opt.WantedESP then
                        local w = tonumber(getWanted(p)) or 0
                        if w > 0 then show(l.wanted, "WANTED " .. string.rep("*", math.min(w, 5)))
                        else l.wanted.Visible = false end
                    else
                        l.wanted.Visible = false
                    end
                    if opt.OfficerESP and isOfficer(p) then show(l.officer, "COP")
                    else l.officer.Visible = false end
                    if opt.WeaponESP then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then show(l.weapon, "[" .. tool.Name .. "]")
                        else l.weapon.Visible = false end
                    else
                        l.weapon.Visible = false
                    end
                    if opt.BoxingESP then
                        local bv = getBoxing(p)
                        if bv and bv > 0 then show(l.boxing, "Lvl " .. bv)
                        else l.boxing.Visible = false end
                    else
                        l.boxing.Visible = false
                    end
                    if opt.StatsESP then
                        local tk = getTask(p)
                        if tk and tk ~= "" then show(l.task, tk)
                        else l.task.Visible = false end
                    else
                        l.task.Visible = false
                    end
                end
            end
        end
    end
end

local function tryAntiWanted()
    for _, r2 in ipairs({ Network, MainEvent }) do
        if r2 then
            pcall(function() r2:FireServer("ClearWanted") end)
            break
        end
    end
    if MainRF then pcall(function() MainRF:InvokeServer("ClearWanted") end) end
end

local function doSpamBounty()
    local SetBounty = Remotes and Remotes:FindFirstChild("SetBounty")
    if not SetBounty then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            pcall(function() SetBounty:FireServer(p, 999999) end)
            break
        end
    end
end

function DaHood.Init(deps)
    Utils = deps and deps.Utils
    Speed = deps and deps.Modules and deps.Modules["sp"] or nil
    Fly = deps and deps.Modules and deps.Modules["fl"] or nil
    Noclip = deps and deps.Modules and deps.Modules["nc"] or nil
    DrawingPool = deps and deps.DrawingPool

    Players.PlayerRemoving:Connect(removeLbl)

    renderConn = RunSvc.RenderStepped:Connect(function()
        if not enabled then return end
        pcall(renderESP)
        if opt.InfiniteAmmo or opt.OneShot or opt.RapidFire or opt.InfiniteRange then
            pcall(applyAllGuns)
        end
    end)
end

function DaHood.Enable()
    if enabled then return end
    enabled = true
end

function DaHood.Disable()
    if not enabled then return end
    enabled = false
    for _, p in ipairs(Players:GetPlayers()) do hideLbl(p) end
    if Speed and Speed.IsEnabled and Speed.IsEnabled() then Speed.Disable() end
    if Fly and Fly.IsEnabled and Fly.IsEnabled() then Fly.Disable() end
    if Noclip and Noclip.IsEnabled and Noclip.IsEnabled() then Noclip.Disable() end
end

function DaHood.Toggle()
    if enabled then DaHood.Disable() else DaHood.Enable() end
end

function DaHood.SetOption(k, v)
    opt[k] = v
    if k == "Speed" then
        if Speed then
            if v then Speed.Enable() else Speed.Disable() end
        end
    elseif k == "Fly" then
        if Fly then
            if v then Fly.Enable() else Fly.Disable() end
        end
    elseif k == "Noclip" then
        if Noclip then
            if v then Noclip.Enable() else Noclip.Disable() end
        end
    elseif k == "InfiniteAmmo" or k == "OneShot" or k == "RapidFire" or k == "InfiniteRange" then
        pcall(applyAllGuns)
    elseif k == "AntiWanted" and v then
        pcall(tryAntiWanted)
    elseif k == "SpamBounty" and v then
        pcall(doSpamBounty)
    end
end

function DaHood.GetOption(k) return opt[k] end
function DaHood.IsEnabled() return enabled end
DaHood.AntiWanted = tryAntiWanted
DaHood.GetCash = getCash
DaHood.GetBank = getBank
DaHood.GetWanted = getWanted
DaHood.IsOfficer = isOfficer

function DaHood.Destroy()
    if renderConn then renderConn:Disconnect() renderConn = nil end
    for _, p in ipairs(Players:GetPlayers()) do removeLbl(p) end
    labels = {}
end

return DaHood
