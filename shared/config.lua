Config = {}

Config.Language = 'pl'

Config.Cooldown = 3000

Config.SyncRange = 350.0

Config.Anim = {
    place = { dict = 'anim@mp_fireworks', clip = 'place_firework_3_box', duration = 2500 },
    light = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer', flag = 1, duration = 3000 },
}

Config.Lighter = {
    item = 'lighter',
    prop = { model = 'p_cs_lighter_01', bone = 57005, pos = vec3(0.12, 0.03, -0.02), rot = vec3(-90.0, 0.0, 0.0) },
}

Config.PlacedTimeout = 15 * 60 * 1000

local COLORS = {
    { 255, 40, 40 }, { 40, 120, 255 }, { 255, 215, 0 }, { 60, 255, 90 }, { 255, 255, 255 }, { 200, 60, 255 },
}

local AERIAL = {
    asset = 'proj_indep_firework_v2',
    names = { 'scr_firework_indep_burst_rwb', 'scr_firework_indep_spiral_burst_rwb', 'scr_firework_indep_ring_burst_rwb' },
    colors = COLORS,
    scale = 1.0,
}

local AERIAL_BIG = {
    asset = 'proj_xmas_firework',
    names = { 'scr_firework_xmas_burst_rgw', 'scr_firework_xmas_ring_burst_rgw', 'scr_firework_xmas_spiral_burst_rgw', 'scr_firework_xmas_repeat_burst_rgw' },
    colors = COLORS,
    scale = 1.6,
}

local CUSTOM = {
    asset = 'npk_newyear_fx',
    names = { 'npk_fw_willow', 'npk_fw_crossette', 'npk_fw_crackle' },
    scale = 1.0,
}

local CUSTOM_BIG = {
    asset = 'npk_newyear_fx',
    names = { 'npk_fw_willow', 'npk_fw_crossette', 'npk_fw_crackle', 'npk_fw_heart' },
    scale = 1.0,
}

local FINALE = { asset = 'npk_newyear_fx', names = { 'npk_fw_2027' }, scale = 1.0 }

Config.FuseFx = { asset = 'scr_indep_fireworks', name = 'scr_indep_firework_trail_spawn', scale = 0.15 }

Config.FuseSound = { asset = 'scr_indep_fireworks', name = 'scr_indep_firework_fountain', interval = 1200 }

local TRAIL = { asset = 'scr_indep_fireworks', name = 'scr_indep_firework_trail_spawn', scale = 0.6 }

Config.Fireworks = {
    WEAPON_PETARDA = {
        type = 'grenade',
        fuse = 2500,
        model = 'w_am_flare',
        visual = { model = 'npk_fw_petarda', scale = 3.0, offset = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        sound = { files = { 'petarda_1.ogg', 'petarda_2.ogg', 'petarda_3.ogg' }, volume = 0.8, range = 120.0 },
        burst = { asset = 'proj_indep_firework_v2', names = { 'scr_firework_indep_burst_rwb' }, colors = { { 255, 255, 255 } }, scale = 0.25 },
        explosion = { type = 0, damage = 1.0, audible = false, invisible = true, shake = 0.0 },
        killRadius = 0.7,
        shake = { radius = 6.0, amplitude = 0.08 },
    },

    fontanna = {
        type = 'fountain',
        prop = 'npk_fw_fontanna',
        fuseOffset = vec3(0.0162, 0.0, 0.1713),
        fuse = 3000,
        duration = 20000,
        interval = 1200,
        linger = 4000,
        hurt = { radius = 1.2, amount = 4, burn = 1500 },
        effect = { asset = 'scr_indep_fireworks', names = { 'scr_indep_firework_fountain' }, scale = 1.0 },
    },

    rakieta = {
        type = 'rocket',
        prop = 'npk_fw_rakieta',
        fuseOffset = vec3(0.0131, -0.0301, 0.3799),
        fuse = 6000,
        height = 70.0,
        flight = 2600,
        bursts = 1,
        hurt = { radius = 1.5, amount = 15, burn = 1500 },
        trail = TRAIL,
        burst = CUSTOM,
        explosion = { type = 38, invisible = true, shake = 0.0 },
        directExplosion = { type = 0, damage = 1.0, invisible = true, shake = 0.4 },
        killRadius = 0.9,
    },

    bateria_16 = {
        type = 'battery',
        prop = 'npk_fw_bateria_16',
        fuseOffset = vec3(0.0980, 0.0081, 0.0093),
        fuse = 4000,
        shots = 16,
        interval = 900,
        rise = 2000,
        height = 55.0,
        heightVariance = 15.0,
        spread = 6.0,
        hurt = { radius = 1.5, amount = 8, burn = 1500 },
        trail = TRAIL,
        launch = { asset = 'scr_indep_fireworks', names = { 'scr_indep_firework_shotburst' }, scale = 0.5 },
        burst = CUSTOM,
        explosion = { type = 38, invisible = true, shake = 0.0 },
        directExplosion = { type = 0, damage = 1.0, invisible = true, shake = 0.4 },
        killRadius = 0.9,
    },

    WEAPON_KOBRA = {
        type = 'grenade',
        fuse = 3000,
        model = 'w_am_flare',
        visual = { model = 'npk_fw_kobra', scale = 2.0, offset = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        sound = { files = { 'kobra_1.ogg', 'kobra_2.ogg', 'kobra_3.ogg' }, volume = 1.0, range = 250.0 },
        burst = { asset = 'proj_indep_firework_v2', names = { 'scr_firework_indep_burst_rwb' }, colors = { { 255, 220, 150 } }, scale = 0.45 },
        ragdoll = { radius = 4.0, time = 2500 },
        explosion = { type = 0, damage = 1.0, audible = false, invisible = true, shake = 0.0 },
        killRadius = 0.7,
        shake = { radius = 15.0, amplitude = 0.4 },
    },

    rakieta_xl = {
        type = 'rocket',
        prop = 'npk_fw_rakieta_xl',
        fuseOffset = vec3(0.0183, -0.0490, 0.5571),
        fuse = 3000,
        height = 75.0,
        flight = 2800,
        bursts = 4,
        burstInterval = 350,
        hurt = { radius = 2.0, amount = 25, burn = 1500 },
        trail = TRAIL,
        burst = CUSTOM_BIG,
        explosion = { type = 38, invisible = true, shake = 0.1 },
        directExplosion = { type = 0, damage = 1.0, invisible = true, shake = 0.4 },
        killRadius = 0.9,
    },

    rakieta_2027 = {
        type = 'rocket',
        prop = 'npk_fw_rakieta_xl',
        fuseOffset = vec3(0.0183, -0.0490, 0.5571),
        fuse = 6000,
        height = 70.0,
        flight = 3000,
        bursts = 1,
        text = {
            lines = { 'Szczęśliwego', 'Nowego Roku', '2027' },
            colors = {
                { '#d8fbff', '#35c8ff', '#2f5bff' },
                { '#ffe0f4', '#ff4fb4', '#a032ff' },
                { '#fff8d0', '#ffc62e', '#ff5a1f' },
            },
            width = 110.0,
            minDistance = 90.0,
            duration = 12000,
        },
        hurt = { radius = 2.0, amount = 25, burn = 1500 },
        trail = TRAIL,
        burst = CUSTOM,
        explosion = { type = 38, invisible = true, shake = 0.1 },
        directExplosion = { type = 0, damage = 1.0, invisible = true, shake = 0.4 },
        killRadius = 0.9,
    },

    bateria_50 = {
        type = 'battery',
        prop = 'npk_fw_bateria_50',
        fuseOffset = vec3(0.1730, 0.0081, 0.0308),
        fuse = 5000,
        shots = 50,
        interval = 450,
        rise = 2400,
        height = 80.0,
        heightVariance = 30.0,
        spread = 15.0,
        hurt = { radius = 2.0, amount = 12, burn = 1500 },
        trail = TRAIL,
        launch = { asset = 'scr_indep_fireworks', names = { 'scr_indep_firework_shotburst', 'scr_indep_firework_starburst' }, scale = 0.7 },
        burst = CUSTOM_BIG,
        finale = FINALE,
        explosion = { type = 38, invisible = true, shake = 0.05 },
        directExplosion = { type = 0, damage = 1.0, invisible = true, shake = 0.4 },
        killRadius = 0.9,
    },
}
