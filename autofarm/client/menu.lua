-- AutoFarm - Gestion du menu NUI
-- Touche + (pavé numérique) pour ouvrir / fermer

local menuOpen = false

-- ───────────────────────────────────────────────────────────────────────────
-- Envoi de l'état complet vers le menu
-- ───────────────────────────────────────────────────────────────────────────
local function PushState()
    SendNUIMessage({
        action = 'updateState',
        data   = {
            enabled         = AFState.enabled,
            phase           = AFState.phase,
            currentBle      = AFState.currentBle,
            currentDonuts   = AFState.currentDonuts,
            totalCycles     = AFState.totalCycles,
            maxQuantity     = AFState.maxQuantity,
            harvestCooldown = AFState.harvestCooldown,
        }
    })
end

-- ───────────────────────────────────────────────────────────────────────────
-- Ouvrir / fermer le menu
-- ───────────────────────────────────────────────────────────────────────────
function AFMenu_Open()
    menuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'toggleMenu', data = { visible = true } })
    PushState()
end

function AFMenu_Close()
    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'toggleMenu', data = { visible = false } })
end

function AFMenu_Toggle()
    if menuOpen then AFMenu_Close() else AFMenu_Open() end
end

-- ───────────────────────────────────────────────────────────────────────────
-- Binding touche + (pavé numérique) via RegisterKeyMapping
-- ───────────────────────────────────────────────────────────────────────────
RegisterCommand('autofarm_menu', function()
    AFMenu_Toggle()
end, false)

RegisterKeyMapping('autofarm_menu', 'Ouvrir/Fermer le menu AutoFarm', 'keyboard', 'NUMPADPLUS')

-- ───────────────────────────────────────────────────────────────────────────
-- Thread : mise à jour de l'état toutes les 250 ms (quand menu ouvert)
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        if menuOpen then
            PushState()
            Wait(250)
        else
            Wait(500)
        end
    end
end)

-- ───────────────────────────────────────────────────────────────────────────
-- NUI Callbacks
-- ───────────────────────────────────────────────────────────────────────────

-- Fermer le menu
RegisterNUICallback('close', function(_, cb)
    AFMenu_Close()
    cb('ok')
end)

-- Activer / désactiver l'autofarm
RegisterNUICallback('toggle', function(_, cb)
    AFState.enabled = not AFState.enabled

    if AFState.enabled then
        AFState.phase = 'goto_vehicle'
        AFUI_Notify('AutoFarm ~g~ACTIVÉ~s~')
    else
        AFState.phase = 'idle'
        ClearPedTasks(PlayerPedId())
        AFUI_Notify('AutoFarm ~r~DÉSACTIVÉ~s~')
    end

    PushState()
    cb('ok')
end)

-- Actions manuelles (forcent la phase correspondante)
RegisterNUICallback('manual_goto', function(_, cb)
    AFState.enabled       = true
    AFState.targetVehicle = nil
    AFState.phase         = 'goto_vehicle'
    PushState()
    cb('ok')
end)

RegisterNUICallback('manual_trunk', function(_, cb)
    AFState.phase = 'open_trunk'
    PushState()
    cb('ok')
end)

RegisterNUICallback('manual_harvest', function(_, cb)
    AFState.enabled = true
    AFState.phase   = 'harvest'
    PushState()
    cb('ok')
end)

RegisterNUICallback('manual_transform', function(_, cb)
    AFState.enabled = true
    AFState.phase   = 'transform'
    PushState()
    cb('ok')
end)

RegisterNUICallback('manual_store', function(_, cb)
    AFState.phase = 'store'
    PushState()
    cb('ok')
end)

-- Reset complet du cycle
RegisterNUICallback('reset', function(_, cb)
    AFState.enabled       = false
    AFState.phase         = 'idle'
    AFState.targetVehicle = nil
    AFState.currentBle    = 0
    AFState.currentDonuts = 0
    ClearPedTasks(PlayerPedId())
    AFUI_Notify('AutoFarm ~y~réinitialisé~s~')
    PushState()
    cb('ok')
end)

-- Paramètre : quantité max
RegisterNUICallback('set_max_qty', function(data, cb)
    local v = tonumber(data.value)
    if v and v >= 5 and v <= 100 then
        AFState.maxQuantity = v
    end
    cb('ok')
end)

-- Paramètre : cooldown
RegisterNUICallback('set_cooldown', function(data, cb)
    local v = tonumber(data.value)
    if v and v >= 300 and v <= 3000 then
        AFState.harvestCooldown = v
    end
    cb('ok')
end)
