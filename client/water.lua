-- The wall of water beside a car, and people who are wet from it. Everything here is only what this player sees.
Water = {}
local live, wet = {}, {} -- effects that run; ped -> game time until which it stays wet
local thrown, dripping = {}, {} -- car, ped -> game time until which the same thing is not shown twice
local drying = false

local function stop(handle)
    if live[handle] then
        live[handle] = nil
        StopParticleFxLooped(handle, false)
    end
end

-- where the wheels are, seen from the middle of the car. A bus throws its water in one place too, so the second one is never far behind the first.
function Water.wheels(car)
    local lo, hi = GetModelDimensions(GetEntityModel(car))
    local front, back = hi.y * 0.62, lo.y * 0.62
    local bone = GetEntityBoneIndexByName(car, 'wheel_lf')
    if bone ~= -1 then
        local p = GetWorldPositionOfEntityBone(car, bone)
        front = Kit.clamp(GetOffsetFromEntityGivenWorldCoords(car, p.x, p.y, p.z).y, 0.0, hi.y)
    end
    return { front = front, back = math.max(back, front - 3.1), half = hi.x, floor = lo.z }
end

-- side: 1 = right, -1 = left. k: 0 = just fast enough, 1 = as high as it gets
-- Two people at the kerb both notice the same bus, so the same car can be told twice; it is shown once.
function Water.throw(car, side, k)
    local now = GetGameTimer()
    if thrown[car] and now < thrown[car] then return end
    for c, till in pairs(thrown) do if now >= till then thrown[c] = nil end end
    thrown[car] = now + 900
    local w, bike = Water.wheels(car), GetVehicleClass(car) == 8
    local size = Config.Water.low + (Config.Water.high - Config.Water.low) * k
    if bike then size = size * Config.Water.motorbike end
    local x = bike and 0.0 or side * (w.half - 0.15)
    local mine = {}
    for _, y in ipairs(bike and { w.front } or { w.front, w.back }) do
        UseParticleFxAsset('core')
        local h = StartParticleFxLoopedOnEntity('wheel_decal_water_deep', car, x, y, w.floor + 0.1, 0.0, 0.0, 0.0, size, false, false, false)
        if h and h ~= 0 then
            SetParticleFxLoopedEvolution(h, 'groundspeed', 1.0, false)
            live[h], mine[#mine + 1] = true, h
        end
    end
    SetTimeout(math.floor(Config.Water.seconds * 1000), function() for _, h in ipairs(mine) do stop(h) end end)
    Kit.sound('splash', GetEntityCoords(car), 0.65 + 0.35 * k, bike and 1.25 or 1.05 - 0.15 * k)
end

local function tell(ped) SetPedWetnessHeight(ped, 2.0); SetPedWetnessEnabledThisFrame(ped) end

-- the game lets clothes dry after a while, so it is told again now and then
local function dry()
    if drying then return end
    drying = true
    CreateThread(function()
        while next(wet) do
            Wait(4000)
            local now = GetGameTimer()
            for ped, till in pairs(wet) do
                if now >= till or not DoesEntityExist(ped) then wet[ped] = nil else tell(ped) end
            end
        end
        drying = false
    end)
end

function Water.soak(ped)
    if not DoesEntityExist(ped) then return end
    tell(ped)
    wet[ped] = GetGameTimer() + Config.Wet.seconds * 1000
    dry()
    local now = GetGameTimer()
    if Config.Wet.drip > 0 and not (dripping[ped] and now < dripping[ped]) then
        dripping[ped] = now + Config.Wet.drip * 1000
        UseParticleFxAsset('core')
        local h = StartParticleFxLoopedOnEntityBone('ped_water_drips', ped, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, GetPedBoneIndex(ped, 24818), 1.0, false, false, false)
        if h and h ~= 0 then
            live[h] = true
            SetTimeout(math.floor(Config.Wet.drip * 1000), function() stop(h); dripping[ped] = nil end)
        end
    end
end

function Water.isWet(ped) return wet[ped] ~= nil and GetGameTimer() < wet[ped] end

function Water.stop()
    for h in pairs(live) do stop(h) end
    for ped in pairs(wet) do wet[ped] = nil; if DoesEntityExist(ped) then ClearPedWetness(ped) end end
end
