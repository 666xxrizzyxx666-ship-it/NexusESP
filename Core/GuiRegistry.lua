local GuiRegistry = {}

local guis = {}
local hidden = false

function GuiRegistry.Init()
    guis = {}
    hidden = false
end

function GuiRegistry.Register(name, gui)
    if not name or not gui then return end
    guis[name] = gui
end

function GuiRegistry.Unregister(name)
    if name then guis[name] = nil end
end

function GuiRegistry.Get(name) return guis[name] end

function GuiRegistry.HideAll()
    hidden = true
    for _, gui in pairs(guis) do
        pcall(function() if gui and gui.Parent then gui.Enabled = false end end)
    end
end

function GuiRegistry.ShowAll()
    hidden = false
    for _, gui in pairs(guis) do
        pcall(function() if gui and gui.Parent then gui.Enabled = true end end)
    end
end

function GuiRegistry.DestroyAll()
    for _, gui in pairs(guis) do
        pcall(function() if gui then gui:Destroy() end end)
    end
    guis = {}
end

function GuiRegistry.IsHidden() return hidden end

function GuiRegistry.List()
    local list = {}
    for n in pairs(guis) do table.insert(list, n) end
    return list
end

return GuiRegistry
