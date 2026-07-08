-- Webhook for admin's actions and important game events (like start/end)
local WebhookAdmin = ''
-- Webhook for posting winners
local WebhookWinner = ''

local activePlayers = {}
local allBrParticipants = {} 
local savedInventories = {}
local isBrActive = false
local isTestMode = false
local adminId = nil
local currentRadius = Config.InitialRadius
local currentCenter = nil
local lastWinner = nil
local spawnedVehicles = {}
local hasAirdropSpawned = false
local activeDeathDrops = {}
local playerKills = {} 
local gameSession = 0 


local setupAdmin = nil
local acceptedPlayers = {}


local function SendAdminLog(title, message, color)
    if WebhookAdmin == "" or WebhookAdmin == "THERE_WEBHOOK_ADMIN" then return end
        -- CHANGE YOUR EMBED TO YOUR LIKING, THIS IS JUST AN EXAMPLE
    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color or 3447003,
            ["footer"] = { ["text"] = "Logi Administracyjne BR" },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }
    PerformHttpRequest(WebhookAdmin, function(err, text, headers) end, 'POST', json.encode({username = "BR Admin", embeds = embed}), { ['Content-Type'] = 'application/json' })
end

local function GetPlayerLicense(source)
    local identifiers = GetPlayerIdentifiers(source)
    for _, id in ipairs(identifiers) do
        if string.find(id, "license:") then
            return id
        end
    end
    return tostring(source)
end

local function RestorePlayerInventory(playerId)
    local currentInv = exports.ox_inventory:GetInventory(playerId).items
    
    if currentInv then
        for _, item in pairs(currentInv) do
            if type(item) == "table" and item.name then
                local isKept = false
                for _, keptName in ipairs(Config.KeptItems) do
                    if item.name == keptName then
                        isKept = true
                        break
                    end
                end
                
                if not isKept then
                    exports.ox_inventory:RemoveItem(playerId, item.name, item.count, item.metadata, item.slot)
                end
            end
        end
    end

    local identifier = GetPlayerLicense(playerId)
    if identifier and savedInventories[identifier] then
        for _, item in pairs(savedInventories[identifier]) do
            exports.ox_inventory:AddItem(playerId, item.name, item.count, item.metadata, item.slot)
        end
        savedInventories[identifier] = nil
    end
    SendDebug('Inventory Restored', 'Przywrócono ekwipunek dla gracza ID: ' .. playerId, 3447003)
end

local function KeepPlayerClothesAndClear(playerId)
    local currentInv = exports.ox_inventory:GetInventory(playerId).items
    if not currentInv then return end
    
    local removedItems = {}
    for _, item in pairs(currentInv) do
        if type(item) == "table" and item.name then
            local isKept = false
            for _, keptName in ipairs(Config.KeptItems) do
                if item.name == keptName then
                    isKept = true
                    break
                end
            end
            
            if not isKept then
                table.insert(removedItems, {name = item.name, count = item.count, metadata = item.metadata, slot = item.slot})
                exports.ox_inventory:RemoveItem(playerId, item.name, item.count, item.metadata, item.slot)
            end
        end
    end

    local identifier = GetPlayerLicense(playerId)
    if identifier then
        savedInventories[identifier] = removedItems
    end
end

local function SpawnBrVehicles()
    for _, sp in ipairs(Config.Cars.spawns) do
        local model = Config.Cars.models[math.random(1, #Config.Cars.models)]
        local veh = CreateVehicle(joaat(model), sp.x, sp.y, sp.z, sp.w, true, true)
        Citizen.Wait(50)
        if DoesEntityExist(veh) then
            SetEntityRoutingBucket(veh, Config.Bucket)
            table.insert(spawnedVehicles, veh)
        end
    end

    for _, sp in ipairs(Config.Motorcycles.spawns) do
        local model = Config.Motorcycles.models[math.random(1, #Config.Motorcycles.models)]
        local veh = CreateVehicle(joaat(model), sp.x, sp.y, sp.z, sp.w, true, true)
        Citizen.Wait(50)
        if DoesEntityExist(veh) then
            SetEntityRoutingBucket(veh, Config.Bucket)
            table.insert(spawnedVehicles, veh)
        end
    end
end

local function SpawnAirdrop()
    local angle = math.random() * math.pi * 2
    local dist = math.random() * (currentRadius * 0.7)
    local dropCenter = currentCenter or Config.CayoCenter
    local dropX = dropCenter.x + math.cos(angle) * dist
    local dropY = dropCenter.y + math.sin(angle) * dist

    exports.ox_inventory:RegisterStash('br_airdrop', 'Zrzut Zaopatrzenia', 10, 100000, false)
    exports.ox_inventory:ClearInventory('br_airdrop')

    local numItems = math.random(3, 5)
    for j = 1, numItems do
        local lootType = math.random(1, 3)
        local itemData = nil
        if lootType == 1 then itemData = Config.AirdropLootPool.Weapons[math.random(1, #Config.AirdropLootPool.Weapons)]
        elseif lootType == 2 then itemData = Config.AirdropLootPool.Ammo[math.random(1, #Config.AirdropLootPool.Ammo)]
        else itemData = Config.AirdropLootPool.Items[math.random(1, #Config.AirdropLootPool.Items)] end
        
        local amount = math.random(itemData.min, itemData.max)
        exports.ox_inventory:AddItem('br_airdrop', itemData.name, amount)
    end

    SendDebug('Airdrop Spawned', 'Pojawił się zrzut na koordynatach: X: ' .. dropX .. ' Y: ' .. dropY, 15158332)
    SendAdminLog('Airdrop Zesłany', 'Wylądował zrzut zaopatrzenia na koordynatach: X: '..math.floor(dropX)..' Y: '..math.floor(dropY), 15158332)

    for _, pId in ipairs(allBrParticipants) do
        TriggerClientEvent('endlessbtroyal:spawnAirdrop', pId, dropX, dropY)
    end
    if adminId then
        TriggerClientEvent('endlessbtroyal:spawnAirdrop', adminId, dropX, dropY)
    end
end

local function EndBattleRoyale()
    isBrActive = false
    isTestMode = false
    gameSession = gameSession + 1 
    currentRadius = Config.InitialRadius
    currentCenter = Config.CayoCenter
    SendDebug('Game Ended', 'Rozgrywka Battle Royale została oficjalnie zakończona.', 15158332)
    SendAdminLog('Koniec Gry', 'Rozgrywka Battle Royale dobiegła końca.', 15158332)

    local currentWinner = lastWinner

    if currentWinner then
        local discordMention = "Brak powiązanego konta"
        local kills = playerKills[currentWinner] or 0 

        for _, id in ipairs(GetPlayerIdentifiers(currentWinner)) do
            if string.sub(id, 1, 8) == "discord:" then
                discordMention = "<@" .. string.sub(id, 9) .. ">"
                break
            end
        end
        -- CHANGE YOUR EMBED TO YOUR LIKING, THIS IS JUST AN EXAMPLE
        local embed = {
            {
                ["title"] = "🏆 Zwycięzca Battle Royale",
                ["color"] = 15844367,
                ["description"] = "🌟 **Wielkie Gratulacje!** 🌟\n\nKolejna brutalna walka dobiegła końca, a na placu boju pozostał tylko jeden wojownik!\n\n👑 **Zwycięzca:** " .. discordMention .. "\n💀 **Zabójstwa:** " .. kills,
                ["footer"] = { 
                    ["text"] = "Zwycięstwa Battle Royale" 
                },
                ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }

        if WebhookWinner ~= "THERE_WEBHOOK_WINNER" and WebhookWinner ~= "" then
            PerformHttpRequest(WebhookWinner, function(err, text, headers) end, 'POST', json.encode({username = "Battle Royale", embeds = embed}), { ['Content-Type'] = 'application/json' })
        end
    end

    for _, pId in ipairs(allBrParticipants) do
        if GetPlayerPing(pId) > 0 then
            TriggerClientEvent('endlessbtroyal:endGame', pId)
            
            Citizen.SetTimeout(2000, function()
                if GetPlayerPing(pId) > 0 then
                    SetPlayerRoutingBucket(pId, 0)
                    RestorePlayerInventory(pId)

                    if currentWinner == pId and Config.Reward.enabled then
                        GivePlayerReward(pId, Config.Reward.account, Config.Reward.amount)
                        SendNotificationServer(pId, _L('success_title'), _L('reward_msg') .. Config.Reward.amount .. '$', 'success')
                    end
                end
            end)
        end
    end

    if adminId and GetPlayerPing(adminId) > 0 then
        TriggerClientEvent('endlessbtroyal:endGame', adminId)
        Citizen.SetTimeout(2000, function()
            if GetPlayerPing(adminId) > 0 then
                SetPlayerRoutingBucket(adminId, 0)
            end
        end)
    end

    for _, pId in ipairs(allBrParticipants) do
        TriggerClientEvent('endlessbtroyal:removeGlobalAirdrop', pId)
    end
    if adminId then
        TriggerClientEvent('endlessbtroyal:removeGlobalAirdrop', adminId)
    end
    for _, dropId in ipairs(activeDeathDrops) do
        exports.ox_inventory:ClearInventory(dropId)
    end
    activeDeathDrops = {}

    Citizen.SetTimeout(2500, function()
        for _, veh in ipairs(spawnedVehicles) do
            if DoesEntityExist(veh) then
                DeleteEntity(veh)
            end
        end
        spawnedVehicles = {}
    end)

    activePlayers = {}
    allBrParticipants = {}
    playerKills = {}
    adminId = nil
    lastWinner = nil
    hasAirdropSpawned = false
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2000)
        if isBrActive then
            local emptyData = { crates = {}, airdrop = false }
            
            for i = 1, #Config.CrateSpawns do
                local stashId = 'br_crate_' .. i
                local inv = exports.ox_inventory:GetInventory(stashId)
                local isEmpty = true
                if inv and inv.items then
                    for _, v in pairs(inv.items) do
                        if v.count and v.count > 0 then
                            isEmpty = false
                            break
                        end
                    end
                end
                if isEmpty then
                    emptyData.crates[i] = true
                end
            end
            
            if hasAirdropSpawned then
                local inv = exports.ox_inventory:GetInventory('br_airdrop')
                local isEmpty = true
                if inv and inv.items then
                    for _, v in pairs(inv.items) do
                        if v.count and v.count > 0 then
                            isEmpty = false
                            break
                        end
                    end
                end
                emptyData.airdrop = isEmpty
            end
            for _, pId in ipairs(allBrParticipants) do
                TriggerClientEvent('endlessbtroyal:syncCratesState', pId, emptyData)
            end
            if adminId then
                TriggerClientEvent('endlessbtroyal:syncCratesState', adminId, emptyData)
            end
        end
    end
end)

AddEventHandler('chatMessage', function(source, name, message)
    if isBrActive and message:sub(1, 1) == '/' then
        for _, pId in ipairs(activePlayers) do
            if pId == source then
                CancelEvent()
                SendNotificationServer(source, _L('error_title'), 'Komendy są zablokowane podczas Battle Royale!', 'error')
                return
            end
        end
    end
end)

RegisterNetEvent('endlessbtroyal:requestPlayerList', function()
    local source = source
    if not isBrActive then return end

    local listData = {}
    for _, pId in ipairs(activePlayers) do
        local name = GetPlayerName(pId) or "Unknown"
        table.insert(listData, { id = pId, name = name })
    end

    TriggerClientEvent('endlessbtroyal:showPlayerList', source, listData)
end)

if Config.Commands.list then
    RegisterCommand(Config.Commands.list, function(source, args, rawCommand)
        if source == 0 then return end
        if not isBrActive then
            SendNotificationServer(source, _L('error_title'), _L('no_active_game'), 'error')
            return
        end

        local listData = {}
        for _, pId in ipairs(activePlayers) do
            local name = GetPlayerName(pId) or "Unknown"
            table.insert(listData, { id = pId, name = name })
        end

        TriggerClientEvent('endlessbtroyal:showPlayerList', source, listData)
    end, true)
end

if Config.Commands.stop then
    RegisterCommand(Config.Commands.stop, function(source, args, rawCommand)
        if source == 0 then return end
        if not isBrActive then
            SendNotificationServer(source, _L('error_title'), _L('no_active_game'), 'error')
            return
        end
        SendNotificationServer(source, _L('success_title'), _L('force_end'), 'success')
        SendDebug('Force End', 'Administrator ID: ' .. source .. ' wymusił zamknięcie gry.', 15158332)
        SendAdminLog('Gra Wymuszona', 'Administrator ID: ' .. source .. ' awaryjnie zatrzymał trwającą grę.', 15158332)
        EndBattleRoyale()
    end, true)
end

RegisterNetEvent('endlessbtroyal:requestRevive', function()
    local source = source
    ServerRevivePlayer(source)
end)

RegisterNetEvent('endlessbtroyal:enforceBucket', function()
    local source = source
    if isBrActive then
        SetPlayerRoutingBucket(source, Config.Bucket)
    end
end)

RegisterNetEvent('endlessbtroyal:leaveEarly', function()
    local source = source
    if not isBrActive then return end

    local found = false
    for i = #allBrParticipants, 1, -1 do
        if allBrParticipants[i] == source then
            table.remove(allBrParticipants, i)
            found = true
            break
        end
    end

    if adminId == source then
        adminId = nil
        found = true
    end

    if found then
        ServerRevivePlayer(source)
        TriggerClientEvent('endlessbtroyal:endGame', source)
        
        Citizen.SetTimeout(2000, function()
            if GetPlayerPing(source) > 0 then
                SetPlayerRoutingBucket(source, 0)
                RestorePlayerInventory(source)
            end
        end)
        SendDebug('Player Left Early', 'Gracz (ID: ' .. source .. ') ręcznie opuścił tryb obserwatora wracając do lobby.', 15158332)
        SendAdminLog('Gracz Opuścił Arenę', 'Gracz (ID: ' .. source .. ') opuścił tryb obserwatora i wrócił do lobby.', 16753920)
    end
end)

lib.callback.register('endlessbtroyal:getTargetCoords', function(source, targetId)
    local ped = GetPlayerPed(targetId)
    if ped and ped ~= 0 then
        return GetEntityCoords(ped)
    end
    return nil
end)

if Config.Commands.setup then
    RegisterCommand(Config.Commands.setup, function(source, args, rawCommand)
        if source == 0 then return end
        
        if isBrActive then
            SendNotificationServer(source, _L('error_title'), _L('game_already_active'), 'error')
            return
        end

        if setupAdmin ~= nil and setupAdmin ~= source then
            SendNotificationServer(source, _L('error_title'), _L('setup_in_progress'), 'error')
            return
        end

        setupAdmin = source
        acceptedPlayers = {}
        TriggerClientEvent('endlessbtroyal:openSetupMenu', source)
    end, true)
end

RegisterNetEvent('endlessbtroyal:invitePlayer', function(targetId)
    if source ~= setupAdmin then return end
    TriggerClientEvent('endlessbtroyal:showInvite', targetId)
    SendNotificationServer(source, _L('info_title'), _L('invited_msg') .. targetId, 'info')
end)

RegisterNetEvent('endlessbtroyal:invitePlayersArray', function(playersArray)
    if source ~= setupAdmin then return end
    for _, id in ipairs(playersArray) do
        TriggerClientEvent('endlessbtroyal:showInvite', id)
    end
    SendNotificationServer(source, _L('info_title'), _L('invited_mass_msg'), 'info')
end)

RegisterNetEvent('endlessbtroyal:acceptInvite', function()
    local src = source
    for _, v in ipairs(acceptedPlayers) do
        if v == src then return end
    end
    
    table.insert(acceptedPlayers, src)
    SendNotificationServer(src, _L('success_title'), _L('accepted_invite'), 'success')
    
    if setupAdmin and GetPlayerPing(setupAdmin) > 0 then
        SendNotificationServer(setupAdmin, _L('info_title'), _L('admin_player_accepted') .. src, 'info')
    end
end)

lib.callback.register('endlessbtroyal:getAcceptedPlayers', function(source)
    return acceptedPlayers
end)

RegisterNetEvent('endlessbtroyal:cancelSetup', function()
    if source ~= setupAdmin then return end
    setupAdmin = nil
    acceptedPlayers = {}
    SendNotificationServer(source, _L('info_title'), _L('setup_cancelled'), 'info')
end)

RegisterNetEvent('endlessbtroyal:startFromSetup', function()
    if source ~= setupAdmin then return end

    if #acceptedPlayers == 0 then
        SendNotificationServer(source, _L('error_title'), _L('no_players_accepted'), 'error')
        return
    end

    adminId = source
    SetPlayerRoutingBucket(adminId, Config.Bucket)

    activePlayers = {}
    allBrParticipants = {}
    playerKills = {}
    isBrActive = true
    isTestMode = false
    currentRadius = Config.InitialRadius
    currentCenter = Config.CayoCenter
    gameSession = gameSession + 1
    local mySession = gameSession
    lastWinner = nil
    spawnedVehicles = {}
    hasAirdropSpawned = false
    activeDeathDrops = {}

    SendDebug('Game Started', 'Admin ID: ' .. adminId .. ' wystartował grę z ' .. #acceptedPlayers .. ' graczami.', 3066993)
    SendAdminLog('Start Gry', 'Admin (ID: ' .. adminId .. ') wystartował nową grę Battle Royale. Liczba graczy: ' .. #acceptedPlayers, 3066993)

    SpawnBrVehicles()

    for i = 1, #Config.CrateSpawns do
        local stashId = 'br_crate_' .. i
        exports.ox_inventory:RegisterStash(stashId, 'Skrzynka Drop', 5, 50000, false)
        exports.ox_inventory:ClearInventory(stashId)
        
        local numItems = math.random(1, 3)
        for j = 1, numItems do
            local lootType = math.random(1, 3)
            local itemData = nil
            if lootType == 1 then itemData = Config.LootPool.Weapons[math.random(1, #Config.LootPool.Weapons)]
            elseif lootType == 2 then itemData = Config.LootPool.Ammo[math.random(1, #Config.LootPool.Ammo)]
            else itemData = Config.LootPool.Items[math.random(1, #Config.LootPool.Items)] end
            
            local amount = math.random(itemData.min, itemData.max)
            exports.ox_inventory:AddItem(stashId, itemData.name, amount)
        end
    end

    local availableSpawns = {}
    for _, sp in ipairs(Config.PlayerSpawns) do table.insert(availableSpawns, sp) end

    for _, playerId in ipairs(acceptedPlayers) do
        if GetPlayerPing(playerId) > 0 then
            table.insert(activePlayers, playerId)
            table.insert(allBrParticipants, playerId)
            playerKills[playerId] = 0 
            SetPlayerRoutingBucket(playerId, Config.Bucket)
            
            KeepPlayerClothesAndClear(playerId)
            
            local spawnIndex = math.random(1, #availableSpawns)
            local spawnPoint = availableSpawns[spawnIndex]
            table.remove(availableSpawns, spawnIndex)
            
            if #availableSpawns == 0 then
                for _, sp in ipairs(Config.PlayerSpawns) do table.insert(availableSpawns, sp) end
            end

            TriggerClientEvent('endlessbtroyal:startPlayer', playerId, spawnPoint, currentRadius, #acceptedPlayers, currentCenter)
        end
    end

    if adminId then
        TriggerClientEvent('endlessbtroyal:startAdminSpectate', adminId, activePlayers, currentRadius, currentCenter)
    end

    setupAdmin = nil
    acceptedPlayers = {}

    Citizen.CreateThread(function()
        Citizen.Wait(Config.WarmupTime + 240000)
        if isBrActive and gameSession == mySession and not hasAirdropSpawned then
            hasAirdropSpawned = true
            SpawnAirdrop()
        end
    end)

    Citizen.CreateThread(function()
        Citizen.Wait(Config.WarmupTime)
        local isFirstShrink = true
        local shrinkCount = 0
        while isBrActive and gameSession == mySession do
            local currentShrinkTime = isFirstShrink and Config.FirstShrinkTime or Config.NormalShrinkTime
            local shrinkTimeSeconds = currentShrinkTime / 1000
            
            for _, pId in ipairs(allBrParticipants) do
                TriggerClientEvent('endlessbtroyal:startZoneTimer', pId, shrinkTimeSeconds)
            end
            if adminId then
                TriggerClientEvent('endlessbtroyal:startZoneTimer', adminId, shrinkTimeSeconds)
            end

            for i = 1, shrinkTimeSeconds do
                Citizen.Wait(1000)
                if not isBrActive or gameSession ~= mySession then break end
            end

            if not isBrActive or gameSession ~= mySession then break end
            
            isFirstShrink = false
            shrinkCount = shrinkCount + 1
            local newDamage = 4 + (shrinkCount * 4)

            if currentRadius > 100.0 then
                local targetRadius = currentRadius - Config.ShrinkAmount
                if targetRadius < 100.0 then targetRadius = 100.0 end
                local maxOffset = currentRadius - targetRadius
                local targetCenter = currentCenter
                if maxOffset > 0.0 then
                    local angle = math.random() * math.pi * 2
                    local dist = math.random() * maxOffset
                    targetCenter = vector3(currentCenter.x + math.cos(angle) * dist, currentCenter.y + math.sin(angle) * dist, currentCenter.z)
                end
                
                currentRadius = targetRadius
                currentCenter = targetCenter
                
                SendDebug('Zone Shrink', 'Strefa zmniejszona. Aktualny promień: ' .. currentRadius .. ' Nowy środek: X: ' .. currentCenter.x .. ' Y: ' .. currentCenter.y, 3447003)
                for _, pId in ipairs(allBrParticipants) do
                    TriggerClientEvent('endlessbtroyal:updateRadius', pId, currentRadius, newDamage, currentCenter)
                end
                if adminId then
                    TriggerClientEvent('endlessbtroyal:updateRadius', adminId, currentRadius, newDamage, currentCenter)
                end
            end
        end
    end)
end)

if Config.Commands.test then
    RegisterCommand(Config.Commands.test, function(source, args, rawCommand)
        if source == 0 then return end
        if not HasGroup(source, 'best') then
            SendNotificationServer(source, _L('error_title'), _L('no_perms'), 'error')
            return
        end
        if isBrActive then
            SendNotificationServer(source, _L('error_title'), _L('game_already_active'), 'error')
            return
        end

        activePlayers = {}
        allBrParticipants = {}
        playerKills = {}
        isBrActive = true
        isTestMode = true
        currentRadius = Config.InitialRadius
        currentCenter = Config.CayoCenter
        gameSession = gameSession + 1
        local mySession = gameSession
        lastWinner = nil
        adminId = nil
        spawnedVehicles = {}
        hasAirdropSpawned = false
        activeDeathDrops = {}

        SendDebug('Test Started', 'Gracz ID: ' .. source .. ' wystartował grę testową (Solo).', 3066993)
        SendAdminLog('Testowy Start', 'Admin (ID: ' .. source .. ') wystartował grę testową (Solo).', 15158332)

        SpawnBrVehicles()

        for i = 1, #Config.CrateSpawns do
            local stashId = 'br_crate_' .. i
            exports.ox_inventory:RegisterStash(stashId, 'Skrzynka Drop', 5, 50000, false)
            exports.ox_inventory:ClearInventory(stashId)
            
            local numItems = math.random(1, 3)
            for j = 1, numItems do
                local lootType = math.random(1, 3)
                local itemData = nil
                if lootType == 1 then itemData = Config.LootPool.Weapons[math.random(1, #Config.LootPool.Weapons)]
                elseif lootType == 2 then itemData = Config.LootPool.Ammo[math.random(1, #Config.LootPool.Ammo)]
                else itemData = Config.LootPool.Items[math.random(1, #Config.LootPool.Items)] end
                local amount = math.random(itemData.min, itemData.max)
                exports.ox_inventory:AddItem(stashId, itemData.name, amount)
            end
        end

        local playerId = source
        table.insert(activePlayers, playerId)
        table.insert(allBrParticipants, playerId)
        playerKills[playerId] = 0
        SetPlayerRoutingBucket(playerId, Config.Bucket)
        
        KeepPlayerClothesAndClear(playerId)
        
        local spawnPoint = Config.PlayerSpawns[math.random(1, #Config.PlayerSpawns)]
        TriggerClientEvent('endlessbtroyal:startPlayer', playerId, spawnPoint, currentRadius, 1, currentCenter)

        Citizen.CreateThread(function()
            Citizen.Wait(Config.WarmupTime + 240000)
            if isBrActive and gameSession == mySession and not hasAirdropSpawned then
                hasAirdropSpawned = true
                SpawnAirdrop()
            end
        end)

        Citizen.CreateThread(function()
            Citizen.Wait(Config.WarmupTime)
            local isFirstShrink = true
            local shrinkCount = 0
            while isBrActive and gameSession == mySession do
                local currentShrinkTime = isFirstShrink and Config.FirstShrinkTime or Config.NormalShrinkTime
                local shrinkTimeSeconds = currentShrinkTime / 1000
                for _, pId in ipairs(allBrParticipants) do
                    TriggerClientEvent('endlessbtroyal:startZoneTimer', pId, shrinkTimeSeconds)
                end

                for i = 1, shrinkTimeSeconds do
                    Citizen.Wait(1000)
                    if not isBrActive or gameSession ~= mySession then break end
                end

                if not isBrActive or gameSession ~= mySession then break end
                
                isFirstShrink = false
                shrinkCount = shrinkCount + 1
                local newDamage = 4 + (shrinkCount * 4)

                if currentRadius > 100.0 then
                    local targetRadius = currentRadius - Config.ShrinkAmount
                    if targetRadius < 100.0 then targetRadius = 100.0 end
                    
                    local maxOffset = currentRadius - targetRadius
                    local targetCenter = currentCenter
                    if maxOffset > 0.0 then
                        local angle = math.random() * math.pi * 2
                        local dist = math.random() * maxOffset
                        targetCenter = vector3(currentCenter.x + math.cos(angle) * dist, currentCenter.y + math.sin(angle) * dist, currentCenter.z)
                    end
                    
                    currentRadius = targetRadius
                    currentCenter = targetCenter

                    for _, pId in ipairs(allBrParticipants) do
                        TriggerClientEvent('endlessbtroyal:updateRadius', pId, currentRadius, newDamage, currentCenter)
                    end
                end
            end
        end)
    end, false)
end

RegisterCommand('brairdrop', function(source, args, rawCommand)
    if source == 0 then return end
    if not HasGroup(source, 'best') then
        SendNotificationServer(source, _L('error_title'), _L('no_perms'), 'error')
        return
    end
    if not isBrActive then
        SendNotificationServer(source, _L('error_title'), _L('no_active_game'), 'error')
        return
    end
    
    SpawnAirdrop()
    SendNotificationServer(source, 'Airdrop', 'Wymuszono natychmiastowy zrzut zaopatrzenia.', 'success')
end, false)

AddEventHandler('playerDropped', function(reason)
    local source = source
    
    if setupAdmin == source then
        setupAdmin = nil
        acceptedPlayers = {}
    end
    for _, pId in ipairs(allBrParticipants) do
        if pId == source then
            RestorePlayerInventory(source)
            break
        end
    end

    if not isBrActive then return end

    local found = false
    for i = #activePlayers, 1, -1 do
        if activePlayers[i] == source then
            table.remove(activePlayers, i)
            found = true
            SendDebug('Player Disconnect', 'Gracz (ID: ' .. source .. ') wyszedł z serwera podczas gry. Pozostało: ' .. #activePlayers, 15158332)
            break
        end
    end

    if not found then return end

    if #activePlayers <= 1 and isBrActive and not isTestMode then
        if #activePlayers == 1 then lastWinner = activePlayers[1] end
        for _, pId in ipairs(activePlayers) do
            SendNotificationServer(pId, _L('success_title'), _L('victory_msg'), 'success')
            SendDebug('Winner Decided', 'Wygrał gracz ID: ' .. pId, 3066993)
        end
        Citizen.SetTimeout(5000, function()
            if isBrActive then EndBattleRoyale() end
        end)
    else
        for _, pId in ipairs(allBrParticipants) do
            if GetPlayerPing(pId) > 0 then
                TriggerClientEvent('endlessbtroyal:updateAliveCount', pId, #activePlayers)
                TriggerClientEvent('endlessbtroyal:syncSpectators', pId, activePlayers)
            end
        end
        if adminId and GetPlayerPing(adminId) > 0 then
            TriggerClientEvent('endlessbtroyal:updateAliveCount', adminId, #activePlayers)
            TriggerClientEvent('endlessbtroyal:syncSpectators', adminId, activePlayers)
        end
    end
end)

RegisterNetEvent('endlessbtroyal:playerDied', function(isZoneDeath, deathCoords, killerId)
    local source = source
    local found = false
    
    if killerId and playerKills[killerId] ~= nil and killerId ~= source then
        playerKills[killerId] = playerKills[killerId] + 1
    end

    for i = #activePlayers, 1, -1 do
        if activePlayers[i] == source then
            table.remove(activePlayers, i)
            found = true
            break
        end
    end

    if not found then return end

    local droppedItems = {}
    local currentInv = exports.ox_inventory:GetInventory(source).items
    if currentInv then
        for _, item in pairs(currentInv) do
            if type(item) == "table" and item.name then
                local isKept = false
                for _, keptName in ipairs(Config.KeptItems) do
                    if item.name == keptName then
                        isKept = true
                        break
                    end
                end
                
                if not isKept and item.count > 0 then
                    table.insert(droppedItems, {name = item.name, count = item.count, metadata = item.metadata})
                    exports.ox_inventory:RemoveItem(source, item.name, item.count, item.metadata, item.slot)
                end
            end
        end
    end

    if deathCoords then
        local dropId = 'br_death_' .. source .. '_' .. math.random(1000, 9999)
        exports.ox_inventory:RegisterStash(dropId, 'Loot po Graczu', 50, 100000, false)
        table.insert(activeDeathDrops, dropId)
        
        if #droppedItems > 0 then
            for _, item in ipairs(droppedItems) do
                exports.ox_inventory:AddItem(dropId, item.name, item.count, item.metadata)
            end
        end
        
        for _, pId in ipairs(allBrParticipants) do
            TriggerClientEvent('endlessbtroyal:spawnDeathDrop', pId, dropId, deathCoords)
        end
        if adminId then
            TriggerClientEvent('endlessbtroyal:spawnDeathDrop', adminId, dropId, deathCoords)
        end
    end

    local deathReason = isZoneDeath and "od strefy" or "w walce"
    SendDebug('Player Died', 'Gracz (ID: ' .. source .. ') zginął (' .. deathReason .. '). Pozostało żywych: ' .. #activePlayers, 15158332)

    for _, pId in ipairs(allBrParticipants) do
        if GetPlayerPing(pId) > 0 then
            TriggerClientEvent('endlessbtroyal:killfeed', pId, #activePlayers)
            TriggerClientEvent('endlessbtroyal:syncSpectators', pId, activePlayers)
        end
    end
    
    if adminId and GetPlayerPing(adminId) > 0 then
        TriggerClientEvent('endlessbtroyal:killfeed', adminId, #activePlayers)
        TriggerClientEvent('endlessbtroyal:syncSpectators', adminId, activePlayers)
    end
    
    if #activePlayers <= 1 and not isTestMode then
        if #activePlayers == 1 then lastWinner = activePlayers[1] end
        for _, pId in ipairs(activePlayers) do
            SendNotificationServer(pId, _L('success_title'), _L('victory_msg'), 'success')
            SendDebug('Winner Decided', 'Wygrał gracz ID: ' .. pId, 3066993)
        end
        Citizen.SetTimeout(10000, function()
            if isBrActive then
                EndBattleRoyale()
            end
        end)
    end

    TriggerClientEvent('endlessbtroyal:setSpectateMode', source, activePlayers)
end)