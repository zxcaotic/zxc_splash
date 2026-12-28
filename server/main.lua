-- Checks what a client says and passes it on to the players who are near enough to see it.
local function far(speed) return 12.0 + speed * 0.45 end -- metres between a car and somebody it can have hit; positions on the server are a moment old
local last = {} -- player -> time of the last splash

local function number(v) return type(v) == 'number' and v == v and math.abs(v) < 1e9 end
local function whole(v) return number(v) and math.floor(v) == v end
local function list(v, most)
    if type(v) ~= 'table' or #v > most then return nil end
    local out, seen = {}, {}
    for i = 1, #v do
        if not whole(v[i]) or v[i] <= 0 then return nil end
        if not seen[v[i]] then seen[v[i]] = true; out[#out + 1] = math.floor(v[i]) end
    end
    return out
end

local function safe(at)
    for _, zone in ipairs(Config.Safe) do if #(at - zone.at) < zone.size then return true end end
    return false
end

-- to everybody near, but not to the one whose game showed it already
local function tell(at, bucket, except, ...)
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= except and GetPlayerRoutingBucket(id) == bucket then
            local ped = GetPlayerPed(id)
            if ped ~= 0 and #(GetEntityCoords(ped) - at) < Config.Water.view then TriggerClientEvent('zxc_splash:show', id, ...) end
        end
    end
end

local function soaked(victim, driver)
    Bridge.onSoaked(victim, driver)
    TriggerEvent('zxc_splash:soaked', victim, driver)
end

RegisterNetEvent('zxc_splash:hit', function(net, side, k, players, npcs)
    local src = source
    players, npcs = list(players, 12), list(npcs, 8)
    if not whole(net) or net <= 0 or (side ~= 1 and side ~= -1) or not number(k) or not players or not npcs then return end
    local now = GetGameTimer()
    if last[src] and now - last[src] < 600 then return end
    last[src] = now

    local car = NetworkGetEntityFromNetworkId(math.floor(net))
    if not car or car == 0 or not DoesEntityExist(car) or GetEntityType(car) ~= 2 then return end
    local me, bucket, at = GetPlayerPed(src), GetPlayerRoutingBucket(src), GetEntityCoords(car)
    if me == 0 or GetEntityRoutingBucket(car) ~= bucket then return end

    -- either the player drives this car, or nobody does and the player is the one who got wet
    local driver, from = GetPedInVehicleSeat(car, -1), Config.Car.speed
    local traffic = driver ~= me
    if traffic then
        if not Config.Traffic.on or (driver ~= 0 and IsPedAPlayer(driver)) or #npcs > 0 or #players ~= 1 or players[1] ~= src then return end
        from = Config.Traffic.speed
    end
    local speed = GetEntitySpeed(car)
    if speed * 3.6 < from * 0.5 then return end
    local reach = far(speed)

    local wet, people = {}, {}
    for _, id in ipairs(players) do
        local ped = GetPlayerPed(id)
        if ped and ped ~= 0 and (traffic or id ~= src) and GetPlayerRoutingBucket(id) == bucket then
            local where = GetEntityCoords(ped)
            if #(where - at) < reach and not safe(where) and Bridge.canSoak(id, not traffic and src or nil) ~= false then wet[#wet + 1] = id end
        end
    end
    if Config.People.npc then
        for _, id in ipairs(npcs) do
            local ped = NetworkGetEntityFromNetworkId(id)
            if ped and ped ~= 0 and DoesEntityExist(ped) and GetEntityType(ped) == 1 and not IsPedAPlayer(ped) and #(GetEntityCoords(ped) - at) < reach then people[#people + 1] = id end
        end
    end
    if #wet + #people == 0 then return end
    tell(at, bucket, src, math.floor(net), side, math.min(1.0, math.max(0.0, k)), wet, people)
    for _, id in ipairs(wet) do soaked(id, not traffic and src or nil) end
end)

-- For other scripts: this player is wet now, without a car (a fire hose, a bucket...).
exports('soak', function(id)
    id = tonumber(id)
    local ped = id and GetPlayerPed(id) or 0
    if ped == 0 then return false end
    tell(GetEntityCoords(ped), GetPlayerRoutingBucket(id), nil, 0, 1, 0.0, { id }, {})
    soaked(id, nil)
    return true
end)

AddEventHandler('playerDropped', function() last[source] = nil end)
