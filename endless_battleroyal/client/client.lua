local inBr = false
local currentRadius = 1500.0
local currentCenter = nil
local currentDamage = 4
local radiusBlip = nil
local airdropBlip = nil
local spawnedCrates = {}
local crateEntities = {}
local emptyCrates = {}
local airdropEntity = nil
local airdropFlareEntity = nil
local isAirdropEmpty = false
local isSpectating = false
local spectateTargetIndex = 1
local alivePlayersList = {}
local alivePlayersCount = 0
local spectateThreadActive = false
local shrinkTimer = 0
local deathDrops = {}
local isShrinking = false


local drawThreadActive = false
local borderDamageThreadActive = false
local deathCheckThreadActive = false


RegisterNetEvent('endlessbtroyal:openSetupMenu', function()
    OpenSetupMenu()
end)

function OpenSetupMenu()
    local players = lib.getNearbyPlayers(GetEntityCoords(PlayerPedId()), 50.0, false)

    local nearbyElements = {}
    
    table.insert(nearbyElements, {
        title = _L('btn_back'),
        icon = 'fas fa-arrow-left',
        onSelect = function() OpenSetupMenu() end
    })

    table.insert(nearbyElements, {
        title = _L('invite_nearby_all'),
        icon = 'fas fa-users',
        onSelect = function()
            local ids = {}
            for _, p in ipairs(players) do
                table.insert(ids, GetPlayerServerId(p.id))
            end
            if #ids > 0 then
                TriggerServerEvent('endlessbtroyal:invitePlayersArray', ids)
            else
                SendNotificationClient(_L('info_title'), _L('br_list_empty'), 'info')
            end
            OpenSetupMenu()
        end
    })

    if #players == 0 then
        table.insert(nearbyElements, {
            title = _L('br_list_empty'),
            icon = 'fas fa-times'
        })
    else
        for _, p in ipairs(players) do
            local sId = GetPlayerServerId(p.id)
            local pName = GetPlayerName(p.id) or "Nieznany"
            table.insert(nearbyElements, {
                title = pName .. ' (ID: ' .. sId .. ')',
                icon = 'fas fa-user',
                description = _L('invite_player') .. sId,
                onSelect = function()
                    TriggerServerEvent('endlessbtroyal:invitePlayer', sId)
                    OpenSetupMenu()
                end
            })
        end
    end

    lib.registerContext({
        id = 'br_nearby_menu',
        title = _L('nearby_players_title'),
        options = nearbyElements
    })

    local elements = {}

    table.insert(elements, {
        title = _L('start_btn'),
        icon = 'fas fa-play',
        iconColor = 'green',
        onSelect = function()
            TriggerServerEvent('endlessbtroyal:startFromSetup')
        end
    })

    table.insert(elements, {
        title = _L('cancel_btn'),
        icon = 'fas fa-times',
        iconColor = 'red',
        onSelect = function()
            TriggerServerEvent('endlessbtroyal:cancelSetup')
        end
    })

    table.insert(elements, {
        title = _L('accepted_list'),
        icon = 'fas fa-list',
        onSelect = function()
            local accepted = lib.callback.await('endlessbtroyal:getAcceptedPlayers', 100)
            ShowAcceptedMenu(accepted)
        end
    })

    table.insert(elements, {
        title = _L('nearby_players_title'),
        icon = 'fas fa-street-view',
        menu = 'br_nearby_menu'
    })

    table.insert(elements, {
        title = _L('invite_all'),
        icon = 'fas fa-globe',
        onSelect = function()
            local allActive = GetActivePlayers()
            local ids = {}
            for _, p in ipairs(allActive) do
                local sId = GetPlayerServerId(p)
                if p ~= PlayerId() then
                    table.insert(ids, sId)
                end
            end
            TriggerServerEvent('endlessbtroyal:invitePlayersArray', ids)
            OpenSetupMenu()
        end
    })

    lib.registerContext({
        id = 'br_setup_menu',
        title = _L('setup_menu_title'),
        options = elements
    })
    lib.showContext('br_setup_menu')
end

function ShowAcceptedMenu(acceptedIds)
    local elements = {}
    table.insert(elements, {
        title = _L('btn_back'),
        icon = 'fas fa-arrow-left',
        onSelect = function() OpenSetupMenu() end
    })

    if #acceptedIds == 0 then
        table.insert(elements, {
            title = _L('br_list_empty'),
            icon = 'fas fa-times'
        })
    else
        for _, id in ipairs(acceptedIds) do
            table.insert(elements, {
                title = 'Gracz ID: ' .. id,
                icon = 'fas fa-check',
                iconColor = 'green'
            })
        end
    end

    lib.registerContext({
        id = 'br_accepted_menu',
        title = _L('accepted_list'),
        options = elements
    })
    lib.showContext('br_accepted_menu')
end

RegisterNetEvent('endlessbtroyal:showInvite', function()
    local alert = lib.alertDialog({
        header = _L('invite_title'),
        content = _L('invite_desc'),
        centered = true,
        cancel = true
    })

    if alert == 'confirm' then
        TriggerServerEvent('endlessbtroyal:acceptInvite')
    else
        SendNotificationClient(_L('info_title'), _L('invite_declined'), 'error')
    end
end)

RegisterNetEvent('endlessbtroyal:startZoneTimer', function(timeSeconds)
    shrinkTimer = timeSeconds
end)

RegisterNetEvent('endlessbtroyal:syncCratesState', function(data)
    emptyCrates = data.crates
    isAirdropEmpty = data.airdrop
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if inBr and shrinkTimer > 0 then
            shrinkTimer = shrinkTimer - 1
            UpdateAliveHUD()
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if inBr and not isSpectating then
            DisableControlAction(0, 245, true)
            DisableControlAction(0, 246, true)
        else
            Citizen.Wait(1000)
        end
    end
end)

Citizen.CreateThread(function()
    SetEntityDrawOutlineColor(255, 215, 0, 255)
    while true do
        Citizen.Wait(500)
        local pedCoords = GetEntityCoords(PlayerPedId())
        
        if inBr then
            for i, crate in pairs(crateEntities) do
                if DoesEntityExist(crate) then
                    if emptyCrates[i] then
                        SetEntityDrawOutline(crate, false)
                    else
                        local dist = #(pedCoords - GetEntityCoords(crate))
                        if dist <= 40.0 then
                            SetEntityDrawOutline(crate, true)
                        else
                            SetEntityDrawOutline(crate, false)
                        end
                    end
                end
            end
        end
        
        if airdropEntity and DoesEntityExist(airdropEntity) then
            if isAirdropEmpty then
                SetEntityDrawOutline(airdropEntity, false)
            else
                SetEntityDrawOutline(airdropEntity, true)
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        if airdropEntity and DoesEntityExist(airdropEntity) and not isAirdropEmpty then
            sleep = 0
            local aCoords = GetEntityCoords(airdropEntity)
            DrawMarker(1, aCoords.x, aCoords.y, aCoords.z - 5.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 5.0, 5.0, 5000.0, 150, 0, 255, 150, false, false, 2, false, nil, nil, false)
        end
        Citizen.Wait(sleep)
    end
end)

function UpdateAliveHUD()
    if inBr then
        local min = math.floor(shrinkTimer / 60)
        local sec = shrinkTimer % 60
        local timeStr = string.format("%02d:%02d", min, sec)
        
        local text = ''
        if isSpectating then
            text = _L('spectator_ui') .. alivePlayersCount .. '\n' .. _L('zone_timer') .. timeStr .. '\n[H] Lista graczy'
        else
            text = _L('alive_ui') .. alivePlayersCount .. '\n' .. _L('zone_timer') .. timeStr
        end
        
        lib.showTextUI(text, { position = 'top-center' })
    else
        lib.hideTextUI()
    end
end

RegisterNetEvent('endlessbtroyal:showPlayerList', function(players)
    local elements = {}

    if #players == 0 then
        table.insert(elements, {
            title = _L('br_list_empty'),
            icon = 'fas fa-users-slash'
        })
    else
        for i, p in ipairs(players) do
            table.insert(elements, {
                title = _L('br_list_player') .. p.name .. ' (ID: ' .. p.id .. ')',
                icon = 'fas fa-user'
            })
        end
    end

    lib.registerContext({
        id = 'br_player_list',
        title = _L('br_list_title'),
        options = elements
    })

    lib.showContext('br_player_list')
end)

RegisterNetEvent('endlessbtroyal:updateAliveCount', function(count)
    alivePlayersCount = count
    UpdateAliveHUD()
end)

RegisterNetEvent('endlessbtroyal:killfeed', function(count)
    alivePlayersCount = count
    if inBr then
        SendNotificationClient(_L('kill_title'), _L('killfeed_msg') .. count, 'info')
        UpdateAliveHUD()
    end
end)

RegisterNetEvent('endlessbtroyal:spawnDeathDrop', function(dropId, coords)
    local model = `prop_cs_heist_bag_02`
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    local bag = CreateObject(model, coords.x, coords.y, coords.z - 0.85, false, false, false)
    SetEntityCoords(bag, coords.x, coords.y, coords.z - 0.85, false, false, false, false)
    FreezeEntityPosition(bag, true)
    
    table.insert(deathDrops, bag)
    
    exports.ox_target:addLocalEntity(bag, {
        {
            name = dropId,
            icon = 'fas fa-box-open',
            label = 'Przeszukaj łup gracza',
            onSelect = function()
                exports.ox_inventory:openInventory('stash', dropId)
            end,
            distance = 2.0
        }
    })
end)

RegisterNetEvent('endlessbtroyal:spawnAirdrop', function(dropX, dropY)
    SendNotificationClient('Info', 'Zrzut zaopatrzenia Battle Royale wylądował!', 'info')

    local modelHash = type(Config.CrateModel) == 'string' and GetHashKey(Config.CrateModel) or Config.CrateModel
    RequestModel(modelHash)
    
    local timeout = 500
    while not HasModelLoaded(modelHash) and timeout > 0 do 
        Wait(10) 
        timeout = timeout - 1 
    end

    local initialZ = Config.CayoCenter.z + 10.0
    local airdrop = CreateObject(modelHash, dropX, dropY, initialZ, false, false, false)
    FreezeEntityPosition(airdrop, true)
    SetEntityCollision(airdrop, false, false)

    airdropEntity = airdrop
    table.insert(spawnedCrates, airdrop)

    local flareModel = `weapon_flare`
    RequestModel(flareModel)
    timeout = 500
    while not HasModelLoaded(flareModel) and timeout > 0 do 
        Wait(10) 
        timeout = timeout - 1 
    end
    
    if HasModelLoaded(flareModel) then
        local flare = CreateObject(flareModel, dropX, dropY, initialZ, false, false, false)
        AttachEntityToEntity(flare, airdrop, 0, 0.0, 0.0, 0.5, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
        airdropFlareEntity = flare
        table.insert(spawnedCrates, flare)
    end

    RegisterCrateTarget(airdrop, 'br_airdrop', 99)

    airdropBlip = AddBlipForCoord(dropX, dropY, initialZ)
    SetBlipSprite(airdropBlip, 306)
    SetBlipColour(airdropBlip, 5)
    SetBlipScale(airdropBlip, 1.2)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Zrzut zaopatrzenia")
    EndTextCommandSetBlipName(airdropBlip)

    Citizen.CreateThread(function()
        local placed = false
        while inBr and not placed do
            Citizen.Wait(1000)
            if DoesEntityExist(airdrop) then
                local pCoords = GetEntityCoords(PlayerPedId())
                local dist = #(vector2(pCoords.x, pCoords.y) - vector2(dropX, dropY))
                
                if dist < 250.0 then
                    RequestCollisionAtCoord(dropX, dropY, pCoords.z)
                    Citizen.Wait(500)
                    local found, groundZ = GetGroundZFor_3dCoord(dropX, dropY, 1000.0, 0)
                    if found then
                        SetEntityCoords(airdrop, dropX, dropY, groundZ, false, false, false, false)
                        PlaceObjectOnGroundProperly(airdrop)
                        SetEntityCollision(airdrop, true, true)
                        placed = true
                    end
                end
            else
                placed = true
            end
        end
    end)
end)

RegisterNetEvent('endlessbtroyal:removeGlobalAirdrop', function()
    if airdropEntity and DoesEntityExist(airdropEntity) then DeleteEntity(airdropEntity) end
    if airdropFlareEntity and DoesEntityExist(airdropFlareEntity) then DeleteEntity(airdropFlareEntity) end
    if airdropBlip then RemoveBlip(airdropBlip) airdropBlip = nil end
    airdropEntity = nil
    airdropFlareEntity = nil
    isAirdropEmpty = false
end)

RegisterNetEvent('endlessbtroyal:startPlayer', function(spawnCoords, radius, totalPlayers, center)
    inBr = true
    isSpectating = false
    isShrinking = false
    currentRadius = radius
    currentCenter = center or Config.CayoCenter
    alivePlayersCount = totalPlayers
    shrinkTimer = 0
    currentDamage = 4
    crateEntities = {}
    emptyCrates = {}
    local ped = PlayerPedId()

    DoScreenFadeOut(500)
    Citizen.Wait(1000)

    SetEntityCoords(ped, spawnCoords.x, spawnCoords.y, spawnCoords.z + 400.0, false, false, false, true)
    SetEntityHealth(ped, 200)
    FreezeEntityPosition(ped, true)
    
    GiveWeaponToPed(ped, GetHashKey("GADGET_PARACHUTE"), 1, false, true)

    DoScreenFadeIn(500)
    
    local warmupStr = Config.WarmupTime / 1000
    for i = warmupStr, 1, -1 do
        if not inBr then return end
        lib.showTextUI(_L('jump_in') .. i .. 's', { position = 'top-center' })
        Citizen.Wait(1000)
    end

    if not inBr then return end
    
    FreezeEntityPosition(ped, false)
    UpdateAliveHUD()

    UpdateRadiusBlip()
    SpawnCrates()
    StartZoneDrawLoop()

    SendNotificationClient(_L('info_title'), _L('jump_start'), 'info')

    StartBorderDamageLoop()
    StartDeathCheckLoop()
end)

RegisterNetEvent('endlessbtroyal:startAdminSpectate', function(aliveList, radius, center)
    inBr = true
    isShrinking = false
    alivePlayersList = aliveList
    isSpectating = true
    spectateTargetIndex = 1
    alivePlayersCount = #aliveList
    shrinkTimer = 0
    currentRadius = radius or 1500.0
    currentCenter = center or Config.CayoCenter
    crateEntities = {}
    emptyCrates = {}

    local ped = PlayerPedId()
    
    RemoveAllPedWeapons(ped, true)
    SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)

    SetEntityVisible(ped, false, false)
    SetEntityInvincible(ped, true)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SendNotificationClient(_L('info_title'), _L('admin_spectate'), 'info')

    UpdateAliveHUD()
    UpdateRadiusBlip()
    SpawnCrates()
    StartZoneDrawLoop()

    Citizen.Wait(500)
    SpectatePlayer(spectateTargetIndex)
    StartSpectateLoop()
end)

RegisterNetEvent('endlessbtroyal:endGame', function()
    inBr = false
    isShrinking = false
    isSpectating = false
    spectateThreadActive = false
    local ped = PlayerPedId()

    DoScreenFadeOut(1000)
    Citizen.Wait(1000)

    if IsPedInAnyVehicle(ped, false) then
        local veh = GetVehiclePedIsIn(ped, false)
        TaskLeaveVehicle(ped, veh, 16)
        ClearPedTasksImmediately(ped)
        Citizen.Wait(200)
    end

    for _, crate in ipairs(spawnedCrates) do
        if DoesEntityExist(crate) then
            DeleteEntity(crate)
        end
    end
    spawnedCrates = {}
    crateEntities = {}
    emptyCrates = {}
    
    for _, drop in ipairs(deathDrops) do
        if DoesEntityExist(drop) then
            DeleteEntity(drop)
        end
    end
    deathDrops = {}

    if radiusBlip ~= nil then
        RemoveBlip(radiusBlip)
        radiusBlip = nil
    end

    NetworkSetInSpectatorMode(false, ped)
    lib.hideTextUI()

    SetEntityVisible(ped, true, false)
    SetEntityInvincible(ped, false)
    SetEntityCollision(ped, true, true)
    
    FreezeEntityPosition(ped, true)
    SetEntityCoords(ped, Config.LobbySpawn.x, Config.LobbySpawn.y, Config.LobbySpawn.z, false, false, false, true)

    Citizen.Wait(500)
    TriggerServerEvent('endlessbtroyal:requestRevive')
    
    Citizen.Wait(2500)
    RequestCollisionAtCoord(Config.LobbySpawn.x, Config.LobbySpawn.y, Config.LobbySpawn.z)
    local timer = GetGameTimer()
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() - timer < 3000 do
        Citizen.Wait(100)
    end

    SetEntityCoords(ped, Config.LobbySpawn.x, Config.LobbySpawn.y, Config.LobbySpawn.z, false, false, false, true)
    ClearPedTasksImmediately(ped)
    FreezeEntityPosition(ped, false)

    DoScreenFadeIn(1000)
    SendNotificationClient(_L('info_title'), _L('game_end_restore'), 'info')
end)

RegisterNetEvent('endlessbtroyal:updateRadius', function(targetRadius, newDamage, targetCenter)
    if newDamage then
        currentDamage = newDamage
    end
    if inBr then
        SendNotificationClient(_L('warning_title'), _L('zone_shrinking'), 'warning')
    end

    if not isShrinking then
        isShrinking = true
        Citizen.CreateThread(function()
            local totalShrinkTime = 15000 
            local waitTime = 50
            local steps = totalShrinkTime / waitTime
            
            local startRadius = currentRadius
            local startCenter = currentCenter

            for i = 1, steps do
                if not inBr then break end
                Citizen.Wait(waitTime)
                
                local progress = i / steps
                currentRadius = startRadius - ((startRadius - targetRadius) * progress)
                
                local newX = startCenter.x + ((targetCenter.x - startCenter.x) * progress)
                local newY = startCenter.y + ((targetCenter.y - startCenter.y) * progress)
                currentCenter = vector3(newX, newY, startCenter.z)
            end

            currentRadius = targetRadius
            currentCenter = targetCenter
            UpdateRadiusBlip() 
            isShrinking = false
        end)
    end
end)

function UpdateRadiusBlip()
    if not currentCenter then return end
    if radiusBlip ~= nil then
        RemoveBlip(radiusBlip)
    end
    radiusBlip = AddBlipForRadius(currentCenter.x, currentCenter.y, currentCenter.z, currentRadius)
    SetBlipColour(radiusBlip, 1)
    SetBlipAlpha(radiusBlip, 128)
end

function StartZoneDrawLoop()
    if drawThreadActive then return end
    drawThreadActive = true
    Citizen.CreateThread(function()
        while inBr and currentCenter do
            Citizen.Wait(0)
            DrawMarker(1, currentCenter.x, currentCenter.y, -50.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, currentRadius * 2.0, currentRadius * 2.0, 2000.0, 255, 0, 0, 100, false, false, 2, false, nil, nil, false)
        end
        drawThreadActive = false
    end)
end

function SpawnCrates()
    for i, coords in ipairs(Config.CrateSpawns) do
        local model = Config.CrateModel
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end

        RequestCollisionAtCoord(coords.x, coords.y, coords.z)

        local crate = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
        FreezeEntityPosition(crate, true)
        PlaceObjectOnGroundProperly(crate)
        
        table.insert(spawnedCrates, crate)
        crateEntities[i] = crate

        local crateId = 'br_crate_' .. i
        RegisterCrateTarget(crate, crateId, i)
    end
end

function StartBorderDamageLoop()
    if borderDamageThreadActive then return end
    borderDamageThreadActive = true
    Citizen.CreateThread(function()
        while inBr and not isSpectating and currentCenter do
            Citizen.Wait(1000)
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            
            local distance = #(vector2(coords.x, coords.y) - vector2(currentCenter.x, currentCenter.y))

            if distance > currentRadius then
                ApplyDamageToPed(ped, currentDamage, false)
            end
        end
        borderDamageThreadActive = false
    end)
end

function StartDeathCheckLoop()
    if deathCheckThreadActive then return end
    deathCheckThreadActive = true
    Citizen.CreateThread(function()
        local wasDead = false
        while inBr and not isSpectating do
            Citizen.Wait(500)
            local ped = PlayerPedId()
            if IsPedDeadOrDying(ped, 1) or LocalPlayer.state.isDead then
                if not wasDead then
                    wasDead = true
                    HandlePlayerDeath()
                end
            else
                wasDead = false
            end
        end
        deathCheckThreadActive = false
    end)
end

function HandlePlayerDeath()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local diedFromZone = false
    local killerId = nil

        if currentCenter then
        local distance = #(vector2(coords.x, coords.y) - vector2(currentCenter.x, currentCenter.y))
        if distance > currentRadius then
            diedFromZone = true
        end
    end
    local killerPed = GetPedSourceOfDeath(ped)
    if killerPed == 0 then
        killerPed = GetPedKiller(ped)
    end

    if killerPed and killerPed ~= 0 and IsEntityAPed(killerPed) and IsPedAPlayer(killerPed) then
        local killerPlayerIndex = NetworkGetPlayerIndexFromPed(killerPed)
        if killerPlayerIndex ~= -1 then
            killerId = GetPlayerServerId(killerPlayerIndex)
        end
    end

    TriggerServerEvent('endlessbtroyal:playerDied', diedFromZone, coords, killerId)
end

RegisterNetEvent('endlessbtroyal:syncSpectators', function(aliveList)
    alivePlayersList = aliveList
    if isSpectating then
        if #alivePlayersList == 0 then
            NetworkSetInSpectatorMode(false, PlayerPedId())
        else
            if spectateTargetIndex > #alivePlayersList then
                spectateTargetIndex = 1
            end
            SpectatePlayer(spectateTargetIndex)
        end
    end
end)

RegisterNetEvent('endlessbtroyal:setSpectateMode', function(aliveList)
    alivePlayersList = aliveList
    isSpectating = true
    spectateTargetIndex = 1
    alivePlayersCount = #aliveList

    local ped = PlayerPedId()
    
    TriggerServerEvent('endlessbtroyal:requestRevive')
    Citizen.Wait(2000)
    TriggerServerEvent('endlessbtroyal:enforceBucket')

    ClearFocus()
    RenderScriptCams(false, false, 0, true, false)
    DestroyAllCams(true)

    RemoveAllPedWeapons(ped, true)
    SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)

    SetEntityVisible(ped, false, false)
    SetEntityInvincible(ped, true)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)

    UpdateRadiusBlip()
    StartZoneDrawLoop()

    SpectatePlayer(spectateTargetIndex)
    UpdateAliveHUD()
    StartSpectateLoop()
end)

function StartSpectateLoop()
    if spectateThreadActive then return end
    spectateThreadActive = true
    
    Citizen.CreateThread(function()
        while isSpectating do
            Citizen.Wait(0)
            
            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 24, true) 
            DisableControlAction(0, 25, true) 
            DisableControlAction(0, 140, true) 
            DisableControlAction(0, 141, true) 
            DisableControlAction(0, 142, true) 
            DisableControlAction(0, 257, true) 
            DisableControlAction(0, 263, true) 
            DisableControlAction(0, 264, true) 
            DisableControlAction(0, 249, true) 

            if IsControlJustPressed(0, 38) then 
                spectateTargetIndex = spectateTargetIndex + 1
                if spectateTargetIndex > #alivePlayersList then
                    spectateTargetIndex = 1
                end
                SpectatePlayer(spectateTargetIndex)
            elseif IsControlJustPressed(0, 44) then 
                spectateTargetIndex = spectateTargetIndex - 1
                if spectateTargetIndex < 1 then
                    spectateTargetIndex = #alivePlayersList
                end
                SpectatePlayer(spectateTargetIndex)
            elseif IsControlJustPressed(0, 73) then 
                local alert = lib.alertDialog({
                    header = _L('leave_confirm_title'),
                    content = _L('leave_confirm_desc'),
                    centered = true,
                    cancel = true
                })
                
                if alert == 'confirm' then
                    TriggerServerEvent('endlessbtroyal:leaveEarly')
                end
            elseif IsControlJustPressed(0, 74) then 
                TriggerServerEvent('endlessbtroyal:requestPlayerList')
            end
        end
        spectateThreadActive = false
    end)
    
    Citizen.CreateThread(function()
        while isSpectating do
            Citizen.Wait(2000)
            local targetServerId = alivePlayersList[spectateTargetIndex]
            if targetServerId then
                local coords = lib.callback.await('endlessbtroyal:getTargetCoords', 500, targetServerId)
                if coords then
                    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z + 5.0, false, false, false, false)
                end
            end
        end
    end)
end

function SpectatePlayer(index)
    if #alivePlayersList == 0 then
        NetworkSetInSpectatorMode(false, PlayerPedId())
        return 
    end
    
    local targetServerId = alivePlayersList[index]
    if not targetServerId then return end

    local coords = lib.callback.await('endlessbtroyal:getTargetCoords', 500, targetServerId)
    
    if coords then
        local ped = PlayerPedId()
        NetworkSetInSpectatorMode(false, ped)
        SetEntityCoords(ped, coords.x, coords.y, coords.z + 5.0, false, false, false, false)
        
        local targetPlayer = GetPlayerFromServerId(targetServerId)
        local timer = GetGameTimer()
        
        while (targetPlayer == -1 or GetPlayerPed(targetPlayer) == 0) and GetGameTimer() - timer < 3000 do
            Citizen.Wait(100)
            targetPlayer = GetPlayerFromServerId(targetServerId)
        end

        if targetPlayer ~= -1 then
            local targetPed = GetPlayerPed(targetPlayer)
            if targetPed ~= 0 then
                NetworkSetInSpectatorMode(true, targetPed)
            end
        end
    end
end