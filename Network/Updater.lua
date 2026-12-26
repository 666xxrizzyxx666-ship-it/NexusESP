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
    local Firebase = getgenv and getgenv().
