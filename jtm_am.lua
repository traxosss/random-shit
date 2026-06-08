
RegisterCommand('revive', function(s, args)
    if LocalPlayer.state.group ~= "user" and LocalPlayer.state.group ~= "trial" then
        if args ~= nil and next(args) ~= nil and args?[1] ~= "me" then
            ExecuteCommand('adminmenucommandone ' .. args[1])
            TriggerServerEvent('jtm_adminmenu:simplelog', "revive", args[1])
        else
            ExecuteCommand('adminmenucommandone ' .. GetPlayerServerId(PlayerId()))
            TriggerServerEvent('jtm_adminmenu:simplelog', "revive", GetPlayerServerId(PlayerId()))
        end
    end
end, false)

RegisterCommand('pedmenu', function(s, args)
    if LocalPlayer.state.group ~= "user" and LocalPlayer.state.group ~= "trial" then
        if args ~= nil and next(args) ~= nil and args?[1] ~= "me" then
            ExecuteCommand('adminmenucommandtwo ' .. args[1])
            TriggerServerEvent('jtm_adminmenu:simplelog', "pedmenu", args[1])
        else
            ExecuteCommand('adminmenucommandtwo')
            TriggerServerEvent('jtm_adminmenu:simplelog', "pedmenu", GetPlayerServerId(PlayerId()))
        end
    end
end, false)

local vanished = false

RegisterCommand('vanish', function()
    if LocalPlayer.state.group ~= "user" and LocalPlayer.state.group ~= "trial" then
        if vanished then
            vanished = false
            lib.notify({
                type = 'error',
                description = "Vypnul jsi vanish"
            })
            SetEntityVisible(PlayerPedId(), true, false)
            ResetEntityAlpha(PlayerPedId())
        else
            vanished = true
            lib.notify({
                type = 'success',
                description = "Zapnul jsi vanish"
            })
            SetEntityVisible(PlayerPedId(), false, false)
            SetEntityAlpha(PlayerPedId(), 150)
            CreateThread(function()
                while vanished do
                    Wait(0)
                    SetEntityLocallyVisible(PlayerPedId())
                end
            end)
        end
        TriggerServerEvent('jtm_adminmenu:commandLog', "vanish", vanished)
    end
end, false)

RegisterCommand('tpm', function()
    if LocalPlayer.state.group ~= "user" and LocalPlayer.state.group ~= "trial" then
        local WaypointHandle = GetFirstBlipInfoId(8)
        if WaypointHandle == 0 then return end
        local waypointCoords = GetBlipInfoIdCoord(WaypointHandle)
        DoScreenFadeOut(500)
        while IsScreenFadingOut() do Wait(10) end
        for height = 1, 1000 do
            SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)

            local foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, height + 0.0)

            if foundGround then
                SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)
                TriggerServerEvent('jtm_adminmenu:coordsLog', "tpm", nil, waypointCoords.x, waypointCoords.y,
                    height + 0.0)

                break
            end

            Citizen.Wait(5)
        end
        DoScreenFadeIn(500)
    end
end, false)

RegisterCommand('spectate', function(s, args)
    if LocalPlayer.state.group ~= 'user' then
        TriggerServerEvent('jtm_adminmenu:startSpectate', args[1])
    end
end, false)

RegisterCommand('kick', function(s, args)
    if LocalPlayer.state.group ~= "user" and LocalPlayer.state.group ~= "trial" then
        TriggerServerEvent('jtm_adminmenu:kickPlayer', args[1], args[2])
    end
end, false) --jtm_adminmenu
local veh = nil

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(1000) end
    Wait(5000)
    while true do
        if LocalPlayer.state.group ~= nil and LocalPlayer.state.group ~= 'user' and LocalPlayer.state.group ~= "trial" then
            if veh == nil then
                Wait(2000)
            else
                if DoesEntityExist(veh) then
                    local coords = GetEntityCoords(veh)
                    if #(coords - GetEntityCoords(PlayerPedId())) < 10.0 then
                        exports['core']:DrawM3Text(coords.x, coords.y, coords.z + 0.6,
                            'Model: ' .. GetLabelText(GetDisplayNameFromVehicleModel(GetEntityModel(veh))), '0.035')
                        exports['core']:DrawM3Text(coords.x, coords.y, coords.z + 0.5,
                            'Plate: ' .. GetVehicleNumberPlateText(veh), '0.035')
                        exports['core']:DrawM3Text(coords.x, coords.y, coords.z + 0.4,
                            'Fuel: ' .. GetVehicleFuelLevel(veh), '0.035')
                        exports['core']:DrawM3Text(coords.x, coords.y, coords.z + 0.3,
                            'Engine Health: ' .. GetVehicleEngineHealth(veh), '0.035')
                        exports['core']:DrawM3Text(coords.x, coords.y, coords.z + 0.2,
                            'Body Health: ' .. GetVehicleBodyHealth(veh), '0.035')
                        Wait(0)
                    else
                        Wait(500)
                    end
                else
                    Wait(1000)
                end
            end
        elseif LocalPlayer.state.group == 'user' then
            break
        else
            Wait(1000)
        end
    end
end)

local function OpenSelectVehicleMenu()
    lib.registerContext({
        id = 'admin_select_vehicle',
        title = 'Výběr vozidla',
        menu = 'admin_vehicles',
        options = {
            {
                title = 'Vybrat nejblížší vozidlo',
                icon = 'car',
                onSelect = function()
                    local dst
                    veh, dst = ESX.Game.GetClosestVehicle()
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "scanvehicle", GetVehicleNumberPlateText(veh))
                    end
                    Wait(10)
                    OpenVehiclesMenu()
                end
            },
            {
                title = 'Vybrat aktuální vozidlo',
                icon = 'car-side',
                onSelect = function()
                    veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "scanvehicle", GetVehicleNumberPlateText(veh))
                    end
                    Wait(10)
                    OpenVehiclesMenu()
                end
            },
            {
                title = 'Vybrat minulé vozidlo',
                icon = 'clock-rotate-left',
                onSelect = function()
                    veh = GetVehiclePedIsIn(PlayerPedId(), true)
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "scanvehicle", GetVehicleNumberPlateText(veh))
                    end
                    Wait(10)
                    OpenVehiclesMenu()
                end
            },
            {
                title = 'Odznačit vozidlo',
                icon = 'xmark',
                onSelect = function()
                    veh = nil
                    Wait(10)
                    OpenVehiclesMenu()
                end
            }
        }
    })
    lib.showContext('admin_select_vehicle')
end

function OpenVehiclesMenu()
    local vehicleInfo = {}
    if veh ~= nil and DoesEntityExist(veh) then
        vehicleInfo = {
            { label = 'SPZ',              value = GetVehicleNumberPlateText(veh) },
            { label = 'Model',            value = GetLabelText(GetDisplayNameFromVehicleModel(GetEntityModel(veh))) },
            { label = 'Palivo',           value = math.floor(GetVehicleFuelLevel(veh)) .. '%' },
            { label = 'Health motoru',    value = math.floor(GetVehicleEngineHealth(veh)) },
            { label = 'Health karoserie', value = math.floor(GetVehicleBodyHealth(veh)) }
        }
    end

    lib.registerContext({
        id = 'admin_vehicles',
        title = 'ADMIN MENU - Vozidla',
        menu = 'admin_main',
        options = {
            {
                title = 'Vybrat vozidlo',
                icon = 'hand-pointer',
                arrow = true,
                metadata = veh ~= nil and DoesEntityExist(veh) and vehicleInfo or
                    { { label = 'Stav', value = 'Žádné vozidlo nevybráno' } },
                onSelect = function()
                    OpenSelectVehicleMenu()
                end
            },
            {
                title = 'Opravit vozidlo',
                icon = 'wrench',
                disabled = veh == nil or not DoesEntityExist(veh),
                onSelect = function()
                    SetVehicleFixed(veh)
                    lib.callback.await("ac:allowToFix", false, NetworkGetNetworkIdFromEntity(veh))
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "repairvehicle", GetVehicleNumberPlateText(veh))
                    end
                end
            },
            {
                title = 'Dát vozidlo zpět na kola',
                icon = 'rotate',
                disabled = veh == nil or not DoesEntityExist(veh),
                onSelect = function()
                    SetVehicleOnGroundProperly(veh)
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "flipvehicle", GetVehicleNumberPlateText(veh))
                    end
                end
            },
            {
                title = 'Teleportovat se na vozidlo',
                icon = 'angle-right',
                disabled = veh == nil or not DoesEntityExist(veh),
                onSelect = function()
                    local coords = GetEntityCoords(veh)
                    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
                end
            },
            {
                title = 'Teleportovat se do vozidla',
                icon = 'right-to-bracket',
                disabled = veh == nil or not DoesEntityExist(veh),
                onSelect = function()
                    local coords = GetEntityCoords(veh)
                    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
                    Wait(10)
                    TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
                end
            },
            {
                title = 'Smazat vozidlo',
                icon = 'trash',
                disabled = veh == nil or not DoesEntityExist(veh),
                onSelect = function()
                    if DoesEntityExist(veh) then
                        TriggerServerEvent('jtm_adminmenu:vehiclelog', "deletevehicle", GetVehicleNumberPlateText(veh))
                    end
                    Wait(50)
                    ESX.Game.DeleteVehicle(veh)
                    veh = nil
                end
            }
        }
    })
    lib.showContext('admin_vehicles')
end

local function OpenPlayersMenu()
    lib.registerContext({
        id = 'admin_players',
        title = 'ADMIN MENU',
        menu = 'admin_main',
        options = {
            {
                title = 'Ban',
                icon = 'gavel',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče',                    required = true },
                        { type = 'input',  label = 'Zadej dobu trvání (0 = permanent)', description = "h = hodiny; d = dny; mo = měsíce", required = true },
                        { type = 'input',  label = 'Důvod',                             required = true }
                    })
                    if input ~= nil and input[1] ~= nil and input[2] ~= nil and input[3] ~= nil then
                        ExecuteCommand('ban ' .. input[1] .. " " .. input[2] .. " " .. input[3])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Kick',
                icon = 'right-from-bracket',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true },
                        { type = 'input',  label = 'Důvod',          required = true }
                    })
                    if input ~= nil and input[1] ~= nil and input[2] ~= nil then
                        TriggerServerEvent('jtm_adminmenu:kickPlayer', input[1], input[2])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Spectate',
                icon = 'eye',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        TriggerServerEvent('jtm_adminmenu:startSpectate', input[1])
                        lib.hideContext()
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Goto',
                icon = 'person-walking-arrow-right',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('goto ' .. input[1])
                        TriggerServerEvent('jtm_adminmenu:coordsLog', "goto", input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Bring',
                icon = 'person-walking-arrow-loop-left',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('bring ' .. input[1])
                        TriggerServerEvent('jtm_adminmenu:coordsLog', "bring", input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Pedmenu',
                icon = 'user-gear',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('pedmenu ' .. input[1])
                        TriggerServerEvent('jtm_adminmenu:simplelog', "pedmenu", input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Heal',
                icon = 'heart',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('heal ' .. input[1])
                        TriggerServerEvent('jtm_adminmenu:simplelog', "heal", input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Revive',
                icon = 'heart-pulse',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('revive ' .. input[1])
                        TriggerServerEvent('jtm_adminmenu:simplelog', "revive", input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'DM',
                icon = 'message',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true },
                        { type = 'input',  label = 'Zpráva',         required = true }
                    })
                    if input ~= nil and input[1] ~= nil and input[2] ~= nil then
                        ExecuteCommand('msg ' .. input[1] .. ' ' .. input[2])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Screenshot',
                icon = 'camera',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'Zadej ID hráče', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('screenshot ' .. input[1])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            }
        }
    })
    lib.showContext('admin_players')
end

local function OpenSelfMenu()
    lib.registerContext({
        id = 'admin_self',
        title = 'ADMIN MENU',
        menu = 'admin_main',
        options = {
            {
                title = 'Noclip',
                icon = 'ghost',
                onSelect = function()
                    ExecuteCommand('noclip')
                end
            },
            {
                title = 'Users',
                icon = 'users',
                onSelect = function()
                    ExecuteCommand('users')
                end
            },
            {
                title = 'Revive',
                icon = 'heart-pulse',
                onSelect = function()
                    ExecuteCommand('revive ' .. GetPlayerServerId(PlayerId()))
                end
            },
            {
                title = 'Heal',
                icon = 'heart',
                onSelect = function()
                    ExecuteCommand('heal ' .. GetPlayerServerId(PlayerId()))
                end
            },
            {
                title = 'Vanish',
                icon = 'eye-slash',
                onSelect = function()
                    ExecuteCommand('vanish')
                end
            },
            {
                title = 'Pedmenu',
                icon = 'user-gear',
                onSelect = function()
                    ExecuteCommand('pedmenu ' .. GetPlayerServerId(PlayerId()))
                end
            },
            {
                title = 'Teleportovat se na coordy',
                icon = 'location-dot',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'number', label = 'X', required = true },
                        { type = 'number', label = 'Y', required = true },
                        { type = 'number', label = 'Z', required = true }
                    })
                    if input ~= nil and input[1] ~= nil and input[2] ~= nil and input[3] ~= nil then
                        SetEntityCoords(PlayerPedId(), input[1], input[2], input[3])
                        TriggerServerEvent('jtm_adminmenu:coordsLog', "tpc", nil, input[1], input[2], input[3])
                    else
                        exports['core']:showAlert('Nezadal jsi všechny hodnoty', 'red', '7500')
                    end
                end
            },
            {
                title = 'Teleportovat se na waypoint',
                icon = 'map-pin',
                onSelect = function()
                    local WaypointHandle = GetFirstBlipInfoId(8)
                    local waypointCoords = GetBlipInfoIdCoord(WaypointHandle)
                    for height = 1, 1000 do
                        SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)

                        local foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, height + 0.0)

                        if foundGround then
                            SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)
                            TriggerServerEvent('jtm_adminmenu:coordsLog', "tpm", nil, waypointCoords.x, waypointCoords.y,
                                height + 0.0)
                            break
                        end

                        Citizen.Wait(5)
                    end
                end
            }
        }
    })
    lib.showContext('admin_self')
end

function OpenActivePlayers()
    local players = lib.callback.await("adminmenu:getOnlinePlayers", false)
    local options = {}

    for k, v in pairs(players) do
        table.insert(options, {
            title = v.info.charname .. " [" .. v.id .. "]",
            icon = 'fa-solid fa-user',
            colorScheme = (v.group ~= "user" and "blue" or nil),
            progress = (v.group ~= "user" and 100 or nil),
            onSelect = function()
                OpenPlayerActionsMenu(v)
            end
        })
    end

    lib.registerContext({
        id = 'onlineplayers',
        title = "Online hráči",
        menu = "admin_main",
        options = options
    })

    lib.showContext('onlineplayers')
end

function OpenPlayerActionsMenu(playerData)
    lib.registerContext({
        id = 'player_actions',
        title = playerData.info.charname .. " [" .. playerData.id .. "]",
        menu = 'onlineplayers',
        options = {
            {
                title = 'Ban',
                icon = 'gavel',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'input', label = 'Zadej dobu trvání (0 = permanent)', description = "h = hodiny; d = dny; mo = měsíce", required = true },
                        { type = 'input', label = 'Důvod',                             required = true }
                    })
                    if input ~= nil and input[1] ~= nil and input[2] ~= nil then
                        lib.callback('adminmenu:banPlayer', false, function()
                            lib.notify({
                                description = 'Hráč byl úspěšně zabanován',
                                type = 'success'
                            })
                        end, playerData.id, input[1], input[2])
                    else
                        lib.notify({
                            description = 'Nezadal jsi všechny hodnoty',
                            type = 'error'
                        })
                    end
                end
            },
            {
                title = 'Kick',
                icon = 'right-from-bracket',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'input', label = 'Důvod', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        TriggerServerEvent('jtm_adminmenu:kickPlayer', playerData.id, input[1])
                        lib.notify({
                            description = 'Hráč byl vykopnut',
                            type = 'success'
                        })
                    else
                        lib.notify({
                            description = 'Nezadal jsi všechny hodnoty',
                            type = 'error'
                        })
                    end
                end
            },
            {
                title = 'Spectate',
                icon = 'eye',
                onSelect = function()
                    TriggerServerEvent('jtm_adminmenu:startSpectate', playerData.id)
                    lib.hideContext()
                end
            },
            {
                title = 'Goto',
                icon = 'person-walking-arrow-right',
                onSelect = function()
                    ExecuteCommand('goto ' .. playerData.id)
                    TriggerServerEvent('jtm_adminmenu:coordsLog', "goto", playerData.id)
                    lib.notify({
                        description = 'Teleportoval jsi se k hráči',
                        type = 'inform'
                    })
                end
            },
            {
                title = 'Bring',
                icon = 'person-walking-arrow-loop-left',
                onSelect = function()
                    ExecuteCommand('bring ' .. playerData.id)
                    TriggerServerEvent('jtm_adminmenu:coordsLog', "bring", playerData.id)
                    lib.notify({
                        description = 'Hráč byl přitažen k tobě',
                        type = 'inform'
                    })
                end
            },
            {
                title = 'Pedmenu',
                icon = 'user-gear',
                onSelect = function()
                    ExecuteCommand('pedmenu ' .. playerData.id)
                    TriggerServerEvent('jtm_adminmenu:simplelog', "pedmenu", playerData.id)
                end
            },
            {
                title = 'Heal',
                icon = 'heart',
                onSelect = function()
                    ExecuteCommand('heal ' .. playerData.id)
                    TriggerServerEvent('jtm_adminmenu:simplelog', "heal", playerData.id)
                    lib.notify({
                        description = 'Hráč byl vyléčen',
                        type = 'success'
                    })
                end
            },
            {
                title = 'Revive',
                icon = 'heart-pulse',
                onSelect = function()
                    ExecuteCommand('revive ' .. playerData.id)
                    TriggerServerEvent('jtm_adminmenu:simplelog', "revive", playerData.id)
                    lib.notify({
                        description = 'Hráč byl oživen',
                        type = 'success'
                    })
                end
            },
            {
                title = 'DM',
                icon = 'message',
                onSelect = function()
                    local input = lib.inputDialog('Zadej informace', {
                        { type = 'input', label = 'Zpráva', required = true }
                    })
                    if input ~= nil and input[1] ~= nil then
                        ExecuteCommand('msg ' .. playerData.id .. ' ' .. input[1])
                        lib.notify({
                            description = 'Zpráva byla odeslána',
                            type = 'success'
                        })
                    else
                        lib.notify({
                            description = 'Nezadal jsi zprávu',
                            type = 'error'
                        })
                    end
                end
            },
            {
                title = 'Screenshot',
                icon = 'camera',
                onSelect = function()
                    ExecuteCommand('screenshot ' .. playerData.id)
                    lib.notify({
                        description = 'Screenshot byl pořízen',
                        type = 'success'
                    })
                end
            },
            {
                title = '',
                readOnly = true
            },
            {
                title = 'Informace o hráči',
                icon = 'circle-info',
                onSelect = function()
                    OpenPlayerInfoMenu(playerData)
                end
            }
        }
    })
    lib.showContext('player_actions')
end

function OpenPlayerInfoMenu(playerData)
    lib.registerContext({
        id = 'player_info',
        title = "Informace - " .. playerData.info.charname,
        menu = 'player_actions',
        options = {
            {
                title = 'ID: ' .. playerData.id,
                icon = 'hashtag',
                readOnly = true
            },
            {
                title = 'Jméno: ' .. playerData.info.charname,
                icon = 'user',
                readOnly = true
            },
            {
                title = 'Skupina: ' .. (playerData.group or 'user'),
                icon = 'shield-halved',
                readOnly = true,
                colorScheme = (playerData.group ~= "user" and "blue" or nil)
            },
            {
                title = 'Steam: ' .. (playerData.info.steam or 'N/A'),
                icon = 'brands fa-steam',
                readOnly = true
            },
            {
                title = 'License: ' .. (playerData.info.license or 'N/A'),
                icon = 'id-card',
                readOnly = true
            },
            {
                title = 'Discord: ' .. (playerData.info.discord or 'N/A'),
                icon = 'brands fa-discord',
                readOnly = true
            },
            {
                title = 'IP: ' .. (playerData.info.ip or 'N/A'),
                icon = 'network-wired',
                readOnly = true
            }
        }
    })
    lib.showContext('player_info')
end

local function unixToTime(ts, offsetSeconds)
    if ts > 1e12 then ts = math.floor(ts / 1000) end
    ts = math.floor(ts)
    offsetSeconds = offsetSeconds or 0

    local daySec = (ts + offsetSeconds) % 86400
    if daySec < 0 then daySec = daySec + 86400 end

    local h = math.floor(daySec / 3600)
    local m = math.floor((daySec % 3600) / 60)
    local s = daySec % 60

    return string.format("%02d:%02d:%02d", h, m, s), h, m, s
end

local function openReports()
    local reports = lib.callback.await("adminmenu:reportsys:getReports", false)
    local options = {}

    for k, v in pairs(reports) do
        table.insert(options, {
            title = v.name .. " [" .. v.id .. "] - " .. exports.core:timestampToDate(v.createTime),
            icon = 'fa-solid fa-exclamation',
            onSelect = function()
                local options2 = {
                    {
                        title = "Jméno hráče: " .. v.name .. " [" .. v.id .. "]",
                        icon = 'fa-solid fa-arrow-up-a-z',
                        readOnly = true
                    },
                    {
                        title = "Čas vytvoření: " .. exports.core:timestampToDate(v.createTime),
                        icon = 'fa-solid fa-clock',
                        readOnly = true
                    },
                    {
                        title = "Uzavřít",
                        icon = 'fa-solid fa-lock',
                        onSelect = function()
                            ExecuteCommand("report close " .. v.id)
                        end
                    },
                    {
                        title = "",
                        icon = '',
                        readOnly = true
                    }
                }

                for _, m in ipairs(v.conversation) do
                    if m.admin then
                        table.insert(options2, {
                            title = "(" .. unixToTime(m.time) .. ") " .. m.name .. " - " .. m.text,
                            icon = 'fa-solid fa-circle-user',
                            progress = 100,
                            colorScheme = "red",
                            readOnly = true
                        })
                    else
                        table.insert(options2, {
                            title = "(" .. unixToTime(m.time) .. ") " .. m.name .. " - " .. m.text,
                            icon = 'fa-solid fa-user',
                            readOnly = true
                        })
                    end
                end

                lib.registerContext({
                    id = 'report' .. k,
                    menu = "reports",
                    title = "Report - " .. v.name .. " [" .. v.id .. "]",
                    options = options2
                })
                lib.showContext('report' .. k)
            end
        })
    end

    if #options == 0 then
        table.insert(options, {
            title = "Žádné reporty nejsou nyní aktivní",
            icon = 'fa-solid fa-x',
            readOnly = true
        })
    end

    lib.registerContext({
        id = 'reports',
        menu = "admin_main",
        title = "List reportů",
        options = options
    })
    lib.showContext('reports')
end

RegisterCommand('reports', openReports, false)


function OpenAdminMenu()
    lib.registerContext({
        id = 'admin_main',
        title = 'ADMIN MENU',
        options = {
            {
                title = 'Online hráči',
                icon = 'users',
                arrow = true,
                onSelect = function()
                    OpenActivePlayers()
                end
            },
            {
                title = 'Hráč',
                icon = 'user',
                arrow = true,
                onSelect = function()
                    OpenPlayersMenu()
                end
            },
            {
                title = 'Interakce',
                icon = 'hand',
                arrow = true,
                onSelect = function()
                    OpenSelfMenu()
                end
            },
            {
                title = 'Vozidla',
                icon = 'car',
                arrow = true,
                onSelect = function()
                    OpenVehiclesMenu()
                end
            },
            {
                title = 'Reporty',
                icon = 'clipboard',
                arrow = true,
                onSelect = function()
                    openReports()
                end
            },
            {
                title = 'Ban List',
                icon = 'ban',
                arrow = true,
                onSelect = function()
                    ExecuteCommand('banlist')
                end
            },
        }
    })
    lib.showContext('admin_main')
end

RegisterCommand('admin', function()
    if LocalPlayer.state.group ~= 'user' then
        OpenAdminMenu()
    end
end, false)

exports.l:createNewMapping({
    cmd = 'admin',
    type = 'ADMIN',
    action = 'Otevření admin menu',
    key = ''
})

function openUserHistory(v)
    local options = {}
    local history = lib.callback.await("adminmenu:getUserHistory", false, v.license)

    if next(history) ~= nil then
        for k, e in pairs(history) do
            table.insert(options, {
                title = e.reason .. " - Admin: " .. e.admin,
                icon = 'fa-solid fa-ban',
                colorScheme = e.revoked and "green" or "red",
                progress = 100,
                onSelect = function()
                    banInfo(e, nil, nil, nil, false, true, v.charname)
                end
            })
        end
    else
        table.insert(options, {
            title = "Tento hráč nemá žádné bany",
            icon = 'fa-solid fa-x',
            readOnly = true
        })
    end

    lib.registerContext({
        id = 'userhistory',
        menu = 'userinfo' .. v.charname,
        title = "Historie banů - " .. v.charname,
        options = options
    })

    lib.showContext('userhistory')
end

function openUser(v)
    local options = {
        {
            title = "Jméno: " .. v.charname,
            icon = 'fa-solid fa-user',
            readOnly = true
        },
        {
            title = "Steam HEX: " .. (v.steam or "Žádný"),
            icon = 'fa-brands fa-steam',
            readOnly = true
        },
        {
            title = "License: " .. (v.license or "Žádná"),
            icon = 'fa-solid fa-id-card',
            readOnly = true
        },
        {
            title = "Discord ID: " .. (v.discord or "Žádné"),
            icon = 'fa-brands fa-discord',
            readOnly = true
        },
        {
            title = "XBL ID: " .. (v.xbl or "Žádné"),
            icon = 'fa-brands fa-xbox',
            readOnly = true
        },
        {
            title = "Live ID: " .. (v.live or "Žádné"),
            icon = 'fa-solid fa-globe',
            readOnly = true
        },
        {
            title = "IP Adresa: " .. (v.ip or "Žádná"),
            icon = 'fa-solid fa-network-wired',
            readOnly = true
        },
        {
            title = "Zabanovaný: " .. (v.banned and "Ano" or "Ne"),
            icon = 'fa-solid fa-ban',
            colorScheme = (v.banned and "red" or "green"),
            progress = 100,
            readOnly = true
        },
        {
            title = "",
            readOnly = true
        },
        {
            title = "Otevřít historii banů",
            icon = 'fa-solid fa-clock-rotate-left',
            onSelect = function()
                openUserHistory(v)
            end
        },
        {
            title = "Zabanovat hráče",
            icon = 'fa-solid fa-ban',
            disabled = v.banned,
            onSelect = function()
                local input = lib.inputDialog('Zadej informace', {
                    { type = 'input', label = 'Zadej dobu trvání (0 = permanent)', description = "h = hodiny; d = dny; mo = měsíce", required = true },
                    { type = 'input', label = 'Důvod',                             required = true }
                })
                if input ~= nil and next(input) ~= nil and input[1] ~= nil then
                    ExecuteCommand('offlineban ' .. v.license .. " " .. input[1] .. " " .. input[2])
                end
            end
        },
    }
    lib.registerContext({
        id = 'userinfo' .. v.charname,
        title = "Rejstřík hráčů - " .. v.charname,
        menu = "userinfo",
        options = options
    })

    lib.showContext('userinfo' .. v.charname)
end

function userInfo()
    local options = {}
    local users = lib.callback.await("adminmenu:getUserInfo", false)
    for k, v in pairs(users) do
        table.insert(options, {
            title = v.charname,
            icon = 'fa-solid fa-user',
            onSelect = function()
                openUser(v)
            end
        })
    end
    lib.registerContext({
        id = 'userinfo',
        title = "Rejstřík hráčů",
        menu = "banlist",
        showSearch = true,
        options = options
    })

    lib.showContext('userinfo')
end

function banHistory(bans, banhistory, search)
    local options2 = {}
    if next(banhistory) ~= nil then
        for k, v in pairs(banhistory) do
            for l, m in pairs(v) do
                table.insert(options2,
                    {
                        title = m.charname .. " - " .. m.reason,
                        icon = 'fa-solid fa-user-slash',
                        onSelect = function()
                            banInfo(m, bans, banhistory, search, true)
                        end
                    }
                )
            end
        end
    else
        table.insert(options2, {
            title = "Žádné bany",
            icon = 'fa-solid fa-circle-xmark',
            readOnly = true
        })
    end
    lib.registerContext({
        id = 'banhistory',
        menu = "banlist",
        showSearch = true,
        title = "Historie Banů",
        options = options2
    })
    lib.showContext('banhistory')
end

function banInfo(info, bans, banhistory, search, inhistory, userhistory, charname)
    local options2 = {
        {
            title = "Jméno: " .. (info.charname or "Žádné"),
            icon = 'fa-solid fa-user',
            readOnly = true
        },
        {
            title = "Důvod: " .. (info.reason or "Žádný"),
            icon = 'fa-solid fa-file-circle-exclamation',
            readOnly = true
        },
        {
            title = "Od data: " .. exports.core:timestampToDate(info.bandate),
            icon = 'fa-solid fa-calendar-day',
            readOnly = true
        },
        {
            title = "Do data: " .. (info.todate ~= nil and exports.core:timestampToDate(info.todate) or "Permanentní"),
            icon = 'fa-solid fa-calendar-check',
            readOnly = true
        },
        {
            title = "Zabanoval: " .. (info.admin or "Nikdo"),
            icon = 'fa-solid fa-user-shield',
            readOnly = true
        },
        {
            title = "Steam HEX: " .. (info.steam or "Žádný"),
            icon = 'fa-brands fa-steam',
            readOnly = true
        },
        {
            title = "License: " .. (info.license or "Žádná"),
            icon = 'fa-solid fa-id-card',
            readOnly = true
        },
        {
            title = "Discord ID: " .. (info.discord or "Žádné"),
            icon = 'fa-brands fa-discord',
            readOnly = true
        },
        {
            title = "XBL ID: " .. (info.xbl or "Žádné"),
            icon = 'fa-brands fa-xbox',
            readOnly = true
        },
        {
            title = "Live ID: " .. (info.live or "Žádné"),
            icon = 'fa-solid fa-globe',
            readOnly = true
        },
        {
            title = "IP Adresa: " .. (info.ip or "Žádná"),
            icon = 'fa-solid fa-network-wired',
            readOnly = true
        },
        {
            title = "Zrušen/Vypršel: " .. (info.revoked == true and "Ano" or "Ne"),
            icon = 'fa-solid fa-ban',
            readOnly = true,
            colorScheme = (info.revoked == true and "green" or "red"),
            progress = 100
        }
    }
    if not info.revoked then
        table.insert(options2, {
            title = "",
            readOnly = true
        })
        table.insert(options2, {
            title = "Odbanovat",
            icon = 'fa-solid fa-unlock',
            onSelect = function()
                ExecuteCommand("unban " .. info.license)
            end
        })
    else
        if info.unbanned ~= nil then
            table.insert(options2, {
                title = "Odbanoval: " .. info.unbanned,
                icon = 'fa-solid fa-user-check',
                readOnly = true
            })
        end
    end
    if not userhistory then
        if not inhistory then
            lib.registerContext({
                id = 'baninfo',
                menu = "banhistory",
                title = "Informace o Banu - " .. info.charname,
                options = options2
            })
            lib.showContext('baninfo')
        else
            lib.registerContext({
                id = 'baninfo',
                menu = "banhistory",
                title = "Informace o Banu - " .. info.charname,
                options = options2
            })
            lib.showContext('baninfo')
        end
    else
        lib.registerContext({
            id = 'baninfo',
            menu = "userhistory",
            title = "Informace o Banu - " .. info.charname,
            options = options2
        })
        lib.showContext('baninfo')
    end
end

function openActiveBans(bans, banhistory, search)
    local options = {}
    if next(bans) ~= nil then
        for k, v in pairs(bans) do
            for l, m in pairs(v) do
                table.insert(options, {
                    title = m.charname .. " - " .. m.reason,
                    icon = 'fa-solid fa-user-slash',
                    onSelect = function()
                        banInfo(m, bans, banhistory, search, false)
                    end
                })
            end
        end
    else
        table.insert(options, {
            title = "Žádné aktivní bany",
            icon = 'fa-solid fa-circle-xmark',
            readOnly = true
        })
    end

    lib.registerContext({
        id = 'banlistactive',
        title = "Aktivní bany",
        showSearch = true,
        menu = "banlist",
        options = options
    })
    lib.showContext('banlistactive')
end

function openBanList(bans, banhistory, search)
    if not search then
        local options = {
            {
                title = "Rejstřík hráčů",
                icon = 'fa-solid fa-user',
                onSelect = function()
                    userInfo()
                end
            },
            {
                title = "Historie banů",
                icon = 'fa-solid fa-clock-rotate-left',
                onSelect = function()
                    banHistory(bans, banhistory, search)
                end
            },
            {
                title = "Aktivní bany",
                icon = 'fa-solid fa-ban',
                onSelect = function()
                    openActiveBans(bans, banhistory, search)
                end
            }
        }

        lib.registerContext({
            id = 'banlist',
            title = "Ban Systém",
            menu = "admin_main",
            options = options
        })
        lib.showContext('banlist')
    else
        local options = {}
        local charname = ""

        for k, v in pairs(banhistory) do
            table.insert(options, {
                title = v.charname .. " - " .. v.reason,
                icon = 'fa-solid fa-user-slash',
                onSelect = function()
                    banInfo(v, bans, banhistory, search)
                end
            })
            charname = v.charname
        end

        lib.registerContext({
            id = 'banlistsearch',
            title = "Historie Banů - " .. charname,
            options = options
        })
        lib.showContext('banlistsearch')
    end
end

lib.callback.register("adminmenu:openBanList", openBanList)

local dontshow = {}

RegisterNetEvent('adminmenu:dontshow', function(id)
    if dontshow[id] ~= nil then
        dontshow[id] = nil
        return
    end
    dontshow[id] = true
end)

local isPlayerIdsEnabled = false
local playerGamerTags = {}
local fivemGamerTagCompsEnum = {
    GamerName = 0,
    CrewTag = 1,
    HealthArmour = 2,
    BigText = 3,
    AudioIcon = 4,
    UsingMenu = 5,
    PassiveMode = 6,
    WantedStars = 7,
    Driver = 8,
    CoDriver = 9,
    Tagged = 12,
    GamerNameNearby = 13,
    Arrow = 14,
    Packages = 15,
    InvIfPedIsFollowing = 16,
    RankText = 17,
    Typing = 18
}

local function cleanAllGamerTags()
    for _, v in pairs(playerGamerTags) do
        if IsMpGamerTagActive(v.gamerTag) then
            RemoveMpGamerTag(v.gamerTag)
        end
    end
    playerGamerTags = {}
end

local function setGamerTagFivem(targetTag, pid)
    SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.GamerName, 1)

    SetMpGamerTagHealthBarColor(targetTag, 129)
    SetMpGamerTagAlpha(targetTag, fivemGamerTagCompsEnum.HealthArmour, 255)
    SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.HealthArmour, 1)

    SetMpGamerTagAlpha(targetTag, fivemGamerTagCompsEnum.AudioIcon, 255)
    if NetworkIsPlayerTalking(pid) then
        SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.AudioIcon, true)
        SetMpGamerTagColour(targetTag, fivemGamerTagCompsEnum.AudioIcon, 12)
        SetMpGamerTagColour(targetTag, fivemGamerTagCompsEnum.GamerName, 12)
    else
        SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.AudioIcon, false)
        SetMpGamerTagColour(targetTag, fivemGamerTagCompsEnum.AudioIcon, 0)
        SetMpGamerTagColour(targetTag, fivemGamerTagCompsEnum.GamerName, 0)
    end
end

local function clearGamerTagFivem(targetTag)
    SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.GamerName, 0)
    SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.HealthArmour, 0)
    SetMpGamerTagVisibility(targetTag, fivemGamerTagCompsEnum.AudioIcon, 0)
end

local function showGamerTags()
    local curCoords = GetEntityCoords(PlayerPedId())
    local allActivePlayers = GetActivePlayers()

    for _, pid in ipairs(allActivePlayers) do
        if dontshow[GetPlayerServerId(pid)] == nil then
            local targetPed = GetPlayerPed(pid)

            if
                not playerGamerTags[pid]
                or playerGamerTags[pid].ped ~= targetPed
                or not IsMpGamerTagActive(playerGamerTags[pid].gamerTag)
            then
                local playerName = string.sub(GetPlayerName(pid) or "unknown", 1, 75)
                local playerStr = '[' .. GetPlayerServerId(pid) .. ']' .. ' ' .. playerName
                playerGamerTags[pid] = {
                    gamerTag = CreateFakeMpGamerTag(targetPed, playerStr, false, false, 0),
                    ped = targetPed
                }
            end
            local targetTag = playerGamerTags[pid].gamerTag

            local targetPedCoords = GetEntityCoords(targetPed)
            if #(targetPedCoords - curCoords) <= 400 then
                setGamerTagFivem(targetTag, pid)
            else
                clearGamerTagFivem(targetTag)
            end
        else
            if playerGamerTags[pid] ~= nil then
                local targetTag = playerGamerTags[pid].gamerTag
                clearGamerTagFivem(targetTag)
            end
        end
    end
end

local function createGamerTagThread()
    CreateThread(function()
        while isPlayerIdsEnabled do
            showGamerTags()
            Wait(250)
        end

        cleanAllGamerTags()
    end)
end

function toggleShowPlayerIDs(enabled)
    isPlayerIdsEnabled = enabled
    if isPlayerIdsEnabled then
        createGamerTagThread()
    end
end

function toggleIDs()
    isPlayerIdsEnabled = not isPlayerIdsEnabled
    toggleShowPlayerIDs(isPlayerIdsEnabled)
end

RegisterCommand('users', function()
    if LocalPlayer.state.group ~= "user" then
        isPlayerIdsEnabled = not isPlayerIdsEnabled
        toggleShowPlayerIDs(isPlayerIdsEnabled)
    end
end, false)

exports.l:createNewMapping({
    cmd = 'users',
    type = 'ADMIN',
    action = 'Zobrazení ID',
    key = ''
})
 --jtm_adminmenu
=== PAYLOAD ===	local config = {
    controls = {
        openKey = 243,    -- F2
        goUp = 85,        -- Q
        goDown = 38,      -- E
        turnLeft = 34,    -- A
        turnRight = 35,   -- D
        goForward = 32,   -- S
        goBackward = 33,  -- W
        changeSpeed = 21, -- SHIFT
        camMode = 74,     -- H
    },

    speed = {
        { label = "Hodně pomalu",  speed = 0 },
        { label = "Pomalu",        speed = 0.5 },
        { label = "Normálně",      speed = 2 },
        { label = "Rychle",        speed = 4 },
        { label = "Více rychle",   speed = 6 },
        { label = "Hodně rychle",  speed = 10 },
        { label = "Nejvíc rychle", speed = 20 },
        { label = "Flash",         speed = 25 }
    },
}

local index = 1
local noclipActive = false
local noclipEntity
local currentSpeed = config.speed[index].speed

function DisableControls()
    DisableControlAction(0, 30, true)
    DisableControlAction(0, 31, true)
    DisableControlAction(0, 32, true)
    DisableControlAction(0, 33, true)
    DisableControlAction(0, 34, true)
    DisableControlAction(0, 35, true)
    DisableControlAction(0, 266, true)
    DisableControlAction(0, 267, true)
    DisableControlAction(0, 268, true)
    DisableControlAction(0, 269, true)
    DisableControlAction(0, 44, true)
    DisableControlAction(0, 20, true)
    DisableControlAction(0, 74, true)
end

RegisterCommand('noclip', function()
    if LocalPlayer.state.group ~= 'user' then
        noclipActive = not noclipActive
        TriggerServerEvent('jtm_adminmenu:commandLog', "noclip", noclipActive)
        noclip()

        if exports.baseevents:GetVehAct('inVehicle') then
            noclipEntity = GetVehiclePedIsIn(PlayerPedId(), false)
        else
            noclipEntity = PlayerPedId()
        end

        SetEntityCollision(noclipEntity, not noclipActive, not noclipActive)
        FreezeEntityPosition(noclipEntity, noclipActive)
        SetEntityInvincible(noclipEntity, noclipActive)
        SetEntityLocallyVisible(noclipEntity)
        if IsEntityVisible(noclipEntity) and noclipActive then
            SetEntityVisible(noclipEntity, false, false)
            SetEntityAlpha(noclipEntity, 150)
        else
            SetEntityVisible(noclipEntity, true, false)
            ResetEntityAlpha(noclipEntity)
        end
    end
end, false)

exports.l:createNewMapping({
    cmd = 'noclip',
    type = 'ADMIN',
    action = 'Noclip',
    key = ''
})

function noclip()
    local lastIndex = nil

    CreateThread(function()
        while noclipActive do
            Wait(100)
            if index ~= lastIndex then
                lastIndex = index
                exports.jtm_instrbuttons:updateTextUI({
                    { label = "Vypnout Noclip",                                 key = ";" },
                    { label = "Nahoru",                                         key = "Q" },
                    { label = "Dolů",                                           key = "E" },
                    { label = "Dopředu",                                        key = "W" },
                    { label = "Dozádu",                                         key = "S" },
                    { label = "Rychlost (" .. config.speed[index].label .. ")", key = "SHIFT" },
                })
            end
        end
        exports.jtm_instrbuttons:hideTextUI()
    end)
    CreateThread(function()
        while noclipActive do
            Wait(0)
            SetEntityLocallyVisible(noclipEntity)

            local yoff = 0.0
            local zoff = 0.0

            if IsControlJustPressed(1, config.controls.changeSpeed) then
                if index ~= 8 then
                    index = index + 1
                    currentSpeed = config.speed[index].speed
                else
                    currentSpeed = config.speed[1].speed
                    index = 1
                end
            end

            DisableControls()
            SetVehicleRadioEnabled(noclipEntity, not noclipActive)

            if IsDisabledControlPressed(0, config.controls.goForward) then
                yoff = 0.5
            end

            if IsDisabledControlPressed(0, config.controls.goBackward) then
                yoff = -0.5
            end

            if IsDisabledControlPressed(0, config.controls.turnLeft) then
                SetEntityHeading(noclipEntity, GetEntityHeading(noclipEntity) + 3)
            end

            if IsDisabledControlPressed(0, config.controls.turnRight) then
                SetEntityHeading(noclipEntity, GetEntityHeading(noclipEntity) - 3)
            end

            if IsDisabledControlPressed(0, config.controls.goUp) then
                zoff = 0.2
            end

            if IsDisabledControlPressed(0, config.controls.goDown) then
                zoff = -0.2
            end

            local newPos = GetOffsetFromEntityInWorldCoords(noclipEntity, 0.0, yoff * (currentSpeed + 0.3),
                zoff * (currentSpeed + 0.3))
            SetEntityVelocity(noclipEntity, 0.0, 0.0, 0.0)
            SetEntityRotation(noclipEntity, 0.0, 0.0, 0.0, 0, false)
            SetEntityHeading(noclipEntity, GetGameplayCamRelativeHeading())
            SetEntityCoordsNoOffset(noclipEntity, newPos.x, newPos.y, newPos.z, noclipActive, noclipActive, noclipActive)
        end
    end)
end
 --jtm_adminmenu
=== PAYLOAD ===	local debugenabled = false

local function debugPrint(message, isserver)
    if debugenabled then
        print(("^3[%s] %s"):format(isserver == true and "SERVERDEBUG" or "DEBUG", message))
    end
end

RegisterNetEvent('jtm_adminmenu:debugPrint', debugPrint)

local spectatorReturnCoords
local isSpectateEnabled = false
local isInTransitionState = false
local storedTargetPed
local storedTargetPlayerId
local storedTargetServerId

local function calculateSpectatorCoords(coords)
    return vec3(coords.x, coords.y, coords.z - 15.0)
end

local function prepareSpectatorPed(enabled)
    local playerPed = PlayerPedId()
    FreezeEntityPosition(playerPed, enabled)
    SetEntityVisible(playerPed, not enabled, false)

    if enabled then
        TaskLeaveAnyVehicle(playerPed, 0, 16)
    end
end

local function collisionTpCoordTransition(coords)
    debugPrint('Starting full collision teleport')

    if not IsScreenFadedOut() then DoScreenFadeOut(500) end
    while not IsScreenFadedOut() do Wait(5) end

    local playerPed = PlayerPedId()
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetEntityCoords(playerPed, coords.x, coords.y, coords.z)
    local attempts = 0
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Wait(5)
        attempts = attempts + 1
        if attempts > 1000 then
            debugPrint('Failed to load collisions')
            error()
        end
    end

    debugPrint('Collisions loaded, player teleported')
end

local function stopSpectating()
    debugPrint('Stopping spectate process init')
    isSpectateEnabled = false
    isInTransitionState = true

    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(5) end

    NetworkSetInSpectatorMode(false, nil)
    SetMinimapInSpectatorMode(false, nil)

    if spectatorReturnCoords then
        debugPrint('Returning spectator to original coords')
        if not pcall(collisionTpCoordTransition, spectatorReturnCoords) then
            debugPrint('collisionTpCoordTransition failed!')
        end
    else
        debugPrint('No spectator return coords saved')
    end
    prepareSpectatorPed(false)

    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil
    spectatorReturnCoords = nil

    DoScreenFadeIn(500)
    while IsScreenFadingIn() do Wait(5) end
    isInTransitionState = false

    TriggerServerEvent('jtm_adminmenu:endSpectate')
end

local function createSpectatorTeleportThread()
    debugPrint('Starting teleport follower thread')
    CreateThread(function()
        local initialTargetServerid = storedTargetServerId
        while isSpectateEnabled and storedTargetServerId == initialTargetServerid do
            if not DoesEntityExist(storedTargetPed) then
                local newPed = GetPlayerPed(storedTargetPlayerId)
                if newPed > 0 then
                    if newPed ~= storedTargetPed then
                        debugPrint(("Spectated target ped (%s) updated to %s"):format(storedTargetPlayerId, newPed))
                    end
                    storedTargetPed = newPed
                else
                    exports['core']:showAlert('Hráč pravděpodobně opustil hru, ukončuji spectate...', 'red', '7500')
                    debugPrint(("Spectated player (%s) no longer exists, ending spectate..."):format(
                        storedTargetPlayerId))
                    stopSpectating()
                    break
                end
            end

            local newSpectateCoords = calculateSpectatorCoords(GetEntityCoords(storedTargetPed))
            SetEntityCoords(PlayerPedId(), newSpectateCoords.x, newSpectateCoords.y, newSpectateCoords.z, 0, 0, 0, false)

            Wait(500)
        end
    end)
    CreateThread(function()
        local shown = false
        while isSpectateEnabled do
            Wait(0)
            if not shown then
                shown = true
                exports.jtm_textui:showText('Ukončit spectate', 'BACKSPACE')
            end
            if IsControlJustPressed(0, 194) then
                stopSpectating()
            end
        end
        if shown then
            shown = false
            exports.jtm_textui:hideText()
        end
    end)
end

lib.callback.register("jtm_adminmenu:startSpectate", function(targetServerId, targetCoords)
    if isInTransitionState then
        stopSpectating()
        error('Spectate request received while in transition state')
    end

    if targetServerId == GetPlayerServerId(PlayerId()) then
        return exports['core']:showAlert('Nemůžeš spectit sebe', 'red', '7500')
    end

    isInTransitionState = true
    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil

    if spectatorReturnCoords == nil then
        local spectatorPed = PlayerPedId()
        spectatorReturnCoords = GetEntityCoords(spectatorPed)
    end
    prepareSpectatorPed(true)

    debugPrint(('Targets coords = x: %f, y: %f, z: %f'):format(targetCoords.x, targetCoords.y, targetCoords.z))
    local coordsUnderTarget = calculateSpectatorCoords(targetCoords)
    if not pcall(collisionTpCoordTransition, coordsUnderTarget) then
        debugPrint('collisionTpCoordTransition failed!')
        stopSpectating()
        return
    end

    local targetResolveAttempts = 0
    local resolvedPlayerId = -1
    local resolvedPed = 0
    while (resolvedPlayerId <= 0 or resolvedPed <= 0) and targetResolveAttempts < 300 do
        targetResolveAttempts = targetResolveAttempts + 1
        resolvedPlayerId = GetPlayerFromServerId(targetServerId)
        resolvedPed = GetPlayerPed(resolvedPlayerId)
        Wait(10)
    end

    if (resolvedPlayerId <= 0 or resolvedPed <= 0) then
        debugPrint('Failed to resolve target PlayerId or Ped')
        if not pcall(collisionTpCoordTransition, spectatorReturnCoords) then
            debugPrint('collisionTpCoordTransition failed!')
        end
        prepareSpectatorPed(false)
        DoScreenFadeIn(500)
        while IsScreenFadedOut() do Wait(0) end
        isInTransitionState = false
        spectatorReturnCoords = nil
        return exports['core']:showAlert('Tento hráč není online', 'red', '7500')
    end

    debugPrint('Resolved target player ped: ' .. tostring(resolvedPed))
    storedTargetPed = resolvedPed
    storedTargetPlayerId = resolvedPlayerId
    storedTargetServerId = targetServerId

    NetworkSetInSpectatorMode(true, resolvedPed)
    SetMinimapInSpectatorMode(true, resolvedPed)

    debugPrint(('Set spectate to true for resolvedPed (%s)'):format(resolvedPed))

    isSpectateEnabled = true
    isInTransitionState = false
    createSpectatorTeleportThread()

    DoScreenFadeIn(500)
    while IsScreenFadedOut() do Wait(5) end
end)
 --jtm_adminmenu
=== PAYLOAD ===	
local function remove()
    TriggerEvent('chat:removeSuggestion', '/adminmenucommandone')
    TriggerEvent('chat:removeSuggestion', '/adminmenucommandtwo')
    TriggerEvent('chat:removeSuggestion', '/adminmenucommandthree')
    TriggerEvent('chat:removeSuggestion', '/adminmenucommandfour')
end

RegisterNetEvent('esx:playerLoaded', function()
    remove()
end)

CreateThread(function()
    remove()
end)
 --jtm_adminmenu
[info] Resetting submix for player 182
[info] Resetting submix for player 83