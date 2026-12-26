local Notifications = {}

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Theme, GuiRegistry
local gui, container
local MAX_VISIBLE = 4
local active = {}

local ICONS = { success = "+", error = "x", warning = "!", info = "i" }

local function C(r, g, b) return Color3.fromRGB(r, g, b) end

function Notifications.Init(theme, guiReg)
    Theme = theme
    GuiRegistry = guiReg

    gui = Instance.new("ScreenGui")
    gui.Name = "N_N"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    gui.DisplayOrder = 1000
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
    if GuiRegistry then GuiRegistry.Register("N_N", gui) end

    container = Instance.new("Frame", gui)
    container.Name = "NC"
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Size = UDim2.fromOffset(280, 500)
    container.Position = UDim2.new(1, -290, 1, -20)
    container.AnchorPoint = Vector2.new(0, 1)

    local layout = Instance.new("UIListLayout", container)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.Padding = UDim.new(0, 6)
end

function Notifications.Send(opts)
    opts = opts or {}
    if not container then return end
    if #active >= MAX_VISIBLE then
        local oldest = active[1]
        if oldest then
            pcall(function() oldest:Destroy() end)
            table.remove(active, 1)
        end
    end

    local nType = opts.type or "info"
    local title = opts.title or "Notification"
    local message = opts.message or ""
    local duration = math.max(0.5, opts.duration or 3)

    local accent = Theme and (nType == "success" and Theme.Colors.Success
        or nType == "error" and Theme.Colors.Danger
        or nType == "warning" and Theme.Colors.Warning
        or Theme.Colors.Info) or C(91, 107, 248)
    local icon = ICONS[nType] or ICONS.info

    local notif = Instance.new("Frame", container)
    notif.BackgroundColor3 = Theme and Theme.Colors.Surface or C(12, 12, 18)
    notif.BorderSizePixel = 0
    notif.Size = UDim2.fromOffset(275, 64)
    notif.BackgroundTransparency = 1
    notif.ClipsDescendants = true

    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", notif)
    stroke.Color = Theme and Theme.Colors.Border or C(30, 30, 50)
    stroke.Thickness = 1

    local bar = Instance.new("Frame", notif)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Size = UDim2.fromOffset(3, 64)
    local bc = Instance.new("UICorner", bar)
    bc.CornerRadius = UDim.new(0, 2)

    local ico = Instance.new("TextLabel", notif)
    ico.Text = icon
    ico.Font = Theme and Theme.Fonts.Bold or Enum.Font.GothamBold
    ico.TextSize = 18
    ico.TextColor3 = accent
    ico.BackgroundTransparency = 1
    ico.Size = UDim2.fromOffset(30, 64)
    ico.Position = UDim2.fromOffset(12, 0)

    local titleLbl = Instance.new("TextLabel", notif)
    titleLbl.Text = title
    titleLbl.Font = Theme and Theme.Fonts.Bold or Enum.Font.GothamBold
    titleLbl.TextSize = 12
    titleLbl.TextColor3 = Theme and Theme.Colors.Text or C(220, 220, 235)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Size = UDim2.fromOffset(220, 20)
    titleLbl.Position = UDim2.fromOffset(46, 10)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left

    local msgLbl = Instance.new("TextLabel", notif)
    msgLbl.Text = message
    msgLbl.Font = Theme and Theme.Fonts.Regular or Enum.Font.Gotham
    msgLbl.TextSize = 11
    msgLbl.TextColor3 = Theme and Theme.Colors.TextSub or C(100, 100, 125)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Size = UDim2.fromOffset(220, 18)
    msgLbl.Position = UDim2.fromOffset(46, 32)
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextTruncate = Enum.TextTruncate.AtEnd

    notif.BackgroundTransparency = 0

    local progress = Instance.new("Frame", notif)
    progress.BackgroundColor3 = accent
    progress.BorderSizePixel = 0
    progress.Size = UDim2.new(1, 0, 0, 2)
    progress.Position = UDim2.new(0, 0, 1, -2)
    progress.BackgroundTransparency = 0.5

    local clickBtn = Instance.new("TextButton", notif)
    clickBtn.BackgroundTransparency = 1
    clickBtn.BorderSizePixel = 0
    clickBtn.Size = UDim2.fromScale(1, 1)
    clickBtn.Text = ""
    clickBtn.ZIndex = 5

    local function dismiss()
        pcall(function()
            TweenService:Create(notif, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
        end)
        task.delay(0.22, function()
            if notif and notif.Parent then notif:Destroy() end
            for i, v in ipairs(active) do
                if v == notif then table.remove(active, i) break end
            end
        end)
    end

    clickBtn.MouseButton1Click:Connect(dismiss)

    task.delay(duration, function()
        if notif and notif.Parent then dismiss() end
    end)

    table.insert(active, notif)
end

function Notifications.Success(t, m, d) Notifications.Send({ type = "success", title = t, message = m, duration = d }) end
function Notifications.Error(t, m, d) Notifications.Send({ type = "error", title = t, message = m, duration = d }) end
function Notifications.Warning(t, m, d) Notifications.Send({ type = "warning", title = t, message = m, duration = d }) end
function Notifications.Info(t, m, d) Notifications.Send({ type = "info", title = t, message = m, duration = d }) end

return Notifications
