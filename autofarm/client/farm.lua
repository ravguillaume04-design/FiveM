-- AutoFarm - Récolte, transformation, stockage
-- 1 action E = 5 blé | 1 action E = 5 blé → 5 donuts

local HARVEST_QTY   = 5     -- blé par appui E
local TRANSFORM_QTY = 5     -- blé transformé (= donuts produits) par appui E
local TRANSFORM_DELAY = 2000
local STORE_DELAY     = 1200

-- Compteur de transformations dans le cycle actuel
local transformed = 0

-- ───────────────────────────────────────────────────────────────────────────
local function PressE()
    SetControlNormal(0, 38, 1.0)   -- INPUT_CONTEXT
    TriggerEvent('autofarm:pressE')
end

local function LoadAnim(dict)
    RequestAnimDict(dict)
    local t = GetGameTimer()
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() - t > 3000 then return end
        Wait(50)
    end
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "harvest" — récolte 5 blés par appui E jusqu'à maxQuantity
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_Harvest()
    if AFState.currentBle >= AFState.maxQuantity then
        AFUI_Notify('Recolte complete : ~g~' .. AFState.currentBle .. ' ble~s~ — transformation...')
        transformed       = 0
        AFState.phase     = 'transform'
        return
    end

    local ped = PlayerPedId()
    LoadAnim('amb@world_human_farmer@male@idle_a')
    TaskPlayAnim(ped,
        'amb@world_human_farmer@male@idle_a', 'idle_a',
        8.0, -8.0, 700, 1, 0, false, false, false)

    Wait(350)
    PressE()
    AFState.currentBle = AFState.currentBle + HARVEST_QTY

    AFUI_Notify('Recolte : ~y~' .. AFState.currentBle .. ' / ' .. AFState.maxQuantity .. '~s~')

    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(AFState.harvestCooldown)
        if AFState.enabled then AFState.phase = 'harvest' end
    end)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "transform" — 5 blé → 5 donuts par appui E, boucle jusqu'à maxQty
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_Transform()
    if transformed >= AFState.maxQuantity then
        AFUI_Notify('Transformation terminee : ~y~' .. AFState.currentDonuts .. ' donuts~s~ — stockage...')
        AFState.phase = 'store'
        return
    end

    local ped = PlayerPedId()
    LoadAnim('mini@repair')
    TaskPlayAnim(ped,
        'mini@repair', 'fixing_a_ped',
        8.0, -8.0, 900, 1, 0, false, false, false)

    Wait(450)
    PressE()
    TriggerEvent('autofarm:transform', TRANSFORM_QTY)

    transformed            = transformed + TRANSFORM_QTY
    AFState.currentDonuts  = AFState.currentDonuts + TRANSFORM_QTY

    AFUI_Notify('Transformation : ~y~' .. transformed .. ' / ' .. AFState.maxQuantity .. '~s~ donuts')

    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(AFState.harvestCooldown)
        if AFState.enabled then AFState.phase = 'transform' end
    end)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "store" — glisse les donuts dans l'inventaire puis reset le cycle
-- Compatible ox_inventory / QBCore / custom
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_StoreInventory()
    local qty = AFState.currentDonuts
    AFUI_Notify('Stockage de ~y~' .. qty .. ' donuts~s~ dans l\'inventaire...')

    -- QBCore
    TriggerEvent('qb-inventory:client:ItemBox', { name = 'donut', amount = qty, action = 'add' })

    -- Event generique + serveur
    TriggerEvent('autofarm:storeItem', 'donut', qty)
    TriggerServerEvent('autofarm:server:giveItem', 'donut', qty)

    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(STORE_DELAY)
        if not AFState.enabled then return end

        AFVehicle_CloseTrunk()
        AFState.totalCycles   = AFState.totalCycles + 1
        AFState.currentBle    = 0
        AFState.currentDonuts = 0
        transformed           = 0

        AFUI_Notify('Cycle ~g~#' .. AFState.totalCycles .. '~s~ termine. Nouveau cycle...')
        Wait(800)
        AFState.targetVehicle = nil
        AFState.phase         = 'goto_vehicle'
    end)
end
