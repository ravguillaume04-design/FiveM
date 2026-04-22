-- AutoFarm - Script principal

local AFState = {
    enabled         = false,
    phase           = 'idle',
    targetVehicle   = nil,
    targetCoords    = nil,
    maxQuantity     = 100,
    harvestCooldown = 1500,
    loopDelay       = 300,
    -- Compteurs cycle
    currentBle      = 0,
    currentDonuts   = 0,
    totalCycles     = 0,
}

_G.AFState = AFState

-- ───────────────────────────────────────────────────────────────────────────
-- Boucle principale
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(AFState.loopDelay)

        if not AFState.enabled then goto continue end

        local phase = AFState.phase

        if     phase == 'goto_vehicle' then AFMovement_GoToVehicle()
        elseif phase == 'open_trunk'   then AFVehicle_OpenTrunk()
        elseif phase == 'harvest'      then AFFarm_Harvest()
        elseif phase == 'transform'    then AFFarm_Transform()
        elseif phase == 'store'        then AFFarm_StoreInventory()
        end

        ::continue::
    end
end)
