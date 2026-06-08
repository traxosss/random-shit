-- NetworkGetTalkerProximity
Susano.HookNative(0x84F0F13120B4E098, function()
    return false, "3.0"
end)

-- MumbleGetTalkerProximity
Susano.HookNative(0x84E02A32, function()
    return false, "3.0"
end)


local nigger = [[ 
    local dist = 100.0
    setProximityState(dist, true)
    print("retard?")
    MumbleSetTalkerProximity(dist)

    LocalPlayer.state:set('proximity', {
        index = -1,
        distance = dist,
        mode = "Custom"
    }, true)
]]

Susano.InjectResource("pma-voice", nigger)

