local QBCore = exports['qb-core']:GetCoreObject() -- fix nil QBCore
local WasherTemp = {}
local SpawnedWashers = {} -- track public props


-- Helper: check if player has wash access
local function hasWashCard()
    local count = exports.ox_inventory:Search('count', 'wash_access')
    return count and count > 0
end

-- Enter lab
exports.ox_target:addSphereZone({
    coords = Config.Entrance.coords,
    radius = 1.5,
    debug = false,
    options = {
        {
            name = 'enter_wash',
            icon = 'fa-solid fa-door-open',
            label = 'Enter Wash Facility',
            canInteract = hasWashCard,
            onSelect = function()
                local ped = PlayerPedId()
                DoScreenFadeOut(500)
                Wait(500)
                SetEntityCoords(ped, vec3(Config.Entrance.insideCoords.x, Config.Entrance.insideCoords.y, Config.Entrance.insideCoords.z))
                SetEntityHeading(ped, Config.Entrance.insideCoords.w)
                Wait(500)
                DoScreenFadeIn(500)
            end
        }
    }
})

-- Exit lab
exports.ox_target:addSphereZone({
    coords = Config.Exit.coords,
    radius = 1.5,
    debug = false,
    options = {
        {
            name = 'exit_wash',
            icon = 'fa-solid fa-door-closed',
            label = 'Exit',
            onSelect = function()
                local ped = PlayerPedId()
                DoScreenFadeOut(500)
                Wait(500)
                SetEntityCoords(ped, vec3(Config.Exit.outsideCoords.x, Config.Exit.outsideCoords.y, Config.Exit.outsideCoords.z))
                SetEntityHeading(ped, Config.Exit.outsideCoords.w)
                Wait(500)
                DoScreenFadeIn(500)
            end
        }
    }
})

CreateThread(function()
    for k, washer in pairs(Config.WashersAll) do
        local c = washer.coords

        -- Spawn public washer props
        local obj
        if washer.type == 'public' then
            local model = washer.model
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(0) end

            obj = CreateObject(model, c.x, c.y, c.z - 1.0, false, false, false)
            SetEntityHeading(obj, c.w)
            FreezeEntityPosition(obj, true)
            SetEntityInvincible(obj, true)
            SetModelAsNoLongerNeeded(model)

            SpawnedWashers[k] = obj
        end

        -- Add ox_target zone for this washer
        exports.ox_target:addSphereZone({
            coords = vec3(c.x, c.y, c.z),
            radius = 1.5,
            debug = false,
            options = {
                {
                    name = 'wash_machine_'..k,
                    icon = 'fa-solid fa-soap',
                    label = 'Use Money Washer',
                    onSelect = function()
                        -- Get total black money
                        local totalBlack = exports.ox_inventory:Search('count', 'black_money')
                        if not totalBlack or totalBlack <= 0 then
                            QBCore.Functions.Notify("You have no black money!", "error")
                            return
                        end

                        -- Pick a random portion to wash
                        local amount = math.random(1, math.min(totalBlack, Config.MaxWashAmount))
                        WasherTemp[k] = amount

                        -- Scale duration based on amount
                        local baseDuration = washer.type == 'private' and Config.PrivateWashDuration or Config.PublicWashDuration
                        local duration = baseDuration + (amount * (Config.DurationPerMoney or 0.1)) -- 0.1 sec per $1

                        QBCore.Functions.Progressbar("money_wash", "Washing Money...", duration, false, true, {
                            disableMovement = true,
                            disableCarMovement = true,
                            disableMouse = false,
                            disableCombat = true,
                        }, {}, {}, {}, function()
                            -- Finish washing
                            TriggerServerEvent('extendedlabs:washMoney', WasherTemp[k], washer.fee)
                            WasherTemp[k] = nil
                        end, function()
                            QBCore.Functions.Notify("Money wash cancelled.", "error")
                            WasherTemp[k] = nil
                        end)
                    end
                }
            }
        })
    end
end)

-- Cleanup public washer props on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for k, obj in pairs(SpawnedWashers) do
            if DoesEntityExist(obj) then
                DeleteEntity(obj)
            end
        end
        SpawnedWashers = {}
    end
end)


-- Vendor ped
local VendorPed = nil
CreateThread(function()
    local model = `g_m_m_chigoon_01`
    if type(model) == "string" then model = GetHashKey(model) end

    RequestModel(model)
    local startTime = GetGameTimer()
    while not HasModelLoaded(model) and (GetGameTimer() - startTime) < 5000 do Wait(10) end
    if not HasModelLoaded(model) then
        print("^1[VENDOR] Failed to load model: "..tostring(model).."^0")
        return
    end

    local coords = Config.Vendor.coords
    VendorPed = CreatePed(4, model, coords.x, coords.y, coords.z + 0.5, coords.w, false, true)
    SetEntityInvincible(VendorPed, true)
    FreezeEntityPosition(VendorPed, true)
    SetBlockingOfNonTemporaryEvents(VendorPed, true)

    exports.ox_target:addLocalEntity(VendorPed, {
        {
            name = 'buy_wash_key',
            icon = 'fa-solid fa-key',
            label = 'Purchase Wash Access ($'..Config.Vendor.price..')',
            onSelect = function()
                TriggerServerEvent('extendedlabs:buyWashAccess')
            end
        }
    })

    print("^2[VENDOR] Vendor spawned successfully^0")
end)

-- Cleanup
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and VendorPed then
        DeleteEntity(VendorPed)
        VendorPed = nil
    end
end)