local PanicKey = {}

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local DrawingPool, GuiRegistry, Config
local panicked = false
local panicKey = Enum.KeyCode.Delete
local callbacks = {}

function PanicKey.Init(deps)
    DrawingPool = deps and deps.DrawingPool
    GuiRegistry = deps and deps.GuiRegistry
    Config = deps and deps.Config
    local cfg = Config and Config.Current and Config.Current.PanicKey
    if cfg and cfg.Key then
        pcall(function() panicKey = Enum.KeyCode[cfg.Key] end)
    end
    UIS.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == panicKey then
            if panicked then PanicKey.Restore()
            else PanicKey.Panic() end
        end
    end)
end

function PanicKey.Panic()
    if panicked then return end
    panicked = true
    if DrawingPool then DrawingPool.HideAll() end
    if GuiRegistry then GuiRegistry.HideAll() end
    for _, cb in ipairs(callbacks) do pcall(cb, true) end
end

function PanicKey.Restore()
    if not panicked then return end
    panicked = false
    if DrawingPool then DrawingPool.ShowAll() end
    if GuiRegistry then GuiRegistry.ShowAll() end
    for _, cb in ipairs(callbacks) do pcall(cb, false) end
end

function PanicKey.OnPanic(cb) table.insert(callbacks, cb) end
function PanicKey.SetKey(keyCode) panicKey = keyCode end
function PanicKey.IsPanicked() return panicked end

return PanicKey
