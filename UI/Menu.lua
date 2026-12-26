local Menu = {}

local Platform, Framework, Theme, GuiRegistry
local UIS = game:GetService("UserInputService")

local function isTouch() return UIS.TouchEnabled end
local function isPC() return UIS.KeyboardEnabled and not UIS.TouchEnabled end

function Menu.Init(deps)
    Platform = deps and deps.Platform
    Framework = deps and deps.Framework
    Theme = deps and deps.Theme
    GuiRegistry = deps and deps.GuiRegistry

    local isMobile = Platform and Platform.IsMobile() or isTouch()

    -- Adapte la taille du menu
    if isMobile then
        Framework._W_WIDTH = 420
        Framework._W_HEIGHT = 640
        Framework._SIDEBAR_W = 120
    else
        Framework._W_WIDTH = 760
        Framework._W_HEIGHT = 500
        Framework._SIDEBAR_W = 170
    end

    -- Adapte les tabs
    if isMobile then
        -- Sur mobile, un seul tab "Menu" avec des sections
        Framework.AddTab("Menu", "M")
    else
        Framework.AddTab("ESP", "E")
        Framework.AddTab("Combat", "C")
        Framework.AddTab("Movement", "M")
        Framework.AddTab("World", "W")
        Framework.AddTab("Utility", "U")
        Framework.AddTab("Config", "C")
    end

    -- Sur mobile : pas de keybind clavier, boutons à la place
    if isMobile then
        -- Ajoute un bouton "Toggle" flottant
        -- (à implémenter dans Framework)
    end

    -- Safe area iOS : ajoute un padding en haut
    if Platform and Platform.IsIOS() then
        -- Ajoute un UIPadding de 44px en haut (encoche)
    end
end

function Menu.Toggle()
    if Framework then Framework.Toggle() end
end

return Menu
