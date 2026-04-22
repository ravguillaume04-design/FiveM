-- AutoFarm - HUD minimal (le menu NUI contient les stats détaillées)

function AFUI_Notify(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(false, true)
end

-- Indicateur compact en haut à gauche
CreateThread(function()
    while true do
        Wait(0)

        local label, r, g, b

        if AFState.enabled then
            label = '[AF] ' .. AFState.phase
            r, g, b = 74, 222, 128
        else
            label = '[AF] OFF   + = menu'
            r, g, b = 120, 120, 120
        end

        SetTextFont(0)
        SetTextScale(0.3, 0.3)
        SetTextColour(r, g, b, 210)
        SetTextOutline()
        SetTextEntry('STRING')
        AddTextComponentString(label)
        DrawText(0.01, 0.01)
    end
end)
