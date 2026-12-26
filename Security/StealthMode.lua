local StealthMode = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local enabled = false
local conn = nil
local AdminDetector

function StealthMode.Init(deps)
    AdminDetector = deps and deps.AdminDetector
end

function StealthMode.Enable()
    if enabled then return end
    enabled = true
    conn = RunService.Heartbeat:Connect(function()
        if not enabled then return end
        if not AdminDetector then return end
        local detected = AdminDetector.GetDetected()
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        for userId, _ in pairs(detected) do
            local admin = Players:GetPlayerByUserId(userId)
            if admin and admin.Character then
                local ar = admin.Character:FindFirstChild("HumanoidRootPart")
                if ar and (root.Position - ar.Position).Magnitude < 100 then
                    if getgenv and getgenv().NexusESP and getgenv().NexusESP.PanicKey then
                        pcall(function() getgenv().NexusESP.PanicKey.Panic() end)
                    end
                    break
                end
            end
        end
    end)
end

function StealthMode.Disable()
    if not enabled then return end
    enabled = false
    if conn then conn:Disconnect() conn = nil end
end

function StealthMode.Toggle()
    if enabled then StealthMode.Disable() else StealthMode.Enable() end
end

function StealthMode.IsEnabled() return enabled end

return StealthMode
