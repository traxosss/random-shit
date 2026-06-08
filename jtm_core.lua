RegisterCommand('showcombat', function()
    if show3DText then
        show3DText = false
        lib.notify({
            title = 'Notify',
            description = 'Vypínání hráčů, kteří se odpojili',
            type = 'error'
        })
    else
        show3DText = true
        lib.notify({
            title = 'Notify',
            description = 'Zapínání hráčů, kteří se odpojili',
            type = 'success'
        })
        DisplayCombatLog()
        Wait(5*60*1000)
        show3DText = false
        lib.notify({
            title = 'Notify',
            description = 'Vypínání hráčů, kteří se odpojili',
            type = 'error'
        })
    end
end, false)

RegisterNetEvent("pixel_anticl", function(id, crds, identifier, reason, name)
    local curid = #playersDroppedCombat + 1
    playersDroppedCombat[curid] = {
        id = id,
        reason = reason,
        identifier = identifier,
        crds = crds,
        name = name
    }

    SetTimeout(2*60*1000, function()
        playersDroppedCombat[curid] = nil
    end)
end)

function DisplayCombatLog()
    CreateThread(function()
        while show3DText do
            Wait(0)
            local pcoords = GetEntityCoords(PlayerPedId())
            for k, v in pairs(playersDroppedCombat) do
                local crds = v.crds
                if #(vec3(crds.x, crds.y, crds.z) - vec3(pcoords.x, pcoords.y, pcoords.z)) < 15.0 then
                    DrawText3DCombatLogSecond(crds.x, crds.y, crds.z+0.15, "Hráč ["..v.name.."] odpojil hru")
                    DrawText3DCombatLog(crds.x, crds.y, crds.z, "ID: "..v.id.." - ("..v.identifier..")\nDůvod: "..v.reason)
                end
            end
        end
    end)
end

function DrawText3DCombatLogSecond(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    SetTextScale(0.35, 0.35)
    fontId = RegisterFontId('Inter')
    SetTextFont(fontId)
    SetTextProportional(1)
    SetTextColour(255,0,0, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end

function DrawText3DCombatLog(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    SetTextScale(0.35, 0.35)
    fontId = RegisterFontId('Inter')
    SetTextFont(fontId)
    SetTextProportional(1)
    SetTextColour(255,255,255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end
RegisterNetEvent('printinserver', function(msg)
    print(('[^2DEBUG^7] %s^7'):format(msg))
end)
local fontId = RegisterFontId('Inter')
function DrawM3Text(x, y, z, text)
	local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.55, 0.31)
        SetTextFont(fontId)
        SetTextProportional(true)
        SetTextColour(230, 230, 230, 255)
        SetTextEntry("STRING")
        SetTextOutline()
        SetTextCentre(true)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
local ESX = exports["es_extended"]:getSharedObject()

CreateThread(function()
	if ESX.IsPlayerLoaded() then
		ESX.PlayerData = ESX.GetPlayerData()
	end
end)

RegisterNetEvent('esx:playerLoaded', function(x)
	ESX.PlayerData = x
end)

RegisterNetEvent("esx:setJob", function(job)
	ESX.PlayerData.job = job
end)

local isIn = false

AddEventHandler('marker:enter', function(name, data)
	if name == "vytahy" then
		isIn = true
		CreateThread(function()
			exports.jtm_textui:showText('Výtah', 'E')
			while isIn do
				Wait(0)
				if IsControlJustPressed(0, 38) then
					showFloors({ elevator = data.type.elevator, spawnc = data.type.spawnc, level = data.type.index })
				end
			end
			exports.jtm_textui:hideText()
		end)
	end
end)

AddEventHandler('marker:exit', function(name)
	if name == "vytahy" then
		isIn = false
	end
end)

CreateThread(function()
	local count = 0
	for elevatorName, elevatorFloors in pairs(Config.Elevators) do
		for index, floor in pairs(elevatorFloors) do
			count = count + 1
			exports.bzzz_markers:createBoxZone('vytahy', vec3(floor.spawn.x, floor.spawn.y, floor.spawn.z), 1.5, 1.5, {
				id = "vytahy" .. count,
				type = { elevator = elevatorName, spawnc = floor.spawn, level = index },
				heading = 0,
				minZ = floor.spawn.z - 1.0,
				maxZ = floor.spawn.z + 1.0,
				marker = nil
			})
		end
	end
end)

function showFloors(data)
	local elevator = {}
	for index, floor in pairs(Config.Elevators[data.elevator]) do
		table.insert(elevator, {
			title = floor.level .. ' - ' .. floor.label,
			disabled = isDisabled(index, floor, data),
			onSelect = function()
				movement(floor.spawn or vec3(floor.spawn.x, floor.spawn.y, floor.spawn.z))
			end
		})
	end

	lib.registerContext({
		id = 'elevator',
		title = 'VÝTAH - ' .. data.elevator,
		options = elevator
	})

	lib.showContext('elevator')
end

function movement(arg)
	local floor = {}
	floor.coords = arg
	local ped = PlayerPedId()
	DoScreenFadeOut(1500)
	exports.ox_inventory:Progress({
		duration = 3000,
		label = 'Cestujete výtahem',
		useWhileDead = false,
		canCancel = false,
		disable = {
			move = false,
			car = false,
			combat = false,
			mouse = false
		},
	})
	while not IsScreenFadedOut() do
		Wait(10)
	end
	RequestCollisionAtCoord(floor.coords.x, floor.coords.y, floor.coords.z)
	while not HasCollisionLoadedAroundEntity(ped) do
		Wait(0)
	end
	SetEntityCoords(ped, floor.coords.x, floor.coords.y, floor.coords.z, false, false, false, false)
	SetEntityHeading(ped, floor.coords.w)
	Wait(Config.ElevatorWaitTime * 750)
	DoScreenFadeIn(1500)
end

function isDisabled(index, floor, data)
	if index == data.level then return true end
	local hasJob = false
	if floor.jobs ~= nil and next(floor.jobs) then
		for jobName, gradeLevel in pairs(floor.jobs) do
			if ESX.PlayerData.job.name == jobName and ESX.PlayerData.job.grade >= gradeLevel then
				hasJob = true
				break
			end
		end
	end
	if floor.jobs == nil then return false end
	return not hasJob
end

function NotifyNoAccess()
	AddTextEntry('elevatorHelp', '<font face="Inter">Tato funkce není pro tebe dostupná!')
	BeginTextCommandDisplayHelp('elevatorHelp')
	EndTextCommandDisplayHelp(0, false, true, -1)
end

if not IsDuplicityVersion() then
    local function closPly()
        local choosenPlayer = nil
        local players = GetActivePlayers()
        local pedCoords = GetEntityCoords(PlayerPedId())
        local closePlayers = {}
        for k, v in pairs(players) do
            local dist = #(GetEntityCoords(GetPlayerPed(v)) - pedCoords)
            if dist < 4 and dist > -1 and GetPlayerServerId(v) ~= GetPlayerServerId(PlayerId()) then
                table.insert(closePlayers, { label = 'Hráč #' .. k, args = { id = v } })
            end
        end
        if not closePlayers[1] then
            lib.notify({
                description = 'Nikdo není poblíž',
                type = 'error',
                duration = 5000
            })
            return nil
        end
        local currentlyHoveredPlayer = closePlayers[1].args.id


        local id = math.random(1, 99999)
        lib.registerMenu({
            id = 'choose_player' .. id,
            title = "Vyber hráče",
            position = 'top-right',
            onSideScroll = function(s, sc, args)
                currentlyHoveredPlayer = args.id
            end,
            onSelected = function(s, sc, args)
                currentlyHoveredPlayer = args.id
            end,
            onClose = function()
                choosenPlayer = false
            end,
            options = closePlayers
        }, function(s, sc, args)
            choosenPlayer = GetPlayerServerId(args.id)
        end)

        lib.showMenu('choose_player' .. id)

        Citizen.CreateThread(function()
            while true do
                Wait(0)
                local coords = GetEntityCoords(GetPlayerPed(currentlyHoveredPlayer))
                DrawMarker(0, coords.x, coords.y, coords.z + 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.1, 112, 41, 99,
                    100)
                if choosenPlayer ~= nil then break end
            end
        end)
        while choosenPlayer == nil do
            Wait(50)
        end
        return choosenPlayer
    end

    exports("closPly", closPly)

    local function showAlert(desc, style, time)
        time = tonumber(time)
        if time == nil then time = 5000 end
        if style == "red" then
            style = "error"
        elseif style == "blue" then
            style = "info"
        elseif style == "green" then
            style = "success"
        end
        lib.notify({
            description = desc,
            type = style,
            duration = time
        })
    end

    local function Alert(_, desc, time, style)
        time = tonumber(time)
        if time == nil then time = 5000 end
        if style == "red" then
            style = "error"
        elseif style == "blue" then
            style = "info"
        elseif style == "green" then
            style = "success"
        end
        lib.notify({
            description = desc,
            type = style,
            duration = time
        })
    end

    exports("showAlert", showAlert)
    exports("Alert", Alert)

    local function GetSpawnInFrontOfProp(propCoords, propModel, distance)
        local obj = GetClosestObjectOfType(
            propCoords.x, propCoords.y, propCoords.z,
            1.5, propModel, false, false, false
        )

        local heading = obj ~= 0 and GetEntityHeading(obj) or 0.0
        local rad = math.rad(heading + 180.0)
        local x = propCoords.x - (math.sin(rad) * distance)
        local y = propCoords.y + (math.cos(rad) * distance)

        local found, groundZ = GetGroundZFor_3dCoord(x, y, propCoords.z + 1.0, false)
        local z = found and groundZ or propCoords.z

        return vector4(x, y, z, heading)
    end

    exports("GetSpawnInFrontOfProp", GetSpawnInFrontOfProp)

    local function IsSpawnPointClear(coords, radius)
        local ray = StartShapeTestCapsule(
            coords.x, coords.y, coords.z - 1.0,
            coords.x, coords.y, coords.z + 1.0,
            radius, 10, nil, 7
        )
        local _, final = GetShapeTestResult(ray)

        return final == 0
    end

    exports("IsSpawnPointClear", IsSpawnPointClear)
end

local function format_number(n)
    local formatted = tostring(n)
    local k
    repeat
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1 %2")
    until k == 0
    return formatted
end

exports('format_number', format_number)

local function convertToHours(minutes, _source)
    if minutes < 0 then
        return "Error"
    end

    local language
    if not IsDuplicityVersion() then
        local _, lang = exports.language:getLanguage()
        language = lang
    else
        language = exports.language:getLanguage(_source)
    end

    local totalSeconds = math.floor(minutes * 60 + 0.5)
    local hours = math.floor(totalSeconds / 3600)
    local remainingSeconds = totalSeconds % 3600
    local remainingMinutes = math.floor(remainingSeconds / 60)
    local seconds = remainingSeconds % 60

    local hourString
    if hours == 1 then
        hourString = language == "en" and "hour" or "hodina"
    elseif hours >= 2 and hours <= 4 then
        hourString = language == "en" and "hours" or "hodiny"
    else
        hourString = language == "en" and "hours" or "hodin"
    end

    local minuteString
    if remainingMinutes == 1 then
        minuteString = language == "en" and "minute" or "minuta"
    elseif remainingMinutes >= 2 and remainingMinutes <= 4 then
        minuteString = language == "en" and "minutes" or "minuty"
    else
        minuteString = language == "en" and "minutes" or "minut"
    end

    local secondString
    if seconds == 1 then
        secondString = language == "en" and "second" or "sekunda"
    elseif seconds >= 2 and seconds <= 4 then
        secondString = language == "en" and "seconds" or "sekundy"
    else
        secondString = language == "en" and "seconds" or "sekund"
    end

    if hours > 0 then
        return string.format("%d %s, %d %s, %d %s", hours, hourString, remainingMinutes, minuteString, seconds,
            secondString)
    elseif remainingMinutes > 0 then
        return string.format("%d %s, %d %s", remainingMinutes, minuteString, seconds, secondString)
    else
        return string.format("%d %s", seconds, secondString)
    end
end


exports('convertToHours', convertToHours)

local function isLeapYear(year)
    return (year % 4 == 0 and year % 100 ~= 0) or (year % 400 == 0)
end

local function daysInYear(year)
    return isLeapYear(year) and 366 or 365
end

local function timestampToDate(ts)
    local days = math.floor(ts / 86400)
    local secs = ts % 86400
    local year = 1970

    local yearEstimate = math.floor(days / 365.2425)
    year = year + yearEstimate

    local totalDays = 0
    for y = 1970, year - 1 do
        totalDays = totalDays + daysInYear(y)
    end

    days = days - totalDays

    while days < 0 do
        year = year - 1
        days = days + daysInYear(year)
    end
    while days >= daysInYear(year) do
        days = days - daysInYear(year)
        year = year + 1
    end

    local monthDays = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    if isLeapYear(year) then monthDays[2] = 29 end

    local month = 1
    while days >= monthDays[month] do
        days = days - monthDays[month]
        month = month + 1
    end

    local day = days + 1

    local hour = math.floor(secs / 3600)
    local min = math.floor((secs % 3600) / 60)
    local sec = secs % 60

    return string.format("%02d/%02d/%04d - %02d:%02d:%02d", day, month, year, hour, min, sec)
end

exports("timestampToDate", timestampToDate)

local function benchmark(name, unit, decPlaces, iterations, fn, ...)
    local elapsed = 0
    local args = { ... }

    for i = 1, iterations do
        local now = GetNetworkTimeAccurate()
        fn(table.unpack(args))
        elapsed = elapsed + (GetNetworkTimeAccurate() - now)
    end

    print(string.format(
        'Benchmark [%s]:\n  - %d volání\n  - %.' .. decPlaces .. 'f %s celkem',
        name, iterations,
        elapsed, unit
    ))
end

--[[
RegisterCommand('tryy', function()
    benchmark("export", 'milliseconds', 1, 100000, function()
        return exports.baseevents:GetVehAct('inVehicle')
    end)
    benchmark("native", 'milliseconds', 1, 100000, function()
        return IsPedInAnyVehicle(PlayerPedId(), false)
    end)
end, false)

]]

exports("benchmark", benchmark)

function Trim(value)
	if value then
		return (string.gsub(value, "^%s*(.-)%s*$", "%1"))
	else
		return nil
	end
end

exports('Trim', Trim)

local function round(num, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

exports('Round', round)

local function tprint(tbl, indent)
	indent = indent or 0
	for k, v in pairs(tbl) do
		local tblType = type(v)
		local formatting = string.rep("  ", indent) .. k .. ": "

		if tblType == "table" then
			print(formatting)
			tprint(v, indent + 1)
		elseif tblType == 'boolean' then
			print(formatting .. tostring(v))
		elseif tblType == "function" then
			print(formatting .. tostring(v))
		else
			print(formatting .. v)
		end
	end
end

exports("tprint", tprint)
local equipped = nil
local shaking = false

local function Recoil()
    CreateThread(function()
        while equipped ~= nil do
            if IsPlayerFreeAiming(PlayerId()) then
                if not shaking then
                    shaking = true
                    ShakeGameplayCam("DRUNK_SHAKE", 0.65)
                end
                Wait(0)
            else
                if shaking then
                    shaking = false
                    ShakeGameplayCam("DRUNK_SHAKE", 0.0)
                end
                Wait(100)
            end
        end
        if shaking then
            shaking = false
            ShakeGameplayCam("DRUNK_SHAKE", 0.0)
        end
    end)
end

AddEventHandler('ox_inventory:currentWeapon', function(weapon)
    if weapon == nil or weapon?.name == nil then
        weapon = nil
        return
    end
    if weapon?.name == "WEAPON_UNARMED" then
        equipped = nil
        return
    end
    equipped = weapon?.name
    Recoil()
end)

local inVeh = false

AddEventHandler('baseevents:enteredVehicle', function(veh, seat)
    inVeh = true
    CreateThread(function()
        local MuzeStrilet = false
        while inVeh do
            SetPlayerCanDoDriveBy(PlayerId(), MuzeStrilet)
            Rychlost = GetEntitySpeed(veh) * 3.6
            if seat == -1 then
                if Rychlost > 60 then
                    MuzeStrilet = false
                else
                    MuzeStrilet = true
                end
            else
                if Rychlost > 100 then
                    MuzeStrilet = false
                else
                    MuzeStrilet = true
                end
            end
            Wait(500)
        end
    end)
end)

AddEventHandler('baseevents:leftVehicle', function()
    inVeh = false
end)

RegisterCommand('getpos', function()
    local ped = PlayerPedId()
    local x, y, z = table.unpack(GetEntityCoords(ped))
    local heading = GetEntityHeading(ped)
    lib.notify({
        description = 'Zkopíroval jsi souřadnice',
        type = 'success',
        duration = 5000
    })
    lib.setClipboard(x .. ", " .. y .. ", " .. z .. ", " .. heading)
end, false)

local RestrictEmer = true
local lightMultiplier = 15.0
local CurrentVehicle, PedIsInVehicle = nil, false

local function inVehicle()
	CreateThread(function()
		while PedIsInVehicle do
			if PedIsInVehicle and CurrentVehicle ~= nil then
				local ped = PlayerPedId()
				if GetPedInVehicleSeat(CurrentVehicle, -1) == ped then
					Wait(0)
					if RestrictEmer then
						if GetVehicleClass(CurrentVehicle) == 18 then
							if IsDisabledControlJustPressed(0, 86) then
								SetVehicleLights(CurrentVehicle, 2)
								SetVehicleLightMultiplier(CurrentVehicle, lightMultiplier)
							elseif IsDisabledControlJustReleased(0, 86) then
								SetVehicleLights(CurrentVehicle, 0)
								SetVehicleLightMultiplier(CurrentVehicle, 1.0)
							end
						end
					else
						if IsDisabledControlJustPressed(0, 86) then
							SetVehicleLights(CurrentVehicle, 2)
							SetVehicleLightMultiplier(CurrentVehicle, lightMultiplier)
						elseif IsDisabledControlJustReleased(0, 86) then
							SetVehicleLights(CurrentVehicle, 0)
							SetVehicleLightMultiplier(CurrentVehicle, 1.0)
						end
					end
				else
					Wait(1000)
				end
			else
				Wait(2000)
			end
		end
	end)
end

AddEventHandler("baseevents:enteredVehicle", function(veh)
	CurrentVehicle = veh
	PedIsInVehicle = true
	inVehicle()
end)

AddEventHandler("baseevents:leftVehicle", function()
	CurrentVehicle = nil
	PedIsInVehicle = false
end)
exports('houba_na_myti', function()
    local veh, dst = ESX.Game.GetClosestVehicle()
    if dst <= 3.0 and DoesEntityExist(veh) then
        
            local playerPed = PlayerPedId()
            TaskStartScenarioInPlace(playerPed, 'WORLD_HUMAN_MAID_CLEAN', 0, true)
            if lib.progressBar({
                    duration = 5000,
                    label = 'Umýváš vozidlo',
                    useWhileDead = false,
                    allowRagdoll = false,
                    allowSwimming = false,
                    allowFalling = false,
                    allowCuffed = false,
                    canCancel = true,
                    disable = {
                        car = true,
                        move = true,
                        combat = true,
                        sprint = true
                    }
                })
            then
                ClearPedTasksImmediately(playerPed)
                Wait(500)

                WashDecalsFromVehicle(veh, 1)
                SetVehicleDirtLevel(veh, 0.1)
                RemoveDecalsFromVehicle(veh)

                exports['core']:showAlert('Vozidlo bylo úspěšně umyto', 'green', '5000')
            end
    else
        exports['core']:showAlert('Žádné vozidlo není poblíž', 'red', '5000')
    end
end)

local vehicle, seat, inveh = nil, nil, false

local function checkVehWeapons(veh)
    local ped = PlayerPedId()
    if DoesVehicleHaveWeapons(veh) then
        local vehicleweapon, vehicleweaponhash = GetCurrentPedVehicleWeapon(ped)
        if vehicleweapon == 1 then
            DisableVehicleWeapon(true, vehicleweaponhash, veh, ped)
        else
            DisableVehicleWeapon(false, vehicleweaponhash, veh, ped)
        end
    end
end

local function inVehicle()
    Citizen.CreateThread(function()
        if vehicle == nil then DisplayRadar(false) return end
        checkVehWeapons(vehicle)
        local vehClass = GetVehicleClass(vehicle)
        while inveh and vehicle ~= nil do
            local ped = PlayerPedId()
            local speed = GetEntitySpeed(vehicle) * 3.6
            DisablePlayerVehicleRewards(PlayerId())

            if IsControlPressed(2, 75) then
                Citizen.Wait(300)
                if IsControlPressed(2, 75) and inveh then
                    SetVehicleEngineOn(vehicle, true, true, false)
                    SetVehicleLights(vehicle, 2)
                    SetVehicleFullbeam(vehicle, true)
                    SetVehicleLightMultiplier(vehicle, 1.0)
                    TaskLeaveVehicle(ped, vehicle, 256)
                end
            end

            if speed > 5.0 and vehClass ~= 12 then
                if GetVehicleDoorAngleRatio(vehicle, 5) > 0.1 or GetVehicleDoorAngleRatio(vehicle, 4) > 0.1 then
                    SetVehicleDoorShut(vehicle, 5, true)
                    SetVehicleDoorShut(vehicle, 4, true)
                end
            end

            if IsControlPressed(1, 131) then
                SetBigmapActive(true, false)
            else
                SetBigmapActive(false, false)
                SetRadarZoom(1100)
            end

            if IsEntityInAir(vehicle) or IsEntityUpsidedown(vehicle) then
                DisableControlAction(0, 59, true)
                DisableControlAction(0, 60, true)
            end

            DisableControlAction(0, 354, true)
            DisableControlAction(0, 351, true)
            DisableControlAction(0, 350, true)
            DisableControlAction(0, 357, true)

            DisplayRadar(true)
            SetRadarZoom(1100)
            Citizen.Wait(0)
        end
        DisplayRadar(false)
    end)
end

RegisterNetEvent('esx:playerLoaded', function()
    DisplayRadar(false)
    if exports.baseevents:GetVehAct('inVehicle') then
        vehicle, seat = GetVehiclePedIsIn(PlayerPedId(), false),
            exports.baseevents:GetVehAct('VehicleSeat')
        inveh = true
        inVehicle()
    end
end)

CreateThread(function()
    DisplayRadar(false)
    if exports.baseevents:GetVehAct('inVehicle') then
        vehicle, seat = GetVehiclePedIsIn(PlayerPedId(), false),
            exports.baseevents:GetVehAct('VehicleSeat')
        inveh = true
        inVehicle()
    end
end)

AddEventHandler("baseevents:enteredVehicle", function(veh, seat)
    vehicle, seat = veh, seat
    inveh = true
    inVehicle()
end)

AddEventHandler("baseevents:leftVehicle", function()
    vehicle, seat = nil, nil
    inveh = false
end)
local ESX = exports['es_extended']:getSharedObject()
local isBussy = false

local jobs = {
    ["bennys"] = {
        Dilna = vec4(-207.6481, -1327.7660, 31.3021, 0.0)
    }
}

CreateThread(function()
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
    end
end)

RegisterNetEvent('esx:playerLoaded', function(x)
    ESX.PlayerData = x
end)

RegisterNetEvent('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

exports.ox_target:addGlobalVehicle({
    {
        name = 'mechanic_clean',
        label = 'Umýt vozidlo',
        icon = 'fa-solid fa-spray-can',
        distance = 2.5,
        canInteract = function()
            if not jobs[ESX.PlayerData.job.name] then
                return false
            end
            if exports["baseevents"]:GetVehAct('inVehicle') then
                return false
            end
            if LocalPlayer.state.isDead then
                return false
            end
            if isBussy then
                return false
            end
            return true
        end,
        onSelect = function(data)
            local vehicle = data.entity
            isBussy = true

            if lib.progressBar({
                    duration = 20000,
                    label = 'Umýváš auto',
                    useWhileDead = false,
                    allowRagdoll = false,
                    allowSwimming = false,
                    allowFalling = false,
                    allowCuffed = false,
                    canCancel = true,
                    disable = {
                        car = true,
                        move = true,
                        combat = true,
                        sprint = true
                    },
                    anim = {
                        scenario = "WORLD_HUMAN_MAID_CLEAN"
                    }
                })
            then
                SetVehicleDirtLevel(vehicle, 0)
                exports['core']:Alert('Notifikace', 'Vozidlo bylo umyto', 7500, 'success', false)
            end
            isBussy = false
        end
    },
    {
        name = 'mechanic_impound',
        label = 'Odtáhnout vozidlo',
        icon = 'fa-solid fa-truck-pickup',
        distance = 2.5,
        canInteract = function()
            if (not jobs[ESX.PlayerData.job.name]) and ESX.PlayerData.job.name ~= "police" then
                return false
            end
            if exports["baseevents"]:GetVehAct('inVehicle') then
                return false
            end
            if LocalPlayer.state.isDead then
                return false
            end
            if isBussy then
                return false
            end
            return true
        end,
        onSelect = function(data)
            local vehicle = data.entity
            TriggerEvent('garages:impoundVehicle', { entity = vehicle })
        end
    },
    {
        name = 'mechanic_unlock',
        label = 'Odemknout vozidlo',
        icon = 'fa-solid fa-unlock',
        distance = 2.5,
        canInteract = function()
            if not jobs[ESX.PlayerData.job.name] then
                return false
            end
            if exports["baseevents"]:GetVehAct('inVehicle') then
                return false
            end
            if LocalPlayer.state.isDead then
                return false
            end
            if isBussy then
                return false
            end
            return true
        end,
        onSelect = function(data)
            local vehicle = data.entity
            local success = lib.skillCheck({ 'easy', 'easy', 'medium', 'medium' })

            if success then
                local playerPed = PlayerPedId()
                if lib.progressBar({
                        duration = 5000,
                        label = 'Odemykáš vozidlo',
                        useWhileDead = false,
                        allowRagdoll = false,
                        allowSwimming = false,
                        allowFalling = false,
                        allowCuffed = false,
                        canCancel = true,
                        disable = {
                            car = true,
                            move = true,
                            combat = true,
                            sprint = true
                        },
                        anim = {
                            dict = 'missheistfbisetup1',
                            clip = 'hassle_intro_loop_f'
                        },
                    })
                then
                    TaskWarpPedIntoVehicle(playerPed, vehicle, -1)
                    Wait(500)
                    SetVehicleDoorsLocked(vehicle, 1)
                    SetVehicleDoorsLockedForAllPlayers(vehicle, false)
                    exports['core']:showAlert('Podařilo se ti odemknout vozidlo', 'green', '5000')
                end
            else
                exports['core']:showAlert('Nepodařilo se ti odemknout vozidlo', 'red', '5000')
            end
        end
    }
})

^3Warning: Replacing existing target option 'mechanic_unlock'. ^0(^5@ox_target/client/api.lua^7:155)^7
^3Warning: Replacing existing target option 'mechanic_impound'. ^0(^5@ox_target/client/api.lua^7:155)^7
^3Warning: Replacing existing target option 'mechanic_clean'. ^0(^5@ox_target/client/api.lua^7:155)^7
local isIn = false

AddEventHandler('marker:enter', function(name)
	if name == "urad" then
		isIn = true
		CreateThread(function()
			exports.jtm_textui:showText('Otevřít úřad', 'E')
			while isIn do
				Wait(0)
				if IsControlJustPressed(0, 38) then
					OpenUrad()
				end
			end
			exports.jtm_textui:hideText()
		end)
	end
end)

AddEventHandler('marker:exit', function(name)
	if name == "urad" then
		isIn = false
	end
end)

CreateThread(function()
	local coords = vec3(-1082.0867, -247.5490, 37.7632)
	exports.bzzz_markers:createBoxZone('urad', vec3(coords.x, coords.y, coords.z), 1.5, 1.5, {
		id = "urad",
		heading = 0,
		minZ = coords.z - 0.5,
		maxZ = coords.z + 0.5,
		marker = {
			model = `edynu_marker`,
			drawDist = 10
		}
	})
end)

function OpenUrad()
    lib.registerContext({
        id = 'urad',
        title = 'MĚSTSKÝ ÚŘAD',
        options = {
            {
                title = 'Kopie dokladů',
                onSelect = function()
                    OpenDocuments()
                end,
                icon = 'book',
                arrow = true
            },
            {
                title = 'Smlouvy',
                onSelect = function()
                    OpenFiles()
                end,
                icon = 'file',
                arrow = true
            },
        }
    })
    lib.showContext('urad')
end

-- DOCUMENTS -----------------------------------------------------
function OpenDocuments()
    local options = {}

    for i = 1, #Config.JobCenter.documents do
        options[#options+1] = {
            onSelect = function() 
                GetNewDocument(Config.JobCenter.documents[i].item, Config.JobCenter.documents[i].price) 
            end, 
            title = Config.JobCenter.documents[i].label..' - '..Config.JobCenter.documents[i].price..'$', 
            description = 'Kliknout pro zažádání o nový doklad.'
        }
    end

    lib.registerContext({
        id = 'urad_docs',
        title = 'DOKLADY',
        menu = 'urad',
        options = options
    })
    lib.showContext('urad_docs')
end

function OpenFiles()
    local options = {}

    options[1] = {
        onSelect = function() 
            GetNewDocument("smlouva", 1000) 
        end, 
        title = 'Prodejní smlouva - $1000', 
        description = 'Koupit Prodejní smlouvu'
    }
    lib.registerContext({
        id = 'urad_files',
        title = 'SMLOUVY',
        menu = 'urad',
        options = options
    })
    lib.showContext('urad_files')
end

function GetNewDocument(item, price)
    local balance = exports.ox_inventory:Search('count', 'money')
    if balance >= price then
        TriggerServerEvent('core:urad:giveItem', item, ESX.PlayerData.sex, ESX.PlayerData.dateofbirth)
    else
        lib.notify({
            title = 'ÚŘAD',
            description = 'Nemáte dostatek peněz! Potřebujete: '..price..'$',
            type = 'error',
            duration = 4000,
        })
    end
end
local CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false

local Locations = {
    vec3(26.5906, -1392.0261, 29.7634),
    vec3(167.1034, -1719.4704, 27.2916),
    vec3(-74.5693, 6427.8715, 29.4400),
    vec3(-699.6325, -932.7043, 17.0139)
}

local function effect()
    local pos = GetWorldPositionOfEntityBone(CurrentVehicle, boneIndex)
    local off = GetOffsetFromEntityGivenWorldCoords(CurrentVehicle, pos.x, pos.y, pos.z)
    UseParticleFxAssetNextCall('core')
    StartParticleFxNonLoopedOnEntity('water_splash_vehicle', CurrentVehicle, off.x, off.y, off.z + 1.0, 0.0, 0.0, 0.0,
        10.0, false, false, false)
end

local function washCar()
    FreezeEntityPosition(CurrentVehicle, true)
    SetVehicleEngineOn(CurrentVehicle, false, true, true)
    effect()
    lib.progressBar({
        duration = 3000,
        label = 'Stroj ti čistí vozidlo 1/2',
        useWhileDead = false,
        canCancel = false
    })
    effect()
    lib.progressBar({
        duration = 3000,
        label = 'Stroj ti čistí vozidlo 2/2',
        useWhileDead = false,
        canCancel = false
    })
    effect()
    SetVehicleEngineOn(CurrentVehicle, true, true, false)
    FreezeEntityPosition(CurrentVehicle, false)
    SetVehicleDirtLevel(CurrentVehicle, 0.1)
    exports['core']:showAlert('Čištění bylo dokončeno, bylo ti vzato $50', 'green', '5000')
end

local shown = false

local function inVehicle()
    CreateThread(function()
        while PedIsInVehicle do
            if CurrentSeat == -1 then
                local ped = PlayerPedId()
                local letSleep = true
                local pCoords = GetEntityCoords(ped)
                for k, v in pairs(Locations) do
                    if #(pCoords - v) < 4.88 then
                        letSleep = false
                        if not shown then
                            exports.jtm_textui:showText('Umýt auto za $50', 'E')
                            shown = true
                        end
                        if IsControlJustPressed(0, 38) then
                            if exports.ox_inventory:Search('count', 'money') >= 50 then
                                TriggerServerEvent('jtm_carwash:pay')
                                washCar()
                            else
                                exports['core']:showAlert('Nemáš dostatek peněz', 'red', '5000')
                            end
                        end
                    end
                end
                if letSleep then
                    if shown then
                        exports.jtm_textui:hideText()
                        shown = false
                    end
                    Wait(1000)
                else
                    Wait(0)
                end
            else
                if shown then
                    exports.jtm_textui:hideText()
                    shown = false
                end
                Wait(2000)
            end
        end
        if shown then
            exports.jtm_textui:hideText()
            shown = false
        end
    end)
end

AddEventHandler("baseevents:enteredVehicle", function(veh, seat)
    CurrentVehicle, CurrentSeat = veh, seat
    PedIsInVehicle = true
    inVehicle()
end)

AddEventHandler("baseevents:leftVehicle", function()
    CurrentVehicle, CurrentSeat = nil, nil
    PedIsInVehicle = false
end)

CreateThread(function()
    local HungerWarning, ThirstWarning = false, false
    while true do
        -- These are only sending the notification once you are below 30%.
        TriggerEvent('esx_status:getStatus', 'hunger', function(status)
            if status.val < 300000 then
                if not HungerWarning then
                    lib.notify({
                        title = 'MÁTE HLAD',
                        description = 'Měli by ste se najíst!',
                        type = 'warning',
                        duration = 15000,
                        icon = 'burger',
                        iconColor = '#f09e67'
                    })
                    HungerWarning = true
                end
            else
                HungerWarning = false
            end
        end)

        TriggerEvent('esx_status:getStatus', 'thirst', function(status)
            if status.val < 300000 then
                if not ThirstWarning then
                    lib.notify({
                        title = 'MÁTE ŽÍZEŇ',
                        description = 'Měli by ste se napít!',
                        type = 'warning',
                        duration = 15000,
                        icon = 'glass-water',
                        iconColor = '#6795f0'
                    })
                    ThirstWarning = true
                end
            else
                ThirstWarning = false
            end
        end)
        Wait(60000) -- Does one check every 60 seconds
    end
end)
local npcs = {}

local function createNPC(k, v)
	local characterModel = v.appearance.model and v.appearance.model or v.appearance.model
	if type(characterModel) == "string" then characterModel = joaat(characterModel) end
	lib.requestModel(characterModel)

	local coords = v.coords
	local handleId = CreatePed(4, characterModel, coords.x, coords.y, coords.z - 1.0, coords.w, false, false)
	lib.waitFor(
		function()
			if DoesEntityExist(handleId) then return true end
		end,
		"Cannot create ambient ped!", 5000
	)

	SetModelAsNoLongerNeeded(characterModel)
	FreezeEntityPosition(handleId, true)
	SetBlockingOfNonTemporaryEvents(handleId, true)
	SetEntityInvincible(handleId, true)
	SetPedCanBeTargetted(handleId, false)
	SetEntityAsMissionEntity(handleId, true, true)
	SetPedHearingRange(handleId, 0.0)
	SetPedSeeingRange(handleId, 0.0)
	SetPedAlertness(handleId, 0.0)
	SetPedFleeAttributes(handleId, 0, false)
	SetPedCombatAttributes(handleId, 46, true)
	SetPedCanLosePropsOnDamage(handleId, false, 0)

	if v.appearance then
		exports["illenium-appearance"]:setPedAppearance(handleId, v.appearance)
	end

	Wait(100)

	local Style = v.anim
	if Style then
		if Style.scenario then
			TaskStartScenarioInPlace(handleId, Style.scenario, -1, false)
		elseif Style.name and lib.requestAnimDict(Style.dict, 20000) then
			TaskPlayAnim(
				handleId, Style.dict, Style.name,
				2.0, 2.0, -1, 1, 0, false, false, false
			)
			RemoveAnimDict(Style.dict)
		end
	end
	npcs[k] = handleId
end

local function deleteNPC(k)
	if npcs[k] ~= nil then
		DeleteEntity(npcs[k])
		npcs[k] = nil
	end
end

CreateThread(function()
	for k, v in pairs(Config.NPCS) do
		exports.bzzz_markers:createCircleZone('npcs', vec3(v.coords.x, v.coords.y, v.coords.z), 50.0, {
			id = "npc" .. k,
			type = {k = k, v = v},
			marker = nil
		})
	end
end)

AddEventHandler("marker:enter", function(name, data)
	if name == "npcs" then
		createNPC(data.type.k, data.type.v)
	end
end)

AddEventHandler("marker:exit", function(name, data)
	if name == "npcs" then
		deleteNPC(data.type.k)
	end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for k, _ in pairs(npcs) do
        deleteNPC(k)
		npcs[k] = nil
    end
end)
CreateThread(function()
   AddTextEntry('FE_THDR_GTAO', "<FONT FACE='Inter'>~p~ETERNITY")
   AddTextEntry('PM_SCR_MAP', "<FONT FACE='Inter'>~p~Mapa")
   AddTextEntry('PM_SCR_GAM', "<FONT FACE='Inter'>~p~Hra")
   AddTextEntry('PM_PANE_LEAVE', "<FONT FACE='Inter'>~p~Vrátit se zpět na list serverů")
   AddTextEntry('PM_PANE_QUIT', "<FONT FACE='Inter'>~p~Vypnout FiveM")
   AddTextEntry('PM_SCR_INF', "<FONT FACE='Inter'>~p~Trash")
   AddTextEntry('PM_SCR_STA', "<FONT FACE='Inter'>~p~Statistiky")
   AddTextEntry('PM_SCR_SET', "<FONT FACE='Inter'>~p~Nastavení")
   AddTextEntry('PM_SCR_GAL', "<FONT FACE='Inter'>~p~Galerie")
   AddTextEntry('PM_SCR_RPL', "<FONT FACE='Inter'>~p~Rockstar Editor")
end)
local fivemDeathHashTable = {
    [GetHashKey('WEAPON_ANIMAL')] = 'Animal',
    [GetHashKey('WEAPON_COUGAR')] = 'Cougar',
    [GetHashKey('WEAPON_ADVANCEDRIFLE')] = 'Advanced Rifle',
    [GetHashKey('WEAPON_APPISTOL')] = 'AP Pistol',
    [GetHashKey('WEAPON_ASSAULTRIFLE')] = 'Assault Rifle',
    [GetHashKey('WEAPON_ASSAULTRIFLE_MK2')] = 'Assault Rifke Mk2',
    [GetHashKey('WEAPON_ASSAULTSHOTGUN')] = 'Assault Shotgun',
    [GetHashKey('WEAPON_ASSAULTSMG')] = 'Assault SMG',
    [GetHashKey('WEAPON_AUTOSHOTGUN')] = 'Automatic Shotgun',
    [GetHashKey('WEAPON_BULLPUPRIFLE')] = 'Bullpup Rifle',
    [GetHashKey('WEAPON_BULLPUPRIFLE_MK2')] = 'Bullpup Rifle Mk2',
    [GetHashKey('WEAPON_BULLPUPSHOTGUN')] = 'Bullpup Shotgun',
    [GetHashKey('WEAPON_CARBINERIFLE')] = 'Carbine Rifle',
    [GetHashKey('WEAPON_CARBINERIFLE_MK2')] = 'Carbine Rifle Mk2',
    [GetHashKey('WEAPON_COMBATMG')] = 'Combat MG',
    [GetHashKey('WEAPON_COMBATMG_MK2')] = 'Combat MG Mk2',
    [GetHashKey('WEAPON_COMBATPDW')] = 'Combat PDW',
    [GetHashKey('WEAPON_COMBATPISTOL')] = 'Combat Pistol',
    [GetHashKey('WEAPON_COMPACTRIFLE')] = 'Compact Rifle',
    [GetHashKey('WEAPON_DBSHOTGUN')] = 'Double Barrel Shotgun',
    [GetHashKey('WEAPON_DOUBLEACTION')] = 'Double Action Revolver',
    [GetHashKey('WEAPON_GUSENBERG')] = 'Gusenberg',
    [GetHashKey('WEAPON_HEAVYPISTOL')] = 'Heavy Pistol',
    [GetHashKey('WEAPON_HEAVYSHOTGUN')] = 'Heavy Shotgun',
    [GetHashKey('WEAPON_HEAVYSNIPER')] = 'Heavy Sniper',
    [GetHashKey('WEAPON_HEAVYSNIPER_MK2')] = 'Heavy Sniper',
    [GetHashKey('WEAPON_MACHINEPISTOL')] = 'Machine Pistol',
    [GetHashKey('WEAPON_MARKSMANPISTOL')] = 'Marksman Pistol',
    [GetHashKey('WEAPON_MARKSMANRIFLE')] = 'Marksman Rifle',
    [GetHashKey('WEAPON_MARKSMANRIFLE_MK2')] = 'Marksman Rifle Mk2',
    [GetHashKey('WEAPON_MG')] = 'MG',
    [GetHashKey('WEAPON_MICROSMG')] = 'Micro SMG',
    [GetHashKey('WEAPON_MINIGUN')] = 'Minigun',
    [GetHashKey('WEAPON_MINISMG')] = 'Mini SMG',
    [GetHashKey('WEAPON_MUSKET')] = 'Musket',
    [GetHashKey('WEAPON_PISTOL')] = 'Pistol',
    [GetHashKey('WEAPON_PISTOL_MK2')] = 'Pistol Mk2',
    [GetHashKey('WEAPON_PISTOL50')] = 'Pistol .50',
    [GetHashKey('WEAPON_PUMPSHOTGUN')] = 'Pump Shotgun',
    [GetHashKey('WEAPON_PUMPSHOTGUN_MK2')] = 'Pump Shotgun Mk2',
    [GetHashKey('WEAPON_RAILGUN')] = 'Railgun',
    [GetHashKey('WEAPON_REVOLVER')] = 'Revolver',
    [GetHashKey('WEAPON_REVOLVER_MK2')] = 'Revolver Mk2',
    [GetHashKey('WEAPON_SAWNOFFSHOTGUN')] = 'Sawnoff Shotgun',
    [GetHashKey('WEAPON_SMG')] = 'SMG',
    [GetHashKey('WEAPON_SMG_MK2')] = 'SMG Mk2',
    [GetHashKey('WEAPON_SNIPERRIFLE')] = 'Sniper Rifle',
    [GetHashKey('WEAPON_SNSPISTOL')] = 'SNS Pistol',
    [GetHashKey('WEAPON_SNSPISTOL_MK2')] = 'SNS Pistol Mk2',
    [GetHashKey('WEAPON_SPECIALCARBINE')] = 'Special Carbine',
    [GetHashKey('WEAPON_SPECIALCARBINE_MK2')] = 'Special Carbine Mk2',
    [GetHashKey('WEAPON_STINGER')] = 'Stinger',
    [GetHashKey('WEAPON_STUNGUN')] = 'Stungun',
    [GetHashKey('WEAPON_VINTAGEPISTOL')] = 'Vintage Pistol',
    [GetHashKey('VEHICLE_WEAPON_PLAYER_LASER')] = 'Vehicle Lasers',
    [GetHashKey('WEAPON_FIRE')] = 'Fire',
    [GetHashKey('WEAPON_FLARE')] = 'Flare',
    [GetHashKey('WEAPON_FLAREGUN')] = 'Flaregun',
    [GetHashKey('WEAPON_MOLOTOV')] = 'Molotov',
    [GetHashKey('WEAPON_PETROLCAN')] = 'Petrol Can',
    [GetHashKey('WEAPON_HELI_CRASH')] = 'Helicopter Crash',
    [GetHashKey('WEAPON_RAMMED_BY_CAR')] = 'Rammed by Vehicle',
    [GetHashKey('WEAPON_RUN_OVER_BY_CAR')] = 'Ranover by Vehicle',
    [GetHashKey('VEHICLE_WEAPON_SPACE_ROCKET')] = 'Vehicle Space Rocket',
    [GetHashKey('VEHICLE_WEAPON_TANK')] = 'Tank',
    [GetHashKey('WEAPON_AIRSTRIKE_ROCKET')] = 'Airstrike Rocket',
    [GetHashKey('WEAPON_AIR_DEFENCE_GUN')] = 'Air Defence Gun',
    [GetHashKey('WEAPON_COMPACTLAUNCHER')] = 'Compact Launcher',
    [GetHashKey('WEAPON_EXPLOSION')] = 'Explosion',
    [GetHashKey('WEAPON_FIREWORK')] = 'Firework',
    [GetHashKey('WEAPON_GRENADE')] = 'Grenade',
    [GetHashKey('WEAPON_GRENADELAUNCHER')] = 'Grenade Launcher',
    [GetHashKey('WEAPON_HOMINGLAUNCHER')] = 'Homing Launcher',
    [GetHashKey('WEAPON_PASSENGER_ROCKET')] = 'Passenger Rocket',
    [GetHashKey('WEAPON_PIPEBOMB')] = 'Pipe bomb',
    [GetHashKey('WEAPON_PROXMINE')] = 'Proximity Mine',
    [GetHashKey('WEAPON_RPG')] = 'RPG',
    [GetHashKey('WEAPON_STICKYBOMB')] = 'Sticky Bomb',
    [GetHashKey('WEAPON_VEHICLE_ROCKET')] = 'Vehicle Rocket',
    [GetHashKey('WEAPON_BZGAS')] = 'BZ Gas',
    [GetHashKey('WEAPON_FIREEXTINGUISHER')] = 'Fire Extinguisher',
    [GetHashKey('WEAPON_SMOKEGRENADE')] = 'Smoke Grenade',
    [GetHashKey('WEAPON_BATTLEAXE')] = 'Battleaxe',
    [GetHashKey('WEAPON_BOTTLE')] = 'Bottle',
    [GetHashKey('WEAPON_KNIFE')] = 'Knife',
    [GetHashKey('WEAPON_MACHETE')] = 'Machete',
    [GetHashKey('WEAPON_SWITCHBLADE')] = 'Switch Blade',
    [GetHashKey('OBJECT')] = 'Object',
    [GetHashKey('VEHICLE_WEAPON_ROTORS')] = 'Vehicle Rotors',
    [GetHashKey('WEAPON_BALL')] = 'Ball',
    [GetHashKey('WEAPON_BAT')] = 'Bat',
    [GetHashKey('WEAPON_CROWBAR')] = 'Crowbar',
    [GetHashKey('WEAPON_FLASHLIGHT')] = 'Flashlight',
    [GetHashKey('WEAPON_GOLFCLUB')] = 'Golfclub',
    [GetHashKey('WEAPON_HAMMER')] = 'Hammer',
    [GetHashKey('WEAPON_HATCHET')] = 'Hatchet',
    [GetHashKey('WEAPON_HIT_BY_WATER_CANNON')] = 'Water Cannon',
    [GetHashKey('WEAPON_KNUCKLE')] = 'Knuckle',
    [GetHashKey('WEAPON_NIGHTSTICK')] = 'Night Stick',
    [GetHashKey('WEAPON_POOLCUE')] = 'Pool Cue',
    [GetHashKey('WEAPON_SNOWBALL')] = 'Snowball',
    [GetHashKey('WEAPON_UNARMED')] = 'Fist',
    [GetHashKey('WEAPON_WRENCH')] = 'Wrench',
    [GetHashKey('WEAPON_DROWNING')] = 'Drowned',
    [GetHashKey('WEAPON_DROWNING_IN_VEHICLE')] = 'Drowned in Vehicle',
    [GetHashKey('WEAPON_BARBED_WIRE')] = 'Barbed Wire',
    [GetHashKey('WEAPON_BLEEDING')] = 'Bleed',
    [GetHashKey('WEAPON_ELECTRIC_FENCE')] = 'Electric Fence',
    [GetHashKey('WEAPON_EXHAUSTION')] = 'Exhaustion',
    [GetHashKey('WEAPON_FALL')] = 'Falling/Krvácení',
    [GetHashKey('WEAPON_RAYPISTOL')] = 'Ray Pistol',
    [GetHashKey('WEAPON_RAYCARBINE')] = 'Ray Carbine',
    [GetHashKey('WEAPON_RAYMINIGUN')] = 'Ray Minigun',
    [GetHashKey('WEAPON_STONE_HATCHET')] = 'Stone Hatchet',
    -- MPHEIST3 DLC (v 1868)
    [GetHashKey('WEAPON_CERAMICPISTOL')] = 'Ceramic Pistol',
    [GetHashKey('WEAPON_NAVYREVOLVER')] = 'Navy Revolver',
    [GetHashKey('WEAPON_HAZARDCAN')] = 'Hazard Can',
    -- MPHEIST4 DLC (v 2189)
    [GetHashKey('WEAPON_GADGETPISTOL')] = 'Gadget Pistol',
    [GetHashKey('WEAPON_MILITARYRIFLE')] = 'Military Rifle',
    [GetHashKey('WEAPON_COMBATSHOTGUN')] = 'Combat Shotgun',
    -- MPSECURITY DLC (v 2545)
    [GetHashKey('WEAPON_EMPLAUNCHER')] = 'EMP Launcher',
    [GetHashKey('WEAPON_HEAVYRIFLE')] = 'Heavy Rifle',
    [GetHashKey('WEAPON_FERTILIZERCAN')] = 'Fertilizer Can',
    [GetHashKey('WEAPON_STUNGUN_MP')] = 'Stungun MP',
    -- MPSUM2 DLC (V 2699)
    [GetHashKey('WEAPON_TACTICALRIFLE')] = 'Tactical Rifle',
    [GetHashKey('WEAPON_PRECISIONRIFLE')] = 'Precision Rifle',
    -- MPCHRISTMAS3 DLC (V 2802)
    [GetHashKey('WEAPON_PISTOLXM3')] = 'Pistol XM3',
    [GetHashKey('WEAPON_CANDYCANE')] = 'Candy Cane',
    [GetHashKey('WEAPON_RAILGUNXM3')] = 'Railgun XM3',
    -- MP2023_01 DLC (V 2944)
    [GetHashKey('WEAPON_TECPISTOL')] = 'Tec Pistol',
    -- MP2023_02 DLC (V 3095)
    [GetHashKey('WEAPON_BATTLERIFLE')] = 'Battle Rifle',
    [GetHashKey('WEAPON_SNOWLAUNCHER')] = 'Snow Launcher',
    [GetHashKey('WEAPON_HACKINGDEVICE')] = 'Hacking Device',
}

local function processDeath(ped)
    local killerPed = GetPedSourceOfDeath(ped)
    local causeHash = GetPedCauseOfDeath(ped)
    local killer = false
    if killerPed == ped then
        killer = false
    else
        if IsEntityAPed(killerPed) and IsPedAPlayer(killerPed) then
            killer = NetworkGetPlayerIndexFromPed(killerPed)
        elseif IsEntityAVehicle(killerPed) then
            local drivingPed = GetPedInVehicleSeat(killerPed, -1)
            if IsEntityAPed(drivingPed) == 1 and IsPedAPlayer(drivingPed) then
                killer = NetworkGetPlayerIndexFromPed(drivingPed)
            end
        end
    end

    local deathReason = fivemDeathHashTable[causeHash] or 'unknown'

    if not killer then
        if deathReason ~= "unknown" then
            deathReason = "Sebevražda (" .. deathReason .. ")"
        else
            deathReason = "Sebevražda"
        end
    else
        killer = GetPlayerServerId(killer)
    end

    TriggerServerEvent('logs:sendLogofKill', killer, deathReason)
end

RegisterNetEvent('playerDied', function()
    processDeath(PlayerPedId())
end)
Citizen.CreateThread(function()
    RequestIpl('shr_int') -- Load walls and floor

    local interiorID = 7170
    LoadInterior(interiorID)
    EnableInteriorProp(interiorID, 'csr_beforeMission') -- Load large window
    RefreshInterior(interiorID)
end)
CreateThread(function()
    for i = 1, 15, 1 do EnableDispatchService(i, false) end
    SetRandomBoats(true)
    --SetTrainTrackSpawnFrequency(0, 120000)
    --SetTrainTrackSpawnFrequency(3, 120000)
    --SwitchTrainTrack(0, true)
    --SwitchTrainTrack(3, true)
    --SetRandomTrains(true)
    SetCreateRandomCops(false)
    SetCreateRandomCopsOnScenarios(false)
    SetCreateRandomCopsNotOnScenarios(false)
    SetDispatchCopsForPlayer(PlayerId(), false)
    DistantCopCarSirens(false)
    DisableVehicleDistantlights(true)
    SetFlashLightKeepOnWhileMoving(true)
    StartAudioScene("DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE")
    StartAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE")
    SetAudioFlag('PoliceScannerDisabled', true)
end)

CreateThread(function()
    while true do
        Wait(0)
        SetParkedVehicleDensityMultiplierThisFrame(0.7)
        SetVehicleDensityMultiplierThisFrame(0.7)
        SetRandomVehicleDensityMultiplierThisFrame(0.7)
        SetPedDensityMultiplierThisFrame(0.9)
        SetScenarioPedDensityMultiplierThisFrame(1.0, 1.0)
    end
end)

CreateThread(function()
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        SetPlayerHealthRechargeMultiplier(PlayerId(), 0.0)
        SetPedConfigFlag(ped, 438, true)
        SetPedSuffersCriticalHits(ped, false)
        SetWeaponDamageModifier(GetHashKey('WEAPON_UNARMED'), 0.2)
    end
end)

CreateThread(function()
    while true do
        CancelCurrentPoliceReport()
        ClearAreaOfPeds(962.6413, -131.6956, 74.3340, 30.0, true)
        ClearAreaOfPeds(-1083.6279, -828.5852, 5.4796, 30.0, true)
        ClearAreaOfPeds(-1555.7360, -102.2294, 59.8279, 15.0, true)
        ClearAreaOfPeds(1987.6154, 3048.8953, 47.2151, 10.0, true)
        ClearAreaOfPeds(-1528.0472, 136.4512, 55.6680, 20.0, true)
        ClearAreaOfPeds(121.7760, -1290.1180, 29.2641, 20.0, true)
        ClearAreaOfPeds(-47.7742, -1097.8525, 26.4224, 20.0, true)
        ClearAreaOfPeds(-1893.8296, 2067.8362, 140.8443, 25.0, true)
        ClearAreaOfPeds(2352.0601, 3133.6108, 54.8766, 30.0, true)
        ClearAreaOfPeds(-1390.2950, -616.6790, 30.7029, 20.0, true)
        ClearAreaOfPeds(-556.2474, 285.2344, 82.1762, 20.0, true)
        ClearAreaOfPeds(-763.3428, 799.7357, 214.5413, 10.0, true)
        ClearAreaOfVehicles(1408.3271, 1119.5852, 115.7187, 10.0, false, false, false, false, false)
        ClearAreaOfVehicles(-44.7244, -1097.6360, 26.0829, 5.0, false, false, false, false, false)
        RemoveVehiclesFromGeneratorsInArea(-1528.5920, 84.3852, 56.6385, 197.0927 - 300.0, -724.46 + 300.0,
            -1444.03 + 300.0, 5.0 + 300.0) -- PlayBoy Mansion v2 UncleJust
        Wait(2000)
    end
end)

exports('repairkit', function(data)
    local vehicle, dst = ESX.Game.GetClosestVehicle()
    if vehicle ~= nil and dst < 5.0 then
        if GetVehicleEngineHealth(vehicle) < 401.0 then
            if lib.progressBar({
                duration = 60000,
                label = 'Opravuješ auto',
                useWhileDead = false,
                allowRagdoll = false,
                allowCuffed = false,
                allowFalling = false,
                canCancel = true,
                disable = {
                    car = true,
                    move = true,
                    combat = true,
                    sprint = true
                },
                anim = {
                    dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
                    clip = 'machinic_loop_mechandplayer'
                },
            }) then
                exports['ox_inventory']:useItem(data, function(d)
                    if d then
                        SetVehicleEngineHealth(vehicle, 450.0)
                    end
                end)
            end
        else
            exports['core']:Alert('Notifikace', 'Tvoje vozidlo je ještě pojizdné', 7500, 'error', false)
        end
    else
        exports['core']:Alert('Notifikace', 'Žádné vozidlo není poblíž', 7500, 'error', false)
    end
end)
local recording = false

RegisterCommand('record', function(source,args)
    if not recording then 
        if args[1] == 'replay' then 
            recording = true
            StartRecording(0)
        else
            recording = true
            StartRecording(1)
        end
    else
        lib.notify({
            title = 'Rockstar Editor',
            description = 'Již nahráváš',
            type = 'error'
        })
    end
end,false)

RegisterCommand('stoprecord', function(source,args)
    if recording then 
        recording = false
        StopRecordingAndSaveClip()
    else
        lib.notify({
            title = 'Rockstar Editor',
            description = 'Nenahráváš',
            type = 'error'
        })
    end
end,false)

RegisterCommand('rockstareditor', function(source)
    NetworkSessionLeaveSinglePlayer()
    ActivateRockstarEditor()
end, false)
local CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false

function VehicleFunctions()
	CreateThread(function()
		local shown = false
		while PedIsInVehicle do
			Wait(0)
			if CurrentSeat == 0 and IsVehicleSeatFree(CurrentVehicle, -1) then
				if not shown then
					exports.jtm_textui:showText('Přesednout si', 'E')
					shown = true
				end
				if IsControlPressed(0, 38) then
					TaskShuffleToNextVehicleSeat(PlayerPedId(), CurrentVehicle)
					CurrentSeat = -1
				end
            else
				if shown then
					exports.jtm_textui:hideText()
					shown = false
				end
                Wait(500)
			end
		end
		if shown then
			exports.jtm_textui:hideText()
			shown = false
		end
	end)
end

AddEventHandler("baseevents:enteredVehicle", function(vehicle, seat)
	CurrentVehicle, CurrentSeat = vehicle, seat
	PedIsInVehicle = true

	VehicleFunctions()

	if CurrentSeat == 0 then
		SetPedConfigFlag(PlayerPedId(), 184, 1)
		SetPedIntoVehicle(PlayerPedId(), CurrentVehicle, CurrentSeat)
	end

	if IsThisModelABike(GetEntityModel(vehicle)) then
		SetPedConfigFlag(PlayerPedId(), 35, 0)
	end
end)

AddEventHandler("baseevents:leftVehicle", function()
	CurrentVehicle, CurrentSeat = nil, nil
	PedIsInVehicle = false
end)
RegisterNetEvent('snowball', function (slot)
    exports.ox_inventory:useSlot(slot)
end)

local inPickupAnim = false

RegisterCommand('pickball', function()
    if IsNextWeatherType('XMAS') and not inPickupAnim then
        local playerPed = PlayerPedId()
        if not exports.baseevents:GetVehAct('inVehicle') and not IsPlayerFreeAiming(PlayerId()) and not IsPedSwimming(playerPed) and not IsPedSwimmingUnderWater(playerPed) and not IsPedRagdoll(playerPed) and GetInteriorFromEntity(playerPed) == 0 and not IsPedFalling(playerPed) and not IsPedRunning(playerPed) and not IsPedSprinting(playerPed) and not IsPedShooting(playerPed) and not IsPedUsingAnyScenario(playerPed) and not IsPedInCover(playerPed, 0) then
            inPickupAnim = true
            RequestAnimDict('anim@mp_snowball')
            while not HasAnimDictLoaded('anim@mp_snowball') do Wait(0) end
            TaskPlayAnim(playerPed, 'anim@mp_snowball', 'pickup_snowball', 8.0, 8.0, 1900, 0, 1, 0, 0, 0)
            Citizen.Wait(2000)
            TriggerServerEvent('snowball')
            inPickupAnim = false
            RemoveAnimDict('anim@mp_snowball')
        end
    end
end, false)

exports.l:createNewMapping({
    cmd = 'pickball',
    type = 'ANIMACE',
    action = 'Sebrání sněhové koule',
    key = 'k'
})
local timeout = false

RegisterCommand('takeoffvest', function()
    if timeout then return end
    timeout = true
    local ped = PlayerPedId()
    local armour = GetPedArmour(ped)
    if armour > 0 then
        if lib.progressBar({
                duration = 3000,
                label = 'Sundáváš si vestu',
                useWhileDead = false,
                canCancel = false,
                anim = {
                    dict = 'clothingshirt',
                    clip = 'try_shirt_positive_d'
                },
            })
        then
            lib.callback.await("core:takeoffvest", false)
            exports.jtm_anticheat:setArmour(0)
        end
    else
        lib.notify({
            description = 'Nemáš nasazenou vestu',
            type = 'error',
            duration = 5000
        })
    end
    SetTimeout(5000, function()
        timeout = false
    end)
end, false)

lib.onCache("ped", function(value)
    SetPedMinGroundTimeForStungun(value, 15000)
end)

RegisterNetEvent('esx:playerLoaded', function()
    SetPedMinGroundTimeForStungun(PlayerPedId(), 15000)
end)
local activated = false
local CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false
local maxspeed = 0

RegisterCommand('temp', function(s, args)
    if PedIsInVehicle and CurrentSeat == -1 and tonumber(args[1]) > 20 and tonumber(args[1]) < 350 then
        if not activated then -- vypnout
            if tonumber(args[1]) > math.ceil(GetEntitySpeed(CurrentVehicle) * 2.236936) then
                activated = true
                maxspeed = GetVehicleEstimatedMaxSpeed(CurrentVehicle)
                SetVehicleMaxSpeed(CurrentVehicle, tonumber(args[1]) / 2.236936)
                exports['core']:Alert('Notifikace',
                    'Manuálně jsi nastavil tempomat na ' .. tonumber(args[1]) .. " MPH", 7500, 'success', false)
            end
        else -- zapnout
            activated = false
            SetVehicleMaxSpeed(CurrentVehicle, maxspeed)
            exports['core']:Alert('Notifikace', 'Odnastavil jsi tempomat', 7500, 'error', false)
        end
    elseif tonumber(args[1]) >= 350 then
        exports['core']:Alert('Notifikace', 'Co máš raketu?', 7500, 'error', false)
    elseif tonumber(args[1]) <= 20 then
        exports['core']:Alert('Notifikace', 'Co jsi slimák?', 7500, 'error', false)
    end
end, false)

RegisterCommand('cruisecontrol', function()
    if PedIsInVehicle and CurrentSeat == -1 and GetEntitySpeed(CurrentVehicle) * 2.236936 > 20.0 then
        if not activated then -- vypnout
            activated = true
            maxspeed = GetVehicleEstimatedMaxSpeed(CurrentVehicle)
            SetVehicleMaxSpeed(CurrentVehicle, GetEntitySpeed(CurrentVehicle))
            exports['core']:Alert('Notifikace',
                'Nastavil jsi tempomat na ' .. math.ceil(GetEntitySpeed(CurrentVehicle) * 2.236936) .. " MPH", 7500,
                'success', false)
        else -- zapnout
            activated = false
            SetVehicleMaxSpeed(CurrentVehicle, maxspeed)
            exports['core']:Alert('Notifikace', 'Odnastavil jsi tempomat', 7500, 'error', false)
        end
    elseif GetEntitySpeed(CurrentVehicle) * 2.236936 <= 20 then
        exports['core']:Alert('Notifikace', 'Co jsi slimák?', 7500, 'error', false)
    end
end, false)

exports.l:createNewMapping({
    cmd = 'cruisecontrol',
    type = 'VOZIDLO',
    action = 'Zapnutí/Vypnutí tempomatu',
    key = ''
})

AddEventHandler("baseevents:enteredVehicle", function(veh, seat)
    CurrentVehicle, CurrentSeat, PedIsInVehicle = veh, seat, true
    activated = false
end)

AddEventHandler("baseevents:leftVehicle", function()
    SetVehicleMaxSpeed(CurrentVehicle, maxspeed)
    maxspeed = 0
    CurrentVehicle, CurrentSeat, PedIsInVehicle = nil, nil, false
end)

exports('tintmeter', function()
    local vehicle = ESX.Game.GetVehicleInDirection()
    if DoesEntityExist(vehicle) then
        local plate = ESX.Math.Trim(GetVehicleNumberPlateText(vehicle))
        ExecuteCommand('me přikládá tintmeter na sklo vozidla s SPZ: ' .. plate)
        Wait(500)
        ExecuteCommand('do stroj začal měřit propůstnost skla')
        if lib.progressBar({
                duration = 10000,
                label = 'Měříš propůstnost skla',
                useWhileDead = false,
                allowRagdoll = false,
                allowCuffed = false,
                allowFalling = false,
                canCancel = true,
                disable = {
                    car = true,
                    move = true,
                    combat = true
                },
                anim = {
                    dict = 'weapons@first_person@aim_rng@generic@projectile@sticky_bomb@',
                    clip = 'plant_vertical'
                }
            })
        then
            if GetVehicleWindowTint(vehicle) == -1 or GetVehicleWindowTint(vehicle) == 0 or GetVehicleWindowTint(vehicle) == 4 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Základní')
            elseif GetVehicleWindowTint(vehicle) == 1 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Pure Black')
            elseif GetVehicleWindowTint(vehicle) == 2 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Dark Smoke')
            elseif GetVehicleWindowTint(vehicle) == 3 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Light Smoke')
            elseif GetVehicleWindowTint(vehicle) == 5 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Limo')
            elseif GetVehicleWindowTint(vehicle) == 6 then
                ExecuteCommand('do Vozidlo má propůstnost skla směrující na Green')
            end
        end
    else
        exports['core']:Alert('Notifikace', 'Musíš stát čelem k vozidlu', 7500, 'error', false)
        return
    end
end)

local ESX = exports.es_extended:getSharedObject()
local isDead = false

local AllowedItems = {
    ["roadcone"] = GetHashKey("prop_roadcone02a"),
    ["barrier"] = GetHashKey("prop_barrier_work05"),
    ["spikestrips"] = GetHashKey("p_ld_stinger_s")
}

local function startAnimation(lib, anim)
    while not HasAnimDictLoaded(lib) do
        RequestAnimDict(lib)
        Citizen.Wait(1)
    end

    TaskPlayAnim(PlayerPedId(), lib, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
end

local function startAnimationSpikes(lib, anim)
    while not HasAnimDictLoaded(lib) do
        RequestAnimDict(lib)
        Citizen.Wait(1)
    end

    TaskPlayAnim(PlayerPedId(), lib, anim, 1.0, 1.0, -1, 48, -1, 0, 0, 0)
end

CreateThread(function()
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
    end
end)

RegisterNetEvent('esx:playerLoaded', function(x)
    ESX.PlayerData = x
end)

RegisterNetEvent('playerDied', function()
    isDead = true
end)

RegisterNetEvent('playerRevived', function()
    isDead = false
end)

RegisterNetEvent('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

for k, v in pairs(AllowedItems) do
    exports.ox_target:addModel(v, {
        distance = 3,
        icon = "fas fa-hand-fist",
        label = "Zvednout předmět",
        canInteract = function()
            if ESX.PlayerData.job.name == "police" and not isDead then
                return true
            end
            return false
        end,
        onSelect = function(data)
            local propData = data.entity
            if NetworkGetEntityIsNetworked(propData) then
                local item = k
                startAnimation("anim@heists@narcotics@trash", "pickup")

                Citizen.Wait(700)

                local coords = GetOffsetFromEntityInWorldCoords(propData, 0.0, -1.5 + (3.5 * 2), 0.15)
                local coords2 = GetOffsetFromEntityInWorldCoords(propData, 0.0, 1.5 - 3.5, 0.15)

                TriggerServerEvent("utility_items:deleteObject", ObjToNet(propData), item)

                if item == "spikestrips" then
                    local second = GetClosestObjectOfType(coords.x, coords.y, coords.z, 1.5, AllowedItems[item], 0,
                        0, false, nil, nil)
                    if DoesEntityExist(second) then
                        TriggerServerEvent("utility_items:deleteObject", ObjToNet(second), item)
                    end

                    second = GetClosestObjectOfType(coords2.x, coords2.y, coords2.z, 1.5, AllowedItems[item], 0, 0,
                        false, nil, nil)
                    if DoesEntityExist(second) then
                        TriggerServerEvent("utility_items:deleteObject", ObjToNet(second), item)
                    end
                end

                Citizen.Wait(500)

                if not DoesEntityExist(propData) then
                    TriggerServerEvent("utility_items:takeFromGround", item)
                end

                ClearPedTasks(PlayerPedId())
            end
        end
    })
end

RegisterNetEvent("utility_items:deleteObject")
AddEventHandler(
    "utility_items:deleteObject",
    function(netId)
        if NetworkDoesEntityExistWithNetworkId(netId) then
            local entity = NetToObj(netId)
            DeleteEntity(entity)
        end
    end
)

RegisterNetEvent("utility_items:place")
AddEventHandler(
    "utility_items:place",
    function(entity, count)
        local pPed = PlayerPedId()
        if entity == "p_ld_stinger_s" then
            startAnimationSpikes("weapons@first_person@aim_rng@generic@projectile@thermal_charge@", "plant_floor")
            Citizen.Wait(250)
        else
            startAnimation("anim@heists@money_grab@briefcase", "put_down_case")
            Citizen.Wait(1000)
            ClearPedTasks(pPed)
        end

        local model = GetHashKey(entity)

        while not HasModelLoaded(model) do
            RequestModel(model)
            Citizen.Wait(0)
        end

        for i = 1, count do
            local position
            if entity == "p_ld_stinger_s" then
                position = GetOffsetFromEntityInWorldCoords(pPed, 0.0, -1.5 + (3.5 * i), 0.15)
            else
                position = GetOffsetFromEntityInWorldCoords(pPed, 1, 0.5, -0.98)
            end

            local object = CreateObject(model, position, true, false)
            SetEntityHeading(object, GetEntityHeading(pPed))
            PlaceObjectOnGroundProperly(object)

            if entity == "p_ld_stinger_s" then
                FreezeEntityPosition(object)
            end
        end
    end
)

local spikemodel = AllowedItems["spikestrips"]
local CurrentVehicle, PedIsInVehicle = nil, false

local function inVehicle()
    Citizen.CreateThread(function()
        while PedIsInVehicle do
            Citizen.Wait(10)
            local vehCoord = GetEntityCoords(CurrentVehicle)
            if DoesObjectOfTypeExistAtCoords(vehCoord.x, vehCoord.y, vehCoord.z, 20.5, spikemodel, true) then
                if DoesObjectOfTypeExistAtCoords(vehCoord.x, vehCoord.y, vehCoord.z, 1.5, spikemodel, true) then
                    local tires = {
                        { bone = "wheel_lf", index = 0 },
                        { bone = "wheel_rf", index = 1 },
                        { bone = "wheel_lm", index = 2 },
                        { bone = "wheel_rm", index = 3 },
                        { bone = "wheel_lr", index = 4 },
                        { bone = "wheel_rr", index = 5 }
                    }

                    for a = 1, #tires do
                        local tirePos = GetWorldPositionOfEntityBone(CurrentVehicle,
                            GetEntityBoneIndexByName(CurrentVehicle, tires[a].bone))

                        if DoesObjectOfTypeExistAtCoords(tirePos.x, tirePos.y, tirePos.z, 0.8, spikemodel, true) then
                            if not IsVehicleTyreBurst(CurrentVehicle, tires[a].index, true) then
                                SetVehicleTyreBurst(CurrentVehicle, tires[a].index, true, 1000.0)
                            end
                        end
                    end
                end
            else
                Wait(500)
            end
        end
    end)
end

AddEventHandler("baseevents:enteredVehicle", function(veh)
    CurrentVehicle = veh
    PedIsInVehicle = true
    inVehicle()
end)

AddEventHandler("baseevents:leftVehicle", function()
    CurrentVehicle = nil
    PedIsInVehicle = false
end)

local pedInSameVehicleLast = false
local cfg = {
	deformationMultiplier = 0.5,
	deformationExponent = 0.5,
	collisionDamageExponent = 0.7,

	damageFactorEngine = 2.5,
	damageFactorBody = 4.0,
	damageFactorPetrolTank = 1.0,
	engineDamageExponent = 0.6,
	weaponsDamageMultiplier = 0.7,
	degradingHealthSpeedFactor = 1,
	cascadingFailureSpeedFactor = 1.0,
	degradingFailureThreshold = 300.0,
	cascadingFailureThreshold = 300.0,
	engineSafeGuard = 25.0,

	torqueMultiplierEnabled = true,

	limpMode = false,
	limpModeMultiplier = 0.15,

	preventVehicleFlip = true,

	sundayDriver = false,
	sundayDriverAcceleratorCurve = 7.5,
	sundayDriverBrakeCurve = 5.0,

	displayBlips = false,

	compatibilityMode = false,

	randomTireBurstInterval = 0,

	classDamageMultiplier = {
		[0] = 1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		0.25,
		0.7,
		0.25,
		1.0,
		1.0,
		1.0,
		0.5,
		1.0,
		1.0,
		1.0,
		0.75,
		0.75,
		1.0,
		1.0
	}
}

local vehicle
local lastVehicle
local vehicleClass
local fCollisionDamageMult = 0.0
local fDeformationDamageMult = 0.0
local fEngineDamageMult = 0.0
local fBrakeForce = 1.0
local healthEngineLast = 1000.0
local healthEngineCurrent = 1000.0
local healthEngineNew = 1000.0
local healthEngineDelta = 0.0
local healthEngineDeltaScaled = 0.0
local healthBodyLast = 1000.0
local healthBodyCurrent = 1000.0
local healthBodyNew = 1000.0
local healthBodyDelta = 0.0
local healthBodyDeltaScaled = 0.0
local healthPetrolTankLast = 1000.0
local healthPetrolTankCurrent = 1000.0
local healthPetrolTankNew = 1000.0
local healthPetrolTankDelta = 0.0
local healthPetrolTankDeltaScaled = 0.0
local CurrentVehicle, PedIsInVehicle = nil, false

local function inVehicle()
	CreateThread(function()
		while PedIsInVehicle do
			if GetPedInVehicleSeat(CurrentVehicle, -1) == PlayerPedId() then
				Wait(0)
				if pedInSameVehicleLast then
					local factor = 1.0
					if healthEngineNew < 900 then
						factor = (healthEngineNew + 200.0) / 1100
					end
					SetVehicleEngineTorqueMultiplier(CurrentVehicle, factor)
				end
				local roll = GetEntityRoll(CurrentVehicle)
				if (roll > 75.0 or roll < -75.0) and GetEntitySpeed(CurrentVehicle) < 2 then
					DisableControlAction(2, 59, true)
					DisableControlAction(2, 60, true)
				end
				vehicleClass = GetVehicleClass(CurrentVehicle)
				healthEngineCurrent = GetVehicleEngineHealth(CurrentVehicle)
				if healthEngineCurrent == 1000 then healthEngineLast = 1000.0 end
				healthEngineNew = healthEngineCurrent
				healthEngineDelta = healthEngineLast - healthEngineCurrent
				healthEngineDeltaScaled = healthEngineDelta * cfg.damageFactorEngine *
				cfg.classDamageMultiplier[vehicleClass]

				healthBodyCurrent = GetVehicleBodyHealth(CurrentVehicle)
				if healthBodyCurrent == 1000 then healthBodyLast = 1000.0 end
				healthBodyNew = healthBodyCurrent
				healthBodyDelta = healthBodyLast - healthBodyCurrent
				healthBodyDeltaScaled = healthBodyDelta * cfg.damageFactorBody * cfg.classDamageMultiplier[vehicleClass]

				healthPetrolTankCurrent = GetVehiclePetrolTankHealth(CurrentVehicle)
				if cfg.compatibilityMode and healthPetrolTankCurrent < 1 then
					healthPetrolTankLast = healthPetrolTankCurrent
				end
				if healthPetrolTankCurrent == 1000 then healthPetrolTankLast = 1000.0 end
				healthPetrolTankNew = healthPetrolTankCurrent
				healthPetrolTankDelta = healthPetrolTankLast - healthPetrolTankCurrent
				healthPetrolTankDeltaScaled = healthPetrolTankDelta * cfg.damageFactorPetrolTank *
				cfg.classDamageMultiplier[vehicleClass]

				if healthEngineCurrent > cfg.engineSafeGuard + 1 then
					SetVehicleUndriveable(CurrentVehicle, false)
				end

				if healthEngineCurrent <= cfg.engineSafeGuard + 1 and cfg.limpMode == false then
					SetVehicleUndriveable(CurrentVehicle, true)
				end

				if CurrentVehicle ~= lastVehicle then
					pedInSameVehicleLast = false
				end


				if pedInSameVehicleLast == true then
					if healthEngineCurrent ~= 1000.0 or healthBodyCurrent ~= 1000.0 or healthPetrolTankCurrent ~= 1000.0 then
						local healthEngineCombinedDelta = math.max(healthEngineDeltaScaled, healthBodyDeltaScaled,
							healthPetrolTankDeltaScaled)

						if healthEngineCombinedDelta > (healthEngineCurrent - cfg.engineSafeGuard) then
							healthEngineCombinedDelta = healthEngineCombinedDelta * 0.7
						end

						if healthEngineCombinedDelta > healthEngineCurrent then
							healthEngineCombinedDelta = healthEngineCurrent - (cfg.cascadingFailureThreshold / 5)
						end

						healthEngineNew = healthEngineLast - healthEngineCombinedDelta

						if healthEngineNew > (cfg.cascadingFailureThreshold + 5) and healthEngineNew < cfg.degradingFailureThreshold then
							healthEngineNew = healthEngineNew - (0.038 * cfg.degradingHealthSpeedFactor)
						end

						if healthEngineNew < cfg.cascadingFailureThreshold then
							healthEngineNew = healthEngineNew - (0.1 * cfg.cascadingFailureSpeedFactor)
						end

						if healthEngineNew < cfg.engineSafeGuard then
							healthEngineNew = cfg.engineSafeGuard
						end

						if cfg.compatibilityMode == false and healthPetrolTankCurrent < 750 then
							healthPetrolTankNew = 750.0
						end

						if healthBodyNew < 0 then
							healthBodyNew = 0.0
						end
					end
				else
					fDeformationDamageMult = GetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData',
						'fDeformationDamageMult')
					fBrakeForce = GetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData', 'fBrakeForce')
					local newFDeformationDamageMult = fDeformationDamageMult ^ cfg.deformationExponent
					if cfg.deformationMultiplier ~= -1 then SetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData',
							'fDeformationDamageMult', newFDeformationDamageMult * cfg.deformationMultiplier) end
					if cfg.weaponsDamageMultiplier ~= -1 then SetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData',
							'fWeaponDamageMult', cfg.weaponsDamageMultiplier / cfg.damageFactorBody) end

					fCollisionDamageMult = GetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData',
						'fCollisionDamageMult')
					local newFCollisionDamageMultiplier = fCollisionDamageMult ^ cfg.collisionDamageExponent
					SetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData', 'fCollisionDamageMult',
						newFCollisionDamageMultiplier)

					fEngineDamageMult = GetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData', 'fEngineDamageMult')
					local newFEngineDamageMult = fEngineDamageMult ^ cfg.engineDamageExponent
					SetVehicleHandlingFloat(CurrentVehicle, 'CHandlingData', 'fEngineDamageMult', newFEngineDamageMult)

					if healthBodyCurrent < cfg.cascadingFailureThreshold then
						healthBodyNew = cfg.cascadingFailureThreshold
					end
					pedInSameVehicleLast = true
				end

				if healthEngineNew ~= healthEngineCurrent then
					SetVehicleEngineHealth(CurrentVehicle, healthEngineNew)
				end
				if healthBodyNew ~= healthBodyCurrent then SetVehicleBodyHealth(CurrentVehicle, healthBodyNew) end
				if healthPetrolTankNew ~= healthPetrolTankCurrent then SetVehiclePetrolTankHealth(vehicle,
						healthPetrolTankNew) end

				healthEngineLast = healthEngineNew
				healthBodyLast = healthBodyNew
				healthPetrolTankLast = healthPetrolTankNew
				lastVehicle = CurrentVehicle
				local roll = GetEntityRoll(vehicle)
				if (roll > 75.0 or roll < -75.0) and GetEntitySpeed(vehicle) < 2 then
					DisableControlAction(2, 59, true) -- Disable left/right
					DisableControlAction(2, 60, true) -- Disable up/down
				end
			else
				if pedInSameVehicleLast == true then
					lastVehicle = GetVehiclePedIsIn(PlayerPedId(), true)
					if cfg.deformationMultiplier ~= -1 then SetVehicleHandlingFloat(lastVehicle, 'CHandlingData',
							'fDeformationDamageMult', fDeformationDamageMult) end
					SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fBrakeForce', fBrakeForce)
					if cfg.weaponsDamageMultiplier ~= -1 then SetVehicleHandlingFloat(lastVehicle, 'CHandlingData',
							'fWeaponDamageMult', cfg.weaponsDamageMultiplier) end
					SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fCollisionDamageMult', fCollisionDamageMult)
					SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fEngineDamageMult', fEngineDamageMult)
				end
				pedInSameVehicleLast = false
				Wait(50)
			end
		end
	end)
end

AddEventHandler("baseevents:enteredVehicle", function(veh)
	CurrentVehicle = veh
	PedIsInVehicle = true
	inVehicle()
end)

AddEventHandler("baseevents:leftVehicle", function()
	CurrentVehicle = nil
	PedIsInVehicle = false
end)

math.randomseed(GetGameTimer());

local cola = {
    [-164904344] = "cola",
    [870868698] = "cola"
}

local sprunk = {
    [-912034344] = "sprunk",
    [1114264700] = "sprunk"
}

local water = {
    [2059009409] = "water",
    [-742198632] = "water",
    [-1691644768] = "water"
}

local timeout = false

exports.ox_target:addModel(cola, {
    distance = 3,
    icon = "fa-solid fa-basket-shopping",
    label = "Zakoupit sodovku za $25",
    canInteract = function()
        return (not timeout)
    end,
    onSelect = function()
        if exports.ox_inventory:Search('count', 'money') >= 25 then
            if lib.progressBar({
                    duration = 4500,
                    label = 'Kupuješ si colu',
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        move = true,
                    },
                    anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
                })
            then
                TriggerServerEvent('jtm_vending:buySoda', "cola")
                timeout = true
                SetTimeout(60000, function()
                    timeout = false
                end)
            end
        else
            exports['core']:showAlert('Nemáš dostatek peněz', 'red', '7500')
        end
    end
})

exports.ox_target:addModel(sprunk, {
    distance = 3,
    icon = "fa-solid fa-basket-shopping",
    label = "Zakoupit sodovku za $25",
    canInteract = function()
        return (not timeout)
    end,
    onSelect = function()
        if exports.ox_inventory:Search('count', 'money') >= 25 then
            if lib.progressBar({
                    duration = 4500,
                    label = 'Kupuješ si sprunk',
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        move = true,
                    },
                    anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
                })
            then
                TriggerServerEvent('jtm_vending:buySoda', "sprunk")
                timeout = true
                SetTimeout(60000, function()
                    timeout = false
                end)
            end
        else
            exports['core']:showAlert('Nemáš dostatek peněz', 'red', '7500')
        end
    end
})

exports.ox_target:addModel(water, {
    distance = 3,
    icon = "fa-solid fa-glass-water",
    label = "Nalít si vodu",
    canInteract = function()
        return (not timeout)
    end,
    onSelect = function()
        if lib.progressBar({
                duration = 4500,
                label = 'Kupuješ si sprunk',
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' },
            })
        then
            TriggerServerEvent('jtm_vending:buySoda', "water")
            timeout = true
            SetTimeout(60000, function()
                timeout = false
            end)
        end
    end
})

local ESX = exports.es_extended:getSharedObject()
local pdata = {}

RegisterNetEvent('esx:playerLoaded', function(d)
	pdata = d
end)

CreateThread(function()
	if ESX.IsPlayerLoaded() then
		pdata = ESX.GetPlayerData()
	end
end)

RegisterNetEvent('esx:setJob', function(job)
	pdata.job = job
end)

exports('armour_hard', function(data, data2)
	if GetPedArmour(PlayerPedId()) == 0 then
		if (data2.metadata.armour > 25 and pdata.job.name == "police") or (data2.metadata.armour <= 25) then
			if lib.progressBar({
					duration = 7500,
					label = 'Nasazuješ si vestu',
					useWhileDead = false,
					canCancel = true,
					anim = {
						dict = 'clothingshirt',
						clip = 'try_shirt_positive_d'
					},
				})
			then
				exports.ox_inventory:useItem(data, function(d)
					if d then
						local amount
						if d.metadata.armour ~= nil then
							amount = d.metadata.armour
						else
							amount = 25
						end
        				exports.jtm_anticheat:setArmour(amount)
					end
				end)
			end
		else
			exports['core']:showAlert('Tuto vestu nemůžeš použít..', 'red', '7500')
		end
	else
		exports['core']:showAlert('Vestu již máš', 'red', '7500')
	end
end)
