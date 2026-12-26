local ItemESP = {}

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local enabled = false
local maxDist = 300
local conn = nil
local items = {}
local lastScan = 0
local labelPool = {}

local KEYWORDS = {
    "gun","pistol","rifle","weapon","knife","bat","sword",
    "money","cash","drug","pickup","loot","ammo","grenade","bomb"
}

local function matchKeyword(name)
    local low = name:lower()
    for _, k in ipairs(KEYWORDS) do
        if low:find(k, 1, true) then return true end
    end
    return false
end

local function isPlayerPart(obj)
    for _, p in ipairs(Players:GetPlayers()) do
        local char = p.Character
        if char and obj:IsDescendantOf(char) then return true end
    end
    return false
end

local function getLabel()
    for _, l in ipairs(labelPool) do
        if not l.InUse then
            l.InUse = true
            l.D.Visible = false
            return l
        end
    end
    local t = Drawing.new("Text")
    t.Visible = false
    t.Outline = true
    t.Center = true
    t.Font = Drawing.Fonts.Plex
    t.Size = 12
    t.Color = Color3.fromRGB(255, 220, 50)
    local entry = { D = t, InUse = true }
    table.insert(labelPool, entry)
    return entry
end

local function releaseAllLabels()
    for _, l in ipairs(labelPool) do
        l.InUse = false
        l.D.Visible = false
    end
end

local function clearItems()
    for _, e in ipairs(items) do
        if e.label then e.label.InUse = false; e.label.D.Visible = false end
    end
    items = {}
end

local function scanWorld()
    local newItems = {}
    local allParts = workspace:GetDescendants()
    for _, obj in ipairs(allParts) do
        if obj:IsA("BasePart") or obj:IsA("Tool") then
            local ok = false
            if obj:IsA("Tool") then
                ok = matchKeyword(obj.Name) or obj:FindFirstChildOfClass("BasePart") ~= nil
            else
                ok = matchKeyword(obj.Name)
            end
            if ok and not isPlayerPart(obj) then
                local part = obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart")
                if part then
                    table.insert(newItems, { part = part, name = obj.Name })
                end
            end
        end
    end
    clearItems()
    items = newItems
end

local function onRender()
    if not enabled then return end
    local now = time()
    if now - lastScan > 3 then
        lastScan = now
        task.spawn(scanWorld)
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    releaseAllLabels()
    for _, e in ipairs(items) do
        if e.part and e.part.Parent then
            local dist = (myRoot.Position - e.part.Position).Magnitude
            if dist <= maxDist then
                local sp, on, z = cam:WorldToViewportPoint(e.part.Position)
                if on and z > 0 then
                    local lbl = getLabel()
                    e.label = lbl
                    lbl.D.Text = e.name .. " [" .. math.floor(dist) .. "m]"
                    lbl.D.Position = Vector2.new(sp.X, sp.Y - 14)
                    lbl.D.Visible = true
                end
            end
        end
    end
end

function ItemESP.Init() end

function ItemESP.Enable()
    if conn then return end
    enabled = true
    lastScan = 0
    conn = RunService.RenderStepped:Connect(onRender)
end

function ItemESP.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
    clearItems()
    releaseAllLabels()
end

function ItemESP.Toggle()
    if enabled then ItemESP.Disable() else ItemESP.Enable() end
end

function ItemESP.SetMaxDist(v) maxDist = v end
function ItemESP.IsEnabled() return enabled end

return ItemESP
