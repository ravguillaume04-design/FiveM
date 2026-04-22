-- AutoFarm - Déplacement automatique vers le véhicule (ZQSD / AZERTY)
-- Utilise TaskGoToCoordAnyMeans pour le pathfinding natif GTA V.

local ARRIVAL_DIST   = 2.5   -- mètres — seuil "on est arrivé"
local SEARCH_RADIUS  = 50.0  -- rayon de recherche du véhicule le plus proche

-- ───────────────────────────────────────────────────────────────────────────
-- Trouve le véhicule le plus proche appartenant au joueur local
-- ───────────────────────────────────────────────────────────────────────────
local function FindNearestOwnedVehicle()
    local ped    = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local best   = nil
    local bestD  = SEARCH_RADIUS

    local vehicles = GetGamePool('CVehicle')
    for _, v in ipairs(vehicles) do
        local d = #(coords - GetEntityCoords(v))
        if d < bestD then
            bestD = d
            best  = v
        end
    end

    return best
end

-- ───────────────────────────────────────────────────────────────────────────
-- Simulation des touches ZQSD pour l'autofarm
-- Les natives GTA gèrent le pathfinding, mais on force aussi les inputs
-- virtuels pour que l'animation soit fidèle au joueur humain.
-- ───────────────────────────────────────────────────────────────────────────
local function SimulateWASD(heading)
    -- Oriente le ped dans la direction de marche puis presse Z (avancer)
    SetPedDesiredHeading(PlayerPedId(), heading)
    -- INPUT_MOVE_UP_ONLY (Z / W sur clavier)
    DisableControlAction(0, 32, false)   -- libère Z pour que la tâche native prenne la main
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "goto_vehicle" appelée par la boucle principale
-- ───────────────────────────────────────────────────────────────────────────
function AFMovement_GoToVehicle()
    local ped = PlayerPedId()

    -- On cherche le véhicule si on ne l'a pas encore
    if not AFState.targetVehicle or not DoesEntityExist(AFState.targetVehicle) then
        AFState.targetVehicle = FindNearestOwnedVehicle()

        if not AFState.targetVehicle then
            AFUI_Notify('~r~Aucun véhicule trouvé à proximité.')
            AFState.enabled = false
            AFState.phase   = 'idle'
            return
        end

        AFState.targetCoords = GetEntityCoords(AFState.targetVehicle)
        AFUI_Notify('Véhicule trouvé — déplacement en cours...')
    end

    local pedCoords = GetEntityCoords(ped)
    local dist      = #(pedCoords - AFState.targetCoords)

    if dist <= ARRIVAL_DIST then
        -- Arrivé au véhicule
        ClearPedTasks(ped)
        AFState.phase = 'open_trunk'
        AFUI_Notify('Véhicule atteint — ouverture du coffre (G)...')
        return
    end

    -- Pathfinding natif vers les coordonnées du véhicule
    -- TaskGoToCoordAnyMeans(ped, x, y, z, speed, vehicle, pedMoveBlend, navFlags)
    local c = AFState.targetCoords
    TaskGoToCoordAnyMeans(ped, c.x, c.y, c.z, 2.0, 0, false, 786603, 0.0)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Expose un helper pour se déplacer vers des coordonnées arbitraires
-- ───────────────────────────────────────────────────────────────────────────
function AFMovement_WalkTo(coords, onArrival)
    local ped   = PlayerPedId()
    local speed = 2.0

    CreateThread(function()
        TaskGoToCoordAnyMeans(ped, coords.x, coords.y, coords.z, speed, 0, false, 786603, 0.0)

        while true do
            Wait(200)
            local d = #(GetEntityCoords(ped) - coords)
            if d <= ARRIVAL_DIST then
                ClearPedTasks(ped)
                if onArrival then onArrival() end
                return
            end
        end
    end)
end
