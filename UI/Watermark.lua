local Watermark = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local LP = Players.LocalPlayer

local Theme, GuiRegistry
local gui, frame, label
local conn = nil
local enabled = true
local fps = 60
local gameName = nil

local function fetchGameName()
    if gameName then return gameName end
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and info and info.Name then
        gameName = info.Name
    else
        gameName = "Game"
    end
    return gameName
end

function Watermark.Init(theme, guiReg)
    Theme = theme
    GuiRegistry = guiReg

    gui = Instance.new("ScreenGui")
    gui.Name = "N_W"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    gui.DisplayOrder = 999
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
    if GuiRegistry then GuiRegistry.Register("N_W", gui) end

    frame = Instance.new("Frame", gui)
    frame.Name = "WM"
    frame.BackgroundColor3 = Theme and Theme.Colors.Surface or Color3.fromRGB(12, 12, 18)
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Size = UDim2.fromOffset(320, 28)
    frame.Position = UDim2.fromOffset(10, 8)
    frame.AnchorPoint = Vector2.new(0, 0)

    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Theme and Theme.Colors.Border or Color3.fromRGB(30, 30, 50)
    stroke.Thickness = 1

    local accent = Instance.new("Frame", frame)
    accent.BackgroundColor3 = Theme and Theme.Colors.Accent or Color3.fromRGB(91, 107, 248)
    accent.BorderSizePixel = 0
    accent.Size = UDim2.fromOffset(3, 28)
    local ac = Instance.new("UICorner", accent)
    ac.CornerRadius = UDim.new(0, 2)

    label = Instance.new("TextLabel", frame)
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.Font = Theme and Theme.Fonts.Bold or Enum.Font.GothamBold
    label.TextSize = 12
    label.TextColor3 = Theme and Theme.Colors.Text or Color3.fromRGB(220, 220, 235)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.RichText = true

    local frameCount = 0
    local lastTime = os.clock()

    conn = RunService.RenderStepped:Connect(function()
        frameCount = frameCount + 1
        local now = os.clock()
        if now - lastTime >= 0.5 then
            fps = math.floor(frameCount / (now - lastTime))
            frameCount = 0
            lastTime = now
            pcall(Watermark._update)
        end
    end)
end

function Watermark._update()
    if not label then return end
    local ping = 0
    pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000) end)
    local user = LP.Name
    local name = fetchGameName()
    local fpsColor = fps >= 55 and "#4ADE80" or fps >= 30 and "#FBBF24" or "#F87171"
    local pingColor = ping <= 80 and "#4ADE80" or ping <= 150 and "#FBBF24" or "#F87171"
    label.Text = string.format(
        '<font color="#5B6BF8">N</font><font color="#FFFFFF">exus</font>'
        .. ' <font color="#888888">|</font>'
        .. ' <font color="#5B6BF8">%s</font>'
        .. ' <font color="#888888">|</font>'
        .. ' <font color="%s">%d fps</font>'
        .. ' <font color="#888888">|</font>'
        .. ' <font color="%s">%dms</font>',
        user, fpsColor, fps, pingColor, ping
    )
end

function Watermark.Show()
    enabled = true
    if frame then frame.Visible = true end
end

function Watermark.Hide()
    enabled = false
    if frame then frame.Visible = false end
end

function Watermark.Toggle()
    if enabled then Watermark.Hide() else Watermark.Show() end
end

function Watermark.SetPosition(x, y)
    if frame then frame.Position = UDim2.fromOffset(x, y) end
end

function Watermark.Destroy()
    if conn then conn:Disconnect() conn = nil end
    if gui then gui:Destroy() gui = nil end
end

return Watermark
