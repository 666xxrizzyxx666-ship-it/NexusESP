local CharacterWatcher = {}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local addedCbs, removingCbs = {}, {}
local currentChar = nil
local started = false

local function fire(cbs, char)
    for _, cb in ipairs(cbs) do
        local ok, err = pcall(cb, char)
        if not ok then warn("[CW] " .. tostring(err)) end
    end
end

local function onAdded(char)
    currentChar = char
    task.defer(function()
        task.wait(0.1)
        fire(addedCbs, char)
    end)
end

local function onRemoving(char)
    fire(removingCbs, char)
    if currentChar == char then currentChar = nil end
end

function CharacterWatcher.Init()
    if started then return end
    started = true
    currentChar = LP.Character
    LP.CharacterAdded:Connect(onAdded)
    LP.CharacterRemoving:Connect(onRemoving)
end

function CharacterWatcher.OnAdded(cb)
    if type(cb) ~= "function" then return end
    table.insert(addedCbs, cb)
    if currentChar then task.defer(function() pcall(cb, currentChar) end) end
    return {
        Disconnect = function()
            for i, v in ipairs(addedCbs) do
                if v == cb then table.remove(addedCbs, i) break end
            end
        end
    }
end

function CharacterWatcher.OnRemoving(cb)
    if type(cb) ~= "function" then return end
    table.insert(removingCbs, cb)
    return {
        Disconnect = function()
            for i, v in ipairs(removingCbs) do
                if v == cb then table.remove(removingCbs, i) break end
            end
        end
    }
end

function CharacterWatcher.GetCharacter() return currentChar or LP.Character end

function CharacterWatcher.GetRoot()
    local c = CharacterWatcher.GetCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

function CharacterWatcher.GetHumanoid()
    local c = CharacterWatcher.GetCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end

return CharacterWatcher
