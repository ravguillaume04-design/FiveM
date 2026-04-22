-- AutoFarm - Gestion du coffre du véhicule
-- Touche G = ouvrir / fermer le coffre (boot)

local TRUNK_DOOR_INDEX = 5   -- index GTA V pour le coffre (boot)
local WAIT_AFTER_OPEN  = 800 -- ms d'attente animation

-- ───────────────────────────────────────────────────────────────────────────
-- Simule l'appui sur G pour ouvrir / fermer le coffre
-- ───────────────────────────────────────────────────────────────────────────
local function PressG()
    -- G = INPUT_VEH_DUCK (47) en dehors d'un véhicule est souvent remappé,
    -- mais les serveurs FiveM lient G à l'ouverture du coffre via des events.
    -- On déclenche ici l'event standard RP utilisé par la plupart des frameworks.
    TriggerEvent('autofarm:pressG')  -- event local pour hook serveur si besoin

    -- Envoi natif du contrôle clavier virtuel (G = 47)
    SetControlNormal(0, 47, 1.0)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Ouvre le coffre par native directement (méthode robuste)
-- ───────────────────────────────────────────────────────────────────────────
local function OpenTrunkNative(vehicle)
    if not DoesEntityExist(vehicle) then return end
    SetVehicleDoorOpen(vehicle, TRUNK_DOOR_INDEX, false, false)
end

local function CloseTrunkNative(vehicle)
    if not DoesEntityExist(vehicle) then return end
    SetVehicleDoorShut(vehicle, TRUNK_DOOR_INDEX, false)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "open_trunk" appelée par la boucle principale
-- ───────────────────────────────────────────────────────────────────────────
function AFVehicle_OpenTrunk()
    local vehicle = AFState.targetVehicle

    if not vehicle or not DoesEntityExist(vehicle) then
        AFUI_Notify('~r~Véhicule introuvable pour ouvrir le coffre.')
        AFState.phase = 'goto_vehicle'
        return
    end

    -- Double méthode : native + event (compatible la plupart des serveurs)
    OpenTrunkNative(vehicle)
    PressG()

    AFUI_Notify('Coffre ouvert — démarrage de la récolte (E)...')

    -- On attend l'animation puis on passe à la récolte
    CreateThread(function()
        Wait(WAIT_AFTER_OPEN)
        AFState.phase = 'harvest'
    end)

    -- Sortir de la boucle principale pendant l'attente
    AFState.phase = 'waiting'
end

-- ───────────────────────────────────────────────────────────────────────────
-- Ferme le coffre (appelé après le stockage)
-- ───────────────────────────────────────────────────────────────────────────
function AFVehicle_CloseTrunk()
    local vehicle = AFState.targetVehicle
    if vehicle and DoesEntityExist(vehicle) then
        CloseTrunkNative(vehicle)
        PressG()
    end
end

-- ───────────────────────────────────────────────────────────────────────────
-- Écoute manuelle de la touche G (hors boucle autofarm)
-- Permet d'ouvrir/fermer le coffre manuellement avec G
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(0)

        -- G = INPUT_VEH_DUCK (47) | Certains serveurs utilisent 47 ou un keybind custom
        if IsControlJustPressed(0, 47) then
            local ped     = PlayerPedId()
            local vehicle = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 70)

            if DoesEntityExist(vehicle) then
                local isOpen = GetVehicleDoorAngleRatio(vehicle, TRUNK_DOOR_INDEX) > 0.1

                if isOpen then
                    CloseTrunkNative(vehicle)
                    AFUI_Notify('Coffre ~r~fermé~s~.')
                else
                    OpenTrunkNative(vehicle)
                    AFUI_Notify('Coffre ~g~ouvert~s~.')
                end
            end
        end
    end
end)
