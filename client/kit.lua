-- Small helpers shared by the client files.
Kit = {}

function Kit.clamp(v, lo, hi) return math.min(hi, math.max(lo, v)) end

function Kit.dict(name)
    RequestAnimDict(name)
    local stop = GetGameTimer() + 4000
    while not HasAnimDictLoaded(name) do
        if GetGameTimer() > stop then return false end
        Wait(0)
    end
    return true
end

-- true if something solid is between two points
function Kit.wall(a, b, ignore)
    local handle = StartExpensiveSynchronousShapeTestLosProbe(a.x, a.y, a.z, b.x, b.y, b.z, 1 + 16, ignore or 0, 4)
    local _, hit = GetShapeTestResult(handle)
    return hit == 1 or hit == true
end

function Kit.safe(at)
    for _, zone in ipairs(Config.Safe) do if #(at - zone.at) < zone.size then return true end end
    return false
end

function Kit.toast(text, kind)
    if not Bridge.notify(text, kind) then SendNUIMessage({ a = 'toast', text = text, kind = kind, time = 4000 }) end
end

-- sounds are played by the page from web/sounds, quieter the further away they are
function Kit.sound(name, at, volume, rate)
    if not Config.Sound.enabled then return end
    local far = #(at - GetFinalRenderedCamCoord())
    local v = volume * math.max(0.0, 1.0 - far / Config.Sound.range) ^ 1.6
    if v > 0.01 then SendNUIMessage({ a = 'hit', name = name, v = v * Config.Sound.volume, rate = rate or 1.0 }) end
end
