local SilentAim = {}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Utils, Config
local enabled = false
local hookInstalled = false
local oldNamecall = nil

local function getBestTarget(cfg)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    local best, bestAngle = nil, math.huge
    local fov = cfg.FOV or 30
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local head = char:FindFirstChild("Head")
                if hum and hum.Health > 0 and head then
                    local sameTeam = Utils and Utils.IsSameTeam(player) or false
                    if not (cfg.TeamCheck and sameTeam) then
                        local visible = true
                        if cfg.WallCheck and Utils then
                            visible = Utils.IsVisible(head, char)
                        end
                        if visible then
                            local angle = Utils and Utils.GetAngleFromCenter(head.Position) or 9999
                            if angle < fov and angle < bestAngle then
                                bestAngle = angle
                                best = head
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

function SilentAim.Init(deps)
    Utils = deps and deps.Utils
    Config = deps and deps.Config
end

function SilentAim.Enable()
    if enabled then return end
    if not hookmetamethod or not getnamecallmethod then return end
    enabled = true
    if not hookInstalled then
        local ok = pcall(function()
            oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if enabled and method == "FindPartOnRayWithIgnoreList" then
                    local cfg = Config and Config.Current and Config.Current.SilentAim
                    if cfg then
                        local target = getBestTarget(cfg)
                        if target then
                            local args = { ... }
                            local ray = args[1]
                            if ray and ray.Origin and ray.Direction then
                                local origin = ray.Origin
                                local newDir = (target.Position - origin).Unit * ray.Direction.Magnitude
                                args[1] = Ray.new(origin, newDir)
                                return oldNamecall(self, table.unpack(args))
                            end
                        end
                    end
                end
                return oldNamecall(self, ...)
            end)
        end)
        hookInstalled = ok
    end
end

function SilentAim.Disable()
    enabled = false
end

function SilentAim.Toggle()
    if enabled then SilentAim.Disable() else SilentAim.Enable() end
end

function SilentAim.IsEnabled() return enabled end

return SilentAim
