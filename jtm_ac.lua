                                stikers = 0
                            end
                        end
                    end
                end
            end
        end
        if stikers > 0 and GetGameTimer() - lastStrikeTime > 5000 then
            stikers = 0
        end
    end
end)

CreateThread(function()
    while not isSpawn do Wait(2000) end
    Wait(1000)
    while ac.Godmode.Enable do
        if isAdmin then break end
        local playerPed = PlayerPedId()
        local apperance = exports["illenium-appearance"]:isInAppearance()
        local testdrive = exports["okokVehicleShop"]:getIsInDrive()
        local inmenu = exports.okokVehicleShop:getIsInMenu()
        if not IsPedFatallyInjured(playerPed) and not apperance and not testdrive and not inmenu and not isDead then
            Wait(2500)

            local retval, bulletProof, fireProof, explosionProof, collisionProof, meleeProof, steamProof, p7, drownProof =
                GetEntityProofs(playerPed)
            if inmenu or testdrive or apperance then
            else
                if retval == 1 and bulletProof == 1 and fireProof == 1 and explosionProof == 1 and collisionProof == 1 and steamProof == 1 and p7 == 1 and drownProof == 1 then
                    local reason = 'Godmode [C3]'
                    TriggerServerEvent('ac:DetectPlayer', ac.Godmode.Punishment, reason)
                    --break
                end
            end
        end
        if GetPlayerInvincible_2(playerPed) and not apperance and not testdrive and not inmenu and not isDead and not IsPedFatallyInjured(playerPed) then
            Wait(1000)
            if inmenu or testdrive or apperance then
            else
                TriggerServerEvent('ac:DetectPlayer', ac.Godmode.Punishment, "Godmode [C2]", false, true)
            end
        end
        Wait(1000)
    end
end)

RegisterNetEvent('ac:antitaze', function()
    local hgwpn = HasPedGotWeapon(PlayerPedId(), `WEAPON_STUNGUN`, false)

    if ac.AntiTaze.Enable then
        if not hgwpn then
            TriggerServerEvent('ac:DetectPlayer', ac.AntiTaze.Punishment, 'Anti taze')
            return
        end
    end
end)

CreateThread(function()
    while ac.WeaponDamageModifier.Enable do
        Wait(2500)
        local _ped = PlayerPedId()
        if IsPedArmed(_ped, 6) then
            local weaponselected = GetSelectedPedWeapon(_ped)
            if GetWeaponDamageModifier(weaponselected) > 1.0 then
                TriggerServerEvent('ac:DetectPlayer', ac.WeaponDamageModifier.Punishment, 'Weapon Damage Modifier')
                --break
            end
        else
            Wait(1000)
        end
    end
end)

local weapons = {
    GetHashKey('COMPONENT_COMBATPISTOL_CLIP_01'),
    GetHashKey('COMPONENT_COMBATPISTOL_CLIP_02'),
    GetHashKey('COMPONENT_APPISTOL_CLIP_01'),
    GetHashKey('COMPONENT_APPISTOL_CLIP_02'),
    GetHashKey('COMPONENT_MICROSMG_CLIP_01'),
    GetHashKey('COMPONENT_MICROSMG_CLIP_02'),
    GetHashKey('COMPONENT_SMG_CLIP_01'),
    GetHashKey('COMPONENT_SMG_CLIP_02'),
    GetHashKey('COMPONENT_ASSAULTRIFLE_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTRIFLE_CLIP_02'),
    GetHashKey('COMPONENT_CARBINERIFLE_CLIP_01'),
    GetHashKey('COMPONENT_CARBINERIFLE_CLIP_02'),
    GetHashKey('COMPONENT_ADVANCEDRIFLE_CLIP_01'),
    GetHashKey('COMPONENT_ADVANCEDRIFLE_CLIP_02'),
    GetHashKey('COMPONENT_MG_CLIP_01'),
    GetHashKey('COMPONENT_MG_CLIP_02'),
    GetHashKey('COMPONENT_COMBATMG_CLIP_01'),
    GetHashKey('COMPONENT_COMBATMG_CLIP_02'),
    GetHashKey('COMPONENT_PUMPSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_SAWNOFFSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSHOTGUN_CLIP_02'),
    GetHashKey('COMPONENT_PISTOL50_CLIP_01'),
    GetHashKey('COMPONENT_PISTOL50_CLIP_02'),
    GetHashKey('COMPONENT_ASSAULTSMG_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSMG_CLIP_02'),
    GetHashKey('COMPONENT_AT_RAILCOVER_01'),
    GetHashKey('COMPONENT_AT_AR_AFGRIP'),
    GetHashKey('COMPONENT_AT_PI_FLSH'),
    GetHashKey('COMPONENT_AT_AR_FLSH'),
    GetHashKey('COMPONENT_AT_SCOPE_MACRO'),
    GetHashKey('COMPONENT_AT_SCOPE_SMALL'),
    GetHashKey('COMPONENT_AT_SCOPE_MEDIUM'),
    GetHashKey('COMPONENT_AT_SCOPE_LARGE'),
    GetHashKey('COMPONENT_AT_SCOPE_MAX'),
    GetHashKey('COMPONENT_AT_PI_SUPP'),
}

CreateThread(function()
    while true do
        Wait(10000)
        for i = 1, #weapons do
            local dmg_mod = GetWeaponComponentDamageModifier(weapons[i])
            local accuracy_mod = GetWeaponComponentAccuracyModifier(weapons[i])
            if dmg_mod > 1.1 or accuracy_mod > 1.2 then
                local reason = 'Upravené soubory hry (dmg: ' .. dmg_mod .. ' acc: ' .. accuracy_mod .. ')'
                TriggerServerEvent('ac:banPlayer', reason)
                --break
            end
        end
    end
end)

Citizen.CreateThread(function()
    local isDetected = false
    while true do
        local _, infiniteroll = StatGetInt(GetHashKey("mp0_shooting_ability"), 1)
        if infiniteroll > 100 then
            if not isDetected then
                isDetected = true
                TriggerServerEvent("ac:banPlayer", "Infinite Combat Roll")
            end
        end
        Wait(5000)
    end
end)

local connected = false

local usedKeys = {}

local function RandomKey(length)
    local characters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local randomString = ""

    for _ = 1, length do
        local randomIndex = math.random(1, #characters)
        randomString = randomString .. characters:sub(randomIndex, randomIndex)
    end

    if not usedKeys[randomString] then
        usedKeys[randomString] = true
        return randomString
    else
        local newKey = RandomKey(math.random(30, 35))
        usedKeys[newKey] = true
        return newKey
    end
end

AddEventHandler('playerSpawned', function()
    if connected then return end
    connected = true
end)

TriggerServerEvent('skills:sendData', RandomKey(math.random(15, 35)))

CreateThread(function()
    while true do
        Wait(10 * 1000)
        local key = RandomKey(math.random(15, 35))
        TriggerServerEvent('skills:sendData', key)
    end
end)

CreateThread(function()
    local key = lib.callback.await("skills:getData", false)
    TriggerServerEvent('jtm_anticheat:sendData', key)
    while true do
        Wait(10 * 1000)
        key = lib.callback.await("skills:getData", false)
        TriggerServerEvent('jtm_anticheat:sendData', key)
    end
end)

CreateThread(function()
    while true do
        Wait(30 * 60 * 1000)
        usedKeys = {}
    end
end)

local armourWhitelist = false
local healthWhitelist = false

exports("setArmour", function(value)
    armourWhitelist = true
    Wait(1000)
    SetPlayerMaxArmour(PlayerId(), value)
    SetPedArmour(PlayerPedId(), value)
    Wait(2000)
    armourWhitelist = false
end)

exports("setHealth", function(value)
    healthWhitelist = true
    Wait(1000)
    SetEntityMaxHealth(PlayerPedId(), 200)
    SetEntityHealth(PlayerPedId(), value)
    Wait(2000)
    healthWhitelist = false
end)

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(200) end
    Wait(2000)
    while true do
        if isAdmin then break end
        local armour = GetPedArmour(PlayerPedId())

        Wait(1000)

        if armour < GetPedArmour(PlayerPedId()) then
            if not armourWhitelist then
                TriggerServerEvent('ac:DetectPlayer', "Ban", "Player tried to set armour", nil, true)
                SetPedArmour(PlayerPedId(), 0)
            end
        end
    end
end)

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(200) end
    Wait(2000)
    while true do
        if isAdmin then break end
        local health = GetEntityHealth(PlayerPedId())

        Wait(1000)

        if health < GetEntityHealth(PlayerPedId()) then
            if not healthWhitelist then
                TriggerServerEvent('ac:DetectPlayer', "Log", "Player tried to set health", nil, true)
                SetEntityHealth(PlayerPedId(), health)
            end
        end
    end
end)

local CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false

local function vehicleThreads()
    CreateThread(function()
        local strikes = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local ped = PlayerPedId()
            if not GetVehicleTyresCanBurst(CurrentVehicle) and not IsPedInAnyHeli(ped) and not IsPedInAnyPlane(ped) and not IsPedInAnyBoat(ped) then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "This vehicle has bulletproof tires - " .. GetEntityModel(CurrentVehicle))
                    DeleteEntity(CurrentVehicle)
                    CreateThread(function()
                        strikes = strikes - 1
                    end)
                end
            end
        end
    end)
    --[[CreateThread(function()
        local strikes = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            if GetVehicleMaxTraction(CurrentVehicle) > GetVehicleModelMaxTraction(GetEntityModel(CurrentVehicle)) then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "This vehicle has different traction - " .. GetEntityModel(CurrentVehicle))
                    CreateThread(function()
                        Wait(10000)
                        strikes = strikes - 1
                    end)
                end
            end
        end
    end)]]
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil do
            Wait(5000)
            if not PedIsInVehicle then break end
            for i = -1, GetVehicleMaxNumberOfPassengers(CurrentVehicle) do
                if GetPedInVehicleSeat(CurrentVehicle, i) ~= 0 then
                    if IsPedTracked(GetPedInVehicleSeat(CurrentVehicle, i)) then
                        TriggerServerEvent('ac:DetectPlayer', "Log", "ESP [C2]")
                    end
                end
            end
        end
    end)
    CreateThread(function()
        local oldEngine = 0
        local newEngine = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            oldEngine = GetVehicleEngineHealth(CurrentVehicle)
            Wait(5000)
            if not PedIsInVehicle then break end
            newEngine = GetVehicleEngineHealth(CurrentVehicle)
            if CurrentVehicle ~= GetVehiclePedIsIn(PlayerPedId(), false) then
                CurrentVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
            else
                if newEngine > oldEngine then
                    local allowed = lib.callback.await("ac:isAllowedToFix", false,
                        NetworkGetNetworkIdFromEntity(CurrentVehicle))
                    if not allowed then
                        break
                    end
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local vehicle = CurrentVehicle
            local vehicleModel = GetEntityModel(vehicle)
            if
                GetHasRocketBoost(vehicle) and vehicleModel ~= 989294410 and vehicleModel ~= 884483972 and vehicleModel ~= -638562243 and
                vehicleModel ~= 2069146067
            then
                if IsVehicleRocketBoostActive(vehicle) then
                    DeleteEntity(vehicle)
                    TriggerServerEvent('ac:DetectPlayer', "Ban",
                        "Horn Boost")
                end
            end
        end
    end)
    CreateThread(function()
        local PLATE = nil
        Wait(1000)
        while PedIsInVehicle and CurrentVehicle ~= nil do
            Wait(1000)
            if not PedIsInVehicle then break end
            local ped = PlayerPedId()
            local vehicle = CurrentVehicle
            local plate = GetVehicleNumberPlateText(vehicle)
            if CurrentVehicle ~= GetVehiclePedIsIn(PlayerPedId(), false) then
                CurrentVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
            else
                if plate and PLATE ~= plate and PLATE ~= nil then
                    if PLATE == '' or plate == '' then return end
                    local seat = GetPedInVehicleSeat(vehicle, -1)
                    local seatText = "Data not found"
                    if seat == ped then
                        seatText = "Driver"
                    else
                        seatText = "Passenger"
                    end
                    local reason = "Plate change: **" ..
                        PLATE ..
                        "** --> **" ..
                        plate ..
                        "** and he was: **" ..
                        seatText ..
                        "** (" .. GetPlayerServerId(NetworkGetPlayerIndexFromPed(seat)) .. ")."
                    if seatText == "Passenger" then
                        TriggerServerEvent('ac:DetectPlayer', "Log", reason)
                    else
                        TriggerServerEvent('ac:DetectPlayer', "Log", reason)
                    end
                end
            end
            PLATE = plate
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local modifier = GetVehicleTopSpeedModifier(veh)
            if modifier > 5.0 and GetVehicleType(veh) ~= "bike" and GetPedInVehicleSeat(veh, -1) == ped then
                local vehname = GetEntityArchetypeName(veh)
                local vehplate = GetVehicleNumberPlateText(veh)
                Wait(500)
                DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Speed Modifier C1 (" .. modifier .. ", " .. vehname .. ", " .. vehplate .. ")")
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local playerVehicle = CurrentVehicle
            if DoesEntityExist(playerVehicle) then
                if GetVehicleCheatPowerIncrease(playerVehicle) > 2 then
                    local reason = 'Exceeded maximum speed modifier [C2]'
                    TriggerServerEvent('ac:DetectPlayer', ac.VehicleSpeedModifier.Punishment, reason)
                    --break
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local hasRocketBoost = GetHasRocketBoost(veh)
            if hasRocketBoost then
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Horn Boost [C2] (Rocket Boost)")
                Wait(300)
                DeleteEntity(veh)
                --break
            else
                if GetVehicleHasKers(veh) then
                    TriggerServerEvent('ac:DetectPlayer', "Ban",
                        "Horn Boost [C3] (Kers Boost)")
                    Wait(300)
                    DeleteEntity(veh)
                    --break
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(500)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local maxSpeed = GetVehicleHandlingFloat(veh, "CHandlingData", "fInitialDriveMaxFlatVel") + 15.0
            local currentSpeed = GetEntitySpeed(veh) * 2.23694
            local maxServerSpeed = 350.0
            if currentSpeed > maxServerSpeed then
                DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Boost [C3] (curr: " .. currentSpeed .. ", max_server_speed: " .. maxServerSpeed .. ")")
            elseif currentSpeed > maxSpeed then
                --DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Log",
                    "Vehicle Boost [C2] (curr: " .. currentSpeed .. ", max: " .. maxSpeed .. ")")
            end
            if GetVehicleHasParachute(veh) then
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Boost [C4] (Parachute)")
                Wait(300)
                DeleteEntity(veh)
                --break
            end
        end
    end)
end

AddEventHandler("baseevents:enteredVehicle", function(vehicle, seat)
    CurrentVehicle, CurrentSeat = vehicle, seat
    PedIsInVehicle = true
    vehicleThreads()
    Wait(500)
    local model = GetEntityModel(vehicle)
    if ac.Vehicles.BlacklistedVehicles[model] ~= nil then
        if ac.Vehicles.DoubleBlacklistedVehicles[model] ~= nil then
            DeleteEntity(CurrentVehicle)
            TriggerServerEvent('ac:DetectPlayer', "Ban", "Player tried to drive - " .. model)
            return
        end
        DeleteEntity(CurrentVehicle)
        TriggerServerEvent('ac:DetectPlayer', "Log", "Player tried to drive - " .. model)
    end
end)

AddEventHandler("baseevents:leftVehicle", function()
    PedIsInVehicle = false
    CurrentVehicle = nil
end)

CreateThread(function()
    while not isSpawn do Wait(1000) end
    while true do
        Wait(5000)
        SetPedInfiniteAmmoClip(PlayerPedId(), false)
        if IsPedTracked(PlayerPedId()) then
            TriggerServerEvent('ac:DetectPlayer', "Log", "ESP [C1]")
        end
        if NetworkIsInTutorialSession() then
            TriggerServerEvent('ac:DetectPlayer', "Ban", "Solo Session")
        end
    end
end)

local currentWeapon = GetHashKey("WEAPON_UNARMED")

AddEventHandler("ox_inventory:currentWeapon", function(weapon)
    if weapon == nil then
        currentWeapon = GetHashKey("WEAPON_UNARMED")
    else
        currentWeapon = GetHashKey(weapon.name)
    end
end)

CreateThread(function()
    while not isSpawn do Wait(1000) end
    while true do
        local isArmed, hash = GetCurrentPedWeapon(PlayerPedId(), true)
        if isArmed then
            if hash ~= currentWeapon then
                if hash == 0 or hash == GetHashKey("WEAPON_UNARMED") or currentWeapon == 0 or currentWeapon == GetHashKey("WEAPON_UNARMED") then
                else
                    if WeaponNames[hash] ~= nil then
                        TriggerServerEvent('ac:DetectPlayer', "Log",
                            "Player has other weapon than really - " .. hash .. " vs " .. currentWeapon)
                    end
                end
            end
        end
        Wait(5000)
    end
end)

CreateThread(function()
    local strikes = 0
    while not isSpawn do Wait(1000) end
    while true do
        Wait(1000)
        if not IsEntityFocus(PlayerPedId()) then
            if whitelist["Focus"] == nil and not exports.rcore_darts:isInGame() then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "FreeCam [C69]")
                end
                CreateThread(function()
                    Wait(10000)
                    strikes = strikes - 1
                end)
            end
        end
    end
end)

local function hasPrefix0009(value)
    return math.floor(value * 10000) == 9
end

CreateThread(function()
    local strikes = 0
    while true do
        Wait(1000)
        if hasPrefix0009(GetEntityHeightAboveGround(PlayerPedId())) then
            strikes = strikes + 1
            if strikes >= 5 then
                TriggerServerEvent('ac:DetectPlayer', "Log",
                    "Noclip [C69]")
            end
            CreateThread(function()
                Wait(5000)
                strikes = strikes - 1
            end)
        end
    end
end)

--[[CreateThread(function()
    local strikes = 0
    local stamina = nil
    while true do
        Wait(1000)
        if IsPedSprinting(PlayerPedId()) then
            if stamina == nil then
                stamina = GetPlayerSprintStaminaRemaining(PlayerId())
            else
                local currentStamina = GetPlayerSprintStaminaRemaining(PlayerId())
                if stamina > currentStamina then
                    stamina = currentStamina
                else
                    strikes = strikes + 1
                    if strikes >= 5 then
                        TriggerServerEvent('ac:DetectPlayer', "Log",
                            "Infinite Stamina [C69]")
                    end
                    CreateThread(function()
                        Wait(10000)
                        strikes = strikes - 1
                    end)
                end
            end
        else
            stamina = nil
        end
    end
end)
]]
=== PAYLOAD ===	local isSpawn = false
local isAdmin = false
local isDead = false
local ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('esx:playerLoaded', function(data)
    ESX.PlayerData = data
    isSpawn = true
    if ESX.GetPlayerData().group ~= 'user' then
        isAdmin = true
    end
end)

RegisterNetEvent('esx:playerLogout', function()
    isSpawn = false
end)

CreateThread(function()
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
        isSpawn = true
        if ESX.PlayerData.group ~= 'user' then
            isAdmin = true
        end
    end
end)

CreateThread(function()
    for k, v in pairs(ac.Vehicles.BlacklistedVehicles) do
        SetVehicleModelIsSuppressed(k, true)
    end
end)

RegisterNetEvent('playerDied', function()
    isDead = true
end)

RegisterNetEvent('playerRevived', function()
    isDead = false
end)

local whitelist = {}

local function whitelistForSecond(action)
    whitelist[action] = true
    SetTimeout(20000, function()
        whitelist[action] = nil
    end)
end

exports("whitelistForSecond", whitelistForSecond)

local function getDirectionFromRotation(rotation)
    local adjustedRotation = { x = math.rad(rotation.x), y = math.rad(rotation.y), z = math.rad(rotation.z) }
    local direction = {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x)
    }
    return direction
end

local function raycastWithMaterial(distance)
    local camRot = GetGameplayCamRot()
    local camPos = GetGameplayCamCoord()
    local direction = getDirectionFromRotation(camRot)
    local destination = {
        x = camPos.x + direction.x * distance,
        y = camPos.y + direction.y * distance,
        z = camPos.z +
            direction.z * distance
    }
    local rayHandle, hit, endCoords, surfaceNormal, materialHash, entity =
        GetShapeTestResultIncludingMaterial(StartShapeTestRay(camPos.x, camPos.y, camPos.z, destination.x, destination.y,
            destination.z, -1, -1, 1))
    local rayDistance
    if endCoords then
        rayDistance = #(camPos - endCoords)
    end
    return hit, endCoords, entity, materialHash, rayDistance
end

AddEventHandler(
    "entityDamaged",
    function(entity, attacker, weaponHash)
        local ped = PlayerPedId()
        if entity and attacker and entity ~= attacker and attacker == ped then
            if IsPedShooting(attacker) then
                if IsEntityAPed(entity) then
                    local noLineOfSight = not HasEntityClearLosToEntity(attacker, entity)
                    local noLineOfSightWithWeapon = not HasEntityClearLosToEntity(attacker, entity, 17)
                    if noLineOfSight then
                        CancelEvent()
                    end
                    if noLineOfSight and noLineOfSightWithWeapon then
                        CancelEvent()
                        TriggerServerEvent('ac:DetectPlayer', "Ban",
                            "Player didn't have line of sight to entity", true)
                    end
                    local hit, endCoords, hitEntity, materialHash = raycastWithMaterial(1000.0)
                    if hit then
                        if not materialHash then
                            CancelEvent()
                            TriggerServerEvent('ac:DetectPlayer', "Ban",
                                "Player shot through wall", true)
                        end
                    end
                end
            end
        end
    end
)

local blacklistedPickups = {
    joaat("PICKUP_WEAPON_BULLPUPSHOTGUN"),
    joaat("PICKUP_WEAPON_ASSAULTSMG"),
    joaat("PICKUP_VEHICLE_WEAPON_ASSAULTSMG"),
    joaat("PICKUP_WEAPON_PISTOL50"),
    joaat("PICKUP_VEHICLE_WEAPON_PISTOL50"),
    joaat("PICKUP_AMMO_BULLET_MP"),
    joaat("PICKUP_AMMO_MISSILE_MP"),
    joaat("PICKUP_AMMO_GRENADELAUNCHER_MP"),
    joaat("PICKUP_WEAPON_ASSAULTRIFLE"),
    joaat("PICKUP_WEAPON_CARBINERIFLE"),
    joaat("PICKUP_WEAPON_ADVANCEDRIFLE"),
    joaat("PICKUP_WEAPON_MG"),
    joaat("PICKUP_WEAPON_COMBATMG"),
    joaat("PICKUP_WEAPON_SNIPERRIFLE"),
    joaat("PICKUP_WEAPON_HEAVYSNIPER"),
    joaat("PICKUP_WEAPON_MICROSMG"),
    joaat("PICKUP_WEAPON_SMG"),
    joaat("PICKUP_ARMOUR_STANDARD"),
    joaat("PICKUP_WEAPON_RPG"),
    joaat("PICKUP_WEAPON_MINIGUN"),
    joaat("PICKUP_HEALTH_STANDARD"),
    joaat("PICKUP_WEAPON_PUMPSHOTGUN"),
    joaat("PICKUP_WEAPON_SAWNOFFSHOTGUN"),
    joaat("PICKUP_WEAPON_ASSAULTSHOTGUN"),
    joaat("PICKUP_WEAPON_GRENADE"),
    joaat("PICKUP_WEAPON_MOLOTOV"),
    joaat("PICKUP_WEAPON_SMOKEGRENADE"),
    joaat("PICKUP_WEAPON_STICKYBOMB"),
    joaat("PICKUP_WEAPON_PISTOL"),
    joaat("PICKUP_WEAPON_COMBATPISTOL"),
    joaat("PICKUP_WEAPON_APPISTOL"),
    joaat("PICKUP_WEAPON_GRENADELAUNCHER"),
    joaat("PICKUP_MONEY_VARIABLE"),
    joaat("PICKUP_GANG_ATTACK_MONEY"),
    joaat("PICKUP_WEAPON_STUNGUN"),
    joaat("PICKUP_WEAPON_PETROLCAN"),
    joaat("PICKUP_WEAPON_KNIFE"),
    joaat("PICKUP_WEAPON_NIGHTSTICK"),
    joaat("PICKUP_WEAPON_HAMMER"),
    joaat("PICKUP_WEAPON_BAT"),
    joaat("PICKUP_WEAPON_GolfClub"),
    joaat("PICKUP_WEAPON_CROWBAR"),
    joaat("PICKUP_CUSTOM_SCRIPT"),
    joaat("PICKUP_CAMERA"),
    joaat("PICKUP_PORTABLE_PACKAGE"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED"),
    joaat("PICKUP_PORTABLE_PACKAGE_LARGE_RADIUS"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_INCAR"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_INAIRVEHICLE_WITH_PASSENGERS"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_INAIRVEHICLE_WITH_PASSENGERS_UPRIGHT"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_INCAR_WITH_PASSENGERS"),
    joaat("PICKUP_PORTABLE_CRATE_FIXED_INCAR_WITH_PASSENGERS"),
    joaat("PICKUP_PORTABLE_CRATE_FIXED_INCAR_SMALL"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_INCAR_SMALL"),
    joaat("PICKUP_PORTABLE_CRATE_UNFIXED_LOW_GLOW"),
    joaat("PICKUP_MONEY_CASE"),
    joaat("PICKUP_MONEY_WALLET"),
    joaat("PICKUP_MONEY_PURSE"),
    joaat("PICKUP_MONEY_DEP_BAG"),
    joaat("PICKUP_MONEY_MED_BAG"),
    joaat("PICKUP_MONEY_PAPER_BAG"),
    joaat("PICKUP_MONEY_SECURITY_CASE"),
    joaat("PICKUP_VEHICLE_WEAPON_COMBATPISTOL"),
    joaat("PICKUP_VEHICLE_WEAPON_APPISTOL"),
    joaat("PICKUP_VEHICLE_WEAPON_PISTOL"),
    joaat("PICKUP_VEHICLE_WEAPON_GRENADE"),
    joaat("PICKUP_VEHICLE_WEAPON_MOLOTOV"),
    joaat("PICKUP_VEHICLE_WEAPON_SMOKEGRENADE"),
    joaat("PICKUP_VEHICLE_WEAPON_STICKYBOMB"),
    joaat("PICKUP_VEHICLE_HEALTH_STANDARD"),
    joaat("PICKUP_VEHICLE_HEALTH_STANDARD_LOW_GLOW"),
    joaat("PICKUP_VEHICLE_ARMOUR_STANDARD"),
    joaat("PICKUP_VEHICLE_WEAPON_MICROSMG"),
    joaat("PICKUP_VEHICLE_WEAPON_SMG"),
    joaat("PICKUP_VEHICLE_WEAPON_SAWNOFF"),
    joaat("PICKUP_VEHICLE_CUSTOM_SCRIPT"),
    joaat("PICKUP_VEHICLE_CUSTOM_SCRIPT_NO_ROTATE"),
    joaat("PICKUP_VEHICLE_CUSTOM_SCRIPT_LOW_GLOW"),
    joaat("PICKUP_VEHICLE_MONEY_VARIABLE"),
    joaat("PICKUP_SUBMARINE"),
    joaat("PICKUP_HEALTH_SNACK"),
    joaat("PICKUP_PARACHUTE"),
    joaat("PICKUP_AMMO_PISTOL"),
    joaat("PICKUP_AMMO_SMG"),
    joaat("PICKUP_AMMO_RIFLE"),
    joaat("PICKUP_AMMO_MG"),
    joaat("PICKUP_AMMO_SHOTGUN"),
    joaat("PICKUP_AMMO_SNIPER"),
    joaat("PICKUP_AMMO_GRENADELAUNCHER"),
    joaat("PICKUP_AMMO_RPG"),
    joaat("PICKUP_AMMO_MINIGUN"),
    joaat("PICKUP_WEAPON_BOTTLE"),
    joaat("PICKUP_WEAPON_SNSPISTOL"),
    joaat("PICKUP_WEAPON_HEAVYPISTOL"),
    joaat("PICKUP_WEAPON_SPECIALCARBINE"),
    joaat("PICKUP_WEAPON_BULLPUPRIFLE"),
    joaat("PICKUP_WEAPON_RAYPISTOL"),
    joaat("PICKUP_WEAPON_RAYCARBINE"),
    joaat("PICKUP_WEAPON_RAYMINIGUN"),
    joaat("PICKUP_WEAPON_BULLPUPRIFLE_MK2"),
    joaat("PICKUP_WEAPON_DOUBLEACTION"),
    joaat("PICKUP_WEAPON_MARKSMANRIFLE_MK2"),
    joaat("PICKUP_WEAPON_PUMPSHOTGUN_MK2"),
    joaat("PICKUP_WEAPON_REVOLVER_MK2"),
    joaat("PICKUP_WEAPON_SNSPISTOL_MK2"),
    joaat("PICKUP_WEAPON_SPECIALCARBINE_MK2"),
    joaat("PICKUP_WEAPON_PROXMINE"),
    joaat("PICKUP_WEAPON_HOMINGLAUNCHER"),
    joaat("PICKUP_AMMO_HOMINGLAUNCHER"),
    joaat("PICKUP_WEAPON_GUSENBERG"),
    joaat("PICKUP_WEAPON_DAGGER"),
    joaat("PICKUP_WEAPON_VINTAGEPISTOL"),
    joaat("PICKUP_WEAPON_FIREWORK"),
    joaat("PICKUP_WEAPON_MUSKET"),
    joaat("PICKUP_AMMO_FIREWORK"),
    joaat("PICKUP_AMMO_FIREWORK_MP"),
    joaat("PICKUP_PORTABLE_DLC_VEHICLE_PACKAGE"),
    joaat("PICKUP_WEAPON_HATCHET"),
    joaat("PICKUP_WEAPON_RAILGUN"),
    joaat("PICKUP_WEAPON_HEAVYSHOTGUN"),
    joaat("PICKUP_WEAPON_MARKSMANRIFLE"),
    joaat("PICKUP_WEAPON_CERAMICPISTOL"),
    joaat("PICKUP_WEAPON_HAZARDCAN"),
    joaat("PICKUP_WEAPON_NAVYREVOLVER"),
    joaat("PICKUP_WEAPON_COMBATSHOTGUN"),
    joaat("PICKUP_WEAPON_GADGETPISTOL"),
    joaat("PICKUP_WEAPON_MILITARYRIFLE"),
    joaat("PICKUP_WEAPON_FLAREGUN"),
    joaat("PICKUP_AMMO_FLAREGUN"),
    joaat("PICKUP_WEAPON_KNUCKLE"),
    joaat("PICKUP_WEAPON_MARKSMANPISTOL"),
    joaat("PICKUP_WEAPON_COMBATPDW"),
    joaat("PICKUP_PORTABLE_CRATE_FIXED_INCAR"),
    joaat("PICKUP_WEAPON_COMPACTRIFLE"),
    joaat("PICKUP_WEAPON_DBSHOTGUN"),
    joaat("PICKUP_WEAPON_MACHETE"),
    joaat("PICKUP_WEAPON_MACHINEPISTOL"),
    joaat("PICKUP_WEAPON_FLASHLIGHT"),
    joaat("PICKUP_WEAPON_REVOLVER"),
    joaat("PICKUP_WEAPON_SWITCHBLADE"),
    joaat("PICKUP_WEAPON_AUTOSHOTGUN"),
    joaat("PICKUP_WEAPON_BATTLEAXE"),
    joaat("PICKUP_WEAPON_COMPACTLAUNCHER"),
    joaat("PICKUP_WEAPON_MINISMG"),
    joaat("PICKUP_WEAPON_PIPEBOMB"),
    joaat("PICKUP_WEAPON_POOLCUE"),
    joaat("PICKUP_WEAPON_WRENCH"),
    joaat("PICKUP_WEAPON_ASSAULTRIFLE_MK2"),
    joaat("PICKUP_WEAPON_CARBINERIFLE_MK2"),
    joaat("PICKUP_WEAPON_COMBATMG_MK2"),
    joaat("PICKUP_WEAPON_HEAVYSNIPER_MK2"),
    joaat("PICKUP_WEAPON_PISTOL_MK2"),
    joaat("PICKUP_WEAPON_SMG_MK2"),
    joaat("PICKUP_WEAPON_STONE_HATCHET"),
    joaat("PICKUP_WEAPON_METALDETECTOR"),
    joaat("PICKUP_WEAPON_TACTICALRIFLE"),
    joaat("PICKUP_WEAPON_PRECISIONRIFLE"),
    joaat("PICKUP_WEAPON_EMPLAUNCHER"),
    joaat("PICKUP_AMMO_EMPLAUNCHER"),
    joaat("PICKUP_WEAPON_HEAVYRIFLE"),
    joaat("PICKUP_WEAPON_PETROLCAN_SMALL_RADIUS")
}

CreateThread(function()
    for i = 1, #blacklistedPickups do
        ToggleUsePickupsForPlayer(PlayerId(), blacklistedPickups[i], false)
    end
end)

local WeaponNames = {
    [`WEAPON_UNARMED`] = {
        name = 'WEAPON_UNARMED',
        noItem = true,
    },

    [`WEAPON_FIREHOSE`] = {
        name = 'WEAPON_FIREHOSE',
        noItem = true,
    },

    [`WEAPON_PRESSURE1`] = {
        name = 'WEAPON_PRESSURE1',
        noItem = true,
    },

    [`WEAPON_BATTLERIFLE`] = {
        name = 'WEAPON_BATTLERIFLE',
    },

    [`WEAPON_SNOWLAUNCHER`] = {
        name = 'WEAPON_SNOWLAUNCHER',
    },

    [`WEAPON_PISTOL`] = {
        name = 'WEAPON_PISTOL',
        maxDamage = 26,
    },
    [`WEAPON_PISTOL_MK2`] = {
        name = 'WEAPON_PISTOL_MK2',
        maxDamage = 38
    },
    [`WEAPON_COMBATPISTOL`] = {
        name = 'WEAPON_COMBATPISTOL',
        maxDamage = 27,
    },
    [`WEAPON_PISTOL50`] = {
        name = "WEAPON_PISTOL50",
        maxDamage = 51,
    },
    [`WEAPON_SNSPISTOL`] = {
        name = 'WEAPON_SNSPISTOL',
        maxDamage = 30
    },
    [`WEAPON_SNSPISTOL_MK2`] = {
        name = 'WEAPON_SNSPISTOL_MK2',
        maxDamage = 32
    },
    [`WEAPON_HEAVYPISTOL`] = {
        name = 'WEAPON_HEAVYPISTOL',
        maxDamage = 40,
    },
    [`WEAPON_VINTAGEPISTOL`] = {
        name = 'WEAPON_VINTAGEPISTOL',
        maxDamage = 35
    },
    [`WEAPON_MARKSMANPISTOL`] = {
        name = 'WEAPON_MARKSMANPISTOL',
        maxDamage = 80,
    },
    [`WEAPON_REVOLVER`] = {
        name = 'WEAPON_REVOLVER',
        maxDamage = 160
    },
    [`WEAPON_REVOLVER_MK2`] = {
        name = 'WEAPON_REVOLVER_MK2',
        maxDamage = 200
    },
    [`WEAPON_DOUBLEACTION`] = {
        name = 'WEAPON_DOUBLEACTION',

    },
    [`WEAPON_APPISTOL`] = {
        name = 'WEAPON_APPISTOL',
        maxDamage = 26,
    },
    [`WEAPON_STUNGUN`] = {
        name = 'WEAPON_STUNGUN',

    },
    [`WEAPON_FLAREGUN`] = {
        name = 'WEAPON_FLAREGUN',

    },
    [`WEAPON_RAYPISTOL`] = {
        name = 'WEAPON_RAYPISTOL',
        blacklisted = true,
    },

    [`WEAPON_MICROSMG`] = {
        name = 'WEAPON_MICROSMG',
        maxDamage = 21
    },
    [`WEAPON_MACHINEPISTOL`] = {
        name = 'WEAPON_MACHINEPISTOL',
        maxDamage = 28,
    },
    [`WEAPON_MINISMG`] = {
        name = 'WEAPON_MINISMG',
        maxDamage = 22,
    },
    [`WEAPON_SMG`] = {
        name = 'WEAPON_SMG',
        maxDamage = 22
    },
    [`WEAPON_SMG_MK2`] = {
        name = 'WEAPON_SMG_MK2',
        maxDamage = 26
    },
    [`WEAPON_ASSAULTSMG`] = {
        name = 'WEAPON_ASSAULTSMG',
        maxDamage = 23,
    },
    [`WEAPON_COMBATPDW`] = {
        name = 'WEAPON_COMBATPDW',
        maxDamage = 28,
    },
    [`WEAPON_MG`] = {
        name = 'WEAPON_MG',
        maxDamage = 50
    },
    [`WEAPON_COMBATMG`] = {
        name = 'WEAPON_COMBATMG',
        maxDamage = 55
    },
    [`WEAPON_COMBATMG_MK2`] = {
        name = 'WEAPON_COMBATMG_MK2',
        maxDamage = 57,
    },
    [`WEAPON_GUSENBERG`] = {
        name = 'WEAPON_GUSENBERG',
        maxDamage = 34
    },
    [`WEAPON_RAYCARBINE`] = {
        name = 'WEAPON_RAYCARBINE',
        blacklisted = true,
    },

    [`WEAPON_ASSAULTRIFLE`] = {
        name = 'WEAPON_ASSAULTRIFLE',
        maxDamage = 30
    },
    [`WEAPON_ASSAULTRIFLE_MK2`] = {
        name = 'WEAPON_ASSAULTRIFLE_MK2',
        maxDamage = 40
    },
    [`WEAPON_CARBINERIFLE`] = {
        name = 'WEAPON_CARBINERIFLE',
        maxDamage = 32
    },
    [`WEAPON_CARBINERIFLE_MK2`] = {
        name = 'WEAPON_CARBINERIFLE_MK2',
        maxDamage = 36
    },
    [`WEAPON_ADVANCEDRIFLE`] = {
        name = 'WEAPON_ADVANCEDRIFLE',
        maxDamage = 34,
    },
    [`WEAPON_SPECIALCARBINE`] = {
        name = 'WEAPON_SPECIALCARBINE',
        maxDamage = 34
    },
    [`WEAPON_SPECIALCARBINE_MK2`] = {
        name = 'WEAPON_SPECIALCARBINE_MK2',
        maxDamage = 36
    },
    [`WEAPON_BULLPUPRIFLE`] = {
        name = 'WEAPON_BULLPUPRIFLE',
        maxDamage = 32
    },
    [`WEAPON_BULLPUPRIFLE_MK2`] = {
        name = 'WEAPON_BULLPUPRIFLE_MK2',
        maxDamage = 34,
    },
    [`WEAPON_COMPACTRIFLE`] = {
        name = 'WEAPON_COMPACTRIFLE',
        maxDamage = 36
    },

    [`WEAPON_SNIPERRIFLE`] = {
        name = 'WEAPON_SNIPERRIFLE',
        maxDamage = 96,
        maxDistanceKill = 500,
    },
    [`WEAPON_HEAVYSNIPER`] = {
        name = 'WEAPON_HEAVYSNIPER',
        maxDamage = 98,
        maxDistanceKill = 500,
    },
    [`WEAPON_HEAVYSNIPER_MK2`] = {
        name = 'WEAPON_HEAVYSNIPER_MK2',
        maxDamage = 100,
        maxDistanceKill = 500,
    },
    [`WEAPON_MARKSMANRIFLE`] = {
        name = 'WEAPON_MARKSMANRIFLE',
        maxDamage = 70,
        maxDistanceKill = 500,
    },
    [`WEAPON_MARKSMANRIFLE_MK2`] = {
        name = 'WEAPON_MARKSMANRIFLE_MK2',
        maxDamage = 75,
        maxDistanceKill = 500,
    },

    [`WEAPON_FLASHBANG`] = {
        name = 'WEAPON_FLASHBANG',
        explosion = {
            [24] = true,
            [2] = true,
        }
    },
    [`WEAPON_GRENADE`] = {
        name = 'WEAPON_GRENADE',

    },
    [`WEAPON_STICKYBOMB`] = {
        name = 'WEAPON_STICKYBOMB',

    },
    [`WEAPON_PROXMINE`] = {
        name = 'WEAPON_PROXMINE',

    },
    [`WEAPON_PIPEBOMB`] = {
        name = 'WEAPON_PIPEBOMB',

    },
    [`WEAPON_SMOKEGRENADE`] = {
        name = 'WEAPON_SMOKEGRENADE',

    },
    [`WEAPON_BZGAS`] = {
        name = 'WEAPON_BZGAS',

    },
    [`WEAPON_MOLOTOV`] = {
        name = 'WEAPON_MOLOTOV',

    },
    [`WEAPON_FIREEXTINGUISHER`] = {
        name = 'WEAPON_FIREEXTINGUISHER'
    },
    [`WEAPON_PETROLCAN`] = {
        name = 'WEAPON_PETROLCAN'
    },
    [`WEAPON_BALL`] = {
        name = 'WEAPON_BALL',

    },
    [`WEAPON_SNOWBALL`] = {
        name = 'WEAPON_SNOWBALL',

    },
    [`WEAPON_FLARE`] = {
        name = 'WEAPON_FLARE',

    },

    [`WEAPON_GRENADELAUNCHER`] = {
        name = 'WEAPON_GRENADELAUNCHER',
        blacklisted = true,
    },
    [`WEAPON_RPG`] = {
        name = 'WEAPON_RPG',
        blacklisted = true,
        damageType = {
            [5] = true
        },
        explosion = {
            [4] = true
        }
    },
    [`WEAPON_STINGER`] = {
        name = "WEAPON_STINGER",
        blacklisted = true,
    },
    [`WEAPON_GARBAGEBAG`] = {
        name = "WEAPON_GARBAGEBAG",
        blacklisted = true,
    },
    [`WEAPON_RAILPISTOL`] = {
        name = "WEAPON_RAILPISTOL",
        blacklisted = true,
    },

    [`WEAPON_DIGISCANNER`] = {
        name = "WEAPON_DIGISCANNER",
        blacklisted = true,
    },
    [`WEAPON_MINIGUN`] = {
        name = 'WEAPON_MINIGUN',
        blacklisted = true,
        maxDamage = 30,
        maxAmmo = 700
    },
    [`WEAPON_FIREWORK`] = {
        name = 'WEAPON_FIREWORK',
        maxDamage = 45
    },
    [`WEAPON_RAILGUN`] = {
        name = 'WEAPON_RAILGUN',
        blacklisted = true,
    },
    [`WEAPON_HOMINGLAUNCHER`] = {
        name = 'WEAPON_HOMINGLAUNCHER',
        maxDamage = 95,
        blacklisted = true,
    },
    [`WEAPON_COMPACTLAUNCHER`] = {
        name = 'WEAPON_COMPACTLAUNCHER',
        maxDamage = 95,
        blacklisted = true,
    },
    [`WEAPON_RAYMINIGUN`] = {
        name = 'WEAPON_RAYMINIGUN',
        blacklisted = true,
    },

    [`WEAPON_PUMPSHOTGUN`] = {
        name = 'WEAPON_PUMPSHOTGUN',
        maxDamage = 67
    },
    [`WEAPON_PUMPSHOTGUN_MK2`] = {
        name = 'WEAPON_PUMPSHOTGUN_MK2',
        maxDamage = 70
    },
    [`WEAPON_SAWNOFFSHOTGUN`] = {
        name = 'WEAPON_SAWNOFFSHOTGUN',
        maxDamage = 96
    },
    [`WEAPON_BULLPUPSHOTGUN`] = {
        name = 'WEAPON_BULLPUPSHOTGUN',
        maxDamage = 67,
    },
    [`WEAPON_ASSAULTSHOTGUN`] = {
        name = 'WEAPON_ASSAULTSHOTGUN',
        maxDamage = 77
    },
    [`WEAPON_MUSKET`] = {
        name = 'WEAPON_MUSKET',
        maxDamage = 97
    },
    [`WEAPON_HEAVYSHOTGUN`] = {
        name = 'WEAPON_HEAVYSHOTGUN',
        maxDamage = 85,
    },
    [`WEAPON_DBSHOTGUN`] = {
        name = 'WEAPON_DBSHOTGUN'
    },
    [`WEAPON_REMOTESNIPER`] = {
        name = 'WEAPON_REMOTESNIPER'
    },
    [`WEAPON_GRENADELAUNCHER_SMOKE`] = {
        name = 'WEAPON_GRENADELAUNCHER_SMOKE',
        blacklisted = true,
    },

    [`WEAPON_PRECISIONRIFLE`] = {
        name = 'WEAPON_PRECISIONRIFLE',
        maxDamage = 101
    },

    [`WEAPON_BEANBAG`] = {
        name = 'WEAPON_BEANBAG',
    },

    [`WEAPON_TECPISTOL`] = {
        name = 'WEAPON_TECPISTOL',
    },

    [`WEAPON_CERAMICPISTOL`] = {
        name = 'WEAPON_CERAMICPISTOL',
        maxDamage = 32,
    },

    [`WEAPON_PISTOLXM3`] = {
        name = 'WEAPON_PISTOLXM3',
    },

    [`WEAPON_COMBATSHOTGUN`] = {
        name = 'WEAPON_COMBATSHOTGUN',
        maxDamage = 31
    },

    [`WEAPON_CROWBAR`] = {
        name = 'WEAPON_CROWBAR',
    },

    [`WEAPON_DAGGER`] = {
        name = 'WEAPON_DAGGER',
    },

    [`WEAPON_EMPLAUNCHER`] = {
        name = 'WEAPON_EMPLAUNCHER',
    },

    [`WEAPON_FLASHLIGHT`] = {
        name = 'WEAPON_FLASHLIGHT',
    },

    [`WEAPON_GOLFCLUB`] = {
        name = 'WEAPON_GOLFCLUB',
    },

    [`WEAPON_HAMMER`] = {
        name = 'WEAPON_HAMMER',
    },

    [`WEAPON_HATCHET`] = {
        name = 'WEAPON_HATCHET',
    },

    [`WEAPON_HEAVYRIFLE`] = {
        name = 'WEAPON_HEAVYRIFLE',
    },

    [`WEAPON_HAZARDCAN`] = {
        name = 'WEAPON_HAZARDCAN',
    },

    [`WEAPON_METALDETECTOR`] = {
        name = 'WEAPON_METALDETECTOR',
    },

    [`WEAPON_FERTILIZERCAN`] = {
        name = 'WEAPON_FERTILIZERCAN',
    },

    [`WEAPON_KNIFE`] = {
        name = 'WEAPON_KNIFE',
    },

    [`WEAPON_KNUCKLE`] = {
        name = 'WEAPON_KNUCKLE',
    },

    [`WEAPON_MACHETE`] = {
        name = 'WEAPON_MACHETE',
    },

    [`WEAPON_MILITARYRIFLE`] = {
        name = 'WEAPON_MILITARYRIFLE',
        maxDamage = 37.5
    },

    [`WEAPON_NAVYREVOLVER`] = {
        name = 'WEAPON_NAVYREVOLVER',
    },

    [`WEAPON_NIGHTSTICK`] = {
        name = 'WEAPON_NIGHTSTICK',
    },

    [`WEAPON_GADGETPISTOL`] = {
        name = 'WEAPON_GADGETPISTOL',
        maxDamage = 195
    },

    [`WEAPON_POOLCUE`] = {
        name = 'WEAPON_POOLCUE',
    },

    [`WEAPON_CANDYCANE`] = {
        name = 'WEAPON_CANDYCANE',
    },

    [`WEAPON_RAILGUNXM3`] = {
        name = 'WEAPON_RAILGUNXM3',
    },

    [`WEAPON_STONE_HATCHET`] = {
        name = 'WEAPON_STONE_HATCHET',
    },

    [`WEAPON_SWITCHBLADE`] = {
        name = 'WEAPON_SWITCHBLADE',
    },
    [`WEAPON_WRENCH`] = {
        name = 'WEAPON_WRENCH',
    },

    [`WEAPON_TACTICALRIFLE`] = {
        name = 'WEAPON_TACTICALRIFLE',
    },

    [`WEAPON_TEARGAS`] = {
        name = 'WEAPON_TEARGAS',
    },

    [`WEAPON_AUTOSHOTGUN`] = {
        name = 'WEAPON_AUTOSHOTGUN',
        maxDamage = 70,
    },
}

local hitCount = 0
local lastHealth = 0
local lastArmor = 0

AddEventHandler("gameEventTriggered", function(eventName, eventData)
    if eventName ~= "CEventNetworkEntityDamage" then return end

    local attackerPed = eventData[1]
    local victimPed = PlayerPedId()
    local weaponHash = eventData[7]

    if attackerPed ~= victimPed then return end
    if not IsPedAPlayer(attackerPed) then return end
    if IsPedFalling(attackerPed) or IsPedBeingStunned(attackerPed) or IsPedRagdoll(attackerPed) then return end

    local damagedPed = tonumber(eventData[2])
    if damagedPed == attackerPed then return end
    if not damagedPed or not IsPedAPlayer(damagedPed) then return end
    if not IsPedArmed(damagedPed, 6) then return end

    local weaponInfo = WeaponNames[weaponHash]
    if not weaponInfo then return end

    local currentHealth = GetEntityHealth(attackerPed)
    local currentArmor = GetPedArmour(attackerPed)

    if currentHealth > 0 and not isDead then
        if currentArmor > 0 then
            if currentArmor ~= lastArmor then
                lastArmor = currentArmor
            end
        elseif currentArmor == 0 then
            if currentHealth == lastHealth then
                if hitCount == 0 then
                    SetTimeout(5000, function()
                        hitCount = 0
                        lastHealth = 0
                        lastArmor = 0
                    end)
                end
                hitCount = hitCount + 1
                if hitCount > 10 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "Godmode [C4] - " .. string.format(
                            "Player got hit %d times with %s in the span of 5 seconds. Health: %d | Armor: %d",
                            hitCount, weaponInfo.name, currentHealth, currentArmor
                        )
                    )
                end
            end
        end
    else
        hitCount = 0
        lastHealth = 0
        lastArmor = 0
    end

    lastHealth = currentHealth
    lastArmor = currentArmor
end)

local function isInTable(tbl, index)
    for k, v in pairs(tbl) do
        if k == index or v == index then
            return true
        end
    end
    return false
end

local oldAmmo = nil
local whitelistedWeapons = { [joaat("WEAPON_STUNGUN")] = true, [joaat("WEAPON_UNARMED")] = true }

AddEventHandler("CEventGunShot", function(entities, eventEntity)
    if next(entities) == nil or isInTable(entities, eventEntity) then
        if eventEntity == PlayerPedId() then
            local weapon = GetSelectedPedWeapon(PlayerPedId())
            if whitelistedWeapons[weapon] == nil then
                local _, ammo = GetAmmoInClip(PlayerPedId(), weapon)
                if oldAmmo ~= nil then
                    if ammo == oldAmmo then
                        TriggerServerEvent('ac:DetectPlayer', "Log", "Rapid Fire/Infinite Ammo")
                    else
                        oldAmmo = ammo
                        SetTimeout(1000, function()
                            oldAmmo = nil
                        end)
                    end
                else
                    oldAmmo = ammo
                    SetTimeout(1000, function()
                        oldAmmo = nil
                    end)
                end
            end
        end
    end
end)

local indev = false

RegisterCommand('dev', function()
    if not isAdmin then return end
    indev = not indev
    if indev then
        CreateThread(function()
            while indev do
                Wait(0)
                local hit, ent = GetEntityPlayerIsFreeAimingAt(PlayerId())

                if hit and ent ~= nil and ent ~= 0 then
                    local coords = GetEntityCoords(ent)
                    local isNetworked = NetworkGetEntityIsNetworked(ent)

                    local netId = nil

                    if isNetworked then
                        netId = ObjToNet(ent)
                    else
                        netId = "NOT NETWORKED"
                    end

                    local model = GetEntityModel(ent)

                    local playerId = ''

                    if IsEntityAPed(ent) and IsPedAPlayer(ent) then
                        playerId = '~n~' ..
                            'PLAYER CID: ' ..
                            NetworkGetPlayerIndexFromPed(ent) ..
                            '~n~' ..
                            'PLAYER SID: ' ..
                            GetPlayerServerId(NetworkGetPlayerIndexFromPed(ent)) ..
                            '~n~PLAYER HEALTH: ' .. GetEntityHealth(ent) .. '~n~PLAYER ARMOUR: ' .. GetPedArmour(ent)
                    end

                    local vehicle = ''

                    if IsModelAVehicle(model) then
                        vehicle = "~n~VEHICLE NAME: " .. GetDisplayNameFromVehicleModel(model)
                    end

                    exports['basicscripts']:DrawM3Text(coords.x, coords.y, coords.z,
                        'ENTITY ID: ' .. ent .. '~n~' .. 'NET ID: ' .. netId .. '~n~' .. 'MODEL: ' .. model .. vehicle,
                        '0.035')
                    exports['basicscripts']:DrawM3Text(coords.x, coords.y, coords.z - 0.2, playerId, '0.035')
                    if IsPedShooting(PlayerPedId()) or IsControlJustPressed(0, 24) then
                        if isNetworked then
                            TriggerServerEvent('jtm_anticheat:deleteObj', ObjToNet(ent))
                        else
                            DeleteEntity(ent)
                        end
                    end
                end
            end
        end)
    end
end, false)

CreateThread(function()
    while ac.Spectate.Enable do
        Wait(5000)
        if isAdmin then break end
        if NetworkIsInSpectatorMode() then
            local reason = 'Spectate'
            TriggerServerEvent('ac:DetectPlayer', ac.Spectate.Punishment, reason)
            return
        end
    end
end)

local isInNotBanningZone = false

AddEventHandler('marker:enter', function(name)
    if name == "notbanningzone" then
        isInNotBanningZone = true
    end
end)

AddEventHandler('marker:exit', function(name)
    if name == "notbanningzone" then
        isInNotBanningZone = false
    end
end)

CreateThread(function()
    exports.bzzz_markers:createPolyZone('notbanningzone', {
        vector2(-1400.8889160156, -49.448265075684),
        vector2(-1236.7054443359, -69.741394042969),
        vector2(-1046.9719238281, -170.13188171387),
        vector2(-897.85974121094, -105.85314941406),
        vector2(-1106.6217041016, 248.07925415039),
        vector2(-1331.1907958984, 198.61215209961),
        vector2(-1403.2446289062, 165.71673583984),
        vector2(-1419.1091308594, 127.74283599854),
        vector2(-1420.4796142578, 116.93677520752),
        vector2(-1406.8576660156, -16.200408935547)
    }, {
        id = "vyjimkaacfreecamgolf",
        minZ = 39.47,
        maxZ = 66.84
    })
    exports.bzzz_markers:createBoxZone('notbanningzone', vec3(-827.432, -730.167, 108.389), 10.0, 10.0, {
        id = "vyjimkaacfreecamchar",
        heading = 0,
        minZ = 106.389,
        maxZ = 110.389,
        marker = nil
    })
    exports.bzzz_markers:createPolyZone('notbanningzone', {
        vector2(-15.028329849244, -1123.7432861328),
        vector2(-83.119094848632, -1124.8079833984),
        vector2(-63.365463256836, -1065.7576904296),
        vector2(-9.7122526168824, -1084.9783935546),
        vector2(-15.112460136414, -1121.3903808594)
    }, {
        id = "vyjimkaacfreecampdm",
        minZ = 26.90,
        maxZ = 32.20
    })
    local stikers = 0
    local lastStrikeTime = 0
    while not isSpawn do Wait(200) end
    Wait(1000)
    while ac.FreeCam.Enable do
        Wait(1500)
        if isAdmin then break end
        if isSpawn and not isInNotBanningZone then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local camCoords = GetFinalRenderedCamCoord()
            local distance = #(playerCoords - camCoords)

            if distance > ac.FreeCam.MaxDistance and not IsCutsceneActive() and not IsCutscenePlaying() and not IsPedInAnyVehicle(PlayerPedId(), false) and not exports["lb-phone"]:IsOpen() then
                stikers = stikers + 1
                lastStrikeTime = GetGameTimer()
                Wait(200)
            end

            if stikers >= 3 then
                local reason = 'Free Cam'
                TriggerServerEvent('ac:DetectPlayer', ac.FreeCam.Punishment, reason)
                --break
                stikers = 0
            end

            if stikers > 0 and GetGameTimer() - lastStrikeTime > 5000 then
                stikers = 0
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    while ac.Vision.Enable do
        if not IsPedInAnyHeli(PlayerPedId()) and (GetUsingnightvision() or GetUsingseethrough()) then
            local reason = 'Night Vision'
            TriggerServerEvent('ac:DetectPlayer', ac.Vision.Punishment, reason)
            --break
        end
        Wait(5000)
    end
end)

CreateThread(function()
    if ac.BlacklistedWeapons.Enable then
        local BlackWeapons = ac.BlacklistedWeapons.BlacklistedWeapons
        while true do
            Wait(2000)
            local ped = PlayerPedId()
            for k, weaponHash in pairs(BlackWeapons) do
                local HasWeapon = HasPedGotWeapon(ped, weaponHash, false)
                if HasWeapon then
                    local reason = 'Blacklisted Weapon: ' .. weaponHash
                    TriggerServerEvent('ac:DetectPlayer', ac.BlacklistedWeapons.Punishment, reason)
                    --break
                end
            end
        end
    end
end)

CreateThread(function()
    while not isSpawn do Wait(500) end
    local strikes = 0
    Wait(10000)
    while ac.Invisible.Enable do
        if isAdmin then break end
        if isSpawn and not isInNotBanningZone and not exports["okokVehicleShop"]:getIsInDrive() and not exports["okokVehicleShop"]:getIsInMenu() and not exports["lb-phone"]:IsOpen() and #(GetEntityCoords(PlayerPedId()) - vec3(-613.00219726562, -239.76263427734, 38.15966796875)) > 30.0 then
            local Player = PlayerPedId()
            if not IsEntityVisible(Player) or not IsEntityVisibleToScript(Player) then
                Wait(500)
                if not IsEntityVisible(PlayerPedId()) or not IsEntityVisibleToScript(PlayerPedId()) then
                    strikes = strikes + 1
                    if strikes > 5 then
                        local reason = 'Invisibility'
                        TriggerServerEvent('ac:DetectPlayer', ac.Invisible.Punishment, reason)
                    end
                    CreateThread(function()
                        SetTimeout(10000, function()
                            strikes = strikes - 1
                        end)
                    end)
                end
            end
        end
        Wait(1500)
    end
end)

CreateThread(function()
    while ac.ExplosiveAmmo.Enable do
        local _weapondamage = GetWeaponDamageType(GetSelectedPedWeapon(PlayerPedId()))

        if ac.ExplosiveAmmo.BlacklistedAmmo then
            for _, blacklistedDamageType in pairs(ac.ExplosiveAmmo.BlacklistedAmmo) do
                if _weapondamage == blacklistedDamageType then
                    local reason = 'Explosive ammo'
                    TriggerServerEvent('ac:DetectPlayer', ac.ExplosiveAmmo.Punishment, reason)
                    --break
                end
            end
        end

        Wait(5000)
    end
end)

--[[CreateThread(function()
    while not isSpawn do Wait(500) end
    Wait(5000)
    local strikes = 0
    local maxStrikes = 5
    local lastStrikeTime = 0
    while true do
        if isAdmin then break end
        local Player = PlayerPedId()
        if not IsPedStill(Player) and not IsEntityAttached(Player) and not IsPedInAnyVehicle(Player, false) and not IsPedFalling(Player) and not IsCutscenePlaying() and not IsCutsceneActive() and not IsPedRagdoll(Player) and not IsPedFatallyInjured(Player) and not IsPedSwimming(Player) and not IsPedSwimmingUnderWater(Player) and not IsPedInParachuteFreeFall(Player) and GetPedParachuteState(Player) == -1 and not IsEntityAttachedToAnyPed(Player) and not IsEntityInWater(Player) then
            local _, dst = ESX.Game.GetClosestVehicle()
            if dst > 20.0 then
                local coords = GetEntityCoords(Player)
                local _, groundZ = GetGroundZExcludingObjectsFor_3dCoord(coords.x, coords.y, coords.z, true)
                local _, gz = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, true)
                if groundZ ~= gz then
                    if ((coords.z - groundZ) > 8.5 and not IsPedFalling(Player)) then
                        strikes = strikes + 1
                        lastStrikeTime = GetGameTimer()
                        Wait(250)
                    end
                    if strikes >= maxStrikes then
                        local reason = 'Noclip [C1]'
                        TriggerServerEvent('ac:DetectPlayer', ac.Noclip.Punishment, reason)
                        --break
                    end
                end
            end
        end
        if strikes > 0 and GetGameTimer() - lastStrikeTime > 5000 then
            strikes = 0
        end
        Wait(500)
    end
end)

CreateThread(function()
    while not isSpawn do Wait(500) end
    Wait(5000)
    local strikes = 0
    local maxStrikes = 7
    local lastStrikeTime = 0
    while true do
        if isAdmin then break end
        local Player = PlayerPedId()
        if not IsPedStill(Player) and not isDead and not IsEntityAttached(Player) and not IsPedInAnyVehicle(Player, false) and not IsPedFalling(Player) and not IsCutscenePlaying() and not IsCutsceneActive() and not IsPedRagdoll(Player) and not IsPedFatallyInjured(Player) and not IsPedSwimming(Player) and not IsPedSwimmingUnderWater(Player) and not IsPedInParachuteFreeFall(Player) and GetPedParachuteState(Player) == -1 and not IsEntityAttachedToAnyPed(Player) and not IsEntityInWater(Player) then
            local _, dst = ESX.Game.GetClosestVehicle()
            if dst > 20.0 then
                local coords = GetEntityCoords(Player)
                local _, groundZ = GetGroundZExcludingObjectsFor_3dCoord(coords.x, coords.y, coords.z, true)
                local _, gz = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, true)
                if groundZ ~= gz then
                    if not IsPedFalling(Player) and not IsEntityInWater(Player) and not isDead and not IsPedSwimming(Player) then
                        strikes = strikes + 1
                        lastStrikeTime = GetGameTimer()
                        Wait(500)
                    end
                    if strikes >= maxStrikes then
                        local reason = 'Noclip [C3]'
                        TriggerServerEvent('ac:DetectPlayer', ac.Noclip.Punishment, reason)
                        --break
                    end
                end
            end
        end
        if strikes > 0 and GetGameTimer() - lastStrikeTime > 5000 then
            strikes = 0
        end
        Wait(500)
    end
end)

CreateThread(function()
    while not isSpawn do Wait(500) end
    Wait(5000)
    local strikes = 0
    local maxStrikes = 5
    local lastStrikeTime = 0
    while true do
        if isAdmin then break end
        local Player = PlayerPedId()
        if not IsPedStill(Player) and not IsEntityAttached(Player) and not IsPedInAnyVehicle(Player, false) and not IsPedFalling(Player) and not IsCutscenePlaying() and not IsCutsceneActive() and not IsPedRagdoll(Player) and not IsPedFatallyInjured(Player) and not IsPedSwimming(Player) and not IsPedSwimmingUnderWater(Player) and not IsPedInParachuteFreeFall(Player) and GetPedParachuteState(Player) == -1 and not IsEntityAttachedToAnyPed(Player) and not IsEntityInWater(Player) then
            local _, dst = ESX.Game.GetClosestVehicle()
            if dst > 20.0 then
                local coords = GetEntityCoords(Player)
                local _, groundZ = GetGroundZExcludingObjectsFor_3dCoord(coords.x, coords.y, coords.z, true)
                local _, gz = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, true)
                if groundZ == 0.0 and gz == 0.0 then
                    if not IsPedFalling(Player) and not IsEntityInWater(Player) and not IsPedSwimming(Player) then
                        strikes = strikes + 1
                        lastStrikeTime = GetGameTimer()
                        Wait(250)
                    end
                    if strikes >= maxStrikes then
                        local reason = 'Noclip [C2]'
                        TriggerServerEvent('ac:DetectPlayer', ac.Noclip.Punishment, reason)
                        --break
                    end
                end
            end
        end
        if strikes > 0 and GetGameTimer() - lastStrikeTime > 5000 then
            strikes = 0
        end
        Wait(500)
    end
end)]]

Citizen.CreateThread(function()
    while not isSpawn do Wait(500) end
    Wait(5000)
    local strikes = 0
    local maxStrikes = 3
    local lastStrikeTime = 0
    while true do
        if isAdmin then break end
        Wait(250)
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local still = IsPedStill(ped)
        local speed = GetEntitySpeed(ped)
        Wait(1500)
        local isFalling = IsPedFalling(ped)

        local newpos = GetEntityCoords(ped)
        local dist = #(pos.xy - newpos.xy)

        if dist > 10 and GetEntityHeightAboveGround(ped) > 5 and not IsPedInParachuteFreeFall(ped) and not IsPedInAnyVehicle(ped, false) and not IsPedSwimming(ped) and not IsEntityInWater(ped) and not isFalling and not IsPedStill(ped) then
            strikes = strikes + 1
            lastStrikeTime = GetGameTimer()
            if strikes >= maxStrikes then
                TriggerServerEvent('ac:DetectPlayer', "Log", "Noclip B1")
            end
        end
        if #(pos - newpos) > 10.0 and
            not IsPedInParachuteFreeFall(ped) and
            not IsPedInAnyVehicle(ped, false) and
            not still and
            not IsEntityAttached(ped) and
            not isFalling and
            GetEntityHeightAboveGround(ped) > 5.0 and
            isSpawn and not IsPedInAnyVehicle(ped, false) and
            not IsPedStill(ped) and
            not IsPedInAnyBoat(ped) and
            speed < 1.0 and
            not IsPedSwimming(ped) and
            not IsPedSwimmingUnderWater(ped) and
            not IsEntityInWater(ped)
        then
            strikes = strikes + 1
            lastStrikeTime = GetGameTimer()
            if strikes >= maxStrikes then
                TriggerServerEvent('ac:DetectPlayer', "Log", "Noclip B2")
            end
        end
        if strikes > 0 and GetGameTimer() - lastStrikeTime > 10000 then
            strikes = 0
        end
    end
end)

CreateThread(function()
    while not isSpawn do Wait(500) end
    local stikers = 0
    local lastStrikeTime = 0
    Wait(1000)
    while true do
        if isAdmin then break end
        Wait(1500)
        local ped = PlayerPedId()
        local timecycleIndex = GetTimecycleModifierIndex()
        local timecycleName = timecycleIndex ~= -1 and GetTimecycleModifierNameByIndex(timecycleIndex) or nil

        if not isInNotBanningZone and DoesEntityExist(ped) and not IsCinematicCamRendering() and not IsCinematicIdleCamRendering() and not IsCinematicShotActive(-1096069633) then
            if not IsPedInAnyVehicle(ped, false) and not IsScreenFadedOut() and not IsScreenFadingIn() and not IsEntityInAir(ped) and not IsPlayerTeleportActive() then
                if IsEntityVisible(ped) and not IsGameplayCamRendering() then
                    if (not timecycleName or timecycleName ~= "scanline_cam_cheap") and not exports["lb-phone"]:IsOpen() then
                        local coordX, coordY, coordZ = table.unpack(GetEntityCoords(PlayerPedId()) -
                            GetFinalRenderedCamCoord())
                        if (coordX > 45) or (coordY > 45) or (coordZ > 45) or (coordX < -45) or (coordY < -45) or (coordZ < -45) then
                            stikers = stikers + 1
                            lastStrikeTime = GetGameTimer()
                            if stikers >= 3 then
                                TriggerServerEvent('ac:DetectPlayer', "Log", "FreeCam [C1]", true)
                                stikers = 0
                            end
                        end
                    end
                end
            end
        end
        if stikers > 0 and GetGameTimer() - lastStrikeTime > 5000 then
            stikers = 0
        end
    end
end)

CreateThread(function()
    while not isSpawn do Wait(2000) end
    Wait(1000)
    while ac.Godmode.Enable do
        if isAdmin then break end
        local playerPed = PlayerPedId()
        local apperance = exports["illenium-appearance"]:isInAppearance()
        local testdrive = exports["okokVehicleShop"]:getIsInDrive()
        local inmenu = exports.okokVehicleShop:getIsInMenu()
        if not IsPedFatallyInjured(playerPed) and not apperance and not testdrive and not inmenu and not isDead then
            Wait(2500)

            local retval, bulletProof, fireProof, explosionProof, collisionProof, meleeProof, steamProof, p7, drownProof =
                GetEntityProofs(playerPed)
            if inmenu or testdrive or apperance then
            else
                if retval == 1 and bulletProof == 1 and fireProof == 1 and explosionProof == 1 and collisionProof == 1 and steamProof == 1 and p7 == 1 and drownProof == 1 then
                    local reason = 'Godmode [C3]'
                    TriggerServerEvent('ac:DetectPlayer', ac.Godmode.Punishment, reason)
                    --break
                end
            end
        end
        if GetPlayerInvincible_2(playerPed) and not apperance and not testdrive and not inmenu and not isDead and not IsPedFatallyInjured(playerPed) then
            Wait(1000)
            if inmenu or testdrive or apperance then
            else
                TriggerServerEvent('ac:DetectPlayer', ac.Godmode.Punishment, "Godmode [C2]", false, true)
            end
        end
        Wait(1000)
    end
end)

RegisterNetEvent('ac:antitaze', function()
    local hgwpn = HasPedGotWeapon(PlayerPedId(), `WEAPON_STUNGUN`, false)

    if ac.AntiTaze.Enable then
        if not hgwpn then
            TriggerServerEvent('ac:DetectPlayer', ac.AntiTaze.Punishment, 'Anti taze')
            return
        end
    end
end)

CreateThread(function()
    while ac.WeaponDamageModifier.Enable do
        Wait(2500)
        local _ped = PlayerPedId()
        if IsPedArmed(_ped, 6) then
            local weaponselected = GetSelectedPedWeapon(_ped)
            if GetWeaponDamageModifier(weaponselected) > 1.0 then
                TriggerServerEvent('ac:DetectPlayer', ac.WeaponDamageModifier.Punishment, 'Weapon Damage Modifier')
                --break
            end
        else
            Wait(1000)
        end
    end
end)

local weapons = {
    GetHashKey('COMPONENT_COMBATPISTOL_CLIP_01'),
    GetHashKey('COMPONENT_COMBATPISTOL_CLIP_02'),
    GetHashKey('COMPONENT_APPISTOL_CLIP_01'),
    GetHashKey('COMPONENT_APPISTOL_CLIP_02'),
    GetHashKey('COMPONENT_MICROSMG_CLIP_01'),
    GetHashKey('COMPONENT_MICROSMG_CLIP_02'),
    GetHashKey('COMPONENT_SMG_CLIP_01'),
    GetHashKey('COMPONENT_SMG_CLIP_02'),
    GetHashKey('COMPONENT_ASSAULTRIFLE_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTRIFLE_CLIP_02'),
    GetHashKey('COMPONENT_CARBINERIFLE_CLIP_01'),
    GetHashKey('COMPONENT_CARBINERIFLE_CLIP_02'),
    GetHashKey('COMPONENT_ADVANCEDRIFLE_CLIP_01'),
    GetHashKey('COMPONENT_ADVANCEDRIFLE_CLIP_02'),
    GetHashKey('COMPONENT_MG_CLIP_01'),
    GetHashKey('COMPONENT_MG_CLIP_02'),
    GetHashKey('COMPONENT_COMBATMG_CLIP_01'),
    GetHashKey('COMPONENT_COMBATMG_CLIP_02'),
    GetHashKey('COMPONENT_PUMPSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_SAWNOFFSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSHOTGUN_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSHOTGUN_CLIP_02'),
    GetHashKey('COMPONENT_PISTOL50_CLIP_01'),
    GetHashKey('COMPONENT_PISTOL50_CLIP_02'),
    GetHashKey('COMPONENT_ASSAULTSMG_CLIP_01'),
    GetHashKey('COMPONENT_ASSAULTSMG_CLIP_02'),
    GetHashKey('COMPONENT_AT_RAILCOVER_01'),
    GetHashKey('COMPONENT_AT_AR_AFGRIP'),
    GetHashKey('COMPONENT_AT_PI_FLSH'),
    GetHashKey('COMPONENT_AT_AR_FLSH'),
    GetHashKey('COMPONENT_AT_SCOPE_MACRO'),
    GetHashKey('COMPONENT_AT_SCOPE_SMALL'),
    GetHashKey('COMPONENT_AT_SCOPE_MEDIUM'),
    GetHashKey('COMPONENT_AT_SCOPE_LARGE'),
    GetHashKey('COMPONENT_AT_SCOPE_MAX'),
    GetHashKey('COMPONENT_AT_PI_SUPP'),
}

CreateThread(function()
    while true do
        Wait(10000)
        for i = 1, #weapons do
            local dmg_mod = GetWeaponComponentDamageModifier(weapons[i])
            local accuracy_mod = GetWeaponComponentAccuracyModifier(weapons[i])
            if dmg_mod > 1.1 or accuracy_mod > 1.2 then
                local reason = 'Upravené soubory hry (dmg: ' .. dmg_mod .. ' acc: ' .. accuracy_mod .. ')'
                TriggerServerEvent('ac:banPlayer', reason)
                --break
            end
        end
    end
end)

Citizen.CreateThread(function()
    local isDetected = false
    while true do
        local _, infiniteroll = StatGetInt(GetHashKey("mp0_shooting_ability"), 1)
        if infiniteroll > 100 then
            if not isDetected then
                isDetected = true
                TriggerServerEvent("ac:banPlayer", "Infinite Combat Roll")
            end
        end
        Wait(5000)
    end
end)

local connected = false

local usedKeys = {}

local function RandomKey(length)
    local characters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local randomString = ""

    for _ = 1, length do
        local randomIndex = math.random(1, #characters)
        randomString = randomString .. characters:sub(randomIndex, randomIndex)
    end

    if not usedKeys[randomString] then
        usedKeys[randomString] = true
        return randomString
    else
        local newKey = RandomKey(math.random(30, 35))
        usedKeys[newKey] = true
        return newKey
    end
end

AddEventHandler('playerSpawned', function()
    if connected then return end
    connected = true
end)

TriggerServerEvent('skills:sendData', RandomKey(math.random(15, 35)))

CreateThread(function()
    while true do
        Wait(10 * 1000)
        local key = RandomKey(math.random(15, 35))
        TriggerServerEvent('skills:sendData', key)
    end
end)

CreateThread(function()
    local key = lib.callback.await("skills:getData", false)
    TriggerServerEvent('jtm_anticheat:sendData', key)
    while true do
        Wait(10 * 1000)
        key = lib.callback.await("skills:getData", false)
        TriggerServerEvent('jtm_anticheat:sendData', key)
    end
end)

CreateThread(function()
    while true do
        Wait(30 * 60 * 1000)
        usedKeys = {}
    end
end)

local armourWhitelist = false
local healthWhitelist = false

exports("setArmour", function(value)
    armourWhitelist = true
    Wait(1000)
    SetPlayerMaxArmour(PlayerId(), value)
    SetPedArmour(PlayerPedId(), value)
    Wait(2000)
    armourWhitelist = false
end)

exports("setHealth", function(value)
    healthWhitelist = true
    Wait(1000)
    SetEntityMaxHealth(PlayerPedId(), 200)
    SetEntityHealth(PlayerPedId(), value)
    Wait(2000)
    healthWhitelist = false
end)

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(200) end
    Wait(2000)
    while true do
        if isAdmin then break end
        local armour = GetPedArmour(PlayerPedId())

        Wait(1000)

        if armour < GetPedArmour(PlayerPedId()) then
            if not armourWhitelist then
                TriggerServerEvent('ac:DetectPlayer', "Ban", "Player tried to set armour", nil, true)
                SetPedArmour(PlayerPedId(), 0)
            end
        end
    end
end)

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(200) end
    Wait(2000)
    while true do
        if isAdmin then break end
        local health = GetEntityHealth(PlayerPedId())

        Wait(1000)

        if health < GetEntityHealth(PlayerPedId()) then
            if not healthWhitelist then
                TriggerServerEvent('ac:DetectPlayer', "Log", "Player tried to set health", nil, true)
                SetEntityHealth(PlayerPedId(), health)
            end
        end
    end
end)

local CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false

local function vehicleThreads()
    CreateThread(function()
        local strikes = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local ped = PlayerPedId()
            if not GetVehicleTyresCanBurst(CurrentVehicle) and not IsPedInAnyHeli(ped) and not IsPedInAnyPlane(ped) and not IsPedInAnyBoat(ped) then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "This vehicle has bulletproof tires - " .. GetEntityModel(CurrentVehicle))
                    DeleteEntity(CurrentVehicle)
                    CreateThread(function()
                        strikes = strikes - 1
                    end)
                end
            end
        end
    end)
    --[[CreateThread(function()
        local strikes = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            if GetVehicleMaxTraction(CurrentVehicle) > GetVehicleModelMaxTraction(GetEntityModel(CurrentVehicle)) then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "This vehicle has different traction - " .. GetEntityModel(CurrentVehicle))
                    CreateThread(function()
                        Wait(10000)
                        strikes = strikes - 1
                    end)
                end
            end
        end
    end)]]
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil do
            Wait(5000)
            if not PedIsInVehicle then break end
            for i = -1, GetVehicleMaxNumberOfPassengers(CurrentVehicle) do
                if GetPedInVehicleSeat(CurrentVehicle, i) ~= 0 then
                    if IsPedTracked(GetPedInVehicleSeat(CurrentVehicle, i)) then
                        TriggerServerEvent('ac:DetectPlayer', "Log", "ESP [C2]")
                    end
                end
            end
        end
    end)
    CreateThread(function()
        local oldEngine = 0
        local newEngine = 0
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            oldEngine = GetVehicleEngineHealth(CurrentVehicle)
            Wait(5000)
            if not PedIsInVehicle then break end
            newEngine = GetVehicleEngineHealth(CurrentVehicle)
            if CurrentVehicle ~= GetVehiclePedIsIn(PlayerPedId(), false) then
                CurrentVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
            else
                if newEngine > oldEngine then
                    local allowed = lib.callback.await("ac:isAllowedToFix", false,
                        NetworkGetNetworkIdFromEntity(CurrentVehicle))
                    if not allowed then
                        break
                    end
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local vehicle = CurrentVehicle
            local vehicleModel = GetEntityModel(vehicle)
            if
                GetHasRocketBoost(vehicle) and vehicleModel ~= 989294410 and vehicleModel ~= 884483972 and vehicleModel ~= -638562243 and
                vehicleModel ~= 2069146067
            then
                if IsVehicleRocketBoostActive(vehicle) then
                    DeleteEntity(vehicle)
                    TriggerServerEvent('ac:DetectPlayer', "Ban",
                        "Horn Boost")
                end
            end
        end
    end)
    CreateThread(function()
        local PLATE = nil
        Wait(1000)
        while PedIsInVehicle and CurrentVehicle ~= nil do
            Wait(1000)
            if not PedIsInVehicle then break end
            local ped = PlayerPedId()
            local vehicle = CurrentVehicle
            local plate = GetVehicleNumberPlateText(vehicle)
            if CurrentVehicle ~= GetVehiclePedIsIn(PlayerPedId(), false) then
                CurrentVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
            else
                if plate and PLATE ~= plate and PLATE ~= nil then
                    if PLATE == '' or plate == '' then return end
                    local seat = GetPedInVehicleSeat(vehicle, -1)
                    local seatText = "Data not found"
                    if seat == ped then
                        seatText = "Driver"
                    else
                        seatText = "Passenger"
                    end
                    local reason = "Plate change: **" ..
                        PLATE ..
                        "** --> **" ..
                        plate ..
                        "** and he was: **" ..
                        seatText ..
                        "** (" .. GetPlayerServerId(NetworkGetPlayerIndexFromPed(seat)) .. ")."
                    if seatText == "Passenger" then
                        TriggerServerEvent('ac:DetectPlayer', "Log", reason)
                    else
                        TriggerServerEvent('ac:DetectPlayer', "Log", reason)
                    end
                end
            end
            PLATE = plate
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local modifier = GetVehicleTopSpeedModifier(veh)
            if modifier > 5.0 and GetVehicleType(veh) ~= "bike" and GetPedInVehicleSeat(veh, -1) == ped then
                local vehname = GetEntityArchetypeName(veh)
                local vehplate = GetVehicleNumberPlateText(veh)
                Wait(500)
                DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Speed Modifier C1 (" .. modifier .. ", " .. vehname .. ", " .. vehplate .. ")")
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local playerVehicle = CurrentVehicle
            if DoesEntityExist(playerVehicle) then
                if GetVehicleCheatPowerIncrease(playerVehicle) > 2 then
                    local reason = 'Exceeded maximum speed modifier [C2]'
                    TriggerServerEvent('ac:DetectPlayer', ac.VehicleSpeedModifier.Punishment, reason)
                    --break
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(2000)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local hasRocketBoost = GetHasRocketBoost(veh)
            if hasRocketBoost then
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Horn Boost [C2] (Rocket Boost)")
                Wait(300)
                DeleteEntity(veh)
                --break
            else
                if GetVehicleHasKers(veh) then
                    TriggerServerEvent('ac:DetectPlayer', "Ban",
                        "Horn Boost [C3] (Kers Boost)")
                    Wait(300)
                    DeleteEntity(veh)
                    --break
                end
            end
        end
    end)
    CreateThread(function()
        while PedIsInVehicle and CurrentVehicle ~= nil and CurrentSeat == -1 do
            Wait(500)
            if not PedIsInVehicle then break end
            local veh = CurrentVehicle
            local maxSpeed = GetVehicleHandlingFloat(veh, "CHandlingData", "fInitialDriveMaxFlatVel") + 15.0
            local currentSpeed = GetEntitySpeed(veh) * 2.23694
            local maxServerSpeed = 350.0
            if currentSpeed > maxServerSpeed then
                DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Boost [C3] (curr: " .. currentSpeed .. ", max_server_speed: " .. maxServerSpeed .. ")")
            elseif currentSpeed > maxSpeed then
                --DeleteEntity(veh)
                TriggerServerEvent('ac:DetectPlayer', "Log",
                    "Vehicle Boost [C2] (curr: " .. currentSpeed .. ", max: " .. maxSpeed .. ")")
            end
            if GetVehicleHasParachute(veh) then
                TriggerServerEvent('ac:DetectPlayer', "Ban",
                    "Vehicle Boost [C4] (Parachute)")
                Wait(300)
                DeleteEntity(veh)
                --break
            end
        end
    end)
end

AddEventHandler("baseevents:enteredVehicle", function(vehicle, seat)
    CurrentVehicle, CurrentSeat = vehicle, seat
    PedIsInVehicle = true
    vehicleThreads()
    Wait(500)
    local model = GetEntityModel(vehicle)
    if ac.Vehicles.BlacklistedVehicles[model] ~= nil then
        if ac.Vehicles.DoubleBlacklistedVehicles[model] ~= nil then
            DeleteEntity(CurrentVehicle)
            TriggerServerEvent('ac:DetectPlayer', "Ban", "Player tried to drive - " .. model)
            return
        end
        DeleteEntity(CurrentVehicle)
        TriggerServerEvent('ac:DetectPlayer', "Log", "Player tried to drive - " .. model)
    end
end)

AddEventHandler("baseevents:leftVehicle", function()
    PedIsInVehicle = false
    CurrentVehicle = nil
end)

CreateThread(function()
    while not isSpawn do Wait(1000) end
    while true do
        Wait(5000)
        SetPedInfiniteAmmoClip(PlayerPedId(), false)
        if IsPedTracked(PlayerPedId()) then
            TriggerServerEvent('ac:DetectPlayer', "Log", "ESP [C1]")
        end
        if NetworkIsInTutorialSession() then
            TriggerServerEvent('ac:DetectPlayer', "Ban", "Solo Session")
        end
    end
end)

local currentWeapon = GetHashKey("WEAPON_UNARMED")

AddEventHandler("ox_inventory:currentWeapon", function(weapon)
    if weapon == nil then
        currentWeapon = GetHashKey("WEAPON_UNARMED")
    else
        currentWeapon = GetHashKey(weapon.name)
    end
end)

CreateThread(function()
    while not isSpawn do Wait(1000) end
    while true do
        local isArmed, hash = GetCurrentPedWeapon(PlayerPedId(), true)
        if isArmed then
            if hash ~= currentWeapon then
                if hash == 0 or hash == GetHashKey("WEAPON_UNARMED") or currentWeapon == 0 or currentWeapon == GetHashKey("WEAPON_UNARMED") then
                else
                    if WeaponNames[hash] ~= nil then
                        TriggerServerEvent('ac:DetectPlayer', "Log",
                            "Player has other weapon than really - " .. hash .. " vs " .. currentWeapon)
                    end
                end
            end
        end
        Wait(5000)
    end
end)

CreateThread(function()
    local strikes = 0
    while not isSpawn do Wait(1000) end
    while true do
        Wait(1000)
        if not IsEntityFocus(PlayerPedId()) then
            if whitelist["Focus"] == nil and not exports.rcore_darts:isInGame() then
                strikes = strikes + 1
                if strikes >= 5 then
                    TriggerServerEvent('ac:DetectPlayer', "Log",
                        "FreeCam [C69]")
                end
                CreateThread(function()
                    Wait(10000)
                    strikes = strikes - 1
                end)
            end
        end
    end
end)

local function hasPrefix0009(value)
    return math.floor(value * 10000) == 9
end

CreateThread(function()
    local strikes = 0
    while true do
        Wait(1000)
        if hasPrefix0009(GetEntityHeightAboveGround(PlayerPedId())) then
            strikes = strikes + 1
            if strikes >= 5 then
                TriggerServerEvent('ac:DetectPlayer', "Log",
                    "Noclip [C69]")
            end
            CreateThread(function()
                Wait(5000)
                strikes = strikes - 1
            end)
        end
    end
end)

--[[CreateThread(function()
    local strikes = 0
    local stamina = nil
    while true do
        Wait(1000)
        if IsPedSprinting(PlayerPedId()) then
            if stamina == nil then
                stamina = GetPlayerSprintStaminaRemaining(PlayerId())
            else
                local currentStamina = GetPlayerSprintStaminaRemaining(PlayerId())
                if stamina > currentStamina then
                    stamina = currentStamina
                else
                    strikes = strikes + 1
                    if strikes >= 5 then
                        TriggerServerEvent('ac:DetectPlayer', "Log",
                            "Infinite Stamina [C69]")
                    end
                    CreateThread(function()
                        Wait(10000)
                        strikes = strikes - 1
                    end)
                end
            end
        else
            stamina = nil
        end
    end
end)
]]




--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---
--- NEGRSENSE.EU ---