-- Exercise the native speed, movement-mode, enemy alert and flying-sword hook boundaries.
local test = require("tests.support").new()
local support = require("tests.support")
local obj, ref = support.object, support.ref
local B, hooks = test.api, test.hooks
test.env.FName = function(name)
    return name
end
B.config.travelStrideDelaySeconds = 2.5
B.config.travelStrideSpeedBonusPercent = 50
B.config.travelStrideSwordRechargeBonusPercent = 25
local world = obj()
local function getWorld()
    return world
end
local grounded = true
local move = obj({
    MaxWalkSpeed = 400,
    MovementMode = 1,
    Velocity = { X = 0, Y = 0, Z = 0 },
    IsMovingOnGround = function()
        return grounded
    end,
})
local player = obj({
    CharacterMovement = move,
    LastGroundedHSpeed = 0,
    GetFullName = function()
        return "Player /Test.Player"
    end,
    GetWorld = getWorld,
    IsLocallyControlled = function()
        return true
    end,
})
local enemy = obj({ bAggrod = true, bDead = false, GetWorld = getWorld })
local bindingsReady = false
local bind = B.hook
B.hook = function(path, fn)
    bind(path, fn)
    return function()
        return bindingsReady
    end
end
test.env.StaticFindObject = function(path)
    assert(path == "/Test.Player")
    return player
end
B.lib = function(path)
    if path == "/Script/QueensDomain.FS_EnemyCharacterBase" then
        return obj()
    end
    assert(path == "/Script/Engine.Default__GameplayStatics")
    return {
        GetTimeSeconds = function()
            return test.now
        end,
        GetAllActorsOfClass = function(_, _, _, result)
            result[1] = ref(enemy)
        end,
    }
end
test.loadModule("travelstride")
local function nativeSpeedUpdate(at, base)
    test.now = at
    move.MaxWalkSpeed = base or 400
    hooks.TickMoveSpeed(ref(player))
end
nativeSpeedUpdate(0)
nativeSpeedUpdate(10)
assert(not B.hasTravelStride(player) and move.MaxWalkSpeed == 400)
bindingsReady = true
nativeSpeedUpdate(11)
assert(not B.hasTravelStride(player), "an already-alert enemy must prevent activation")
enemy.bAggrod = false
hooks.UnAggrod(ref(enemy))
nativeSpeedUpdate(12)
nativeSpeedUpdate(14.49)
assert(not B.hasTravelStride(player))
nativeSpeedUpdate(14.5)
assert(B.hasTravelStride(player) and move.MaxWalkSpeed == 600)
nativeSpeedUpdate(20.1, 300)
assert(move.MaxWalkSpeed == 450, "use the current native cap, including debuffs")
move.Velocity = { X = 225, Y = 300, Z = 480 }
player.LastGroundedHSpeed = 375
hooks.Jump(ref(player))
assert(move.Velocity.X == 180 and move.Velocity.Y == 240 and move.Velocity.Z == 480)
assert(move.MaxWalkSpeed == 300 and player.LastGroundedHSpeed == 300 and B.hasTravelStride(player))
grounded = false
nativeSpeedUpdate(20.2, 300)
assert(move.MaxWalkSpeed == 300)

local progress = 0
local sword = obj({
    GetOwner = function()
        return player
    end,
    ReceiveTick = function(self, delta)
        progress = progress + delta
        hooks.ReceiveTick(ref(self), ref(delta))
    end,
})
sword:ReceiveTick(0.25)
assert(progress == 0.3125, "airborne sword recharge includes only the configured extra 25%")
local mushroom = obj({
    GetOwner = sword.GetOwner,
    Enabled = true,
    LocalDT = 0.25,
    GetMaxHeight = function(_, out)
        out.Value = 200
    end,
    Item = {
        DataTags = {
            Find = function(_, key)
                assert(key == "RechargeTime")
                return ref(10)
            end,
        },
    },
})
local function refill(value, drain)
    local cur = {
        get = function()
            return value
        end,
        set = function(_, v)
            value = v
        end,
    }
    hooks.AccumulateCharge(ref(mushroom), cur, ref(drain))
    return value
end
assert(refill(5, false) == 6.25 and refill(199.5, false) == 200 and refill(5, true) == 5)
grounded = true
nativeSpeedUpdate(21)
assert(move.MaxWalkSpeed == 600, "landing must not restart the quiet timer")
grounded = false
move.Velocity = { X = 500, Y = 0, Z = -15 }
hooks.K2_OnMovementModeChanged(ref(player))
assert(move.Velocity.X == 400 and move.Velocity.Z == -15, "stepping off a ledge also sheds the boost")
grounded = true
nativeSpeedUpdate(22)
enemy.bAggrod = true
hooks.Aggrod(ref(enemy))
assert(not B.hasTravelStride(player) and move.MaxWalkSpeed == 400)
sword:ReceiveTick(0.25)
assert(progress == 0.5625, "combat must immediately restore ordinary recharge without losing progress")
assert(refill(5, false) == 5)
nativeSpeedUpdate(40)
assert(not B.hasTravelStride(player), "waiting while an enemy is still alert is not out of combat")
enemy.bDead = true
nativeSpeedUpdate(41)
nativeSpeedUpdate(49)
assert(B.hasTravelStride(player), "death without an unaggro event must not leave combat stuck")
hooks.DamagedHitFX(ref(player))
assert(not B.hasTravelStride(player))
for _, reset in ipairs(B.reset) do
    reset()
end
nativeSpeedUpdate(100)
assert(not B.hasTravelStride(player), "a fresh world starts its own quiet period")

test.env.io = {
    open = function(_, mode)
        return io.open("features.ini", mode)
    end,
}
test.loadModule("options")
test.loadModule("travelstride")
nativeSpeedUpdate(200)
nativeSpeedUpdate(211.99)
assert(not B.hasTravelStride(player), "the shipped default must wait the full 12 seconds")
nativeSpeedUpdate(212)
assert(B.hasTravelStride(player) and move.MaxWalkSpeed == 500)
progress = 0
sword:ReceiveTick(0.25)
assert(progress == 0.5, "default recharge rate is double")
assert(refill(5, false) == 10)

B.config.travelStrideSpeedBonusPercent = 0
B.config.travelStrideSwordRechargeBonusPercent = 0
test.loadModule("travelstride")
nativeSpeedUpdate(300)
nativeSpeedUpdate(312)
assert(B.hasTravelStride(player) and move.MaxWalkSpeed == 400)
sword:ReceiveTick(0.25)
assert(progress == 0.75, "zero recharge bonus leaves the native tick unchanged")
assert(refill(5, false) == 5)
