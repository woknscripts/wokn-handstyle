local MOVEMENT_KVP = 'ox_inv:movement_mode'
local movementMode = GetResourceKvpString(MOVEMENT_KVP) or 'twohand'
local twoHandWanted = (movementMode=='twohand')
local twoHandActive=false

local function myPed()
    return (cache and cache.ped) or PlayerPedId()
end

local function ensureClip()
    if not HasAnimSetLoaded('move_ped_strafing') then
        RequestAnimSet('move_ped_strafing')
        while not HasAnimSetLoaded('move_ped_strafing') do Wait(0) end
    end
end

local function isArmed(p)
    return IsPedArmed(p,6) and GetSelectedPedWeapon(p) ~= `WEAPON_UNARMED`
end

local function apply(force)
    local p=myPed()
    if not DoesEntityExist(p) then return end

    if twoHandWanted and isArmed(p) then
        ensureClip()
        if not twoHandActive or force then
            SetPedUsingActionMode(p,true,-1,'DEFAULT_ACTION')
            SetPedStrafeClipset(p,'move_ped_strafing')
            twoHandActive=true
        end
    else
        if twoHandActive or IsPedUsingActionMode(p) then
            SetPedUsingActionMode(p,false,-1,'DEFAULT_ACTION')
            ResetPedStrafeClipset(p)
            twoHandActive=false
        end
    end
end

AddEventHandler('ox_inventory:currentWeapon', function()
    SetTimeout(50,function() apply(true) end)
end)

CreateThread(function()
    while true do apply(false) Wait(200) end
end)

local function setMovementMode(mode)
    if mode~='twohand' and mode~='onehand' then return end

    movementMode = mode
    twoHandWanted = (mode=='twohand')
    SetResourceKvp(MOVEMENT_KVP, mode)
    apply(true)

    lib.notify({
        type='success',
        description='Hand style set to: '..(twoHandWanted and 'Two-hand' or 'One-hand')
    })
end

local function showMenu()
    local input = lib.inputDialog('Hand settings', {
        {
            type='select',
            label='Hand style',
            required=true,
            default=movementMode,
            options={
                {value='twohand', label='Two-hand', description='Strafing/action movement.'},
                {value='onehand', label='One-hand', description='Default GTA movement.'}
            }
        }
    })

    if not input then return end
    setMovementMode(input[1])
end

RegisterCommand('handstyle', showMenu)

exports('setMovementMode', setMovementMode)

CreateThread(function()
    Wait(300)
    apply(true)
end)
