local Memory = {}

local cache = {}
local frame = 0
local hit, miss = 0, 0

function Memory.Init()
    cache = {}
    frame = 0
    hit, miss = 0, 0
end

function Memory.Set(key, value, ttl)
    cache[key] = { v = value, ttl = math.max(1, ttl or 1), f = frame }
end

function Memory.Get(key)
    local e = cache[key]
    if not e then miss = miss + 1 return nil end
    if frame - e.f >= e.ttl then
        cache[key] = nil
        miss = miss + 1
        return nil
    end
    hit = hit + 1
    return e.v
end

function Memory.Cache(key, fn, ttl)
    local v = Memory.Get(key)
    if v ~= nil then return v end
    local ok, r = pcall(fn)
    if ok and r ~= nil then
        Memory.Set(key, r, ttl)
        return r
    end
    return nil
end

function Memory.Invalidate(key) cache[key] = nil end
function Memory.Clear() cache = {} end

function Memory.Tick()
    frame = frame + 1
    if frame % 300 == 0 then
        for k, e in pairs(cache) do
            if frame - e.f >= e.ttl then cache[k] = nil end
        end
    end
end

function Memory.Stats()
    local total = hit + miss
    local n = 0
    for _ in pairs(cache) do n = n + 1 end
    return { hits = hit, misses = miss, ratio = total > 0 and (hit/total*100) or 0, entries = n }
end

return Memory
