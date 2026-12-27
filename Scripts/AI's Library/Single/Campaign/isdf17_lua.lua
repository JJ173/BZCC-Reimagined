--[[
    BZCC ISDF17 Lua Mission Script
    Written by AI_Unit
--]]

-- Fix for finding files outside of this script directory.
assert(load(assert(LoadFile("_requirefix.lua")), "_requirefix.lua"))()

require("_GlobalVariables")
require("_HelperFunctions")

local _BZCCDatabase = require("_BZCCDatabase")
local _Cooperative = require("_Cooperative")
local _SaveLoad = require("_SaveLoad")
local _Subtitles = require('_Subtitles')

-- =========================
-- Variables
-- =========================

local m_GameTPS = GetTPS()
local m_MissionName = _BZCCDatabase.Missions.ISDF17

-- Time between "Supplies" for difficulty.
local SupplyDropCooldown = { 30, 45, 60 }

-- Weapons for the fishies for difficulty.
local FishWeapons = { "gcoretur", "giongn_c", "ggauss_c" }

-- Weapons for the Scouts for difficulty.
local ScoutWeapons = { "gsplasma_c", "gquill_c", "garc_c" }

-- Constants that don't require sync.
local NEW_PLAYER_HEALTH = 4000
local MAX_TIME_VALUE = 999999.9

local FISH_ODF = 'fc111100'
local NOZ_MINE_ODF = 'noz_mine'
local NOZ_ODF = 'ibnozz01_x'
local SCOUT_ODF = 'fvscout_r17'
local STASIS_ODF = 'gshield'
local MINE_ODF = 'Cseeker'
local DROPSHIP_ODF = 'ivpdrop2'
local MALFUNCTIONING_ROBOT_ODF = 'malfunctioning_bot'

local MissionPhase = {
    FIND_CORE = 1,
    BOSS = 2,
    RETREAT = 3
}

local FindCoreState = {
    INTRO = 1,
    INTRO_MESSAGE = 2,
    SHIELD_PHASE = 3
}

local BossState = {
    INTRO = 1,
    HIGHLIGHT = 2,
    RAISE_SHIELDS = 3,
    FIGHT = 4,
    LOWER_SHIELDS = 5
}

local RetreatState = {
    INTRO = 1,
    YELL = 2,
    TIMER = 3,
    RUN = 4
}

local Mission = {
    m_MissionTime = 0,
    m_MissionDifficulty = 0,

    m_HostTeam = 1,
    m_AlliedTeam = 5,
    m_EnemyTeam = 6,

    -- Specific to mission.
    m_PlayerPilotODF = "ispilo_x",
    -- Specific to mission.
    m_PlayerShipODF = "ivtank_x",

    m_Audioclip = nil,
    m_AudioTimer = 0,

    m_Core = nil,
    m_BigDaddy = nil,

    m_ShieldA = nil,
    m_ShieldB = nil,
    m_ShieldC = nil,
    m_ShieldD = nil,
    m_ShieldE = nil,
    m_ShieldF = nil,

    m_TriggerA = nil,
    m_TriggerB = nil,
    m_TriggerC = nil,
    m_TriggerD = nil,
    m_TriggerE = nil,
    m_TriggerF = nil,

    m_HolderA = nil,
    m_HolderB = nil,
    m_HolderC = nil,
    m_HolderD = nil,
    m_HolderE = nil,
    m_HolderF = nil,

    m_CollapseA = nil,
    m_CollapseB = nil,
    m_CollapseC = nil,

    m_Turret1 = nil,
    m_Turret2 = nil,
    m_Turret3 = nil,

    m_Dropship = nil,

    m_Dropper1 = nil,
    m_Dropper1b = nil,
    m_Dropper2 = nil,
    m_Dropper2b = nil,
    m_Dropper3 = nil,
    m_Dropper4 = nil,
    m_Dropper5 = nil,
    m_Dropper6 = nil,
    m_Dropper7 = nil,
    m_Dropper8 = nil,
    m_Dropper9 = nil,
    m_Dropper10 = nil,
    m_Dropper11 = nil,

    m_Noz1 = nil,
    m_Noz2 = nil,
    m_Noz3 = nil,
    m_Noz4 = nil,

    m_Noz1Shield = nil,
    m_Noz2Shield = nil,
    m_Noz3Shield = nil,
    m_Noz4Shield = nil,

    m_Spawner1 = nil,
    m_Spawner2 = nil,
    m_Spawner3 = nil,
    m_Spawner4 = nil,
    m_Spawner5 = nil,

    m_SoundShieldA = nil,
    m_SoundShieldB = nil,
    m_SoundShieldC = nil,
    m_SoundShieldD = nil,
    m_SoundShieldE = nil,
    m_SoundShieldF = nil,

    m_SoundPoleA = nil,
    m_SoundPoleB = nil,
    m_SoundPoleD = nil,
    m_SoundPoleC = nil,
    m_SoundPoleE = nil,
    m_SoundPoleF = nil,

    m_SupplyTransport = nil,
    m_CoreAlarmSound = nil,

    m_BossObjects = {},
    m_MalfunctioningRobots = {},

    m_DeadNozzleCount = 0,

    m_ShieldADown = false,
    m_ShieldBDown = false,
    m_ShieldCDown = false,
    m_ShieldDDown = false,
    m_ShieldEDown = false,
    m_ShieldFDown = false,

    m_SwapTurret1 = false,
    m_SwapTurret2 = false,
    m_SwapTurret3 = false,

    m_Collapse1 = false,
    m_Collapse2 = false,
    m_Collapse3 = false,

    m_Fox1 = false,
    m_Fox2 = false,

    m_FirstObjectiveSet = false,
    m_RobotMessagePlayed = false,
    m_ShieldDoorsPlayed = false,
    m_NearCorePlayed = false,
    m_ShieldsLowered = false,
    m_NozzlesHighlighted = false,
    m_PlayerAtDropship = false,
    m_PlanetGoBoom = false,

    m_BossMinesSpawned = false,
    m_BossFishSpawned = false,
    m_BossScionSpawned = false,

    m_CrystalSide = false,
    m_CrystalSpinSide = false,
    m_CrystalFall = false,

    m_IsCooperativeMode = false,
    m_StartDone = false,
    m_MissionOver = false,

    m_PowerDownSoundTime = MAX_TIME_VALUE,
    m_CollapseSoundTime = MAX_TIME_VALUE,

    m_ResetQuakeTime = 0,
    m_SupplyTransportDelayTime = 0,
    m_MissionDelayTime = 0,
    m_BossFishSpawnDelay = 0,
    m_BossScionSpawnDelay = 0,
    m_CrystalSpinSideTime = 0,
    m_PlanetGoBoomTime = 0,

    m_CurrentPhase = MissionPhase.FIND_CORE,
    m_FindCorePhase = FindCoreState.INTRO,
    m_BossPhase = BossState.INTRO,
    m_RetreatPhase = RetreatState.INTRO
}

-- =========================
-- Helper Functions
-- =========================

local function playAudioWithDelay(clip, delay)
    Mission.m_Audioclip = _Subtitles.AudioWithSubtitles(clip)
    Mission.m_AudioTimer = Mission.m_MissionTime + SecondsToTurns(delay)
end

-- =========================
-- Phase-based State Machine
-- =========================

local FindCoreHandlers = {
    [FindCoreState.INTRO] = function()
        SetTeamNameForStat(Mission.m_AlliedTeam, "ISDF")
        SetTeamNameForStat(Mission.m_EnemyTeam, "Scion")

        for i = 2, 5 do
            Ally(Mission.m_HostTeam, i)
        end

        Mission.m_Core = GetHandle("core")
        Mission.m_BigDaddy = GetHandle("big_daddy")

        -- Set the bigger crystal to spin.
        SetAnimation(Mission.m_BigDaddy, "spin", 0)

        -- Give all of our players the right weapon.
        for i = 1, _Cooperative.m_TotalPlayerCount do
            local pHandle = GetPlayerHandle(i)
            SetMaxHealth(pHandle, NEW_PLAYER_HEALTH)
            SetCurHealth(pHandle, NEW_PLAYER_HEALTH)
            GiveWeapon(pHandle, "gspstab_c")
            GiveWeapon(pHandle, "gchain_c")
        end

        Mission.m_ShieldA = GetHandle("shielda")
        Mission.m_ShieldB = GetHandle("shieldb")
        Mission.m_ShieldC = GetHandle("shieldc")
        Mission.m_ShieldD = GetHandle("shieldd")
        Mission.m_ShieldE = GetHandle("shielde")
        Mission.m_ShieldF = GetHandle("shieldf")

        Mission.m_TriggerA = GetHandle("triggera")
        Mission.m_TriggerB = GetHandle("triggerb")
        Mission.m_TriggerC = GetHandle("triggerc")
        Mission.m_TriggerD = GetHandle("triggerd")
        Mission.m_TriggerE = GetHandle("triggere")
        Mission.m_TriggerF = GetHandle("triggerf")

        Mission.m_HolderA = GetHandle("holdera")
        Mission.m_HolderB = GetHandle("holderb")
        Mission.m_HolderC = GetHandle("holderc")
        Mission.m_HolderD = GetHandle("holderd")
        Mission.m_HolderE = GetHandle("holdere")
        Mission.m_HolderF = GetHandle("holderf")

        Mission.m_CollapseA = GetHandle("collapsea")
        Mission.m_CollapseB = GetHandle("collapseb")
        Mission.m_CollapseC = GetHandle("collapsec")

        Mission.m_Turret1 = GetHandle("turret1")
        Mission.m_Turret2 = GetHandle("turret2")
        Mission.m_Turret3 = GetHandle("turret3")

        Mission.m_Dropper1 = GetHandle("dropper1")
        Mission.m_Dropper1b = GetHandle("dropper1b")
        Mission.m_Dropper2 = GetHandle("dropper2")
        Mission.m_Dropper2b = GetHandle("dropper2b")
        Mission.m_Dropper3 = GetHandle("dropper3")
        Mission.m_Dropper4 = GetHandle("dropper4")
        Mission.m_Dropper5 = GetHandle("dropper5")
        Mission.m_Dropper6 = GetHandle("dropper6")
        Mission.m_Dropper7 = GetHandle("dropper7")
        Mission.m_Dropper8 = GetHandle("dropper8")
        Mission.m_Dropper9 = GetHandle("dropper9")
        Mission.m_Dropper10 = GetHandle("dropper10")
        Mission.m_Dropper11 = GetHandle("dropper11")

        Mission.m_Noz1 = GetHandle("noz1")
        Mission.m_Noz2 = GetHandle("noz2")
        Mission.m_Noz3 = GetHandle("noz3")
        Mission.m_Noz4 = GetHandle("noz4")

        Mission.m_Spawner1 = GetHandle("spawner1")
        Mission.m_Spawner2 = GetHandle("spawner2")
        Mission.m_Spawner3 = GetHandle("spawner3")
        Mission.m_Spawner4 = GetHandle("spawner4")
        Mission.m_Spawner5 = GetHandle("spawner5")

        Mission.m_SoundShieldA = GetHandle("sound_shielda")
        Mission.m_SoundShieldB = GetHandle("sound_shieldb")
        Mission.m_SoundShieldC = GetHandle("sound_shieldc")
        Mission.m_SoundShieldD = GetHandle("sound_shieldd")
        Mission.m_SoundShieldE = GetHandle("sound_shielde")
        Mission.m_SoundShieldF = GetHandle("sound_shieldf")

        Mission.m_SoundPoleA = GetHandle("sound_polea")
        Mission.m_SoundPoleB = GetHandle("sound_poleb")
        Mission.m_SoundPoleD = GetHandle("sound_polec")
        Mission.m_SoundPoleC = GetHandle("sound_poled")
        Mission.m_SoundPoleE = GetHandle("sound_polee")
        Mission.m_SoundPoleF = GetHandle("sound_polef")

        Mission.m_SupplyTransport = GetHandle("SupplyTransport")

        Mission.m_SupplyTransportDelayTime = Mission.m_MissionTime + SecondsToTurns(SupplyDropCooldown[Mission.m_MissionDifficulty])
        Mission.m_MissionDelayTime = Mission.m_MissionTime + SecondsToTurns(2)
        Mission.m_FindCorePhase = FindCoreState.INTRO_MESSAGE
    end,
    [FindCoreState.INTRO_MESSAGE] = function()
        if (Mission.m_MissionDelayTime > Mission.m_MissionTime) then
            return
        end

        playAudioWithDelay("isdf1701.wav", 13.5)
        Mission.m_FindCorePhase = FindCoreState.SHIELD_PHASE
    end,
    [FindCoreState.SHIELD_PHASE] = function()
        if (not IsAudioMessageFinished(Mission.m_Audioclip, Mission.m_AudioTimer, Mission.m_MissionTime, Mission.m_IsCooperativeMode)) then
            return
        end

        if (not Mission.m_FirstObjectiveSet) then
            AddObjectiveOverride("isdf1701.otf", "WHITE", 10, true, Mission.m_IsCooperativeMode)
            Mission.m_FirstObjectiveSet = true
        end

        if (not Mission.m_RobotMessagePlayed and IsPlayerWithinDistance("end_mission", 30, _Cooperative.GetTotalPlayers())) then
            playAudioWithDelay("isdf1703.wav", 5.5)
            Mission.m_RobotMessagePlayed = true
        end

        if (not Mission.m_ShieldDoorsPlayed and not Mission.m_ShieldADown and not Mission.m_ShieldBDown) then
            local check1 = IsPlayerWithinDistance(Mission.m_ShieldA, 50, _Cooperative.GetTotalPlayers())
            local check2 = IsPlayerWithinDistance(Mission.m_ShieldB, 50, _Cooperative.GetTotalPlayers())

            if (check1 or check2) then
                playAudioWithDelay("isdf1706.wav", 3.5)
                Mission.m_ShieldDoorsPlayed = true
            end
        end

        if (Mission.m_PowerDownSoundTime < Mission.m_MissionTime) then
            AudioMessage("tcmort02.wav")
            Mission.m_PowerDownSoundTime = Mission.m_MissionTime + SecondsToTurns(MAX_TIME_VALUE)
        end

        if (not Mission.m_ShieldADown and not IsAround(Mission.m_TriggerA)) then
            TriggerPowerDownSound()

            Mission.m_HolderA = ReplaceObject(Mission.m_HolderA, "cbhangd2")
            Mission.m_ShieldA = ReplaceObject(Mission.m_ShieldA, "cbroad04")

            RemoveObject(Mission.m_SoundPoleA)
            RemoveObject(Mission.m_SoundShieldA)

            Mission.m_ShieldADown = true
        end

        if (not Mission.m_ShieldBDown and not IsAround(Mission.m_TriggerB)) then
            TriggerPowerDownSound()

            Mission.m_HolderB = ReplaceObject(Mission.m_HolderB, "cbhangd2")
            Mission.m_ShieldB = ReplaceObject(Mission.m_ShieldB, "cbroad04")

            RemoveObject(Mission.m_SoundPoleB)
            RemoveObject(Mission.m_SoundShieldB)

            Mission.m_ShieldBDown = true
        end

        if (not Mission.m_ShieldCDown and not IsAround(Mission.m_TriggerC)) then
            TriggerPowerDownSound()

            Mission.m_HolderC = ReplaceObject(Mission.m_HolderC, "cbhangd2")
            Mission.m_ShieldC = ReplaceObject(Mission.m_ShieldC, "cbroad04")

            RemoveObject(Mission.m_SoundPoleC)
            RemoveObject(Mission.m_SoundShieldC)

            Mission.m_ShieldCDown = true
        end

        if (not Mission.m_ShieldDDown and not IsAround(Mission.m_TriggerD)) then
            TriggerPowerDownSound()

            Mission.m_HolderD = ReplaceObject(Mission.m_HolderD, "cbhangd2")
            Mission.m_ShieldD = ReplaceObject(Mission.m_ShieldD, "cbroad04")

            RemoveObject(Mission.m_SoundPoleD)
            RemoveObject(Mission.m_SoundShieldD)

            Mission.m_ShieldDDown = true
        end

        if (not Mission.m_ShieldEDown and not IsAround(Mission.m_TriggerE)) then
            TriggerPowerDownSound()

            Mission.m_HolderE = ReplaceObject(Mission.m_HolderE, "cbhangd2")
            Mission.m_ShieldE = ReplaceObject(Mission.m_ShieldE, "cbroad04")

            RemoveObject(Mission.m_SoundPoleE)
            RemoveObject(Mission.m_SoundShieldE)

            Mission.m_ShieldEDown = true
        end

        if (not Mission.m_ShieldFDown and not IsAround(Mission.m_TriggerF)) then
            TriggerPowerDownSound()

            Mission.m_HolderF = ReplaceObject(Mission.m_HolderF, "cbhangd2")
            Mission.m_ShieldF = ReplaceObject(Mission.m_ShieldF, "cbroad04")

            RemoveObject(Mission.m_SoundPoleF)
            RemoveObject(Mission.m_SoundShieldF)

            Mission.m_ShieldFDown = true
        end

        if (not Mission.m_SwapTurret1 and not GetTap(Mission.m_Turret1, 0)) then
            SetTeamNum(Mission.m_Turret1, 0)
            Mission.m_SwapTurret1 = true
        end

        if (not Mission.m_SwapTurret2 and not GetTap(Mission.m_Turret2, 0)) then
            SetTeamNum(Mission.m_Turret2, 0)
            Mission.m_SwapTurret2 = true
        end

        if (not Mission.m_SwapTurret3 and not GetTap(Mission.m_Turret3, 0)) then
            SetTeamNum(Mission.m_Turret3, 0)
            Mission.m_SwapTurret3 = true
        end

        if (not Mission.m_NearCorePlayed and IsPlayerWithinDistance(Mission.m_Core, 400, _Cooperative.m_TotalPlayerCount)) then
            playAudioWithDelay("isdf1704.wav", 3.5)
            Mission.m_NearCorePlayed = true
        end

        if (Mission.m_ShieldFDown and IsPlayerWithinDistance(Mission.m_Core, 260, _Cooperative.m_TotalPlayerCount)) then
            Mission.m_CurrentPhase = MissionPhase.BOSS
        end
    end
}

local BossHandlers = {
    [BossState.INTRO] = function()
        if (not IsAudioMessageFinished(Mission.m_Audioclip, Mission.m_AudioTimer, Mission.m_MissionTime, Mission.m_IsCooperativeMode)) then
            return
        end

        playAudioWithDelay("isdf1705.wav", 6.5)
        Mission.m_BossPhase = BossState.HIGHLIGHT
    end,
    [BossState.HIGHLIGHT] = function()
        if (Mission.m_NozzlesHighlighted) then
            return
        end

        if (not IsAudioMessageFinished(Mission.m_Audioclip, Mission.m_AudioTimer, Mission.m_MissionTime, Mission.m_IsCooperativeMode)) then
            return
        end

        local nozzleNameTranslated = TranslateString("Mission1701")

        SetObjectiveName(Mission.m_Noz1, nozzleNameTranslated)
        SetObjectiveName(Mission.m_Noz2, nozzleNameTranslated)
        SetObjectiveName(Mission.m_Noz3, nozzleNameTranslated)
        SetObjectiveName(Mission.m_Noz4, nozzleNameTranslated)

        SetTeamNum(Mission.m_Noz1, Mission.m_EnemyTeam)
        SetTeamNum(Mission.m_Noz2, Mission.m_EnemyTeam)
        SetTeamNum(Mission.m_Noz3, Mission.m_EnemyTeam)
        SetTeamNum(Mission.m_Noz4, Mission.m_EnemyTeam)

        SetObjectiveOn(Mission.m_Noz1)
        SetObjectiveOn(Mission.m_Noz2)
        SetObjectiveOn(Mission.m_Noz3)
        SetObjectiveOn(Mission.m_Noz4)
    end,
    [BossState.RAISE_SHIELDS] = function()
        -- The sequence here is pretty simple. The nozzles become unkillable until the player kills all hostile objects in
        -- the room. We could start by spawning mines and then spawning a couple of robot defenders.
        -- Start by playing the alarm sound at a lower volume as to not annoy people too much.
        Mission.m_CoreAlarmSound = StartSoundEffect("CoreAlarm.wav")

        if (IsAround(Mission.m_Noz1)) then
            Mission.m_Noz1Shield = BuildObject(NOZ_MINE_ODF, Mission.m_EnemyTeam, GetPosition(Mission.m_Noz1))
            SetMaxHealth(Mission.m_Noz1, 0)
            SetObjectiveOff(Mission.m_Noz1)
        end

        if (IsAround(Mission.m_Noz2)) then
            Mission.m_Noz2Shield = BuildObject(NOZ_MINE_ODF, Mission.m_EnemyTeam, GetPosition(Mission.m_Noz2))
            SetMaxHealth(Mission.m_Noz2, 0)
            SetObjectiveOff(Mission.m_Noz2)
        end

        if (IsAround(Mission.m_Noz3)) then
            Mission.m_Noz3Shield = BuildObject(NOZ_MINE_ODF, Mission.m_EnemyTeam, GetPosition(Mission.m_Noz3))
            SetMaxHealth(Mission.m_Noz3, 0)
            SetObjectiveOff(Mission.m_Noz3)
        end

        if (IsAround(Mission.m_Noz4)) then
            Mission.m_Noz4Shield = BuildObject(NOZ_MINE_ODF, Mission.m_EnemyTeam, GetPosition(Mission.m_Noz4))
            SetMaxHealth(Mission.m_Noz4, 0)
            SetObjectiveOff(Mission.m_Noz4)
        end

        Mission.m_BossObjects = {}

        Mission.m_BossFishSpawned = false
        Mission.m_BossMinesSpawned = false
        Mission.m_BossScionSpawned = false

        Mission.m_BossFishSpawnDelay = Mission.m_MissionTime + SecondsToTurns(4)
        Mission.m_BossScionSpawnDelay = Mission.m_MissionTime + SecondsToTurns(8)

        Mission.m_ShieldsLowered = false

        Mission.m_BossPhase = BossState.FIGHT
    end,
    [BossState.FIGHT] = function()
        if (not Mission.m_BossMinesSpawned) then
            SpawnBossMine(Mission.m_Spawner1)
            SpawnBossMine(Mission.m_Spawner2)
            SpawnBossMine(Mission.m_Spawner3)
            SpawnBossMine(Mission.m_Spawner4)
            Mission.m_BossMinesSpawned = true
        end

        if (not Mission.m_BossFishSpawned and Mission.m_BossFishSpawnDelay < Mission.m_MissionTime) then
            SpawnBossFish(Mission.m_Spawner1)
            SpawnBossFish(Mission.m_Spawner1)
            Mission.m_BossFishSpawned = true
        end

        if (not Mission.m_BossScionSpawned and Mission.m_BossScionSpawnDelay < Mission.m_MissionTime) then
            for i = 1, 2 do
                local unit = BuildObjectAtSafePath(SCOUT_ODF, Mission.m_EnemyTeam, "scion_spawn_" .. i .. "_a", "scion_spawn_" .. i .. "_b", _Cooperative.m_TotalPlayerCount)
                SetObjectiveOn(unit)
                AddHandleToBossObjects(unit)
                Goto(unit, "scion_" .. i .. "_go")
            end

            Mission.m_BossScionSpawned = true
        end

        if (Mission.m_BossMinesSpawned and Mission.m_BossFishSpawned and Mission.m_BossScionSpawned) then
            Mission.m_BossPhase = BossState.LOWER_SHIELDS
        end
    end,
    [BossState.LOWER_SHIELDS] = function()
        if (Mission.m_ShieldsLowered) then
            return
        end

        -- Run through and check if all of the boss objects are dead. If so, lower shields, stop the alarm, and let the player kill a nozzle.
        for _, unit in pairs(Mission.m_BossObjects) do
            if (IsAliveAndEnemy(unit, Mission.m_EnemyTeam)) then
                return
            end
        end

        StopSoundEffect(Mission.m_CoreAlarmSound)

        if (IsAround(Mission.m_Noz1)) then
            RemoveObject(Mission.m_Noz1Shield)
            ResetNozzleHealthAndHighlight(Mission.m_Noz1)
        end

        if (IsAround(Mission.m_Noz2)) then
            RemoveObject(Mission.m_Noz2Shield)
            ResetNozzleHealthAndHighlight(Mission.m_Noz2)
        end

        if (IsAround(Mission.m_Noz3)) then
            RemoveObject(Mission.m_Noz3Shield)
            ResetNozzleHealthAndHighlight(Mission.m_Noz3)
        end

        if (IsAround(Mission.m_Noz4)) then
            RemoveObject(Mission.m_Noz4Shield)
            ResetNozzleHealthAndHighlight(Mission.m_Noz4)
        end

        Mission.m_ShieldsLowered = true
    end
}

local RetreatHandlers = {
    [RetreatState.INTRO] = function()
        if (Mission.m_MissionTime < Mission.m_MissionDelayTime) then
            return
        end

        Mission.m_CollapseA = ReplaceObject(Mission.m_CollapseA, "cbroadA4")
        Mission.m_CollapseB = ReplaceObject(Mission.m_CollapseB, "cbroadA4")
        Mission.m_CollapseC = ReplaceObject(Mission.m_CollapseC, "cbroadA4")
        Mission.m_Dropship = BuildObject(DROPSHIP_ODF, Mission.m_HostTeam, "dropship_spawn")

        -- Spawn a few "Malfunctioning" bots around the map. When the player approaches, they'll explode.
        for i = 1, 8 do
            BuildObject(MALFUNCTIONING_ROBOT_ODF, Mission.m_EnemyTeam, "malfunctioning_bot_" .. i)
        end

        StartEarthQuake(15)
        Mission.m_MissionDelayTime = Mission.m_MissionTime + SecondsToTurns(1.5)

        Mission.m_RetreatPhase = RetreatState.YELL
    end,
    [RetreatState.YELL] = function()
        if (Mission.m_MissionTime < Mission.m_MissionDelayTime) then
            return
        end

        playAudioWithDelay("isdf1702.wav", 9.5)

        Mission.m_RetreatPhase = RetreatState.TIMER
    end,
    [RetreatState.TIMER] = function()
        if (not IsAudioMessageFinished(Mission.m_Audioclip, Mission.m_AudioTimer, Mission.m_MissionTime, Mission.m_IsCooperativeMode)) then
            return
        end

        Mission.m_PlanetGoBoomTime = Mission.m_MissionTime + SecondsToTurns(100)

        SetObjectiveName(Mission.m_Dropship, TranslateString("Mission1702"))
        SetObjectiveOn(Mission.m_Dropship)
        SetAnimation(Mission.m_Dropship, "deploy", 1)

        StartCockpitTimer(100, 60, 10)

        AddObjectiveOverride("isdf1703.otf", "WHITE", 10, true, Mission.m_IsCooperativeMode)

        Mission.m_RetreatPhase = RetreatState.RUN
    end,
    [RetreatState.RUN] = function()
        if (not Mission.m_Collapse1 and IsPlayerWithinDistance(Mission.m_CollapseA, 100, _Cooperative.m_TotalPlayerCount)) then
            PerformTunnelCollapse(Mission.m_CollapseA)
            Mission.m_Collapse1 = true
        end

        if (not Mission.m_Collapse2 and IsPlayerWithinDistance(Mission.m_CollapseB, 100, _Cooperative.m_TotalPlayerCount)) then
            PerformTunnelCollapse(Mission.m_CollapseB)
            Mission.m_Collapse2 = true
        end

        if (not Mission.m_Collapse3 and IsPlayerWithinDistance(Mission.m_CollapseC, 100, _Cooperative.m_TotalPlayerCount)) then
            PerformTunnelCollapse(Mission.m_CollapseC)
            Mission.m_Collapse3 = true
        end

        if (Mission.m_CollapseSoundTime < Mission.m_MissionTime) then
            AudioMessage("xcollapse.wav")
            Mission.m_CollapseSoundTime = Mission.m_MissionTime + SecondsToTurns(MAX_TIME_VALUE)
        end

        if (Mission.m_ResetQuakeTime < Mission.m_MissionTime) then
            StopEarthQuake()
            StartEarthQuake(15)
            Mission.m_ResetQuakeTime = Mission.m_MissionTime + SecondsToTurns(MAX_TIME_VALUE)
        end

        if (not Mission.m_PlayerAtDropship and IsPlayerWithinDistance("end_mission", 40, _Cooperative.m_TotalPlayerCount)) then
            if (Mission.m_IsCooperativeMode) then
                NoteGameoverWithCustomMessage("Mission Accomplished.")
                DoGameover(0.1)
            else
                SucceedMission(GetTime() + 0.1, "isdf17w1.txt")
            end

            Mission.m_MissionOver = true
            Mission.m_PlayerAtDropship = true
        end

        if (not Mission.m_PlanetGoBoom and Mission.m_PlanetGoBoomTime < Mission.m_MissionTime) then
            for i = 1, _Cooperative.m_TotalPlayerCount do
                Damage(GetPlayerHandle(i), 10000)
            end

            AddObjectiveOverride("isdf1705.otf", "WHITE", 10, true, Mission.m_IsCooperativeMode)

            if (Mission.m_IsCooperativeMode) then
                NoteGameoverWithCustomMessage("You failed to escape the imploding planet.")
                DoGameover(2)
            else
                FailMission(GetTime() + 2, "isdf17L1.txt")
            end

            Mission.m_MissionOver = true
            Mission.m_PlanetGoBoom = true
        end
    end
}

-- =========================
-- Battlezone Event Hooks
-- =========================

function InitialSetup()
    Mission.m_IsCooperativeMode = IsNetworkOn()
    SetAutoGroupUnits(false)
    WantBotKillMessages()

    -- Set difficulty based on whether it's coop or not.
    if (Mission.m_IsCooperativeMode) then
        Mission.m_MissionDifficulty = GetVarItemInt("network.session.ivar102") + 1
    else
        Mission.m_MissionDifficulty = IFace_GetInteger("options.play.difficulty") + 1
    end

    PreloadODF(SCOUT_ODF)
    PreloadODF(DROPSHIP_ODF)
    PreloadODF(MALFUNCTIONING_ROBOT_ODF)
end

function Save()
    return _SaveLoad.Save(), Mission
end

function Load(ModuleData, MissionData)
    -- Do not auto group units.
    SetAutoGroupUnits(false);

    -- We want bot kill messages as this may be a coop mission.
    WantBotKillMessages();

    if (MissionData) then
        for k, v in pairs(MissionData) do
            Mission[k] = v
        end
    end

    if (ModuleData) then
        _SaveLoad.Load(ModuleData)
    else
        print("WARNING: No ModuleData provided to _SaveLoad.Load()")
    end
end

function AddObject(h)
    local teamNum = GetTeamNum(h)
    if (teamNum == Mission.m_EnemyTeam) then
        SetSkill(h, Mission.m_MissionDifficulty)

        if (IsPerson(h)) then
            RemoveObject(h)
            return
        end

        local cfg = GetCfg(h)

        if (cfg == MALFUNCTIONING_ROBOT_ODF) then
            Mission.m_MalfunctioningRobots[#Mission.m_MalfunctioningRobots + 1] = h
            SetIndependence(h, 0)
            LookAt(h, h, 1)
            return
        end

        if (cfg == FISH_ODF) then
            GiveWeapon(h, FishWeapons[Mission.m_MissionDifficulty])
            return
        end

        if (cfg == SCOUT_ODF) then
            GiveWeapon(h, ScoutWeapons[Mission.m_MissionDifficulty])
            GiveWeapon(h, "gseeker")

            if (Mission.m_MissionDifficulty > _BZCCDatabase.Difficulty.DIFFICULTY_EASY) then
                GiveWeapon(h, STASIS_ODF)
            end

            return
        end
    elseif (teamNum < Mission.m_AlliedTeam and teamNum > 0) then
        SetSkill(h, 3)
    end
end

function DeleteObject(h)
    local cfg = GetCfg(h)

    if (cfg == NOZ_ODF) then
        Mission.m_DeadNozzleCount = Mission.m_DeadNozzleCount + 1

        if (Mission.m_DeadNozzleCount == 4) then
            Mission.m_MissionDelayTime = Mission.m_MissionTime + SecondsToTurns(5)
            Mission.m_CurrentPhase = MissionPhase.RETREAT
        else
            Mission.m_BossPhase = BossState.RAISE_SHIELDS
        end
    end

    if (cfg == MALFUNCTIONING_ROBOT_ODF) then
        TableRemoveByHandle(Mission.m_MalfunctioningRobots, h)
    end
end

function Start()
    _Cooperative.Start(m_MissionName, Mission.m_PlayerShipODF, Mission.m_PlayerPilotODF, Mission.m_IsCooperativeMode)

    Mission.m_StartDone = true
end

function Update()
    if (Mission.m_IsCooperativeMode) then
        _Cooperative.Update(m_GameTPS)
    end

    _Subtitles.Run()

    Mission.m_MissionTime = Mission.m_MissionTime + 1
    Mission.m_MainPlayer = GetPlayerHandle(1)

    if (not Mission.m_MissionOver) then
        if (Mission.m_StartDone) then
            if (Mission.m_CurrentPhase == MissionPhase.FIND_CORE) then
                FindCoreHandlers[Mission.m_FindCorePhase]()
            elseif (Mission.m_CurrentPhase == MissionPhase.BOSS) then
                BossHandlers[Mission.m_BossPhase]()
            elseif (Mission.m_CurrentPhase == MissionPhase.RETREAT) then
                RetreatHandlers[Mission.m_RetreatPhase]()
            end

            -- Handles the animations for the big core crystal.
            if (not Mission.m_CrystalSide and Mission.m_DeadNozzleCount == 2) then
                SetAnimation(Mission.m_BigDaddy, "side", 1)
                Mission.m_CrystalSpinSideTime = Mission.m_MissionTime + SecondsToTurns(5)
                Mission.m_CrystalSide = true
            elseif (Mission.m_CrystalSide and not Mission.m_CrystalSpinSide and Mission.m_CrystalSpinSideTime < Mission.m_MissionTime) then
                SetAnimation(Mission.m_BigDaddy, "spinside", 0)
                Mission.m_CrystalSpinSide = true
            elseif (Mission.m_CrystalSpinSide and not Mission.m_CrystalFall and Mission.m_DeadNozzleCount == 4) then
                SetAnimation(Mission.m_BigDaddy, "fall", 1)
                Mission.m_CrystalFall = true
            end

            -- Force the "Malfunctioning" bots to explode if the player gets too close.
            for _, bot in pairs(Mission.m_MalfunctioningRobots) do
                if (IsAround(bot) and IsPlayerWithinDistance(bot, 75, _Cooperative.m_TotalPlayerCount)) then
                    Damage(bot, 10000)
                end
            end

            -- Drop Service Pods from the Supply Transport every 20 seconds for a player.
            -- Mimics a forgotten feature from the Demo DLL :)
            if (IsAlive(Mission.m_SupplyTransport) and Mission.m_SupplyTransportDelayTime < Mission.m_MissionTime) then
                -- Reset this based on difficulty.
                Mission.m_SupplyTransportDelayTime = Mission.m_MissionTime +
                    SecondsToTurns(SupplyDropCooldown[Mission.m_MissionDifficulty])

                -- For each player that's around, spawn a Service Pod.
                for i = 1, _Cooperative.m_TotalPlayerCount do
                    local pos = GetPositionNear(Mission.m_SupplyTransport, 16, 16)
                    pos.y = GetTerrainHeightAndNormal(pos)
                    BuildObject("apserv", Mission.m_HostTeam, pos)
                end

                -- Make it nice and obvious that we're doing something.
                StartSoundEffect("iapc04.wav", Mission.m_SupplyTransport)
            end
        end
    end
end

function AddPlayer(id, Team, IsNewPlayer)
    return _Cooperative.AddPlayer(id, Team, IsNewPlayer, Mission.m_PlayerShipODF, Mission.m_PlayerPilotODF, false, 0)
end

function DeletePlayer(id)
    return _Cooperative.DeletePlayer(id)
end

function PlayerEjected(DeadObjectHandle)
    return _Cooperative.PlayerEjected(DeadObjectHandle)
end

function ObjectKilled(DeadObjectHandle, KillersHandle)
    return _Cooperative.ObjectKilled(DeadObjectHandle, KillersHandle, Mission.m_PlayerPilotODF)
end

function ObjectSniped(DeadObjectHandle, KillersHandle)
    return _Cooperative.ObjectSniped(DeadObjectHandle, KillersHandle, Mission.m_PlayerPilotODF)
end

function PreSnipe(curWorld, shooterHandle, victimHandle, ordnanceTeam, pOrdnanceODF)
    return _Cooperative.PreSnipe(curWorld, shooterHandle, victimHandle, ordnanceTeam, pOrdnanceODF)
end

function PreGetIn(curWorld, pilotHandle, emptyCraftHandle)
    return _Cooperative.PreGetIn(curWorld, pilotHandle, emptyCraftHandle)
end

-- =========================
-- Related Mission Logic
-- =========================

function TriggerPowerDownSound()
    Mission.m_PowerDownSoundTime = Mission.m_MissionTime + SecondsToTurns(0.1)
end

function SpawnBossMine(spawnHandle)
    local mine = BuildObject(MINE_ODF, Mission.m_EnemyTeam, GetPosition(spawnHandle))
    SetObjectiveOn(mine)
    AddHandleToBossObjects(mine)
end

function SpawnBossFish(spawnHandle)
    local pos = GetPositionNear(spawnHandle, 10, 15)
    pos.y = pos.y + 200

    local fish = BuildObject(FISH_ODF, Mission.m_EnemyTeam, pos)
    SetObjectiveOn(fish)
    AddHandleToBossObjects(fish)
    Attack(fish, GetPlayerHandle(GetRandomInt(1, _Cooperative.m_TotalPlayerCount)))
end

function AddHandleToBossObjects(bossHandle)
    Mission.m_BossObjects[#Mission.m_BossObjects + 1] = bossHandle
end

function ResetNozzleHealthAndHighlight(nozzleHandle)
    SetMaxHealth(nozzleHandle, 6500)
    SetCurHealth(nozzleHandle, 6500)
    SetObjectiveOn(nozzleHandle)
end

function PerformTunnelCollapse(collapseHandle)
    if (not IsAround(collapseHandle)) then
        return
    end

    StopEarthQuake()
    StartEarthQuake(50)

    SetAnimation(collapseHandle, "collapse", 1)

    Mission.m_CollapseSoundTime = Mission.m_MissionTime + SecondsToTurns(1)
    Mission.m_ResetQuakeTime = Mission.m_MissionTime + SecondsToTurns(6)
end
