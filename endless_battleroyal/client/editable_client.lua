function SendDebugClient(title, message, color)
    if not Config.Debug then return end
    print('^3[BR DEBUG] ^7' .. title .. ' - ' .. message)
    TriggerServerEvent('endlessbtroyal:clientDebug', title, message, color)
end

function SendNotificationClient(title, msg, type)
    if Config.Notifications == 'ox_lib' then
        lib.notify({ title = title, description = msg, type = type })
    elseif Config.Notifications == 'esx' then
        TriggerEvent('esx:showNotification', msg)
    elseif Config.Notifications == 'qbcore' then
        TriggerEvent('QBCore:Notify', msg, type)
    else
        -- Custom notification system
    end
end

function RegisterCrateTarget(crateEntity, crateId, index)
    if Config.Target == 'ox_target' then
        exports.ox_target:addLocalEntity(crateEntity, {
            {
                name = crateId,
                icon = 'fas fa-box-open',
                label = _L('search_crate'),
                onSelect = function(data)
                    if DoesEntityExist(data.entity) then
                        exports.ox_inventory:openInventory('stash', crateId)
                    end
                end
            }
        })
    elseif Config.Target == 'qb-target' then
        exports['qb-target']:AddTargetEntity(crateEntity, {
            options = {
                {
                    icon = 'fas fa-box-open',
                    label = _L('search_crate'),
                    action = function(entity)
                        if DoesEntityExist(entity) then
                            exports.ox_inventory:openInventory('stash', crateId)
                        end
                    end
                }
            },
            distance = 2.5
        })
    else
        -- Custom target system
    end
end