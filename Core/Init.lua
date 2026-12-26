local Init = {}

local _R = "aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tLzY2Nnh4cml6enl4eDY2Ni1zaGlwLWl0L05leHVzRVNQL3JlZnMvaGVhZHMvbWFpbi8="
local function _D(s)
    local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local r, i = {}, 1
    s = s:gsub("[^"..b.."=]", "")
    while i <= #s do
        local a, c, d, e = s:byte(i), s:byte(i+1), s:byte(i+2), s:byte(i+3)
        local n = (b:find(string.char(a), 1, true) - 1) * 262144
            + ((c and c ~= 61) and (b:find(string.char(c), 1, true) - 1) * 4096 or 0)
            + ((d and d ~= 61) and (b:find(string.char(d), 1, true) - 1) * 64 or 0)
            + ((e and e ~= 61) and (b:find(string.char(e), 1, true) - 1) or 0)
        r[#r+1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
        if d and d ~= 61 then r[#r+1] = string.char(bit32.band(bit32.rshift(n, 8), 255)) end
        if e and e ~= 61 then r[#r+1] = string.char(bit32.band(n, 255)) end
        i = i + 4
    end
    return table.concat(r)
end
local _U = _D(_R)

local function _L(p)
    local ok, fn = pcall(function()
        return loadstring(game:HttpGet(_U .. p), p)
    end)
    if not ok or not fn then return nil end
    local ok2, m = pcall(fn)
    if not ok2 then return nil end
    return m
end

local M, L = {}, {}

local function _I(n, mod, d)
    if not mod then L[n] = false return end
    M[n] = mod
    local ok = pcall(function()
        if type(mod.Init) == "function" then mod.Init(d)
        elseif type(mod.init) == "function" then mod.init(d) end
    end)
    L[n] = ok
end

function Init.Run()
    local S = _L("Core/Signal.lua")
    local E = _L("Core/EventBus.lua")
    local T = _L("Core/Thread.lua")
    local Me = _L("Core/Memory.lua")
    local DP = _L("Core/DrawingPool.lua")
    local GR = _L("Core/GuiRegistry.lua")
    local CW = _L("Core/CharacterWatcher.lua")

    local C = _L("Config/Manager.lua")
    local P = _L("Config/Profiles.lua")
    local U = _L("Modules/Utils.lua")

    local F = _L("Network/Firebase.lua")
    local Up = _L("Network/Updater.lua")

    local PK = _L("Security/PanicKey.lua")
    local SM = _L("Security/StealthMode.lua")
    local KS = _L("Security/KeySystem.lua")
    local GB = _L("Security/GenericBypass.lua")

    local Dt = _L("Game/Detector.lua")
    local gn = "Generic"
    if Dt then pcall(function() gn = Dt.Detect() end) end

    local Ab = _L("Modules/Combat/Aimbot.lua")
    local Sa = _L("Modules/Combat/SilentAim.lua")
    local Tb = _L("Modules/Combat/Triggerbot.lua")
    local Rc = _L("Modules/Combat/RecoilControl.lua")

    local Sp = _L("Modules/Movement/Speed.lua")
    local Fl = _L("Modules/Movement/Fly.lua")
    local Nc = _L("Modules/Movement/Noclip.lua")
    local Bh = _L("Modules/Movement/BunnyHop.lua")
    local Ij = _L("Modules/Movement/InfiniteJump.lua")
    local Ar = _L("Modules/Movement/AntiRagdoll.lua")
    local Tp = _L("Modules/Movement/Teleport.lua")

    local Es = _L("Modules/ESP/ESP.lua")
    local Ch = _L("Modules/ESP/Chams.lua")
    local Ie = _L("Modules/ESP/ItemESP.lua")

    local Sh = _L("Modules/Utility/ServerHop.lua")
    local Fu = _L("Modules/Utility/FPSUnlock.lua")
    local Cl = _L("Modules/Utility/ChatLogger.lua")
    local Rs = _L("Modules/Utility/RemoteSpy.lua")
    local Af = _L("Modules/Utility/AntiAFK.lua")
    local Ad = _L("Modules/Utility/AdminDetector.lua")

    local Fb = _L("Modules/World/FullBright.lua")
    local Nf = _L("Modules/World/NoFog.lua")

    local Gm = nil
    if gn ~= "Generic" then Gm = _L("Game/Games/" .. gn .. "/Init.lua") end
    if not Gm then Gm = _L("Game/Games/Generic/Init.lua") end

    local Th = _L("UI/Theme.lua")
    local An = _L("UI/Animation.lua")
    local Fw = _L("UI/Framework.lua")
    local Wm = _L("UI/Watermark.lua")
    local Nt = _L("UI/Notifications.lua")

    local d = {
        Signal = S, EventBus = E, Thread = T, Memory = Me,
        DrawingPool = DP, GuiRegistry = GR, CharacterWatcher = CW,
        Config = C, Profiles = P, Utils = U,
        Firebase = F, Updater = Up,
        PanicKey = PK, StealthMode = SM, KeySystem = KS, GenericBypass = GB,
        Detector = Dt, AdminDetector = Ad,
        Theme = Th, Animation = An, Notifications = Nt,
        GameName = gn, GameModule = Gm,
    }

    _I("s", S, d); _I("e", E, d); _I("t", T, d); _I("m", Me, d)
    _I("dp", DP, d); _I("gr", GR, d); _I("cw", CW, d)
    _I("c", C, d); _I("p", P, d)
    _I("u", U, d)
    _I("f", F, d); _I("up", Up, d)
    _I("dt", Dt, d)
    _I("ab", Ab, d); _I("sa", Sa, d); _I("tb", Tb, d); _I("rc", Rc, d)
    _I("sp", Sp, d); _I("fl", Fl, d); _I("nc", Nc, d); _I("bh", Bh, d)
    _I("ij", Ij, d); _I("ar", Ar, d); _I("tp", Tp, d)
    _I("es", Es, d); _I("ch", Ch, d); _I("ie", Ie, d)
    _I("sh", Sh, d); _I("fu", Fu, d); _I("cl", Cl, d); _I("rs", Rs, d)
    _I("af", Af, d); _I("ad", Ad, d)
    _I("fb", Fb, d); _I("nf", Nf, d)
    _I("gm", Gm, d)
    _I("pk", PK, d); _I("sm", SM, d); _I("ks", KS, d); _I("gb", GB, d)
    _I("th", Th, d); _I("an", An, d); _I("fw", Fw, d); _I("wm", Wm, d); _I("nt", Nt, d)

    if getgenv then
        getgenv().NexusESP = {
            V = "3.0.0", M = M, L = L, D = d,
            S = S, E = E, T = T, Me = Me, DP = DP, GR = GR, CW = CW,
            C = C, P = P, U = U, F = F, Up = Up,
            PK = PK, SM = SM, KS = KS, GB = GB,
            Dt = Dt, Ad = Ad, Th = Th, An = An, Nt = Nt,
            Firebase = F, PanicKey = PK, StealthMode = SM, KeySystem = KS,
            DrawingPool = DP, GuiRegistry = GR, Config = C, Profiles = P, Utils = U,
            Modules = M,
        }
    end

    local ok, fail = 0, 0
    for _, v in pairs(L) do
        if v then ok = ok + 1 else fail = fail + 1 end
    end
    print(("[N] %d/%d"):format(ok, ok + fail))
    return M
end

function Init.Shutdown()
    for _, mod in pairs(M) do
        if type(mod.Disable) == "function" then pcall(mod.Disable) end
    end
    local gr = M["gr"]
    if gr and type(gr.DestroyAll) == "function" then pcall(gr.DestroyAll) end
end

return Init
