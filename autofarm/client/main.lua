-- AutoFarm - Script principal
-- Contrôles AZERTY (Z/Q/S/D), G = coffre, E = récolter/transformer

local AFState = {
    enabled       = false,
    phase         = 'idle',   -- idle | goto_vehicle | open_trunk | harvest | transform | store
    targetVehicle = nil,
    targetCoords  = nil,
    maxQuantity   = 100,
    loopDelay     = 500,      -- ms entre chaque tick de boucle
}

-- Exposé globalement pour les autres modules
_G.AFState = AFState

-- ───────────────────────────────────────────────────────────────────────────
-- Boucle principale
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(AFState.loopDelay)

        if not AFState.enabled then goto continue end

        local phase = AFState.phase

        if phase == 'idle' then
            -- Rien à faire, on attend un déclenchement

        elseif phase == 'goto_vehicle' then
            AFMovement_GoToVehicle()

        elseif phase == 'open_trunk' then
            AFVehicle_OpenTrunk()

        elseif phase == 'harvest' then
            AFFarm_Harvest()

        elseif phase == 'transform' then
            AFFarm_Transform()

        elseif phase == 'store' then
            AFFarm_StoreInventory()
        end

        ::continue::
    end
end)

-- ───────────────────────────────────────────────────────────────────────────
-- Hotkeys (FiveM natives)
-- F5 → activer / désactiver l'autofarm
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(0)

        -- F5 : toggle autofarm
        if IsControlJustPressed(0, 166) then   -- INPUT_REPLAY_RECORD (F5)
            AFState.enabled = not AFState.enabled

            if AFState.enabled then
                AFState.phase = 'goto_vehicle'
                AFUI_Notify('AutoFarm ~g~ACTIVÉ~s~ — déplacement vers le véhicule...')
            else
                AFState.phase = 'idle'
                ClearPedTasks(PlayerPedId())
                AFUI_Notify('AutoFarm ~r~DÉSACTIVÉ~s~')
            end
        end
    end
end)
