local VISUALS = {}
local CARRIERS = {}
local RANGE = 150.0

local function rotation(rot)
    local x, y, z = math.rad(rot.x), math.rad(rot.y), math.rad(rot.z)
    local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)

    return vec3(cz * cy, sz * cy, -sy),
        vec3(cz * sy * sx - sz * cx, sz * sy * sx + cz * cx, cy * sx),
        vec3(cz * sy * cx + sz * sx, sz * sy * cx - cz * sx, cy * cx)
end

for name, firework in pairs(Config.Fireworks) do
    local visual = firework.visual

    if visual then
        local c1, c2, c3 = rotation(visual.rot or vec3(0.0, 0.0, 0.0))

        VISUALS[name] = {
            hash = joaat(visual.model),
            model = visual.model,
            scale = visual.scale or 1.0,
            offset = visual.offset or vec3(0.0, 0.0, 0.0),
            c1 = c1,
            c2 = c2,
            c3 = c3,
        }

        if firework.model then
            CARRIERS[joaat(firework.model)] = true
        end
    end
end

if not next(VISUALS) then
    return
end

CreateThread(function()
    for _, visual in pairs(VISUALS) do
        if IsModelInCdimage(visual.hash) then
            lib.requestModel(visual.model)
        else
            visual.invalid = true
        end
    end
end)

local carriers = {}
local clones = {}

local function tagCarrier(entity, name)
    if entity ~= 0 and name and VISUALS[name] and CARRIERS[GetEntityModel(entity)] then
        carriers[entity] = name
    end
end

AddStateBagChangeHandler('npkFirework', nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)

    if entity ~= 0 then
        tagCarrier(entity, value)
    end
end)

AddEventHandler('npk-firework:visual:carrier', tagCarrier)

CreateThread(function()
    while true do
        for _, object in ipairs(GetGamePool('CObject')) do
            if not carriers[object] and CARRIERS[GetEntityModel(object)] then
                tagCarrier(object, Entity(object).state.npkFirework)
            end
        end

        Wait(200)
    end
end)

local function follow(target, name)
    local visual = VISUALS[name]
    local entry = clones[target]

    if visual.invalid then
        return
    end

    SetEntityLocallyInvisible(target)

    if entry and entry.name ~= name then
        DeleteEntity(entry.clone)
        entry = nil
    end

    if not entry then
        if not HasModelLoaded(visual.hash) then
            RequestModel(visual.hash)
            return
        end

        local clone = CreateObject(visual.hash, 0.0, 0.0, 0.0, false, false, false)

        SetEntityCollision(clone, false, false)
        FreezeEntityPosition(clone, true)
        entry = { clone = clone, name = name }
        clones[target] = entry
    end

    local forward, right, up, position = GetEntityMatrix(target)
    local s, c1, c2, c3, offset = visual.scale, visual.c1, visual.c2, visual.c3, visual.offset
    local axisX = (right * c1.x + forward * c1.y + up * c1.z) * s
    local axisY = (right * c2.x + forward * c2.y + up * c2.z) * s
    local axisZ = (right * c3.x + forward * c3.y + up * c3.z) * s
    local at = position + right * offset.x + forward * offset.y + up * offset.z

    SetEntityMatrix(entry.clone, axisY.x, axisY.y, axisY.z, axisX.x, axisX.y, axisX.z, axisZ.x, axisZ.y, axisZ.z, at.x, at.y, at.z)
end

CreateThread(function()
    while true do
        local active = {}
        local origin = GetEntityCoords(cache.ped)

        for _, player in ipairs(GetActivePlayers()) do
            local name = Player(GetPlayerServerId(player)).state.npkFirework

            if name and VISUALS[name] then
                local ped = GetPlayerPed(player)
                local weapon = GetCurrentPedWeaponEntityIndex(ped)

                if weapon ~= 0 and #(GetEntityCoords(ped) - origin) <= RANGE then
                    active[weapon] = name
                end
            end
        end

        for entity, name in pairs(carriers) do
            if DoesEntityExist(entity) then
                active[entity] = name
            else
                carriers[entity] = nil
            end
        end

        for target, name in pairs(active) do
            follow(target, name)
        end

        for target, entry in pairs(clones) do
            if not active[target] then
                DeleteEntity(entry.clone)
                clones[target] = nil
            end
        end

        Wait(next(active) and 0 or 100)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then
        return
    end

    for _, entry in pairs(clones) do
        DeleteEntity(entry.clone)
    end

    LocalPlayer.state:set('npkFirework', nil, true)
end)
