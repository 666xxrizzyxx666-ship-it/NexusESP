local DrawingPool = {}

local pool = {}
local byOwner = {}
local hidden = false

function DrawingPool.Init()
    pool = {}
    byOwner = {}
    hidden = false
end

function DrawingPool.Create(kind, owner)
    local ok, d = pcall(function() return Drawing.new(kind) end)
    if not ok or not d then return nil end
    pool[d] = { kind = kind, owner = owner or "?", visible = false }
    if owner then
        byOwner[owner] = byOwner[owner] or {}
        table.insert(byOwner[owner], d)
    end
    return d
end

function DrawingPool.Remove(d)
    if not d then return end
    local e = pool[d]
    if e and e.owner and byOwner[e.owner] then
        for i, v in ipairs(byOwner[e.owner]) do
            if v == d then table.remove(byOwner[e.owner], i) break end
        end
    end
    pool[d] = nil
    pcall(function() d:Remove() end)
end

function DrawingPool.RemoveOwner(owner)
    local list = byOwner[owner]
    if not list then return end
    for _, d in ipairs(list) do
        pool[d] = nil
        pcall(function() d:Remove() end)
    end
    byOwner[owner] = nil
end

function DrawingPool.HideAll()
    hidden = true
    for d, e in pairs(pool) do
        if e.visible then
            pcall(function() d.Visible = false end)
            e.visible = false
        end
    end
end

function DrawingPool.ShowAll()
    hidden = false
end

function DrawingPool.IsHidden() return hidden end
function DrawingPool.ShouldDraw() return not hidden end

function DrawingPool.Count()
    local n = 0
    for _ in pairs(pool) do n = n + 1 end
    return n
end

return DrawingPool
