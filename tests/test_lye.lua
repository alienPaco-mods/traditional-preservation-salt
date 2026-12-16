-- Checks lye (soap's second step): Slaked Lime stirred into Potash Liquor, a lime a 6 L of liquor (its water not
-- counted), a short dose liming its share, and the limed liquor settling to Lye in a day, not in frost. Run from the
-- mod folder: luajit tests/test_lye.lua
local H = dofile((os.getenv("TPCORE") or "../TraditionalPreservationCore") .. "/tests/harness.lua")
local check, near = H.check, H.near
H.useModPaths()
H.installClock(100)
H.installModData()
H.installEvents()
H.installGetText()
Fluid = { Get = function(name) return name end }

require "TraditionalPreservationSaltLye"
local FluidAgeing = require "TraditionalPreservationCore/FluidAgeing"
local S = TraditionalPreservationSalt

local function container(fluids)
    local c = { fluids = fluids }
    function c:isEmpty() return self:getAmount() <= 0 end
    function c:getAmount() local t = 0; for _, v in pairs(self.fluids) do t = t + v end; return t end
    function c:getSpecificFluidAmount(name) return self.fluids[name] or 0 end
    function c:adjustSpecificFluidAmount(name, amount) self.fluids[name] = amount > 0 and amount or nil end
    function c:addFluid(name, amount) self.fluids[name] = (self.fluids[name] or 0) + amount end
    return c
end
local function item(fluids)
    local it = { modData = {}, fc = container(fluids) }
    function it:getFluidContainer() return self.fc end
    function it:getModData() return self.modData end
    return it
end
local limes = {}
local function carry(count, oldAt)
    limes = {}
    for i = 1, count do
        local modData = { [require("TraditionalPreservationCore/Lime").SLAKED_AT_KEY] = oldAt }
        limes[i] = { getModData = function() return modData end,
            getContainer = function() return { Remove = function(_, l) l.gone = true end } end }
    end
end
local character = { getInventory = function() return { getAllTypeRecurse = function()
    local left = {}
    for _, l in ipairs(limes) do if not l.gone then table.insert(left, l) end end
    return H.list(left)
end } end }

check("a lime a 6 L of liquor: 12 L takes 2, 7 L takes 2, a splash 1", S.limesForLiquor(12) == 2 and S.limesForLiquor(7) == 2
    and S.limesForLiquor(0.5) == 1)
check("liquor and clean water only; some liquor; a lime", S.lyeRefusalFor(nil, 3) == S.LYE_REFUSALS.notLiquor
    and S.lyeRefusalFor(0, 3) == S.LYE_REFUSALS.noLiquor and S.lyeRefusalFor(5, 0) == S.LYE_REFUSALS.noLime
    and S.lyeRefusalFor(5, 1) == nil)
check("brine in it is refused", S.limeableLiquor(container({ PotashLiquor = 3, Brine = 1 })) == nil)

carry(3)
local bucket = item({ PotashLiquor = 12, Water = 8 })
check("12 L of liquor in 20 L and 3 limes: all 12 L limed with 2, the water left alone",
    near(S.limeLiquor(bucket, character), 12) and near(bucket.fc.fluids.LimedPotashLiquor, 12)
    and bucket.fc.fluids.PotashLiquor == nil and near(bucket.fc.fluids.Water, 8) and S.limesCarriedForLye(character) == 1)
carry(1)
local short = item({ PotashLiquor = 10, Water = 5 })
check("one lime for 10 L: 6 L limed, 4 L stays Potash Liquor", near(S.limeLiquor(short, character), 6)
    and near(short.fc.fluids.LimedPotashLiquor, 6) and near(short.fc.fluids.PotashLiquor, 4))
carry(1)
check("limed again later: the rest takes the next lime", near(S.limeLiquor(short, character), 4)
    and near(short.fc.fluids.LimedPotashLiquor, 10))
carry(2, 100 - 61 * 24)
check("limes gone to chalk don't count", S.limesCarriedForLye(character) == 0
    and S.lyeRefusal(item({ PotashLiquor = 6 }), character) == S.LYE_REFUSALS.noLime)

local kind = FluidAgeing.fluidKindOf(S.LIMED_LIQUOR)
check("limed liquor is a fluid kind that settles to Lye in a day and never ends", kind and kind.turnHours == 24
    and kind.fresh[S.LIMED_LIQUOR] == S.LYE and kind.spoiledOf[S.LYE] == S.LYE)
check("it settles above freezing, not frozen", kind.rate(15) == 1 and kind.rate(-5) == 0)
check("limed liquor poured into Lye clouds it: the younger age", kind.settles
    and FluidAgeing.merge({ age = 40 }, { age = 1 }, kind).age == 1)
carry(1)
local old = item({ Lye = 4, PotashLiquor = 3, Water = 3 })
old.modData[FluidAgeing.KEY] = { process = S.LYE_PROCESS, age = 50 }
S.limeLiquor(old, character)
check("liming a bucket that holds Lye stirs it all up: its age back to 0, the Lye still Lye",
    old.modData[FluidAgeing.KEY].age == 0 and near(old.fc.fluids.Lye, 4) and near(old.fc.fluids.LimedPotashLiquor, 3))

H.done()
