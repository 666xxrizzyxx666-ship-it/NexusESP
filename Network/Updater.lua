local Updater = {}

local REPO = "https://raw.githubusercontent.com/666xxrizzyxx666-ship-it/NexusESP/refs/heads/main/"

local function compareVersions(v1, v2)
    local function parse(v)
        if type(v) ~= "string" then return nil end
        local a, b, c = v:match("(%d+)%.(%d+)%.?(%d*)")
        if not a then return nil end
        return (tonumber(a) or 0) * 10000 + (tonumber(b) or 0) * 100 + (tonumber(c) or 0)
    end
    local n1, n2 = parse(v1), parse(v2)
    if not n1 or not n2 then return 0 end
    return n1 - n2
end

function Updater.Init() end

function Updater.Check(currentVersion)
    local Firebase = getgenv and getgenv().NexusESP and getgenv().NexusESP.Firebase
    if not Firebase or not Firebase.IsConnected or not Firebase.IsConnected() then
        return
    end
    local latest = Firebase.GetLatestVersion and Firebase.GetLatestVersion()
    if not latest then return end
    local diff = compareVersions(latest, currentVersion)
    if diff > 0 then
        warn("[Updater] Mise à jour : v" .. latest .. " (actuelle : v" .. currentVersion .. ")")
    end
end

function Updater.HotReload()
    if not game.HttpGet then
        warn("[Updater] HttpGet indisponible")
        return
    end
    if not loadstring then
        warn("[Updater] loadstring indisponible")
        return
    end
    local ok, err = pcall(function()
        local fn = loadstring(game:HttpGet(REPO .. "Main.lua", true), "Main.lua")
        if not fn then error("loadstring a échoué") end
        fn()
    end)
    if not ok then
        warn("[Updater] Hot reload échoué : " .. tostring(err))
    end
end

return Updater
