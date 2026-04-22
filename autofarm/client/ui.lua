-- AutoFarm - Notifications et HUD

-- Wrapper simple autour de SetNotificationTextEntry
function AFUI_Notify(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(false, true)
end

-- ───────────────────────────────────────────────────────────────────────────
-- HUD permanent — affiche l'état de l'autofarm en haut à gauche
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(0)

        if AFState.enabled then
            local phase = AFState.phase
            local label = ('[AutoFarm] Phase : %s'):format(phase)

            -- Dessin du texte sur l'écran (coordonnées normalisées 0.0-1.0)
            SetTextFont(0)
            SetTextScale(0.35, 0.35)
            SetTextColour(255, 255, 0, 220)
            SetTextOutline()
            SetTextEntry('STRING')
            AddTextComponentString(label)
            DrawText(0.01, 0.01)

            -- Barre de progression simple (blé / MAX_QTY) simulée par un rectangle
            local progress = math.min((harvested or 0) / AFState.maxQuantity, 1.0)
            DrawRect(0.08, 0.055, 0.14, 0.012, 50,  50,  50,  180)  -- fond
            DrawRect(0.01 + progress * 0.07, 0.055, 0.14 * progress, 0.012, 80, 200, 80, 200)  -- remplissage
        end
    end
end)

-- ───────────────────────────────────────────────────────────────────────────
-- Légende des contrôles (affichée seulement quand autofarm est ON)
-- ───────────────────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(0)

        if AFState.enabled then
            local lines = {
                '~INPUT_CONTEXT~ Récolter / Transformer',
                '~g~G~s~ Coffre véhicule',
                '~r~F5~s~ Désactiver AutoFarm',
            }
            for i, line in ipairs(lines) do
                SetTextFont(0)
                SetTextScale(0.3, 0.3)
                SetTextColour(255, 255, 255, 200)
                SetTextOutline()
                SetTextEntry('STRING')
                AddTextComponentString(line)
                DrawText(0.01, 0.07 + (i - 1) * 0.022)
            end
        else
            -- Hint minimal quand désactivé
            SetTextFont(0)
            SetTextScale(0.3, 0.3)
            SetTextColour(200, 200, 200, 150)
            SetTextOutline()
            SetTextEntry('STRING')
            AddTextComponentString('~r~F5~s~ Activer AutoFarm')
            DrawText(0.01, 0.01)
        end
    end
end)
