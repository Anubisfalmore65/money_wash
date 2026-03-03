local QBCore = exports['qb-core']:GetCoreObject()

-- Allowed fees for security
local AllowedFees = {
    [0.10] = true, -- Private lab
    [0.20] = true, -- Public wash
}

RegisterNetEvent('extendedlabs:washMoney', function(amount, fee)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    -- Round values
    amount = math.floor(tonumber(amount))
    fee = math.floor((tonumber(fee) or 0) * 100) / 100
    if amount <= 0 then return end

    -- Check fee validity
    local AllowedFees = { [0.10]=true, [0.20]=true }
    if not AllowedFees[fee] then return end

    -- Get player inventory black_money
    local totalBlack = exports.ox_inventory:Search(src, 'count', 'black_money')
    if not totalBlack or totalBlack <= 0 then
        TriggerClientEvent('ox_lib:notify', src, {title='Money Wash', description='No black money to wash.', type='error'})
        return
    end

    -- Clamp amount to what player actually has
    if amount > totalBlack then amount = totalBlack end

    -- Remove black money
    exports.ox_inventory:RemoveItem(src, 'black_money', amount)

    -- Calculate cleaned money after fee
    local cleanAmount = math.floor(amount * (1 - fee))
    Player.Functions.AddMoney('cash', cleanAmount)

    TriggerClientEvent('ox_lib:notify', src, {
        title='Money Washed',
        description='You received $'..cleanAmount..' after fees.',
        type='success'
    })
end)

RegisterNetEvent('extendedlabs:buyWashAccess', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local price = Config.Vendor.price
    local item = Config.Vendor.item

    -- Check if already has card
    local hasItem = exports.ox_inventory:Search(src, 'count', item) or 0
    if hasItem > 0 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Vendor',
            description = 'You already have wash access.',
            type = 'error'
        })
        return
    end

    if Player.Functions.RemoveMoney('cash', price) then
        exports.ox_inventory:AddItem(src, item, 1)

        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Vendor',
            description = 'You purchased wash access.',
            type = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Vendor',
            description = 'Not enough cash.',
            type = 'error'
        })
    end
end)
