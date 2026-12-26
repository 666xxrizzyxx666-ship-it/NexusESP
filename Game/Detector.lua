local Detector = {}

local GAMES = {
    [292439477]  = "PhantomForces",
    [286090429]  = "Arsenal",
    [2788229376] = "DaHood",
    [142823291]  = "MurderMystery",
    [6872265039] = "Bedwars",
    [6516141723] = "Doors",
    [16732694052]= "Fisch",
    [2753915549] = "BloxFruits",
}

function Detector.Init() end
function Detector.Detect() return GAMES[game.PlaceId] or "Generic" end
function Detector.GetGameName() return Detector.Detect() end
function Detector.IsGame(name) return Detector.Detect() == name end

return Detector
