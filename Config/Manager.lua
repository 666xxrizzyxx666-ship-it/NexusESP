local Manager = {}

local HS = game:GetService("HttpService")
local FOLDER = "NexusESP"
local AUTO = FOLDER .. "/c.json"

Manager.Defaults = {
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

Manager.Current = {}

local function deepCopy(o)
    if type(o) ~= "table" then return o end
    local c = {}
    for k, v in pairs(o) do c[deepCopy(k)] = deepCopy(v) end
    return c
end

local function merge(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            merge(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
end

function Manager.ToC3(t)
    if not t then return Color3.new(1,1,1) end
    return Color3.fromRGB(t.R or 255, t.G or 255, t.B or 255)
end

function Manager.FromC3(c)
    return { R = math.floor(c.R*255), G = math.floor(c.G*255), B = math.floor(c.B*255) }
end

function Manager:Init()
    Manager.Current = deepCopy(Manager.Defaults)
    pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        if not isfolder(FOLDER .. "/p") then makefolder(FOLDER .. "/p") end
    end)
    Manager:_load(AUTO)
    return Manager.Current
end

function Manager:_load(path)
    local ok, raw = pcall(readfile, path)
    if not ok or not raw or raw == "" then return false end
    local ok2, dec = pcall(function() return HS:JSONDecode(raw) end)
    if ok2 and type(dec) == "table" then
        merge(dec, Manager.Defaults)
        Manager.Current = dec
        return true
    end
    return false
end

function Manager:_save(path)
    local ok, enc = pcall(function() return HS:JSONEncode(Manager.Current) end)
    if ok then pcall(writefile, path, enc) end
end

function Manager:Save() Manager:_save(AUTO) end

function Manager:SaveProfile(name)
    name = name:gsub("[^%w_%-]", "_")
    Manager:_save(FOLDER .. "/p/" .. name .. ".json")
    Manager:Save()
end

function Manager:LoadProfile(name)
    name = name:gsub("[^%w_%-]", "_")
    return Manager:_load(FOLDER .. "/p/" .. name .. ".json")
end

function Manager:Reset()
    Manager.Current = deepCopy(Manager.Defaults)
    Manager:Save()
end

function Manager:ListProfiles()
    local list = {}
    pcall(function()
        for _, f in ipairs(listfiles(FOLDER .. "/p")) do
            local n = f:match("([^/\\]+)%.json$")
            if n then table.insert(list, n) end
        end
    end)
    return list
end

function Manager:Get(key) return Manager.Current[key] end

function Manager:Set(key, value)
    Manager.Current[key] = value
    Manager:Save()
end

function Manager.SetAll(data)
    if type(data) ~= "table" then return end
    for k, v in pairs(data) do Manager.Current[k] = v end
    pcall(function() Manager:Save() end)
end

return Manager
