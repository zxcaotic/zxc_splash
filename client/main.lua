-- Shows a splash here at once and tells the server; the server tells everybody else near.
local AFTER = 230 -- ms until the water comes down on people

local function show(car, side, k, people)
    if car and DoesEntityExist(car) then Water.throw(car, side, k) end
    SetTimeout(car and AFTER or 0, function()
        local me = PlayerPedId()
        for _, ped in ipairs(people) do
            if DoesEntityExist(ped) then
                Water.soak(ped)
                if ped == me then React.me() elseif not IsPedAPlayer(ped) then React.npc(ped) end
            end
        end
    end)
end

function Drive.hit(car, now)
    if not NetworkGetEntityIsNetworked(car) then return show(car, now.side, now.k, now.hit) end
    local players, npcs, seen = {}, {}, {}
    for _, ped in ipairs(now.hit) do
        if IsPedAPlayer(ped) then
            local id = GetPlayerServerId(NetworkGetPlayerIndexFromPed(ped))
            if id > 0 and #players < 12 then players[#players + 1] = id; seen[#seen + 1] = ped end
        elseif #npcs < 8 then
            if NetworkGetEntityIsNetworked(ped) then npcs[#npcs + 1] = NetworkGetNetworkIdFromEntity(ped) end
            seen[#seen + 1] = ped
        end
    end
    show(car, now.side, now.k, seen)
    TriggerServerEvent('zxc_splash:hit', NetworkGetNetworkIdFromEntity(car), now.side, now.k + 0.0, players, npcs)
end

-- net 0: no car, somebody just gets wet (exports.zxc_splash:soak on the server)
RegisterNetEvent('zxc_splash:show', function(net, side, k, players, npcs)
    local car = net ~= 0 and NetworkDoesNetworkIdExist(net) and NetworkGetEntityFromNetworkId(net) or nil
    local people = {}
    for _, id in ipairs(players) do
        local player = GetPlayerFromServerId(id)
        if player ~= -1 then people[#people + 1] = GetPlayerPed(player) end
    end
    for _, id in ipairs(npcs) do
        if NetworkDoesNetworkIdExist(id) then people[#people + 1] = NetworkGetEntityFromNetworkId(id) end
    end
    show(car, side, k, people)
end)

if Config.Command then
    RegisterCommand(Config.Command, function() Kit.toast(L(React.toggle() and 'say_on' or 'say_off'), 'info') end, false)
    TriggerEvent('chat:addSuggestion', '/' .. Config.Command, L('cmd_help'))
end

exports('isWet', function() return Water.isWet(PlayerPedId()) end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    React.stop()
    Water.stop()
    if Config.Command then TriggerEvent('chat:removeSuggestion', '/' .. Config.Command) end
end)
