local ESX = exports['es_extended']:getSharedObject()
local cooldown = {}

local function getNearbyPlayers(source, radius)
    local nearby = { source }
    local srcPed = GetPlayerPed(source)

    if srcPed == 0 then
        return nearby
    end

    local srcCoords = GetEntityCoords(srcPed)

    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        local target = xPlayer.source

        if target ~= source then
            local ped = GetPlayerPed(target)

            if ped ~= 0 and #(GetEntityCoords(ped) - srcCoords) <= radius then
                nearby[#nearby + 1] = target
            end
        end
    end

    return nearby
end

RegisterCommand('tentar', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return
    end

    local action = table.concat(args, ' ')
    if action == '' then
        xPlayer.showNotification('Use /tentar [ação]')
        return
    end

    if #action > Config.MaxActionLength then
        xPlayer.showNotification('Ação demasiado longa.')
        return
    end

    local now = os.time()
    if cooldown[source] and (now - cooldown[source]) < Config.Cooldown then
        xPlayer.showNotification('Aguarda antes de tentar outra ação.')
        return
    end

    cooldown[source] = now

    local success = math.random(100) <= Config.SuccessChance
    local name = xPlayer.getName()
    local message

    if success then
        message = name .. ' tentou ' .. action .. ' e CONSEGUIU!'
    else
        message = name .. ' tentou ' .. action .. ' e FALHOU!'
    end

    local targets = getNearbyPlayers(source, Config.MaxDistance)

    for i = 1, #targets do
        TriggerClientEvent('tentar:showText', targets[i], source, message, success)
    end
end, false)

AddEventHandler('playerDropped', function()
    cooldown[source] = nil
end)
