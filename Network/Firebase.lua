local Firebase = {}

local HS = game:GetService("HttpService")
local BASE_URL = ""
local API_KEY = ""

Firebase._connected = false
Firebase._configured = BASE_URL ~= ""

local function sanitize(s)
    if type(s) ~= "string" then return "" end
    return s:gsub("[^%w%-_]", "")
end

local function request(path, method, data)
    if not Firebase._configured then return nil, "not_configured" end
    local url = BASE_URL .. path .. ".json"
    if API_KEY ~= "" then url = url .. "?auth=" .. API_KEY end
    local opts = { Url = url, Method = method or "GET" }
    if data then
        opts.Headers = { ["Content-Type"] = "application/json" }
        opts.Body = HS:JSONEncode(data)
    end
    local ok, res = pcall(function() return HS:RequestAsync(opts) end)
    if not ok or not res then return nil, "network" end
    if res.StatusCode == 404 then return nil, "not_found" end
    if res.StatusCode == 401 or res.StatusCode == 403 then return nil, "unauthorized" end
    if res.StatusCode ~= 200 and res.StatusCode ~= 201 and res.StatusCode ~= 204 then
        return nil, "http_" .. res.StatusCode
    end
    if res.StatusCode == 204 then return true end
    local ok2, dec = pcall(function() return HS:JSONDecode(res.Body) end)
    return ok2 and dec or nil
end

function Firebase.Init()
    if not Firebase._configured then
        Firebase._connected = false
        return
    end
    local test = request("/status")
    Firebase._connected = test ~= nil
end

function Firebase.ValidateKey(key)
    if not Firebase._configured then
        return { valid = true, tier = "dev" }
    end
    key = sanitize(key)
    if key == "" then return { valid = false, reason = "Clé vide" } end
    local result = request("/keys/" .. key)
    if not result then return { valid = false, reason = "Erreur réseau" } end
    if result.valid then return { valid = true, tier = result.tier or "free" } end
    return { valid = false, reason = result.reason or "Clé invalide" }
end

function Firebase.GetConfig(key)
    if not Firebase._configured then return nil end
    return request("/config/" .. sanitize(key))
end

function Firebase.GetMOTD()
    if not Firebase._configured then return nil end
    return request("/motd")
end

function Firebase.IsConnected() return Firebase._connected end

return Firebase
