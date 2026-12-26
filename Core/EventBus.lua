local EventBus = {}

local Signal = nil
local events = {}
local history = {}
local MAX_HISTORY = 100
local noop = {
    Connect = function() return { Disconnect = function() end } end,
    Fire = function() end,
    DisconnectAll = function() end,
}

function EventBus.Init(deps)
    Signal = deps and deps.Signal
    events = {}
    history = {}
end

local function getEvent(name)
    if not events[name] then
        if not Signal then
            events[name] = noop
        else
            events[name] = Signal.new()
        end
    end
    return events[name]
end

function EventBus.Subscribe(name, fn)
    return getEvent(name):Connect(fn)
end

function EventBus.Publish(name, ...)
    local args = table.pack(...)
    table.insert(history, { name = name, time = os.clock(), args = args })
    if #history > MAX_HISTORY then table.remove(history, 1) end
    getEvent(name):Fire(table.unpack(args, 1, args.n))
end

EventBus.On = EventBus.Subscribe
EventBus.Emit = EventBus.Publish

function EventBus.Once(name, fn)
    local conn
    conn = getEvent(name):Connect(function(...)
        conn:Disconnect()
        fn(...)
    end)
    return conn
end

function EventBus.Wait(name)
    return getEvent(name):Wait()
end

function EventBus.Clear(name)
    if events[name] then
        events[name]:DisconnectAll()
        events[name] = nil
    end
end

function EventBus.GetEvents()
    local list = {}
    for name in pairs(events) do table.insert(list, name) end
    return list
end

function EventBus.GetHistory()
    return history
end

return EventBus
