SkyText = {}

local URL = ('https://cfx-nui-%s/web/dist/index.html?dui=1'):format(cache.resource)
local WIDTH, HEIGHT = 1536, 768

local screens = {}

local function triangle(a, b, c, dict, ua, ub, uc)
    DrawSpritePoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, 255, 255, 255, 255, dict, 'text', ua.x, ua.y, 1.0, ub.x, ub.y, 1.0, uc.x, uc.y, 1.0)
end

local UV_TL, UV_TR, UV_BL, UV_BR = vec2(0.0, 0.0), vec2(1.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0)

local function upright(center, minDistance)
    local camera = GetFinalRenderedCamCoord()
    local offset = center.xy - camera.xy
    local distance = #offset
    local direction

    if distance < 10.0 then
        local heading = math.rad(GetFinalRenderedCamRot(2).z)
        direction = vec2(-math.sin(heading), math.cos(heading))
    else
        direction = offset / distance
    end

    if distance < minDistance then
        center = vec3(camera.x + direction.x * minDistance, camera.y + direction.y * minDistance, center.z)
    end

    return center, vec3(direction.y, -direction.x, 0.0), vec3(0.0, 0.0, 1.0)
end

function SkyText.prepare(id)
    local dict = ('npk_firework_text_%s'):format(id)
    local dui = CreateDui(URL, WIDTH, HEIGHT)

    screens[dict] = dui
    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(dict), 'text', GetDuiHandle(dui))

    return dict
end

function SkyText.destroy(dict)
    if dict and screens[dict] then
        DestroyDui(screens[dict])
        screens[dict] = nil
    end
end

function SkyText.show(dict, origin, text)
    local center, right, up = upright(origin, text.minDistance or 0.0)
    local x, y = right * (text.width * 0.5), up * (text.width * 0.5 * HEIGHT / WIDTH)
    local tl, tr, bl, br = center - x + y, center + x + y, center - x - y, center + x - y

    SendDuiMessage(screens[dict], json.encode({ action = 'text', lines = text.lines, colors = text.colors, duration = text.duration }))

    CreateThread(function()
        local ends = GetGameTimer() + text.duration + 200

        while GetGameTimer() < ends do
            triangle(tl, bl, br, dict, UV_TL, UV_BL, UV_BR)
            triangle(tl, br, tr, dict, UV_TL, UV_BR, UV_TR)
            triangle(tl, br, bl, dict, UV_TL, UV_BR, UV_BL)
            triangle(tl, tr, br, dict, UV_TL, UV_TR, UV_BR)
            Wait(0)
        end

        SkyText.destroy(dict)
    end)
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then
        return
    end

    for _, dui in pairs(screens) do
        DestroyDui(dui)
    end
end)
