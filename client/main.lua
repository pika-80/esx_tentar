local activeTexts = {}

local function drawText3D(coords, text, success)
    local color = success and Config.Colors.success or Config.Colors.fail
    local onScreen, screenX, screenY = World3dToScreen2d(coords.x, coords.y, coords.z)

    if not onScreen then
        return
    end

    SetTextScale(Config.Text.scale, Config.Text.scale)
    SetTextFont(Config.Text.font)
    SetTextProportional(true)
    SetTextColour(color.r, color.g, color.b, color.a)
    SetTextCentre(true)
    SetTextOutline()
    SetTextDropShadow()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(screenX, screenY)
end

RegisterNetEvent('tentar:showText', function(playerId, text, success)
    activeTexts[playerId] = {
        text = text,
        success = success,
        expires = GetGameTimer() + Config.DisplayTime
    }
end)

CreateThread(function()
    while true do
        local sleep = 500
        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)
        local now = GetGameTimer()

        for playerId, data in pairs(activeTexts) do
            if now >= data.expires then
                activeTexts[playerId] = nil
            else
                local player = GetPlayerFromServerId(playerId)
                if player ~= -1 then
                    local ped = GetPlayerPed(player)

                    if DoesEntityExist(ped) then
                        local targetCoords = GetEntityCoords(ped)
                        local distance = #(myCoords - targetCoords)

                        if distance <= Config.MaxDistance then
                            sleep = 0
                            drawText3D(
                                vector3(targetCoords.x, targetCoords.y, targetCoords.z + Config.Text.height),
                                data.text,
                                data.success
                            )
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

TriggerEvent('chat:addSuggestion', '/tentar', 'Tenta uma ação com resultado aleatório.', {
    { name = 'ação', help = 'Exemplo: a porta não abre' }
})
