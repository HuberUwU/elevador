-- NUI: reproducir sonido
RegisterNUICallback('playSound', function(data, cb)
    if not data or not data.set or not data.name then
        if cb then cb(false) end
        return
    end

    if not data.loop then
        -- Reproducción simple (sin loop)
        PlaySoundFrontend(-1, data.set, data.name, true)
    else
        -- Reproducción usando un id de sonido y liberándolo después
        CreateThread(function()
            local soundId = GetSoundId()
            PlaySoundFrontend(soundId, data.set, data.name, true)
            Wait(10)
            StopSound(soundId)
            ReleaseSoundId(soundId)
        end)
    end

    if cb then cb(true) end
end)

-- NUI: clic en un item de RageUI
RegisterNUICallback('rageui:click', function(data, cb)
    local menu = RageUI and RageUI.CurrentMenu
    local uuid = data and data.item and data.item.uuid

    if not menu or not uuid then
        if cb then cb(false) end
        return
    end

    for _, item in pairs(menu.Items or {}) do
        if item.uuid == uuid and item.Trigger then
            item:Trigger('click', data.item)
            break
        end
    end

    if cb then cb(true) end
end)

-- NUI: cambio en un item de RageUI (por ejemplo, lista/slider)
RegisterNUICallback('rageui:change', function(data, cb)
    local menu = RageUI and RageUI.CurrentMenu
    local uuid = data and data.item and data.item.uuid

    if not menu or not uuid then
        if cb then cb(false) end
        return
    end

    for _, item in pairs(menu.Items or {}) do
        if item.uuid == uuid and item.Trigger then
            local current = data.item.options and data.item.options.current
            item:Trigger('change', current)
            break
        end
    end

    if cb then cb(true) end
end)

-- NUI: atrás en RageUI
RegisterNUICallback('rageui:back', function(_, cb)
    if not (RageUI and RageUI.CurrentMenu) then
        if cb then cb(false) end
        return
    end

    if #RageUI.OpenedMenus <= 1 then
        RageUI.OpenedMenus = {}
        RageUI:Close()
    else
        RageUI:Back()
    end

    if cb then cb(true) end
end)

