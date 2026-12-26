local Profiles = {}

local HS = game:GetService("HttpService")
local FOLDER = "NexusESP/p"
local MAX_PROF = 10

local profiles = {}
local current = "Default"

local function deepCopy(o)
    if type(o) ~= "table" then return o end
    local c = {}
    for k, v in pairs(o) do c[deepCopy(k)] = deepCopy(v) end
    return c
end

local DEFAULT_PROFILE = {
    name = "Default",
    created = 0,
    Config = {
        Global = { TeamCheck = true, VisCheck = false },
        ESP = {
            Enabled = false,
            Box = { Enabled = true, Color = {R=255,G=255,B=255}, Thickness = 1, Style = "Box" },
            Skeleton = { Enabled = true, Color = {R=255,G=255,B=255} },
            Tracers = { Enabled = false, Color = {R=255,G=255,B=255}, Origin = "Bottom" },
            Health = { Enabled = true, Position = "Left" },
            Name = { Enabled = true, Color = {R=255,G=255,B=255} },
            Distance = { Enabled = true, Color = {R=180,G=180,B=180}, Max = 800 },
            Chams = { Enabled = false, Color = {R=255,G=60,B=60}, Style = "Outline" },
        },
        Aimbot = { Enabled = false, FOV = 100, Smoothness = 10, Bone = "Head", TeamCheck = true, WallCheck = true },
        SilentAim = { Enabled = false, FOV = 30, TeamCheck = true, WallCheck = false },
        Triggerbot = { Enabled = false, Delay = 0.05, TeamCheck = true },
        RecoilControl = { Enabled = false, Strength = 50 },
        Speed = { Enabled = false, Value = 32 },
        Fly = { Enabled = false, Speed = 50 },
        Noclip = { Enabled = false },
        BunnyHop = { Enabled = false },
        InfiniteJump = { Enabled = false },
        AntiRagdoll = { Enabled = false },
        FullBright = { Enabled = false },
        NoFog = { Enabled = false },
        ItemESP = { Enabled = false, MaxDist = 500 },
        AntiAFK = { Enabled = true },
        FPSUnlock = { Enabled = false, Target = 144 },
        PanicKey = { Key = "Delete" },
        Keybinds = { ToggleMenu = "RightControl" },
    }
}

function Profiles.Init()
    pcall(function()
        if not isfolder("NexusESP") then makefolder("NexusESP") end
        if not isfolder(FOLDER) then makefolder(FOLDER) end
    end)
    Profiles.Load("Default")
    Profiles.Scan()
end

function Profiles.Scan()
    pcall(function()
        for _, f in ipairs(listfiles(FOLDER)) do
            local n = f:match("([^/\\]+)%.json$")
            if n and not profiles[n] then
                Profiles.Load(n)
            end
        end
    end)
end

function Profiles.Save(name, cfg)
    name = name or current
    name = name:gsub("[^%w_%-]", "_")
    local existing = profiles[name]
    local prof = {
        name = name,
        created = existing and existing.created or os.time(),
        Config = cfg or (existing and existing.Config) or deepCopy(DEFAULT_PROFILE.Config),
    }
    profiles[name] = prof
    pcall(function()
        writefile(FOLDER .. "/" .. name .. ".json", HS:JSONEncode(prof))
    end)
    return true
end

function Profiles.Load(name)
    name = name or "Default"
    current = name
    local ok, data = pcall(function()
        local raw = readfile(FOLDER .. "/" .. name .. ".json")
        return HS:JSONDecode(raw)
    end)
    if ok and data then
        profiles[name] = data
        return data.Config
    end
    profiles[name] = deepCopy(DEFAULT_PROFILE)
    return profiles[name].Config
end

function Profiles.List()
    local list = {}
    pcall(function()
        for _, file in ipairs(listfiles(FOLDER)) do
            local name = file:match("([^/\\]+)%.json$")
            if name then table.insert(list, name) end
        end
    end)
    if #list == 0 then table.insert(list, "Default") end
    return list
end

function Profiles.Delete(name)
    if name == "Default" then return false end
    profiles[name] = nil
    pcall(function() delfile(FOLDER .. "/" .. name .. ".json") end)
    return true
end

function Profiles.Export(name)
    name = name or current
    local prof = profiles[name]
    if not prof then return nil end
    return HS:JSONEncode(prof)
end

function Profiles.Import(jsonStr)
    local ok, data = pcall(function() return HS:JSONDecode(jsonStr) end)
    if not ok or not data or not data.name then return false end
    if #Profiles.List() >= MAX_PROF then return false end
    local safe = data.name:gsub("[^%w_%-]", "_")
    return Profiles.Save(safe, data.Config)
end

function Profiles.Reset(name)
    name = name or current
    profiles[name] = deepCopy(DEFAULT_PROFILE)
    Profiles.Save(name, profiles[name].Config)
    return profiles[name].Config
end

function Profiles.GetCurrent() return current end
function Profiles.GetDefault() return deepCopy(DEFAULT_PROFILE.Config) end
function Profiles.Get(name) return profiles[name or current] end

return Profiles
