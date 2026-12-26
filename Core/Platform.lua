local Platform = {}

local UIS = game:GetService("UserInputService")

local PLATFORM = "unknown"
local IS_MOBILE = false
local IS_PC = false
local IS_IOS = false
local IS_ANDROID = false

local function detect()
    -- UserInputService:TouchEnabled est le plus fiable sur Roblox
    local touch = UIS.TouchEnabled
    local keyboard = UIS.KeyboardEnabled
    local gamepad = UIS.GamepadEnabled

    if touch and not keyboard then
        -- Mobile (Android ou iOS)
        IS_MOBILE = true
        -- Roblox ne donne pas directement iOS vs Android.
        -- On utilise des indices : UserAgent / os.name via executor si dispo.
        local ok, osName = pcall(function()
            return (getgenv and getgenv().os and getgenv().os.name) or nil
        end)
        if ok and type(osName) == "string" then
            local low = osName:lower()
            if low:find("ios") or low:find("iphone") or low:find("ipad") then
                IS_IOS = true
                PLATFORM = "ios"
            elseif low:find("android") then
                IS_ANDROID = true
                PLATFORM = "android"
            else
                PLATFORM = "mobile"
            end
        else
            -- Fallback : on ne peut pas distinguer iOS/Android de façon fiable
            -- On regarde la résolution / le touch
            IS_ANDROID = true  -- hypothèse par défaut (Android = plus courant)
            PLATFORM = "android"
        end
    elseif keyboard then
        IS_PC = true
        PLATFORM = "pc"
    else
        -- Gamepad seul ou inconnu
        IS_PC = true
        PLATFORM = "pc"
    end
end

function Platform.Init()
    detect()
end

function Platform.Get()
    return PLATFORM
end

function Platform.IsPC() return IS_PC end
function Platform.IsMobile() return IS_MOBILE end
function Platform.IsIOS() return IS_IOS end
function Platform.IsAndroid() return IS_ANDROID end

-- Renvoie le nom du dossier Game/Games/... ou UI/... à charger
function Platform.GetMenuModule()
    if IS_IOS then return "UI/Menu_IOS.lua" end
    if IS_ANDROID then return "UI/Menu_Android.lua" end
    if IS_PC then return "UI/Menu_PC.lua" end
    return "UI/Menu_PC.lua"
end

return Platform
