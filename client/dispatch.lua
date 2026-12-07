-- XS-MDT Client Dispatch — detects game events and sends auto-dispatch calls

local function InternalDetectionActive()
    if Config.DispatchProvider == 'internal' then return true end
    if Config.DispatchProvider ~= 'auto' then return false end
    for _, adapter in ipairs(Config.DispatchAdapters or {}) do
        if adapter.id ~= 'XS-Dispatch' and adapter.resource and GetResourceState(adapter.resource) == 'started' then return false end
    end
    return true
end

local QUIET_WEAPONS = {
    [GetHashKey('WEAPON_STUNGUN')] = true, [GetHashKey('WEAPON_STUNGUN_MP')] = true, [GetHashKey('WEAPON_FLARE')] = true, [GetHashKey('WEAPON_FLAREGUN')] = true,
    [GetHashKey('WEAPON_SNOWBALL')] = true, [GetHashKey('WEAPON_BALL')] = true, [GetHashKey('WEAPON_FIREEXTINGUISHER')] = true, [GetHashKey('WEAPON_PETROLCAN')] = true,
}

local function OnDutyResponder()
    local job = Framework.GetJob()
    return job ~= nil and job.onduty and Dept.OfJob(job.name) ~= nil
end

-- Suppression table: callType -> true means blocked
local _suppressed = {}

-- Export: other resources suppress a call type
--   exports['XS-MDT']:SuppressDispatch('SHOTS_FIRED', true)
--   exports['XS-MDT']:SuppressDispatch('SHOTS_FIRED', false)
exports('SuppressDispatch', function(callType, suppressed)
    _suppressed[callType] = suppressed == true
end)

-- Net event alternative (for scripts that prefer events over exports)
--   TriggerEvent('XS-MDT:client:setSuppression', 'SHOTS_FIRED', true)
AddEventHandler('XS-MDT:client:setSuppression', function(callType, suppressed)
    _suppressed[callType] = suppressed == true
end)

local function IsSuppr(callType)
    if Config.DisableInternalDispatchDetection or _suppressed[callType] == true then return true end
    if GlobalState['xs-mdt:feed'] then
        for _, replaced in ipairs(Config.DispatchCallsReplace or { 'SHOTS_FIRED', 'FIGHT' }) do
            if replaced == callType then return true end
        end
    end
    return false
end

local function GetStreetLabel(x, y, z)
    local streetHash, _ = GetStreetNameAtCoord(x, y, z)
    return GetStreetNameFromHashKey(streetHash)
end

local function SendDispatch(callType, description, coords, custom)
    if not InternalDetectionActive() then return end
    local street = GetStreetLabel(coords.x, coords.y, coords.z)
    TriggerServerEvent('XS-MDT:server:autoDispatch', {
        callType    = callType,
        description = description,
        street      = street,
        coords      = { x = coords.x, y = coords.y, z = coords.z },
        custom      = custom or nil,
    })
end

local _lastShotAlert = 0
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if not IsPedArmed(ped, 4) then
            Wait(500)
        else
            Wait(0)
            if IsPedShooting(ped) and GetGameTimer() - _lastShotAlert > 15000 then
                local weapon = GetSelectedPedWeapon(ped)
                if not QUIET_WEAPONS[weapon] and not IsPedCurrentWeaponSilenced(ped) and not OnDutyResponder() and not IsSuppr('SHOTS_FIRED') then
                    _lastShotAlert = GetGameTimer()
                    SendDispatch('SHOTS_FIRED', 'Shots fired reported in the area.', GetEntityCoords(ped))
                end
            end
        end
    end
end)

-- Fight / assault detection — requires sustained melee combat to avoid
-- single-punch false positives (2 consecutive 3s checks = ~6s of fighting)
local _lastFightAlert = 0
local _fightTicks     = 0
CreateThread(function()
    while true do
        Wait(3000)
        if IsSuppr('FIGHT') then _fightTicks = 0; goto continue end
        local ped = PlayerPedId()
        if IsPedInMeleeCombat(ped) then
            _fightTicks = _fightTicks + 1
            local now = GetGameTimer()
            if _fightTicks >= 2 and now - _lastFightAlert > 30000 then
                _lastFightAlert = now
                _fightTicks     = 0
                SendDispatch('FIGHT', 'Physical altercation reported.', GetEntityCoords(ped))
            end
        else
            _fightTicks = 0
        end
        ::continue::
    end
end)

-- Vehicle crash detection
local _lastCrashAlert = 0
CreateThread(function()
    while true do
        Wait(1000)
        if IsSuppr('VEHICLE_CRASH') then goto continue end
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            local spd = GetEntitySpeed(veh)
            local now = GetGameTimer()
            if GetEntityHealth(veh) < 700 and spd < 2.0 and now - _lastCrashAlert > 45000 then
                _lastCrashAlert = now
                local coords = GetEntityCoords(veh)
                SendDispatch('VEHICLE_CRASH', 'Vehicle crash reported.', coords)
            end
        end
        ::continue::
    end
end)

-- Robbery / store robbery events (common QBCore events)
AddEventHandler('police:client:robbery', function(coords, desc)
    if IsSuppr('ROBBERY') then return end
    if not coords then coords = GetEntityCoords(PlayerPedId()) end
    SendDispatch('ROBBERY', desc or 'Robbery in progress.', coords)
end)

-- Bank robbery
AddEventHandler('qb-bankrobbery:client:started', function(data)
    if IsSuppr('BANK_ROBBERY') then return end
    local coords = data and data.coords or GetEntityCoords(PlayerPedId())
    SendDispatch('BANK_ROBBERY', 'Bank robbery in progress!', coords)
end)

-- Store robbery (common event from qb-robbery)
AddEventHandler('qb-robbery:client:notify', function(data)
    if IsSuppr('STORE_ROBBERY') then return end
    local coords = data and data.coords or GetEntityCoords(PlayerPedId())
    SendDispatch('STORE_ROBBERY', 'Store robbery in progress.', coords)
end)

-- Public API: other resources trigger a custom dispatch call directly
--   TriggerEvent('XS-MDT:client:dispatch:custom', 'CUSTOM', 'Description', vector3(x,y,z))
AddEventHandler('XS-MDT:client:dispatch:custom', function(callType, description, coords)
    if _suppressed[callType] or _suppressed['CUSTOM'] then return end
    if not coords then coords = GetEntityCoords(PlayerPedId()) end
    SendDispatch(callType, description, coords, true)
end)
