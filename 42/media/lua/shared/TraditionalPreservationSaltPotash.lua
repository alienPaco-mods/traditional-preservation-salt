-- Traditional Preservation (Salt & Lime): Potash Liquor, the soap chain's first liquid (NewChains_Design section 4).
-- Clean water run through wood ash on the Leaching Vat (TraditionalPreservationSaltVat.lua, an ash charge) draws the
-- potash out: the tub catches Potash Liquor in water, as soil gives Brine in water. In a container it is two fluids,
-- Potash Liquor and Water; its strength is the share of Potash Liquor, in tenths as brine's (Weak under BRINE_FROM,
-- Good, Strong from STRONG_FROM). Hazardous: not to drink.
TraditionalPreservationSalt = TraditionalPreservationSalt or {}
local S = TraditionalPreservationSalt

-- The fluid (scripts/TraditionalPreservationSalt_fluids.txt): never rename it once the mod is out, saves hold it.
S.POTASH_LIQUOR = "PotashLiquor"
S.WATER = S.WATER or "Water"

local EPSILON = 0.001

local fluids
local function potashFluids()
    if fluids then return fluids end
    local found = { [S.POTASH_LIQUOR] = Fluid.Get(S.POTASH_LIQUOR), [S.WATER] = Fluid.Get(S.WATER) }
    if found[S.POTASH_LIQUOR] and found[S.WATER] then fluids = found end
    return found
end

local function amountOf(container, name)
    local fluid = potashFluids()[name]
    return fluid and container:getSpecificFluidAmount(fluid) or 0
end

-- Litres of Potash Liquor in a fluid container.
function S.containerPotash(container)
    if not container or container:isEmpty() then return 0 end
    return amountOf(container, S.POTASH_LIQUOR)
end

-- Litres of Potash Liquor, the rest's fluid (clean water) and the litres in all of a fluid container holding nothing
-- but Potash Liquor and clean water (what an ash bed takes); nil when empty or holding anything else.
function S.potashLiquid(container)
    if not container or container:isEmpty() then return nil end
    local potash = amountOf(container, S.POTASH_LIQUOR)
    if container:getAmount() - potash - amountOf(container, S.WATER) > EPSILON then return nil end
    return potash, S.WATER, container:getAmount()
end

-- True if a carried item can take Potash Liquor: room left, and empty or holding only liquor and clean water.
function S.canTakePotash(item)
    local container = item:getFluidContainer()
    if not container or container:getFreeCapacity() < EPSILON then return false end
    local potash = potashFluids()[S.POTASH_LIQUOR]
    if not potash or not container:canAddFluid(potash) then return false end
    return container:isEmpty() or S.potashLiquid(container) ~= nil
end

-- Pours litres into a fluid container, potash of them Potash Liquor, the rest clean water.
function S.fillPotash(container, litres, potash)
    if potash > EPSILON then container:addFluid(S.POTASH_LIQUOR, potash) end
    if litres - potash > EPSILON then container:addFluid(S.WATER, litres - potash) end
end

-- Weak, Good or Strong by the share of Potash Liquor (0 to 1); nil for no liquor worth the name.
function S.potashStrength(share)
    local tenths = math.floor(share * 10 + EPSILON)
    if tenths < 1 then return nil end
    if tenths < S.BRINE_FROM then return "Weak" end
    if tenths < S.STRONG_FROM then return "Good" end
    return "Strong"
end
