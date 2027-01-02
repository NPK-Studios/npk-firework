lib.locale(Config.Language)

local cooldowns = {}
local armed = {}
local placed = {}
local nextId = 0

local function playerCoords(source)
    return GetEntityCoords(GetPlayerPed(source))
end

local function broadcast(data)
    for _, player in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(player)

        if ped ~= 0 and #(GetEntityCoords(ped) - data.to) <= Config.SyncRange then
            TriggerClientEvent('npk-firework:fireworks:play', tonumber(player), data)
        elseif Config.Fireworks[data.name].prop then
            TriggerClientEvent('npk-firework:fireworks:removed', tonumber(player), data.id)
        end
    end
end

local function onCooldown(source)
    local now = GetGameTimer()

    if (cooldowns[source] or 0) > now then
        return true
    end

    cooldowns[source] = now + Config.Cooldown
    return false
end

local function removePlaced(id)
    placed[id] = nil
    TriggerClientEvent('npk-firework:fireworks:removed', -1, id)
end

for name, firework in pairs(Config.Fireworks) do
    if firework.type ~= 'grenade' then
        Bridge.Framework.registerItem(name, function(source)
            TriggerClientEvent('npk-firework:fireworks:use', source, name)
        end)
    end
end

Bridge.Callback.register('npk-firework:fireworks:place', function(source, name, to)
    local firework = Config.Fireworks[name]

    if not firework or firework.type == 'grenade' or type(to) ~= 'vector3' or #(playerCoords(source) - to) > 4.0 then
        return 'failed'
    end

    if onCooldown(source) then
        return 'cooldown'
    end

    if (Bridge.Inventory.getItemCount(source, name) or 0) < 1 or Bridge.Inventory.removeItem(source, name, 1) == false then
        return 'no_item'
    end

    nextId = nextId + 1
    placed[nextId] = { name = name, to = to, expires = GetGameTimer() + Config.PlacedTimeout }
    TriggerClientEvent('npk-firework:fireworks:placed', -1, nextId, name, to)

    return true
end)

Bridge.Callback.register('npk-firework:fireworks:list', function()
    local list = {}

    for id, entry in pairs(placed) do
        list[#list + 1] = { id = id, name = entry.name, to = entry.to }
    end

    return list
end)

Bridge.Callback.register('npk-firework:fireworks:ignite', function(source, id)
    local entry = placed[id]

    if not entry or #(playerCoords(source) - entry.to) > 3.0 then
        return 'failed'
    end

    if (Bridge.Inventory.getItemCount(source, Config.Lighter.item) or 0) < 1 then
        return 'no_lighter'
    end

    placed[id] = nil
    broadcast({ id = id, name = entry.name, to = entry.to, owner = source })

    return true
end)

Bridge.Callback.register('npk-firework:fireworks:pickup', function(source, id)
    local entry = placed[id]

    if not entry or #(playerCoords(source) - entry.to) > 3.0 then
        return 'failed'
    end

    if not Bridge.Inventory.canCarryItem(source, entry.name, 1) then
        return 'no_space'
    end

    removePlaced(id)
    Bridge.Inventory.addItem(source, entry.name, 1)

    return true
end)

RegisterNetEvent('npk-firework:fireworks:arm', function(name)
    local source = source
    local firework = Config.Fireworks[name]
    local weapon = exports.ox_inventory:GetCurrentWeapon(source)

    if not firework or firework.type ~= 'grenade' or not weapon or weapon.name ~= name then
        return
    end

    armed[source] = armed[source] or {}

    if #armed[source] < 3 then
        table.insert(armed[source], { name = name, expires = GetGameTimer() + firework.fuse + 20000 })
    end
end)

Bridge.Callback.register('npk-firework:fireworks:bang', function(source, name, to)
    local tokens = armed[source] or {}
    local now = GetGameTimer()
    local found

    for i = #tokens, 1, -1 do
        if tokens[i].expires < now then
            table.remove(tokens, i)
        elseif not found and tokens[i].name == name then
            found = table.remove(tokens, i)
        end
    end

    if not found or type(to) ~= 'vector3' or #(playerCoords(source) - to) > 80.0 then
        return false
    end

    nextId = nextId + 1
    broadcast({ id = nextId, name = name, to = to, owner = source })

    return true
end)

CreateThread(function()
    while true do
        Wait(30000)

        local now = GetGameTimer()

        for id, entry in pairs(placed) do
            if entry.expires < now then
                removePlaced(id)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    cooldowns[source] = nil
    armed[source] = nil
end)
