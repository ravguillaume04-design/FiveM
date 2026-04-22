-- AutoFarm - Logique de récolte, transformation et stockage
-- E = récolter le blé | transformation auto | glisser donuts → inventaire

local MAX_QTY          = 100   -- quantité maximale par opération
local HARVEST_COOLDOWN = 1500  -- ms entre chaque action E
local TRANSFORM_DELAY  = 2000  -- ms pour l'animation de transformation
local STORE_DELAY      = 1200  -- ms pour l'animation de glissement inventaire

local harvested  = 0  -- blé récolté dans ce cycle
local donuts     = 0  -- donuts produits dans ce cycle

-- ───────────────────────────────────────────────────────────────────────────
-- Simule l'appui sur E (interaction)
-- ───────────────────────────────────────────────────────────────────────────
local function PressE()
    -- E = INPUT_CONTEXT (38) dans GTA V / FiveM
    SetControlNormal(0, 38, 1.0)
    TriggerEvent('autofarm:pressE')
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "harvest" — récolte du blé en appuyant E jusqu'à MAX_QTY
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_Harvest()
    if harvested >= MAX_QTY then
        AFUI_Notify('Récolte complète : ~g~' .. harvested .. ' blé~s~ — passage à la transformation...')
        AFState.phase = 'transform'
        harvested     = 0
        return
    end

    -- On joue l'animation de ramassage + appui E
    local ped = PlayerPedId()
    RequestAnimDict('amb@world_human_farmer@male@idle_a')
    while not HasAnimDictLoaded('amb@world_human_farmer@male@idle_a') do
        Wait(50)
    end

    TaskPlayAnim(ped,
        'amb@world_human_farmer@male@idle_a', 'idle_a',
        8.0, -8.0, 800, 1, 0, false, false, false)

    Wait(400)
    PressE()
    -- On suppose qu'un appui E = 1 unité de blé
    harvested = harvested + 1

    AFUI_Notify('Récolte : ~y~' .. harvested .. ' / ' .. MAX_QTY .. '~s~')

    -- Pause cooldown avant le prochain tick
    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(HARVEST_COOLDOWN)
        if AFState.enabled then
            AFState.phase = 'harvest'
        end
    end)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "transform" — transforme le blé en donuts
-- Appuie E sur la zone de transformation puis attend l'animation
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_Transform()
    local ped = PlayerPedId()

    AFUI_Notify('Transformation du blé en ~y~donuts~s~...')

    -- Animation de cuisine / transformation
    RequestAnimDict('mini@repair')
    while not HasAnimDictLoaded('mini@repair') do
        Wait(50)
    end

    TaskPlayAnim(ped,
        'mini@repair', 'fixing_a_ped',
        8.0, -8.0, TRANSFORM_DELAY, 1, 0, false, false, false)

    -- Appui E pour déclencher la transformation (event serveur classique)
    Wait(500)
    PressE()
    TriggerEvent('autofarm:transform', MAX_QTY)

    donuts = MAX_QTY  -- on suppose 1 blé = 1 donut (adapter selon le serveur)

    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(TRANSFORM_DELAY)
        if AFState.enabled then
            AFUI_Notify('~g~' .. donuts .. ' donuts~s~ prêts — stockage dans l\'inventaire...')
            AFState.phase = 'store'
        end
    end)
end

-- ───────────────────────────────────────────────────────────────────────────
-- Phase "store" — glisse les donuts dans l'inventaire
-- Déclenche les events NUI de glisser-déposer utilisés par ox_inventory /
-- qb-inventory / qs-inventory (les trois frameworks les plus courants).
-- ───────────────────────────────────────────────────────────────────────────
function AFFarm_StoreInventory()
    AFUI_Notify('Glissement des donuts → inventaire...')

    -- ── ox_inventory ────────────────────────────────────────────────────
    -- ox_inventory utilise des NUI callbacks.  On envoie l'event de move item.
    SendNUIMessage({
        action = 'stackItem',
        data   = {
            fromSlot  = 'trunk',
            toSlot    = 'player',
            item      = 'donut',
            quantity  = donuts,
            maxQty    = MAX_QTY,
        }
    })

    -- ── QBCore / qb-inventory ───────────────────────────────────────────
    TriggerEvent('qb-inventory:client:ItemBox', {
        name   = 'donut',
        amount = donuts,
        action = 'add',
    })

    -- ── Event générique autofarm (pour serveurs custom) ─────────────────
    TriggerEvent('autofarm:storeItem', 'donut', donuts)
    TriggerServerEvent('autofarm:server:giveItem', 'donut', donuts)

    local stored = donuts
    donuts        = 0

    AFState.phase = 'waiting'
    CreateThread(function()
        Wait(STORE_DELAY)
        if AFState.enabled then
            -- Ferme le coffre puis recommence un nouveau cycle
            AFVehicle_CloseTrunk()
            AFUI_Notify('Cycle terminé : ~g~' .. stored .. ' donuts~s~ stockés. Nouveau cycle...')
            Wait(800)
            -- Remet à zéro pour un nouveau cycle complet
            AFState.targetVehicle = nil
            AFState.phase         = 'goto_vehicle'
        end
    end)
end
