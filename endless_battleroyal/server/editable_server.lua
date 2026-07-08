local ESX = nil
local QBCore = nil
if Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
elseif Config.Framework == 'qbcore' then
    QBCore = exports['qb-core']:GetCoreObject()
end

function SendDebug(title, message, color)
    if not Config.Debug then return end
    print('^3[BATTLE ROYALE DEBUG] ^7' .. title .. ' - ' .. message)

    if Config.Webhook and Config.Webhook ~= '' then
        local embed = {
            {
                ["color"] = color or 3447003,
                ["title"] = title,
                ["description"] = message,
                ["footer"] = {
                    ["text"] = "Battle Royale Log | " .. os.date("%Y-%m-%d %H:%M:%S"),
                },
            }
        }
        PerformHttpRequest(Config.Webhook, function(err, text, headers) end, 'POST', json.encode({username = "Battle Royale Admin", embeds = embed}), { ['Content-Type'] = 'application/json' })
    end
end

function SendNotificationServer(source, title, msg, type)
    if Config.Notifications == 'ox_lib' then
        TriggerClientEvent('ox_lib:notify', source, { title = title, description = msg, type = type })
    elseif Config.Notifications == 'esx' then
        TriggerClientEvent('esx:showNotification', source, msg)
    elseif Config.Notifications == 'qbcore' then
        TriggerClientEvent('QBCore:Notify', source, msg, type)
    else
        -- Custom
    end
end

function GivePlayerReward(source, account, amount)
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            if account == 'money' or account == 'cash' then
                xPlayer.addMoney(amount)
            else
                xPlayer.addAccountMoney(account, amount)
            end
        end
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            local qbAccount = account
            if account == 'money' then qbAccount = 'cash' end
            Player.Functions.AddMoney(qbAccount, amount, "battleroyale-reward")
        end
    else
        exports.ox_inventory:AddItem(source, account, amount)
    end
end

function GetPlayerIdentifierFormatted(source)
    return GetPlayerIdentifierByType(source, 'license')
end

function HasGroup(source, groupName)
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            local group = xPlayer.getGroup()
            return group == groupName or group == 'admin' or group == 'superadmin'
        end
    elseif Config.Framework == 'qbcore' then
        return QBCore.Functions.HasPermission(source, groupName)
    else
        return IsPlayerAceAllowed(source, "group." .. groupName)
    end
    return false
end


function ServerRevivePlayer(source)
    if not source or source == 0 then return end
    
    SendDebug('Server Revive', 'Uruchamiam event wskrzeszenia dla gracza ID: ' .. source, 3066993)
    -- Andd your own custom revive logic here if needed, for example if you have a custom health system or want to reset certain player states upon revival.
    if Config.Framework == 'esx' then
        TriggerClientEvent('esx_ambulancejob:revive', source)
        TriggerClientEvent('wasabi_ambulance:revive', source) 
        TriggerClientEvent('piotreq_ambulance:client:revive', source) 
    elseif Config.Framework == 'qbcore' then
        TriggerClientEvent('hospital:client:Revive', source)
    end
end

RegisterNetEvent('endlessbtroyal:clientDebug', function(title, message, color)
    SendDebug(title, "[Client ID: " .. source .. "] " .. message, color)
end)