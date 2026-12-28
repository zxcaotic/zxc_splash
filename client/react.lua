-- What people do when the water hits them: duck, then shake it off. Moving ends it, and it never takes anybody out of something else.
React = {}
local DUCK = { male = 'amb@code_human_cower_stand@male@enter', female = 'amb@code_human_cower_stand@female@enter' }
local SHAKE = 'move_m@_idles@shake_off'
local ANIM = joaat('SCRIPT_TASK_PLAY_ANIM')
local UPPER = 16 + 32 -- only the arms and the head, on top of what the body does
local busy, last, playing = false, -1e9, nil
local off = GetResourceKvpString('reaction') == 'off'

function React.toggle()
    off = not off
    SetResourceKvp('reaction', off and 'off' or 'on')
    return not off
end

local function able(ped)
    if off or busy or not Config.Reaction.on then return false end
    if GetGameTimer() - last < Config.Reaction.pause * 1000 then return false end
    if IsEntityDead(ped) or IsPedInAnyVehicle(ped, false) or IsPedRagdoll(ped) or IsPedGettingUp(ped) or IsPedFalling(ped) or IsPedClimbing(ped) or IsPedJumping(ped) or IsPedSwimming(ped) then return false end
    if IsPedInCover(ped, false) or IsPedShooting(ped) or IsPedInMeleeCombat(ped) or (not Config.Reaction.armed and IsPedArmed(ped, 2 + 4)) then return false end
    if IsPedUsingAnyScenario(ped) or GetScriptTaskStatus(ped, ANIM) ~= 7 then return false end -- sitting, an emote, the animation of another script
    return Bridge.canReact()
end

local function moves() return math.abs(GetControlNormal(0, 30)) > 0.3 or math.abs(GetControlNormal(0, 31)) > 0.3 end

local function play(ped, dict, clip, seconds, flags, hold)
    TaskPlayAnim(ped, dict, clip, 8.0, -4.0, math.floor(seconds * 1000), flags, 0.0, false, false, false)
    playing = { dict, clip }
    local from = GetGameTimer()
    while GetGameTimer() - from < seconds * 1000 do
        Wait(0)
        if hold() then
            StopAnimTask(ped, dict, clip, -4.0)
            return false
        end
        if IsPedRagdoll(ped) or IsEntityDead(ped) or IsPedInAnyVehicle(ped, false) then return false end
    end
    return true
end

function React.me()
    local ped = PlayerPedId()
    if not able(ped) then return end
    busy, last = true, GetGameTimer()
    if Config.Reaction.camera > 0.0 then ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', Config.Reaction.camera + 0.0) end
    CreateThread(function()
        local duck, clip = IsPedMale(ped) and DUCK.male or DUCK.female, ('shakeoff_%d'):format(math.random(3))
        if Kit.dict(duck) and Kit.dict(SHAKE) then
            local from = GetGameTimer()
            local function hold() return GetGameTimer() - from > Config.Hold * 1000 and moves() end
            if IsPedStill(ped) then
                if play(ped, duck, 'enter', 1.0, 2, hold) then play(ped, SHAKE, clip, GetAnimDuration(SHAKE, clip), 0, hold) end
            else
                play(ped, duck, 'enter', 0.8, UPPER, function() return false end) -- on the way somewhere: the arms go up, the legs walk on
            end
        end
        RemoveAnimDict(duck); RemoveAnimDict(SHAKE)
        busy, playing = false, nil
    end)
end

-- People of the game. Everybody near hears them; the animation comes from the player whose computer moves them, and the game passes it on.
function React.npc(ped)
    if Config.People.swear then PlayPedAmbientSpeechNative(ped, 'GENERIC_INSULT_HIGH', 'SPEECH_PARAMS_FORCE') end
    if not NetworkHasControlOfEntity(ped) or IsPedInAnyVehicle(ped, false) or IsPedRagdoll(ped) then return end
    CreateThread(function()
        local clip = ('shakeoff_%d'):format(math.random(3))
        if Kit.dict(SHAKE) and DoesEntityExist(ped) then TaskPlayAnim(ped, SHAKE, clip, 8.0, -4.0, -1, UPPER, 0.0, false, false, false) end
        RemoveAnimDict(SHAKE)
    end)
end

function React.stop()
    if playing then StopAnimTask(PlayerPedId(), playing[1], playing[2], -4.0) end
end
