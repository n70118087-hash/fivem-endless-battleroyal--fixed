Config = {}


Config.Locale = 'pl' -- 'pl', 'en'
Config.Debug = false 


Config.Commands = {
    setup = 'brsetup',       
    stop = 'brstop',         
    list = 'brlista',        
    test = 'brtest'         
}


Config.Framework = 'esx' -- 'esx', 'qbcore', 'custom'
Config.Target = 'ox_target' -- 'ox_target', 'qb-target', 'custom'
Config.Notifications = 'ox_lib' -- 'ox_lib', 'esx', 'qbcore', 'custom'

Config.CayoCenter = vector3(4982.0, -4718.0, 15.0)
Config.InitialRadius = 1500.0
Config.ShrinkAmount = 250.0

-- time is in milliseconds
Config.FirstShrinkTime = 210000 
Config.NormalShrinkTime = 150000 

Config.DamageOutside = 10
Config.Bucket = 1337
Config.WarmupTime = 25000 


Config.LobbySpawn = vector3(1286.7794, -3226.3037, 5.9039) 


Config.Reward = {
    enabled = true,
    account = 'money',
    amount = 100000
}

-- add your own items from if u wanna let them keep smt into battle royale, for example if you want them to keep their clothes or something else, add it here and then check for it in the revive function on the server side to give it back to them after they get revived.
Config.KeptItems = {
    'clothes_hat',
    'clothes_ears',
    'clothes_tshirt',
    'clothes_torso',
    'clothes_arms',
    'clothes_pants',
    'clothes_shoes',
    'clothes_mask',
    'clothes_glasses',
    'clothes_vest',
    'clothes_bag',
    'clothes_watch',
    'clothes_chain',
    'clothes_bracelet'
    
}

Config.Cars = {
    models = {'crusader', 'mesa3', 'winky', 'kamacho'},
    spawns = {
        vector4(4498.7720, -4499.8237, 4.1870, 286.5371),
        vector4(5017.0703, -4551.5312, 8.6442, 270.8479),
        vector4(5169.3428, -4698.6860, 2.1974, 10.8213),
        vector4(4928.4507, -4904.6577, 3.5448, 223.8590),
        vector4(3931.6606, -4709.1055, 4.2140, 257.2180),
        vector4(4297.7915, -4542.7739, 4.1445, 295.3880),
        vector4(4496.5820, -4449.8687, 4.1506, 211.7785),
        vector4(5173.4961, -5095.8115, 3.2092, 210.9599),
        vector4(5154.2949, -5245.3599, 8.5029, 189.9751),
        vector4(5312.5244, -5240.4990, 32.5953, 233.1468),
        vector4(5426.4946, -5276.5308, 32.1606, 339.9099),
        vector4(5479.9067, -5161.1191, 13.4177, 243.8417),
        vector4(5244.1382, -5418.0293, 64.9267, 178.1074),
        vector4(5277.1538, -5412.4385, 65.8782, 220.3645),
        vector4(5120.6665, -5515.5767, 54.2255, 304.7591),
        vector4(5092.9556, -5726.8984, 15.7736, 47.1368),
        vector4(4916.9331, -5806.5845, 24.0659, 69.2231),
        vector4(4897.6851, -5469.0820, 30.1703, 184.3196),
    }
}

Config.Motorcycles = {
    models = {'sanchez', 'bf400', 'manchez2'},
    spawns = {
        vector4(4950.0, -5160.0, 2.5, 45.0),
        vector4(4915.0, -5120.0, 2.5, 90.0),
        vector4(4700.0, -4400.0, 4.0, 210.0),
        vector4(5100.0, -4600.0, 4.0, 300.0),
        vector4(4901.2246, -4492.7959, 9.8640, 273.1772),
        vector4(4950.2153, -4751.8848, 8.2426, 205.3728),
        vector4(5111.5581, -4923.1421, 16.4879, 234.6577),
        vector4(5126.2354, -5209.0967, 2.8908, 263.6195),
        vector4(5283.0947, -5095.0601, 13.9513, 243.7741),
        vector4(5398.2700, -5179.2861, 31.2754, 234.1999),
        vector4(5582.6870, -5235.6382, 15.2839, 121.4408),
        vector4(5358.8579, -5459.0151, 50.5420, 148.1465),
        vector4(4986.4092, -5588.4097, 24.1799, 34.6313),
        vector4(4968.2974, -5487.7969, 31.4470, 359.2495),
        vector4(4847.9600, -5417.8804, 18.4442, 337.0911),
    }
}

Config.PlayerSpawns = {
    vector3(4981.1, -5171.1, 645.6639), vector3(4900.5, -5243.2, 645.6639), vector3(4726.2, -5126.3, 645.6639),
    vector3(4532.1, -5000.1, 645.6639), vector3(4400.0, -4800.0, 645.6639), vector3(4500.0, -4500.0, 645.6639),
    vector3(4700.0, -4400.0, 645.6639), vector3(4900.0, -4400.0, 645.6639), vector3(5100.0, -4600.0, 645.6639),
    vector3(5200.0, -4800.0, 645.6639), vector3(4049.2468, -4488.5908, 645.6639), vector3(4377.2085, -5269.1475, 645.6639),
    vector3(4755.5200, -3960.6377, 645.6639), vector3(5269.9473, -4306.1216, 645.6639), vector3(5758.0352, -4854.5728, 645.6639),
    vector3(4598.9409, -5041.1221, 645.6639), vector3(4586.3613, -5435.1680, 645.6639), vector3(4622.4395, -6004.4839, 645.6639),
    vector3(5070.4380, -6073.6025, 645.6639), vector3(5269.2734, -6086.5957, 645.6639), vector3(5656.5972, -5968.5635, 645.6639),
    vector3(5777.3848, -5476.3052, 645.6639), vector3(5468.7520, -5581.0078, 645.6639), vector3(5267.1001, -5506.0054, 645.6639),
    vector3(4899.6343, -5599.0127, 645.6639), vector3(5045.6963, -5168.5581, 645.6639), vector3(5285.5571, -4825.8721, 645.6639),
    vector3(4918.7559, -4719.3315, 645.6639), vector3(4518.4775, -4628.4238, 645.6639), vector3(4919.7031, -5237.2285, 645.6639),
    vector3(3867.0679, -4705.0454, 645.6639), vector3(4270.5869, -4500.1982, 645.6639), vector3(5461.4751, -5322.0137, 645.6639)
}

Config.CrateSpawns = {
    vector3(4956.8013, -5156.7202, 2.4388), vector3(4910.5, -5233.2, 2.5), vector3(4746.3525, -5105.4521, 2.5606),
    vector3(4542.1, -4990.1, 2.5), vector3(4491.6597, -4732.6006, 9.5404), vector3(4510.0, -4490.0, 4.0),
    vector3(4710.0, -4390.0, 5.0), vector3(4910.0, -4390.0, 4.0), vector3(5110.0, -4590.0, 5.0),
    vector3(5155.0767, -4812.2603, 0.4985), vector3(3902.0, -4696.7, 5.0), vector3(4370.9, -4575.0, 4.0),
    vector3(5087.6323, -4891.4199, 16.0501), vector3(5005.5942, -4923.5977, 8.4505), vector3(4936.6, -4905.1, 5.0),
    vector3(4875.2998, -4624.8999, 13.7770), vector3(4819.1, -4307.8, 5.5), vector3(4622.4, -4458.8, 4.0),
    vector3(4924.6, -5244.2, 4.0), vector3(5140.4126, -5243.9390, 26.2919), vector3(5405.1001, -5204.7998, 32.4139),
    vector3(5320.7964, -5308.4990, 34.9168), vector3(5046.7998, -5110.8999, 5.1581), vector3(5434.7998, -5451.1001, 40.2070),
    vector3(5225.1001, -5397.3999, 66.6648), vector3(4900.6963, -5336.2993, 35.6060), vector3(4983.8999, -5707.2002, 18.8916),
    vector3(4904.8003, -5827.5908, 27.1914), vector3(5483.7998, -5840.2002, 18.4152), vector3(5607.5938, -5659.5996, 9.5208),
    vector3(5091.4673, -4682.9482, 1.4074), vector3(5162.6, -4617.1, 4.0), vector3(4763.7, -4780.1, 4.0),
    vector3(4600.8970, -4886.9985, 16.3995), vector3(4513.8970, -4641.1982, 10.1282), vector3(4817.6001, -5020.9028, 31.6243),
    vector3(4797.4, -4306.0, 5.0), vector3(4262.2002, -4357.8999, 21.2073),
    vector3(4592.1807, -4876.3979, 17.1320), vector3(4619.2690, -4765.7935, 10.7737), vector3(4437.6567, -4568.6997, 2.1524),
    vector3(4516.8892, -4549.8018, 3.1273), vector3(4998.5225, -4410.4492, 4.0275), vector3(5212.9565, -4617.3687, 5.1294),
    vector3(5181.8652, -4662.3838, 2.5146), vector3(5183.5591, -5157.9126, 2.6841), vector3(4919.2188, -5279.0781, 5.9723),
    vector3(5205.1338, -5313.3306, 25.9974), vector3(5397.1489, -5166.6299, 30.3329), vector3(5532.6162, -5227.1562, 11.9956),
    vector3(5545.7759, -5338.7715, 23.5303), vector3(5596.2563, -5459.5703, 9.7231), vector3(5498.0938, -5588.0000, 14.0720),
    vector3(5258.0747, -5686.5522, 34.5798), vector3(5099.7329, -5722.6196, 15.7741), vector3(4715.2573, -5669.7998, 23.3717),
    vector3(4875.7905, -5817.0156, 31.1448), vector3(4888.6196, -5737.7749, 25.3507), vector3(4862.0205, -5530.2944, 29.5306),
    vector3(4856.9111, -5337.9829, 12.1868), vector3(4861.2471, -5156.1870, 1.5484), vector3(4861.5322, -4912.0415, 1.3824),
    vector3(4744.0186, -4694.2383, 1.3952), vector3(4574.3110, -4664.1885, 5.1910), vector3(4534.0522, -4654.8779, 10.6809),
    vector3(4371.2632, -4590.4580, 3.1947), vector3(3949.3633, -4774.3999, 2.1425), vector3(4767.2065, -4774.5171, 3.8550),
    vector3(4885.3467, -4612.3804, 14.6207), vector3(4877.1655, -4638.9751, 13.6867), vector3(5012.3467, -4659.0908, 6.2719),
    vector3(5074.4824, -4599.8701, 10.4425), vector3(5175.5498, -4658.8892, 6.5356), vector3(5200.9600, -4934.1367, 20.4438),
    vector3(5296.6196, -5060.8149, 17.5790), vector3(4985.1582, -5872.5649, 18.9040), vector3(4982.2036, -5875.1934, 19.9226),
    vector3(4803.2109, -5877.6401, 22.8433), vector3(4779.1528, -5986.3950, 21.1865), vector3(4667.2812, -5086.0054, 12.2413),
    vector3(5159.5225, -5060.1523, 2.9373),vector3(5180.6831, -5001.4849, 12.4704), vector3(5248.3208, -5341.0190, 45.0453),
    vector3(5312.7358, -5605.2593, 63.7912), vector3(4821.4004, -5543.3711, 22.4277), vector3(4918.4902, -5072.6519, 1.2795),
    vector3(4697.3813, -4656.5190, 2.0163), vector3(4412.8594, -4431.5098, 4.5561), vector3(4918.5737, -4723.0317, 11.6882),
    vector3(5552.8481, -5365.1089, 24.0485), vector3(5454.4619, -5645.2134, 35.5566), vector3(5123.1650, -4850.1724, 8.0533),
    vector3(5123.1650, -4850.1724, 8.0533), vector3(5149.3779, -5129.6865, 6.9303),
}

Config.CrateModel = `prop_box_wood02a_pu`

Config.LootPool = {
Weapons = {
        { name = 'WEAPON_PISTOL', min = 1, max = 1 }, { name = 'WEAPON_COMBATPISTOL', min = 1, max = 1 },
        { name = 'WEAPON_APPISTOL', min = 1, max = 1 }, { name = 'WEAPON_PISTOL50', min = 1, max = 1 },
        { name = 'WEAPON_HEAVYPISTOL', min = 1, max = 1 }, { name = 'WEAPON_MACHINEPISTOL', min = 1, max = 1 },
        { name = 'WEAPON_REVOLVER', min = 1, max = 1 }, { name = 'WEAPON_FLAREGUN', min = 1, max = 1 },
        { name = 'WEAPON_MICROSMG', min = 1, max = 1 }, { name = 'WEAPON_SMG', min = 1, max = 1 },
        { name = 'WEAPON_ASSAULTSMG', min = 1, max = 1 }, { name = 'WEAPON_COMBATPDW', min = 1, max = 1 },
        { name = 'WEAPON_MINISMG', min = 1, max = 1 },
        { name = 'WEAPON_ASSAULTRIFLE', min = 1, max = 1 }, { name = 'WEAPON_CARBINERIFLE', min = 1, max = 1 },
        { name = 'WEAPON_ADVANCEDRIFLE', min = 1, max = 1 }, { name = 'WEAPON_SPECIALCARBINE', min = 1, max = 1 },
        { name = 'WEAPON_BULLPUPRIFLE', min = 1, max = 1 }, { name = 'WEAPON_COMPACTRIFLE', min = 1, max = 1 },
        { name = 'WEAPON_TACTICALRIFLE', min = 1, max = 1 }, { name = 'WEAPON_HEAVYRIFLE', min = 1, max = 1 },
        { name = 'WEAPON_PUMPSHOTGUN', min = 1, max = 1 }, { name = 'WEAPON_SAWNOFFSHOTGUN', min = 1, max = 1 },
        { name = 'WEAPON_ASSAULTSHOTGUN', min = 1, max = 1 }, { name = 'WEAPON_BULLPUPSHOTGUN', min = 1, max = 1 },
        { name = 'WEAPON_HEAVYSHOTGUN', min = 1, max = 1 }, { name = 'WEAPON_DBLSHOTGUN', min = 1, max = 1 },
        { name = 'WEAPON_SNIPERRIFLE', min = 1, max = 1 }, { name = 'WEAPON_MARKSMANRIFLE', min = 1, max = 1 },
        { name = 'WEAPON_MOLOTOV', min = 1, max = 3 }, { name = 'WEAPON_GRENADE', min = 1, max = 3 },
        { name = 'WEAPON_PROXMINE', min = 1, max = 2 }, { name = 'WEAPON_STICKYBOMB', min = 1, max = 3 },
        { name = 'WEAPON_SMOKEGRENADE', min = 1, max = 3 },
        { name = 'WEAPON_MACHETE', min = 1, max = 1 }, { name = 'WEAPON_SWITCHBLADE', min = 1, max = 1 },
        { name = 'WEAPON_KNIFE', min = 1, max = 1 }, { name = 'WEAPON_BAT', min = 1, max = 1 },
        { name = 'WEAPON_BATTLEAXE', min = 1, max = 1 }, { name = 'WEAPON_CROWBAR', min = 1, max = 1 },
        { name = 'WEAPON_MUSKET', min = 1, max = 1 },   { name = 'WEAPON_NAVYREVOLVER', min = 1, max = 1 },
    },
    Ammo = { 
        { name = 'ammo-9', min = 30, max = 90 }, { name = 'ammo-rifle', min = 30, max = 90 },
        { name = 'ammo-shotgun', min = 10, max = 24 }, { name = 'ammo-50', min = 30, max = 45 }, 
        { name = 'ammo-flare', min = 5, max = 10 }, { name = 'ammo-sniper', min = 10, max = 20 },
        { name = 'ammo-45', min = 30, max = 90 }, { name = 'ammo-musket', min = 10, max = 30 },
        { name = 'ammo-44', min = 30, max = 90 }
    },
    Items = {
        { name = 'bandage', min = 1, max = 5 }, { name = 'vest_normal', min = 1, max = 2 }
    }
}

Config.AirdropModel = `prop_drop_crate_01_box`

Config.AirdropLootPool = {
    Weapons = {
        { name = 'WEAPON_SPECIALCARBINE_MK2', min = 1, max = 1 },
        { name = 'WEAPON_COMBATMG_MK2', min = 1, max = 1 },
        { name = 'WEAPON_HEAVYSNIPER_MK2', min = 1, max = 1 },
        { name = 'WEAPON_RPG', min = 1, max = 1 },
        { name = 'WEAPON_GRENADELAUNCHER', min = 1, max = 1 },
    },
    Ammo = {
        { name = 'ammo-rifle', min = 150, max = 300 },
        { name = 'ammo-rifle2', min = 150, max = 300 },
        { name = 'ammo-heavysniper', min = 20, max = 40 },
        { name = 'ammo-rocket', min = 2, max = 5 },
        { name = 'ammo-grenade', min = 5, max = 10 }
    },
    Items = {
        { name = 'vest_normal', min = 1, max = 2 },
        { name = 'bandage', min = 5, max = 10 }
    }
}