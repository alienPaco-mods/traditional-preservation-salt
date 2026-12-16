-- Traditional Preservation (Salt & Lime): Lye, soap's second step (NewChains_Design section 4). Slaked Lime (TP Core's)
-- stirred into Potash Liquor makes it caustic: a lime for every LIQUOR_PER_LIME litres of liquor (the Potash Liquor in
-- the container, not its water) turns that much into Potash Liquor (Limed), cloudy with the chalk it throws down. Left
-- still LYE_SETTLE_HOURS it settles to clear Lye over the chalk, by the place it stands in as Milk of Lime settles
-- (TP Core's FluidAgeing, on this mod's own ledger; nothing in frost); the chalk goes out with the last of it, so
-- there is nothing to wet again. Short of limes, only their share is limed; the rest stays Potash Liquor and can be
-- limed later. Lye counts as lye in any water: soap takes its litres of Lye, the water rides along.
-- Liming a container that already holds Lye stirs its chalk up: the whole container settles again from then (its
-- fluidAge back to 0; the Lye in it keeps its name). Limed liquor poured into Lye clouds it the same way (the kind
-- settles: TP Core's FluidAgeing takes the younger age).
TraditionalPreservationSalt = TraditionalPreservationSalt or {}
local S = TraditionalPreservationSalt
require "TraditionalPreservationSaltPotash"
local Lime = require "TraditionalPreservationCore/Lime"
local Weather = require "TraditionalPreservationCore/Weather"
local FluidAgeing = require "TraditionalPreservationCore/FluidAgeing"
local Action = require "TraditionalPreservationCore/Action"

-- Fluids (scripts/TraditionalPreservationSalt_fluids.txt): never rename them once the mod is out.
S.LIMED_LIQUOR = "LimedPotashLiquor"
S.LYE = "Lye"
S.LIQUOR_PER_LIME = 6
S.LYE_SETTLE_HOURS = Lime.SETTLE_HOURS
-- Its ledger and process: save keys, never rename them.
S.LYE_PROCESS = "lyeSettle"
S.LYE_LEDGER_KEY = "TraditionalPreservationSaltLye"
S.LYE_REFUSALS = {
    noLiquor = "IGUI_TraditionalPreservationSalt_LyeNoLiquor",
    notLiquor = "IGUI_TraditionalPreservationSalt_LyeNotLiquor",
    noLime = "IGUI_TraditionalPreservationSalt_LyeNoLime",
}

local EPSILON = 0.001

local function settleRate(celsius) return Weather.curve(Lime.SETTLE_CURVE, celsius) end
local processes = { [S.LYE_PROCESS] = settleRate }

function S.lyeLedger()
    return Weather.fillLedger(Weather.getLedger(S.LYE_LEDGER_KEY, function(now) return Weather.newLedger(now, processes) end), processes)
end

function S.recordLyeWeather(now, temperature)
    Weather.advance(S.lyeLedger(), now, temperature, processes)
end

-- Lye never ends: it keeps as it is (its spoiled fluid is itself, a long way off).
S.LYE_KIND = FluidAgeing.register({
    process = S.LYE_PROCESS,
    rate = settleRate,
    turnHours = S.LYE_SETTLE_HOURS,
    spoilHours = 1e7,
    fresh = { [S.LIMED_LIQUOR] = S.LYE },
    spoiled = { [S.LIMED_LIQUOR] = S.LYE },
    settles = true,
    getLedger = function() return S.lyeLedger() end,
    keepWords = { fresh = "IGUI_TraditionalPreservationSalt_LyeSettles", turned = "IGUI_TraditionalPreservationSalt_LyeSettled" },
}) or FluidAgeing.fluidKind(S.LYE_PROCESS)

-- The soap chain's fluids a container may hold with its water.
local SOAP_LIQUIDS = { [S.POTASH_LIQUOR] = true, [S.LIMED_LIQUOR] = true, [S.LYE] = true, [S.WATER] = true }

local function amount(container, name)
    local fluid = Fluid.Get(name)
    return fluid and container:getSpecificFluidAmount(fluid) or 0
end

-- Litres of Potash Liquor in a container holding nothing but the soap chain's liquids and clean water; nil otherwise.
function S.limeableLiquor(container)
    if not container or container:isEmpty() then return nil end
    local known = 0
    for name in pairs(SOAP_LIQUIDS) do known = known + amount(container, name) end
    if container:getAmount() - known > EPSILON then return nil end
    return amount(container, S.POTASH_LIQUOR)
end

-- Slaked limes for litres of Potash Liquor.
function S.limesForLiquor(litres)
    return math.max(math.ceil(litres / S.LIQUOR_PER_LIME - EPSILON), 0)
end

-- The carried Slaked Lime still good (not gone to chalk).
local function goodLimes(character)
    local found = {}
    local limes = character:getInventory():getAllTypeRecurse(Lime.SLAKED)
    local now = getGameTime():getWorldAgeHours()
    for i = 0, limes:size() - 1 do
        local lime = limes:get(i)
        if not Lime.isAirSlaked(lime, now) then table.insert(found, lime) end
    end
    return found
end

function S.limesCarriedForLye(character)
    return #goodLimes(character)
end

-- Why litres of liquor (nil: something else in it) and limes carried make no lye (a key of LYE_REFUSALS), or nil.
function S.lyeRefusalFor(liquor, limes)
    if not liquor then return S.LYE_REFUSALS.notLiquor end
    if liquor < EPSILON then return S.LYE_REFUSALS.noLiquor end
    if limes < 1 then return S.LYE_REFUSALS.noLime end
    return nil
end

function S.lyeRefusal(item, character)
    return S.lyeRefusalFor(S.limeableLiquor(item:getFluidContainer()), S.limesCarriedForLye(character))
end

-- Limes are stirred in, and how many litres of liquor they lime: all of it, or the limes' share.
function S.liming(liquor, limes)
    local used = math.min(S.limesForLiquor(liquor), limes)
    return used, math.min(liquor, used * S.LIQUOR_PER_LIME)
end

-- Stirs slaked lime into an item's Potash Liquor, taking the limes from the character. Returns the litres limed.
function S.limeLiquor(item, character)
    local container = item:getFluidContainer()
    local liquor = S.limeableLiquor(container)
    local limes = goodLimes(character)
    if S.lyeRefusalFor(liquor, #limes) then return 0 end
    local used, limed = S.liming(liquor, #limes)
    for i = 1, used do Action.removeItem(limes[i]) end
    container:adjustSpecificFluidAmount(Fluid.Get(S.POTASH_LIQUOR), liquor - limed)
    container:addFluid(S.LIMED_LIQUOR, limed)
    local fluidAge = item:getModData()[FluidAgeing.KEY]
    if fluidAge and fluidAge.process == S.LYE_PROCESS then fluidAge.age = 0 end
    return limed
end
