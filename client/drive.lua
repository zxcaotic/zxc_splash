-- Finds the moment. The driver's game looks for people at the kerb; traffic nobody drives is watched by the player it is about to pass.
-- On dry roads it only asks for the weather every five seconds. In the wet it looks once a second, and more often only at speed with somebody ahead.
Drive = {}
local LEAD = 0.22 -- seconds the water needs to rise, so it starts that much before the front wheel is there
local DRY, ANYTIME, SOON, NOW = 5000, 1000, 250, 40
local NEVER = { [13] = true, [14] = true, [15] = true, [16] = true, [21] = true } -- bicycles, boats, helicopters, planes, trains
local wetTill, pause = -1, {}
local blocked = {}
for _, model in ipairs(Config.Car.blocked) do blocked[model & 0xFFFFFFFF] = true end

function Drive.wet()
    if Config.Rain.always then return true end
    local now = GetGameTimer()
    if GetRainLevel() >= Config.Rain.level then wetTill = now + Config.Rain.after * 60000; return true end
    return now < wetTill
end

local function fits(car)
    local class = GetVehicleClass(car)
    return not NEVER[class] and (class ~= 8 or Config.Car.motorbikes) and not blocked[GetEntityModel(car) & 0xFFFFFFFF]
end

-- somebody who can get wet: on foot, or on a bike
local function open(ped)
    return not IsEntityDead(ped) and (not IsPedInAnyVehicle(ped, false) or (Config.People.bikes and IsPedOnAnyBike(ped)))
end

-- the side of the car a person is on (1 right, -1 left) and how far ahead of the front wheel; nil = the water does not get there
local function beside(car, w, at)
    local p = GetOffsetFromEntityGivenWorldCoords(car, at.x, at.y, at.z)
    local gap = math.abs(p.x) - w.half
    if gap < 0.1 or gap > Config.Car.reach then return nil end
    if math.abs((at.z - 1.0) - (GetEntityCoords(car).z + w.floor)) > 1.3 then return nil end -- on a bridge above, or down on a path
    return p.x > 0.0 and 1 or -1, p.y - w.front
end

local function dry(car, at)
    if not Config.Rain.roof then return false end
    return GetInteriorFromEntity(car) ~= 0 or Kit.wall(at + vector3(0.0, 0.0, 1.2), at + vector3(0.0, 0.0, 40.0), car)
end

-- people: peds that may get wet. Returns when to look again, and what happened if it is time: side, k, the ones who are hit
local function look(car, speed, from, people)
    local w, list, nearest = Water.wheels(car), {}, nil
    for _, ped in ipairs(people) do
        local side, ahead = beside(car, w, GetEntityCoords(ped))
        if side and ahead > -2.5 and ahead < speed * 1.2 + 4.0 then
            list[#list + 1] = { ped = ped, side = side, ahead = ahead }
            if not nearest or ahead < nearest.ahead then nearest = list[#list] end
        end
    end
    if not nearest then return SOON end
    if nearest.ahead > speed * LEAD then return NOW end
    local hit = {}
    for _, p in ipairs(list) do
        if p.side == nearest.side and p.ahead < speed * LEAD + 4.0 and not Kit.safe(GetEntityCoords(p.ped)) and HasEntityClearLosToEntity(car, p.ped, 1) then hit[#hit + 1] = p.ped end
    end
    if #hit == 0 or dry(car, GetEntityCoords(car)) then return SOON end
    return SOON, { side = nearest.side, k = Kit.clamp((speed * 3.6 - from) / math.max(1.0, Config.Car.full - from), 0.0, 1.0), hit = hit }
end

local function ready(car) return not pause[car] or GetGameTimer() >= pause[car] end
local function done(car)
    for c, till in pairs(pause) do if GetGameTimer() >= till then pause[c] = nil end end
    pause[car] = GetGameTimer() + math.floor(Config.Car.pause * 1000)
end

-- at the wheel
local function driving(me, car)
    local speed = GetEntitySpeedVector(car, true).y
    if speed * 3.6 < Config.Car.speed then return speed * 3.6 > Config.Car.speed * 0.6 and SOON or ANYTIME end
    if not ready(car) or not IsVehicleOnAllWheels(car) or IsEntityInWater(car) then return SOON end
    local here, far, people = GetEntityCoords(car), speed * 1.2 + 12.0, {}
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me and #(here - GetEntityCoords(ped)) < far and (IsPedAPlayer(ped) or (Config.People.npc and IsPedHuman(ped))) and open(ped) then people[#people + 1] = ped end
    end
    if #people == 0 then return SOON end
    local wait, now = look(car, speed, Config.Car.speed, people)
    if now then done(car); Drive.hit(car, now) end
    return wait
end

-- on foot, with traffic going by
local function walking(me)
    local here, wait = GetEntityCoords(me), ANYTIME
    for _, car in ipairs(GetGamePool('CVehicle')) do
        if #(here - GetEntityCoords(car)) < 45.0 then
            local driver = GetPedInVehicleSeat(car, -1)
            if driver ~= 0 and not IsPedAPlayer(driver) and fits(car) and ready(car) then
                local speed = GetEntitySpeedVector(car, true).y
                if speed * 3.6 >= Config.Traffic.speed and IsVehicleOnAllWheels(car) then
                    local next, now = look(car, speed, Config.Traffic.speed, { me })
                    if now then done(car); Drive.hit(car, now) end
                    wait = math.min(wait, next)
                end
            end
        end
    end
    return wait
end

CreateThread(function()
    while true do
        local wait = DRY
        if Drive.wet() then
            wait = ANYTIME
            local me = PlayerPedId()
            local car = GetVehiclePedIsIn(me, false)
            if car ~= 0 then
                if GetPedInVehicleSeat(car, -1) == me and fits(car) then wait = driving(me, car) end
            elseif Config.Traffic.on and open(me) then
                wait = walking(me)
            end
        end
        Wait(wait)
    end
end)
