Config = {}

-- Entrance to wash facility (requires wash_access)
Config.Entrance = {
    coords = vec4(614.82, 2783.89, 43.39, 90.0), -- Outside entrance
    insideCoords = vec4(1138.0, -3198.0, -39.7, 90.0) -- Where player spawns inside
}

-- Exit from wash facility (no item required)
Config.Exit = {
    coords = vec4(1138.14, -3199.45, -39.56, 270.0), -- Inside exit point
    outsideCoords = vec4(614.76, 2784.13, 43.48, 2.18) -- Where player spawns outside
}

-- Fees
Config.PrivateWashFee = 0.10 -- 10% fee
Config.PublicWashFee = 0.20  -- 20% fee
Config.MaxWashAmount = 50000 -- Optional max wash per interaction
Config.PrivateWashDuration = 10000  -- 10 seconds
Config.PublicWashDuration  = 20000  -- 20 seconds
Config.DurationPerMoney = 0.75  -- 0.05 seconds per $1 (adjust to make faster/slower)

-- Unified washers table (private + public)
Config.WashersAll = {
    -- Private washers (lab, no prop)
    {coords = vec4(1122.41, -3194.42, -40.4, 0.12), fee = Config.PrivateWashFee, type = 'private'},
    {coords = vec4(1123.71, -3194.38, -40.4, 357.88), fee = Config.PrivateWashFee, type = 'private'},
    {coords = vec4(1125.58, -3194.25, -40.4, 356.66), fee = Config.PrivateWashFee, type = 'private'},
    {coords = vec4(1126.97, -3194.26, -40.4, 3.54), fee = Config.PrivateWashFee, type = 'private'},


    -- Public washers (with props)
    {coords = vec4(621.14, 2788.93, 42.14, 180.61), fee = Config.PublicWashFee, type = 'public', model = `prop_washer_02`},
    {coords = vec4(621.05, 2791.48, 42.13, 185.18), fee = Config.PublicWashFee, type = 'public', model = `prop_washer_01`},
    {coords = vec4(620.52, 2793.86, 42.14, 179.05), fee = Config.PublicWashFee, type = 'public', model = `prop_rub_washer_01`}
}

Config.Vendor = {
    model = `g_m_m_chigoon_01`, -- change to any ped model
    coords = vec4(621.3, 2786.0, 42, 89.07), -- outside near entrance
    price = 7500, -- price for wash_access
    item = 'wash_access'
}


