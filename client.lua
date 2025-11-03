local zones = {
    {coords = vector3(228.9210, -788.7248, 30.6713), radius = 40.0},
}

local inSafeZone = false
local notifiedWeapon = false
local notifiedPunch = false

CreateThread(function()
    while true do
        local sleep = 300
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local wasInZone = inSafeZone
        inSafeZone = false

        for _, zone in pairs(zones) do
            if #(coords - zone.coords) < zone.radius then
                inSafeZone = true
                break
            end
        end

        if inSafeZone then
            sleep = 0

            -- Désactivation tir + arme
            if IsControlJustPressed(0, 37) or IsPlayerFreeAiming(PlayerId()) then
                if not notifiedWeapon then
                    ESX.ShowNotification("~r~Vous ne pouvez pas sortir d'armes ici")
                    notifiedWeapon = true
                end
            else
                notifiedWeapon = false
            end

            -- Désactivation coups
            if IsControlJustPressed(0, 24) or IsControlJustPressed(0, 140) then
                if not notifiedPunch then
                    ESX.ShowNotification("~r~Vous ne pouvez pas frapper ici")
                    notifiedPunch = true
                end
            else
                notifiedPunch = false
            end

            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)

            SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
            DisablePlayerFiring(ped, true)

            -- invincible
            SetEntityInvincible(ped, true)
            SetPedCanBeTargetted(ped, false)

        else
            SetEntityInvincible(ped, false)
            SetPedCanBeTargetted(ped, true)
        end

        if wasInZone ~= inSafeZone then
            SendNUIMessage({
                type = "safezone:set",
                isInSafezone = inSafeZone
            })
        end

        Wait(sleep)
    end
end)
