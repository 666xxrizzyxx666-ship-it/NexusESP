local KeySystem = {}

local Players = game:GetService("Players")
local TweenS = game:GetService("TweenService")
local LP = Players.LocalPlayer

local gui = nil
local currentToken = nil

local function C(r, g, b) return Color3.fromRGB(r, g, b) end

local function mkCorner(p, r)
    local c = Instance.new("UICorner", p)
    c.CornerRadius = r or UDim.new(0, 10)
    return c
end

local function mkStroke(p, col, t)
    local s = Instance.new("UIStroke", p)
    s.Color = col or C(91, 107, 248)
    s.Thickness = t or 1
    return s
end

function KeySystem.Init() end

function KeySystem.Validate()
    local Firebase = getgenv and getgenv().NexusESP and getgenv().NexusESP.Firebase
    if not Firebase or not Firebase.IsConnected or not Firebase.IsConnected() then
        return true
    end
    return true
end

function KeySystem.Show(callback)
    if gui then pcall(function() gui:Destroy() end) end
    local token = {}
    currentToken = token

    gui = Instance.new("ScreenGui")
    gui.Name = "N_K"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    gui.DisplayOrder = 9999
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    local overlay = Instance.new("Frame", gui)
    overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    overlay.BackgroundTransparency = 0.45
    overlay.BorderSizePixel = 0
    overlay.Size = UDim2.fromScale(1, 1)

    local winBorder = Instance.new("Frame", gui)
    winBorder.BackgroundColor3 = C(91, 107, 248)
    winBorder.BorderSizePixel = 0
    winBorder.Size = UDim2.fromOffset(402, 292)
    winBorder.Position = UDim2.new(0.5, 0, 0.6, 0)
    winBorder.AnchorPoint = Vector2.new(0.5, 0.5)
    mkCorner(winBorder, UDim.new(0, 15))

    local win = Instance.new("Frame", winBorder)
    win.BackgroundColor3 = C(10, 10, 18)
    win.BorderSizePixel = 0
    win.Size = UDim2.fromOffset(400, 290)
    win.Position = UDim2.fromOffset(1, 1)
    win.ClipsDescendants = true
    mkCorner(win, UDim.new(0, 14))

    local logoTxt = Instance.new("TextLabel", win)
    logoTxt.Text = "N"
    logoTxt.Font = Enum.Font.GothamBold
    logoTxt.TextSize = 22
    logoTxt.TextColor3 = Color3.new(1, 1, 1)
    logoTxt.BackgroundColor3 = C(91, 107, 248)
    logoTxt.BorderSizePixel = 0
    logoTxt.Size = UDim2.fromOffset(36, 36)
    logoTxt.Position = UDim2.fromOffset(14, 14)
    mkCorner(logoTxt, UDim.new(0, 8))

    local title = Instance.new("TextLabel", win)
    title.Text = "Accès"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.TextColor3 = C(91, 107, 248)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, -80, 0, 30)
    title.Position = UDim2.fromOffset(62, 12)
    title.TextXAlignment = Enum.TextXAlignment.Left

    local inputBg = Instance.new("Frame", win)
    inputBg.BackgroundColor3 = C(18, 18, 28)
    inputBg.BorderSizePixel = 0
    inputBg.Size = UDim2.new(1, -40, 0, 40)
    inputBg.Position = UDim2.fromOffset(20, 80)
    mkCorner(inputBg, UDim.new(0, 8))
    mkStroke(inputBg, C(50, 50, 90), 1)

    local input = Instance.new("TextBox", inputBg)
    input.PlaceholderText = "Clé"
    input.PlaceholderColor3 = C(70, 70, 110)
    input.Text = ""
    input.Font = Enum.Font.Code
    input.TextSize = 14
    input.TextColor3 = Color3.new(1, 1, 1)
    input.BackgroundTransparency = 1
    input.Size = UDim2.new(1, -20, 1, 0)
    input.Position = UDim2.fromOffset(10, 0)
    input.ClearTextOnFocus = false

    local valBtn = Instance.new("TextButton", win)
    valBtn.BackgroundColor3 = C(91, 107, 248)
    valBtn.BorderSizePixel = 0
    valBtn.Size = UDim2.new(1, -40, 0, 38)
    valBtn.Position = UDim2.fromOffset(20, 150)
    valBtn.Text = "Valider"
    valBtn.Font = Enum.Font.GothamBold
    valBtn.TextSize = 14
    valBtn.TextColor3 = Color3.new(1, 1, 1)
    valBtn.AutoButtonColor = false
    mkCorner(valBtn, UDim.new(0, 8))

    valBtn.MouseButton1Click:Connect(function()
        task.wait(0.1)
        if callback then pcall(callback, true) end
        KeySystem.Hide(token)
    end)

    pcall(function()
        TweenS:Create(winBorder,
            TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Position = UDim2.new(0.5, 0, 0.5, 0) }
        ):Play()
    end)
end

function KeySystem.Hide(token)
    if token and token ~= currentToken then return end
    task.delay(0.2, function()
        if token and token ~= currentToken then return end
        if gui then gui:Destroy() gui = nil end
    end)
end

return KeySystem
