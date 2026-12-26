-- This isn't an actual database. This is a mock of a concept to store data at runtime to assist with
-- data manipulation and function execution. We will follow the basic CRUD principles (Create, Read, Update, Delete).

BZCCDatabase = {
    AICommands = {
        CMD_NONE = 0,
        CMD_SELECT = 1,
        CMD_STOP = 2,
        CMD_GO = 3,
        CMD_ATTACK = 4,
        CMD_FOLLOW = 5,
        CMD_FORMATION = 6, -- not used anywhere in code.
        CMD_PICKUP = 7,
        CMD_DROPOFF = 8,
        CMD_UNDEPLOY = 9,
        CMD_DEPLOY = 10,
        CMD_NO_DEPLOY = 11, -- Used by crigs, deploybuildings to indicate they can't do that there
        CMD_GET_REPAIR = 12,
        CMD_GET_RELOAD = 13,
        CMD_GET_WEAPON = 14,
        CMD_GET_CAMERA = 15, -- Human players only.
        CMD_GET_BOMB = 16,
        CMD_DEFEND = 17,
        CMD_RESCUE = 18,
        CMD_RECYCLE = 19,
        CMD_SCAVENGE = 20,
        CMD_HUNT = 21,
        CMD_BUILD = 22,
        CMD_PATROL = 23,
        CMD_STAGE = 24,
        CMD_SEND = 25,
        CMD_GET_IN = 26,
        CMD_LAY_MINES = 27,
        CMD_LOOK_AT = 28,
        CMD_SERVICE = 29,
        CMD_UPGRADE = 30,
        CMD_DEMOLISH = 31,
        CMD_POWER = 32,
        CMD_BACK = 33,
        CMD_DONE = 34,
        CMD_CANCEL = 35,
        CMD_SET_GROUP = 36,
        CMD_SET_TEAM = 37,
        CMD_SEND_GROUP = 38,
        CMD_TARGET = 39,
        CMD_INSPECT = 40,
        CMD_SWITCHTEAM = 41,
        CMD_INTERFACE = 42,
        CMD_LOGOFF = 43,
        CMD_AUTOPILOT = 44,
        CMD_MESSAGE = 45,
        CMD_CLOSE = 46,
        CMD_MORPH_SETDEPLOYED = 47,   -- For morphtanks
        CMD_MORPH_SETUNDEPLOYED = 48, -- For morphtanks
        CMD_MORPH_UNLOCK = 49,        -- For morphtanks
        CMD_BAILOUT = 50,
        CMD_BUILD_ROTATE = 51,        -- Update building rotations by 90 degrees.
        CMD_CMDPANEL_SELECT = 52,
        CMD_CMDPANEL_DESELECT = 53
    },
    AIPTypes = {
        AIPType0 = 0,
        AIPType1 = 1,
        AIPType2 = 2,
        AIPType3 = 3,
        AIPTypeA = 4,
        AIPTypeL = 5,
        AIPTypeS = 6,
        MAX_AIP_TYPE = 7
    },
    AIUnitTypes = {
        ANTI_AIR = "AntiAir",
        APC_PATROL = "APCPatrol",
        ASSAULT = "Assault",
        ASSAULT_DEFENDER = "AssaultDefender",
        ASSAULT_SERVICE = "AssaultService",
        BASE_PATROL = "BasePatrol",
        CARRIER = "Carrier",
        COMMANDER = "Commander",
        DROPSHIP_REQUEST = "DropshipRequest",
        LANDING_PAD = "LandingPad",
        PATROL = "Patrol",
        TURRET = "Turret",
        LIEUTENANT = "Lieutenant"
    },
    AnimalStates = {
        GRAZING = "Grazing",
        ATTACKING = "Attacking",
        FLEEING = "Fleeing",
        FOLLOWING = "Following",
    },
    AudioCategories = {
        AUDIO_CAT_UNKNOWN = 0,
        AUDIO_CAT_UNIT_DLG = 1,
        AUDIO_CAT_MISSION_DLG = 2,
        AUDIO_CAT_INTERFACE = 3,
        AUDIO_CAT_WEAPON = 4,
        AUDIO_CAT_ORDNANCE = 5,
        AUDIO_CAT_EXPLOSION = 6,
        AUDIO_CAT_ENGINE = 7,
        AUDIO_CAT_AMBIENT = 8,
        AUDIO_CAT_MUSIC = 9
    },
    BaneMaps = {
        "dunesi.trn",
        "chill.trn",
        "ground4.trn",
        "ground0.trn",
        "MPIIsland.trn",
        "sea_battle.trn"
    },
    Categories = {
        TEAM_SLOT_RECYCLER = 1,
        TEAM_SLOT_FACTORY = 2,
        TEAM_SLOT_ARMORY = 3,
        TEAM_SLOT_PRODUCER4 = 4,
        TEAM_SLOT_PRODUCER5 = 5,
        TEAM_SLOT_PRODUCER6 = 6,
        TEAM_SLOT_PRODUCER7 = 7,
        TEAM_SLOT_PRODUCER8 = 8,
        TEAM_SLOT_PRODUCER9 = 9,
        TEAM_SLOT_TRAINING = 10,
        TEAM_SLOT_BOMBERBAY = 11,
        TEAM_SLOT_SERVICE = 12,
        TEAM_SLOT_TECHCENTER = 13,
        TEAM_SLOT_COMMTOWER = 14,
        TEAM_SLOT_POWER = 15,
        TEAM_SLOT_COMM = 16,
        TEAM_SLOT_EXTRACTOR = 17,
        TEAM_SLOT_JAMMER = 18,
        TEAM_SLOT_SENSOR = 19,
        TEAM_SLOT_GUNTOWER = 20,
        TEAM_SLOT_SHIELDTOWER = 21,
        TEAM_SLOT_OFFENSE = 22,
        TEAM_SLOT_DEFENSE = 23,
        TEAM_SLOT_UTILITY = 24,
        TEAM_SLOT_SCAVENGER = 25,
        TEAM_SLOT_CONSTRUCT = 26,
        TEAM_SLOT_BOMBER = 27
    },
    Controls = {
        CTRL_BRACCEL = bit32.lshift(1, 0),
        CTRL_STEER = bit32.lshift(1, 1),
        CTRL_PITCH = bit32.lshift(1, 2),
        CTRL_STRAFE = bit32.lshift(1, 3),
        CTRL_JUMP = bit32.lshift(1, 4),
        CTRL_DEPLOY = bit32.lshift(1, 5),
        CTRL_EJECT = bit32.lshift(1, 6),
        CTRL_ABANDON = bit32.lshift(1, 7),
        CTRL_FIRE = bit32.lshift(1, 8)
    },
    CPUNames = {
        "SIR BRAMBLEY",
        "GrizzlyOne95",
        "BlackDragon",
        "Spymaster",
        "Autarch Katherlyn",
        "blue_banana",
        "Zorn",
        "Gravey",
        "VTrider",
        "Ultraken",
        "Darkvale",
        "Econchump",
        "Sev",
        "TheBonelord",
        "Lithium",
        "Uncle Kunckles"
    },
    Difficulty = {
        DIFFICULTY_EASY = 1,
        DIFFICULTY_MEDIUM = 2,
        DIFFICULTY_HARD = 3
    },
    DropshipRequestItemTimeToDelete = {
        5 * 60,
        7.5 * 60,
        10 * 60
    },
    DropshipStates = {
        CONDOR_LANDING = 1,
        CONDOR_REPLACE = 2,
        CONDOR_BUILD_UNITS = 3,
        CONDOR_OFFLOAD_UNITS = 4,
        CONDOR_LEAVE = 5,
        CONDOR_REMOVE = 6
    },
    DropshipUnits = {
        ["ScavengerDropship"] = "ivscav_x",
        ["ScrapDropship"] = "ivscrap_gh",
        ["LightDropship"] = "ivmisl_x",
        ["TurretDropship"] = "ivturr_x"
    },
    EventReturnCodes = {
        DoEjectPilot = 0,           -- Do 'standard' eject
        DoRespawnSafest = 1,        -- Respawn a 'PLAYER' at safest spawnpoint
        DLLHandled = 2,             -- DLL handled actions. Do nothing ingame
        DoGameOver = 3,             -- Game over, man.
        PREGETIN_DENY = 0,          -- Deny the pilot entry to the craft
        PREGETIN_ALLOW = 1,         -- Allow the pilot entry
        PREPICKUPPOWERUP_DENY = 0,  -- Deny the powerup from being picked up
        PREPICKUPPOWERUP_ALLOW = 1, -- Allow the powerup to be picked up
        PRESNIPE_KILLPILOT = 0,     -- Kill the pilot (1.0-1.3.6.4 default). Does still pass this to bullet hit code, where damage might also be applied
        PRESNIPE_ONLYBULLETHIT = 1, -- Do not kill the pilot. Does still pass this to bullet hit code, where damage might also be applied
    },
    Factions = {
        ISDF = 'i',
        SCION = 'f'
    },
    ISDFWeaponTable = {
        -- Cannons
        ATStabber = 'gatstab_c',
        PLStabber = 'gplstab_c',
        SPStabber = 'gspstab_c',
        Plasma = 'gplasma_c',
        Blast = 'gblast_c',
        -- Guns
        Minigun = 'gminigun_c',
        Pummel = 'gpummel_c',
        Laser = 'glaser_c',
        Chain = 'gchain_c',
        -- Missiles
        FAF = 'gfafmsl_c',
        Shadower = 'gshadow_c',
        Tag = 'gtaggun_c',
        -- Mortars
        Mortar = 'gmortar',
        Splinter = 'gsplint',
        MDM = 'gmdmgun'
    },
    MAX_FLOAT = 3.402823466e+38,
    MireMaps = {
        "bridges.trn",
        "mpicanyons.trn",
        "iacirclebzcc.trn",
        "iadustbzcc.trn",
        "iaentrapbzcc.trn",
        "iafirebzcc.trn",
        "iafortbzcc.trn",
        "iaghzonebzcc.trn"
    },
    Missions = {
        ISDF01 = "This is Not a Drill",
        ISDF02 = "A Simple S & R",
        ISDF03 = "We Have Hostiles",
        ISDF04 = "Too Hot",
        ISDF05 = "The Dark Planet",
        ISDF06 = "The Wormhole",
        ISDF07 = "Through the Looking Glass",
        ISDF08 = "Get Help",
        ISDF09 = "Rumble in the Jungle",
        ISDF10 = "Snow Blind",
        ISDF11 = "On Thin Ice",
        ISDF12 = "Counterattack",
        ISDF13 = "Payback",
        ISDF14 = "Fanning the Fire",
        ISDF15 = "A Traitor's Fate",
        ISDF16 = "Hole in One",
        ISDF17 = "Core",
        SCION01 = "Transformation",
        SCION02 = "Ambush",
        SCION03 = "The AAN",
        SCION04 = "Escort",
        SCION05 = "Braddock"
    },
    NetlistVars = {
        NETLIST_MPVehicles = 0,
        NETLIST_StratStarting = 1,
        NETLIST_Recyclers = 2,
        NETLIST_AIPs = 3,
        NETLIST_Animals = 4,
        NETLIST_STCTFGoals = 5,
        NETLIST_IAHumanRecyList = 6,
        NETLIST_IACPURecyclers = 7,
        NETLIST_IAAIPs = 8
    },
    PortalUnits = {
        ["ScavengerDropship"] = "fvscav_x",
        ["ScrapDropship"] = "fvscrap_gh",
        ["LightDropship"] = "fvsent_x",
        ["TurretDropship"] = "fvturr_x"
    },
    ScionWeaponTable = {
        -- Cannons
        Plasma = 'gsplasma_c',
        Quill = 'gquill_c',
        Sonic = 'gsonic_c',
        Arc = 'garc_c',
        -- Guns
        Ion = 'giongn_c',
        EMP = 'glock_c',
        Gauss = 'ggauss_c',
        -- Missiles
        Stinger = 'stinger_c',
        Multilock = 'gmlock_c',
        -- Shield
        Absorb = 'gabsorb',
        Deflect = 'gdeflect',
        Stasis = 'gshield'
    },
    ShellVariables = {
        CAN_RESPAWN = "options.instant.bool0",
        INTRO_SCENE_ENABLED = "options.instant.introScene",
        RTS_MODE_ENABLED = "options.instant.rtsMode",
        WILDLIFE_ENABLED = "options.instant.wildlife",
        HIS_RACE = "options.instant.hisrace",
        MY_RACE = "options.instant.myrace",
        DIFFICULTY = "options.instant.difficulty",
        AIP_STRING = "options.instant.string0",
        COMMANDER_ENABLED = "options.instant.aiCommander",
        MPI_DIFFICULTY = "network.session.ivar127",
        MPI_INTRO_SCENE_ENABLED = "network.session.ivar126",
        MPI_WILDLIFE_ENABLED = "network.session.ivar125",
        MPI_COMMANDER_ENABLED = "network.session.ivar124",
        MPI_SNIPEABLE_ENEMIES = "network.session.ivar123",
        MPI_CPU_TEAM_RACE = "network.session.ivar13",
        MPI_PLAYER_COUNT = "network.session.ivar64"
    },
    SubtitlePanelSizes = {
        SubtitlesPanel = 0,
        SubtitlesPanelMedium = 1,
        SubtitlesPanelLarge = 2
    },
    TauntTypes = {
        TAUNTS_GameStart = 0,
        TAUNTS_NewHuman = 1,
        TAUNTS_LeftHuman = 2,
        TAUNTS_HumanShipDestroyed = 3,
        TAUNTS_HumanRecyDestroyed = 4,
        TAUNTS_CPURecyDestroyed = 5,
        TAUNTS_Random = 6,
        TAUNTS_VSR_EasterEgg = 7,
        TAUNTS_Attack = 8,
        TAUNTS_Category9 = 9,
        TAUNTS_Category10 = 10,
        TAUNTS_Category11 = 11,
        TAUNTS_Category12 = 12,
        TAUNTS_Category13 = 13,
        TAUNTS_Category14 = 14,
        TAUNTS_Category15 = 15
    },
    TeamRelationships = {
        TEAMRELATIONSHIP_INVALIDHANDLE = 0, -- One or both handles is invalid
        TEAMRELATIONSHIP_SAMETEAM = 1,      -- Team # for both items is the same
        TEAMRELATIONSHIP_ALLIEDTEAM = 2,    -- Team # isn't identical, but teams are allied
        TEAMRELATIONSHIP_ENEMYTEAM = 3      --Team # isn't identical, and teams are enemies
    }
}

return BZCCDatabase;
