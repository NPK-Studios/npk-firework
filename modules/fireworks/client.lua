lib.locale(Config.Language)

local PROJECTILE = `w_am_flare`
local TARGETS = { 'npk-firework:ignite', 'npk-firework:pickup' }

local busy = false
local props = {}
local placed = {}
local watching

local function notify(key, kind)
    Bridge.Notify.showNotify(locale(key), kind or 'error')
end

local function ground(coords)
    local found, z = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 1.5, false)
    return vec3(coords.x, coords.y, found and z or coords.z)
end

local function spread(radius)
    return (math.random() * 2.0 - 1.0) * radius
end

local function spawnProp(model, coords)
    local hash = lib.requestModel(model)
    local prop = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)

    SetModelAsNoLongerNeeded(hash)
    PlaceObjectOnGroundProperly(prop)
    SetEntityRotation(prop, 0.0, 0.0, 0.0, 2, false)
    FreezeEntityPosition(prop, true)
    props[prop] = true

    return prop
end

local function deleteProp(prop)
    if prop and props[prop] then
        props[prop] = nil
        DeleteEntity(prop)
    end
end

local function particle(effect, coords, scale)
    lib.requestNamedPtfxAsset(effect.asset)
    UseParticleFxAssetNextCall(effect.asset)

    local color = effect.colors and effect.colors[math.random(#effect.colors)]

    if color then
        SetParticleFxNonLoopedColour(color[1] / 255, color[2] / 255, color[3] / 255)
    end

    StartParticleFxNonLoopedAtCoord(effect.names[math.random(#effect.names)], coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, scale or effect.scale or 1.0, false, false, false)
end

local function bang(owner, coords, explosion)
    if owner and explosion then
        AddOwnedExplosion(cache.ped, coords.x, coords.y, coords.z, explosion.type, explosion.damage or 0.0, explosion.audible ~= false, explosion.invisible ~= false, explosion.shake or 0.0)
    end
end

local function playSound(sound, coords)
    local distance = #(GetEntityCoords(cache.ped) - coords)

    if distance > sound.range then
        return
    end

    local volume = sound.volume * (1.0 - distance / sound.range) ^ 2

    SetTimeout(math.floor(distance / 343.0 * 1000), function()
        SendNUIMessage({ action = 'sound', file = sound.files[math.random(#sound.files)], volume = volume })
    end)
end

local function burnFuse(data, firework, prop)
    local offset, fuseFx = firework.fuseOffset, Config.FuseFx
    local fx

    if offset and fuseFx then
        lib.requestNamedPtfxAsset(fuseFx.asset)
        UseParticleFxAssetNextCall(fuseFx.asset)
        fx = StartParticleFxLoopedOnEntity(fuseFx.name, prop, offset.x, offset.y, offset.z, 0.0, 0.0, 0.0, fuseFx.scale or 1.0, false, false, false)
    end

    local sound = Config.FuseSound
    local ends = GetGameTimer() + firework.fuse

    if offset and sound then
        local at = GetOffsetFromEntityInWorldCoords(prop, offset.x, offset.y, offset.z)

        lib.requestNamedPtfxAsset(sound.asset)

        while GetGameTimer() < ends do
            UseParticleFxAssetNextCall(sound.asset)
            SetParticleFxNonLoopedAlpha(0.0)
            StartParticleFxNonLoopedAtCoord(sound.name, at.x, at.y, at.z, 0.0, 0.0, 0.0, 1.0, false, false, false)
            Wait(math.min(sound.interval, math.max(ends - GetGameTimer(), 0)))
        end
    else
        Wait(firework.fuse)
    end

    if fx then
        StopParticleFxLooped(fx, false)
    end
end

local function nearMe(coords, radius)
    return radius and #(GetEntityCoords(cache.ped) - coords) <= radius
end

local function standingOn(ped, coords, radius)
    if not radius or IsPedInAnyVehicle(ped, false) or IsPedDeadOrDying(ped, true) then
        return false
    end

    local offset = GetEntityCoords(ped) - coords

    return #(offset.xy) <= radius and offset.z >= -0.5 and offset.z <= 2.2
end

local function anyoneOn(coords, radius)
    if not radius then
        return false
    end

    for _, ped in ipairs(GetGamePool('CPed')) do
        if standingOn(ped, coords, radius) then
            return true
        end
    end

    return false
end

local function killOn(coords, radius)
    if not standingOn(cache.ped, coords, radius) or GetPlayerInvincible(cache.playerId) then
        return false
    end

    SetEntityHealth(cache.ped, 0)

    return true
end

local burningUntil = 0

local function burn(duration)
    local ped = cache.ped

    burningUntil = math.max(burningUntil, GetGameTimer() + duration)

    if IsEntityOnFire(ped) then
        return
    end

    StartEntityFire(ped)

    CreateThread(function()
        while GetGameTimer() < burningUntil do
            Wait(250)
        end

        StopEntityFire(ped)
    end)
end

local function hurt(firework, coords)
    if not firework.hurt or not nearMe(coords, firework.hurt.radius) then
        return
    end

    ApplyDamageToPed(cache.ped, firework.hurt.amount, false)

    if firework.hurt.burn and not IsPedSwimming(cache.ped) then
        burn(firework.hurt.burn)
    end
end

local function moveProp(prop, from, to, duration)
    local began = GetGameTimer()

    while true do
        local t = (GetGameTimer() - began) / duration

        if t >= 1.0 then
            break
        end

        SetEntityCoordsNoOffset(prop, from + (to - from) * t, false, false, false)
        Wait(0)
    end
end

local function shot(trail, from, to, duration)
    if not trail then
        return Wait(duration)
    end

    lib.requestNamedPtfxAsset(trail.asset)
    UseParticleFxAssetNextCall(trail.asset)

    local fx = StartParticleFxLoopedAtCoord(trail.name, from.x, from.y, from.z, 0.0, 0.0, 0.0, trail.scale or 1.0, false, false, false, false)
    local began = GetGameTimer()

    while true do
        local t = (GetGameTimer() - began) / duration

        if t >= 1.0 then
            break
        end

        local at = from + (to - from) * t
        SetParticleFxLoopedOffsets(fx, at.x, at.y, at.z, 0.0, 0.0, 0.0)
        Wait(0)
    end

    StopParticleFxLooped(fx, false)
end

local PLAY = {}

function PLAY.grenade(data, firework, owner)
    if firework.burst then
        particle(firework.burst, data.to + vec3(0.0, 0.0, 0.2))
    end

    bang(owner, data.to, firework.explosion)

    if firework.sound then
        playSound(firework.sound, data.to)
    end

    if firework.shake and nearMe(data.to, firework.shake.radius) then
        ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', firework.shake.amplitude)
    end

    if firework.ragdoll and not cache.vehicle and nearMe(data.to, firework.ragdoll.radius) then
        SetPedToRagdoll(cache.ped, firework.ragdoll.time, firework.ragdoll.time, 0, false, false, false)
    end

    if killOn(data.to, firework.killRadius) then
        return
    end

    if firework.damage and nearMe(data.to, firework.damage.radius) then
        ApplyDamageToPed(cache.ped, firework.damage.amount, false)
    end
end

local function directHit(firework, owner, base)
    if not anyoneOn(base, firework.killRadius) then
        return false
    end

    local at = base + vec3(0.0, 0.0, 0.8)

    particle(firework.burst, at)
    bang(owner, at, firework.directExplosion)
    killOn(base, firework.killRadius)

    return true
end

function PLAY.rocket(data, firework, owner, prop)
    local screen = firework.text and SkyText.prepare(data.id)

    burnFuse(data, firework, prop)

    local start = GetEntityCoords(prop)
    local top = start + vec3(spread(3.0), spread(3.0), firework.height)
    local trail

    if directHit(firework, owner, start) then
        SkyText.destroy(screen)
        deleteProp(prop)

        for _ = 2, firework.bursts or 1 do
            Wait(firework.burstInterval or 300)
            particle(firework.burst, start + vec3(spread(1.5), spread(1.5), 1.0))
        end

        return
    end

    hurt(firework, start)

    if firework.trail then
        lib.requestNamedPtfxAsset(firework.trail.asset)
        UseParticleFxAssetNextCall(firework.trail.asset)
        trail = StartParticleFxLoopedOnEntity(firework.trail.name, prop, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, firework.trail.scale or 1.0, false, false, false)
    end

    moveProp(prop, start, top, firework.flight)

    if trail then
        StopParticleFxLooped(trail, false)
    end

    deleteProp(prop)

    if screen then
        SkyText.show(screen, top, firework.text)
    end

    for i = 1, firework.bursts or 1 do
        local at = i == 1 and top or top + vec3(spread(8.0), spread(8.0), spread(5.0))

        particle(firework.burst, at)
        bang(owner, at, firework.explosion)
        Wait(firework.burstInterval or 300)
    end
end

function PLAY.battery(data, firework, owner, prop)
    burnFuse(data, firework, prop)

    local base = GetEntityCoords(prop)
    local exploded = false

    for _ = 1, firework.shots do
        if firework.launch then
            particle(firework.launch, base)
        end

        if not exploded and directHit(firework, owner, base) then
            exploded = true
        else
            hurt(firework, base)

            local at = base + vec3(spread(firework.spread), spread(firework.spread), firework.height + math.random() * (firework.heightVariance or 0.0))

            CreateThread(function()
                shot(firework.trail, base, at, firework.rise)
                particle(firework.burst, at)
                bang(owner, at, firework.explosion)
            end)
        end

        Wait(firework.interval)
    end

    Wait(firework.rise + 1000)

    if firework.finale then
        local at = base + vec3(0.0, 0.0, firework.height + (firework.heightVariance or 0.0) * 0.5)

        particle(firework.finale, at)
        bang(owner, at, firework.explosion)
    end

    Wait(1000)
    deleteProp(prop)
end

function PLAY.fountain(data, firework, owner, prop)
    burnFuse(data, firework, prop)

    local base = GetEntityCoords(prop)
    local ends = GetGameTimer() + firework.duration

    while GetGameTimer() < ends do
        particle(firework.effect, base)
        hurt(firework, base)
        Wait(firework.interval)
    end

    Wait(firework.linger or 0)
    deleteProp(prop)
end

local function progress(anim, label, prop)
    return Bridge.Progress.Start({
        duration = anim.duration,
        label = locale(label),
        canCancel = true,
        anim = { dict = anim.dict, clip = anim.clip, flag = anim.flag },
        prop = prop,
        disable = { move = true, car = true, combat = true },
    })
end

local function request(name, ...)
    local result = Bridge.Callback.await(name, ...)

    if result ~= true then
        notify('notify.' .. (result or 'failed'))
    end

    return result == true
end

local function ignite(id)
    if busy then
        return
    end

    if (Bridge.Inventory.getItemCount(Config.Lighter.item) or 0) < 1 then
        return notify('notify.no_lighter')
    end

    busy = true

    if progress(Config.Anim.light, 'progress.light', Config.Lighter.prop) and request('npk-firework:fireworks:ignite', id) then
        notify('notify.step_back', 'warning')
    end

    busy = false
end

local function addPlaced(id, name, to)
    local firework = Config.Fireworks[name]

    if not firework or not firework.prop or placed[id] then
        return
    end

    local prop = spawnProp(firework.prop, to)
    placed[id] = prop

    Bridge.Target.addLocalEntity(prop, {
        {
            name = TARGETS[1],
            label = locale('target.ignite'),
            icon = 'fa-solid fa-fire',
            distance = 2.0,
            onSelect = function() ignite(id) end,
        },
        {
            name = TARGETS[2],
            label = locale('target.pickup'),
            icon = 'fa-solid fa-hand',
            distance = 2.0,
            onSelect = function() request('npk-firework:fireworks:pickup', id) end,
        },
    })
end

local function takePlaced(id)
    local prop = placed[id]
    placed[id] = nil

    if prop then
        Bridge.Target.removeLocalEntity(prop, TARGETS)
    end

    return prop
end

RegisterNetEvent('npk-firework:fireworks:placed', addPlaced)

RegisterNetEvent('npk-firework:fireworks:removed', function(id)
    deleteProp(takePlaced(id))
end)

RegisterNetEvent('npk-firework:fireworks:play', function(data)
    local firework = Config.Fireworks[data.name]

    if not firework or not PLAY[firework.type] then
        return
    end

    local prop = takePlaced(data.id)

    if not prop and firework.prop then
        prop = spawnProp(firework.prop, data.to)
    end

    PLAY[firework.type](data, firework, data.owner == cache.serverId, prop)
end)

CreateThread(function()
    for _, entry in ipairs(Bridge.Callback.await('npk-firework:fireworks:list') or {}) do
        addPlaced(entry.id, entry.name, entry.to)
    end
end)

RegisterNetEvent('npk-firework:fireworks:use', function(name)
    local firework = Config.Fireworks[name]

    if not firework or busy then
        return
    end

    if cache.vehicle then
        return notify('notify.vehicle')
    end

    if IsEntityDead(cache.ped) or IsPedSwimming(cache.ped) or IsPedFalling(cache.ped) or IsPedCuffed(cache.ped) then
        return notify('notify.cant')
    end

    if GetInteriorFromEntity(cache.ped) ~= 0 then
        return notify('notify.indoor')
    end

    busy = true

    local spot = ground(GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 0.9, 0.0))

    if progress(Config.Anim.place, 'progress.place') then
        request('npk-firework:fireworks:place', name, spot)
    end

    busy = false
end)

local function snuffHand()
    local weapon = GetCurrentPedWeaponEntityIndex(cache.ped)

    if weapon == 0 then
        return
    end

    local coords = GetEntityCoords(weapon)

    RemoveParticleFxFromEntity(weapon)
    RemoveParticleFxInRange(coords.x, coords.y, coords.z, 0.5)
end

local function findProjectile()
    for _, entry in ipairs(lib.getNearbyObjects(GetEntityCoords(cache.ped), 25.0)) do
        local object = entry.object

        if not props[object] and GetEntityModel(object) == PROJECTILE and not IsEntityAttached(object) then
            return object
        end
    end
end

local function track(name, firework)
    local deadline = GetGameTimer() + 15000
    local projectile

    while not projectile and GetGameTimer() < deadline do
        snuffHand()
        projectile = findProjectile()
        Wait(0)
    end

    if not projectile then
        return
    end

    local coords = GetEntityCoords(projectile)
    local velocity = GetEntityVelocity(projectile)
    local rotation = GetEntityRotation(projectile, 2)
    local model = lib.requestModel(firework.model)

    SetEntityAsMissionEntity(projectile, true, true)
    DeleteEntity(projectile)
    RemoveAllProjectilesOfType(`WEAPON_FLARE`, false)

    projectile = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityRotation(projectile, rotation.x, rotation.y, rotation.z, 2, false)
    SetEntityNoCollisionEntity(projectile, cache.ped, false)
    ActivatePhysics(projectile)
    SetEntityVelocity(projectile, velocity.x, velocity.y, velocity.z)
    props[projectile] = true
    Entity(projectile).state:set('npkFirework', name, true)
    TriggerEvent('npk-firework:visual:carrier', projectile, name)

    local ends = GetGameTimer() + firework.fuse
    local grounded, resting = false, false
    local still = 0

    Wait(150)

    while GetGameTimer() < ends and DoesEntityExist(projectile) do
        if not grounded and HasEntityCollidedWithAnything(projectile) and GetEntityHeightAboveGround(projectile) < 0.5 then
            grounded = true
        end

        if grounded and not resting and GetEntityHeightAboveGround(projectile) < 0.25 then
            local velocity = GetEntityVelocity(projectile)

            SetEntityVelocity(projectile, velocity.x * 0.95, velocity.y * 0.95, velocity.z)

            still = GetEntitySpeed(projectile) < 0.1 and still + 1 or 0

            if still >= 15 then
                resting = true
                FreezeEntityPosition(projectile, true)
            end
        end

        Wait(0)
    end

    if not DoesEntityExist(projectile) then
        props[projectile] = nil
        return
    end

    coords = GetEntityCoords(projectile)
    deleteProp(projectile)
    Bridge.Callback.await('npk-firework:fireworks:bang', name, coords)
end

AddEventHandler('ox_inventory:currentWeapon', function(weapon)
    local name = weapon and weapon.name
    local firework = name and Config.Fireworks[name]
    local grenade = firework and firework.type == 'grenade' and name or nil

    if grenade and watching == grenade then
        return
    end

    watching = grenade
    LocalPlayer.state:set('npkFirework', grenade, true)

    if not watching then
        return
    end

    CreateThread(function()
        while watching == name do
            snuffHand()

            if IsControlJustPressed(0, 24) or IsDisabledControlJustPressed(0, 24) then
                TriggerServerEvent('npk-firework:fireworks:arm', name)
                track(name, firework)
                return
            end

            Wait(0)
        end
    end)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then
        return
    end

    for prop in pairs(props) do
        DeleteEntity(prop)
    end
end)
