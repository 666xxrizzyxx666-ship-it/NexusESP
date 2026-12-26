local Thread = {}

local threads = {}
local threadId = 0

function Thread.Init()
    threads = {}
    threadId = 0
end

function Thread.Spawn(fn, name)
    threadId = threadId + 1
    local id = threadId
    local t = { id = id, name = name or ("t" .. id), on = true }
    t.thread = task.spawn(function()
        local ok, err = pcall(fn)
        if not ok then warn("[Thread] " .. t.name .. " : " .. tostring(err)) end
        t.on = false
        threads[id] = nil
    end)
    threads[id] = t
    return id
end

function Thread.Delay(delay, fn, name)
    return Thread.Spawn(function()
        task.wait(delay)
        fn()
    end, name or "delay")
end

function Thread.Loop(interval, fn, name)
    threadId = threadId + 1
    local id = threadId
    local t = { id = id, name = name or ("l" .. id), on = true, stop = false }
    t.thread = task.spawn(function()
        while not t.stop do
            local ok, err = pcall(fn)
            if not ok then warn("[Thread] " .. t.name .. " : " .. tostring(err)) end
            task.wait(interval)
        end
        t.on = false
        threads[id] = nil
    end)
    threads[id] = t
    return id
end

function Thread.Stop(id)
    local t = threads[id]
    if t then
        t.stop = true
        t.on = false
        threads[id] = nil
    end
end

function Thread.StopAll()
    for _, t in pairs(threads) do
        t.stop = true
        t.on = false
    end
    threads = {}
end

function Thread.GetActive()
    local list = {}
    for _, t in pairs(threads) do
        if t.on then table.insert(list, { id = t.id, name = t.name }) end
    end
    return list
end

function Thread.Count()
    local n = 0
    for _ in pairs(threads) do n = n + 1 end
    return n
end

return Thread
