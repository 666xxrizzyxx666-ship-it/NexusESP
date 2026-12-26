local Signal = {}
Signal.__index = Signal

function Signal.new()
    local s = setmetatable({}, Signal)
    s._c = {}
    return s
end

function Signal:Connect(fn)
    local conn = { fn = fn, on = true, sig = self }
    conn.Disconnect = function()
        conn.on = false
        for i, c in ipairs(self._c) do
            if c == conn then table.remove(self._c, i) break end
        end
    end
    table.insert(self._c, conn)
    return conn
end

function Signal:Fire(...)
    local snap = table.clone(self._c)
    for _, conn in ipairs(snap) do
        if conn.on then pcall(conn.fn, ...) end
    end
end

function Signal:DisconnectAll()
    self._c = {}
end

function Signal:Wait()
    local thread, isMain = coroutine.running()
    if isMain then
        warn("[Signal] Wait() doit être appelé dans une coroutine")
        return nil
    end
    local conn
    conn = self:Connect(function(...)
        conn:Disconnect()
        task.spawn(function() coroutine.resume(thread, ...) end)
    end)
    return coroutine.yield()
end

return Signal
