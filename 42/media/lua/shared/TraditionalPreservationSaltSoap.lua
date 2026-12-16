-- Traditional Preservation (Salt & Lime): boiling soap, soap's third step (NewChains_Design section 4). Rendered fat
-- (vanilla Lard; Fish & Meat's Tallow when it is on) goes into Lye in a pot (POTS) or TP Core's cauldron: each block
-- takes LYE_PER_BLOCK litres of Lye, counted as Lye in whatever water it came with (the water steams off in the boil),
-- and makes MIXTURE_PER_BLOCK litres of Soap Mixture: a litre of mixture is a bar of soap to come (BARS_PER_LITRE).
-- A block goes in by its share (a part-used one, or part of one when the lye runs short), so the lye can always be
-- used up exactly. While Lye is left the vessel holds a mix and nothing turns; once it is all taken up the vessel holds
-- Soap Mixture alone, and kept steaming BOIL_HOURS it is Soft Soap, the same litres: in a pot by TP Core's ItemFluid
-- turnsHot (vanilla gives a pot's heat only as hot enough or not), in the cauldron by its heat (a kettle watcher,
-- BOIL_CURVE: none under 60 C, slower until it steams at 85). It never scorches. Fat added later starts it again.
TraditionalPreservationSalt = TraditionalPreservationSalt or {}
local S = TraditionalPreservationSalt
require "TraditionalPreservationSaltLye"
local ItemFluid = require "TraditionalPreservationCore/ItemFluid"
local CauldronFluid = require "TraditionalPreservationCore/CauldronFluid"
local Action = require "TraditionalPreservationCore/Action"

-- Fluids (scripts/TraditionalPreservationSalt_fluids.txt): never rename them once the mod is out.
S.SOAP_MIXTURE = "SoapMixture"
S.SOFT_SOAP = "SoftSoap"
S.LYE_PER_BLOCK = 2.5          -- litres of Lye a block of fat (454 g) takes
S.MIXTURE_PER_BLOCK = 3        -- litres of Soap Mixture it makes: 3 bars
S.BARS_PER_LITRE = 1
S.BOIL_HOURS = 6
-- The cauldron's boil by its heat: the share of a steaming hour an hour counts.
S.BOIL_CURVE = { { 60, 0 }, { CauldronFluid.HOT_C, 1 } }
-- Save key in the cauldron's state: the boil done, 0 to 1. Never rename it once the mod is out.
S.BOIL_KEY = "tpsSoapBoil"
S.SOAP_SKILL = 3               -- Cooking, to add fat
S.FAT_XP = 2                   -- Cooking, a block
-- What goes in as fat: vanilla Lard; Fish & Meat adds its Tallow at load (S.addFat).
S.FATS = { ["Base.Lard"] = true }
S.TALLOW = "TraditionalPreservationFishMeat.Tallow"
-- The vessels a pot batch boils in (vanilla's 1.5 L pots: half a block and 1.25 L of Lye).
S.POTS = { ["Base.Pot"] = true, ["Base.PotForged"] = true }

ItemFluid.turnsHot(S.SOAP_MIXTURE, S.SOFT_SOAP, S.BOIL_HOURS)
-- Lye comes to the cauldron in its water.
CauldronFluid.blend(S.LYE, S.WATER)

local EPSILON = 0.0001

-- Fish & Meat's Tallow, when its script is there.
function S.addFat()
    if getScriptManager():FindItem(S.TALLOW) then S.FATS[S.TALLOW] = true end
end
Events.OnInitGlobalModData.Add(S.addFat)

-- The rules, on plain litres

-- Blocks of fat litres of Lye take.
function S.blocksForLye(lye)
    return lye / S.LYE_PER_BLOCK
end

-- Adding blocks of fat (a share counts) to a vessel holding lye litres of Lye, water of water and mixture of Soap
-- Mixture, capacity litres at most: the blocks that go in (no more than the lye takes, nor than fit), and what the
-- vessel then holds: lye, water, mixture. The water goes with the lye it came in, its share for the share taken.
function S.addFatTo(lye, water, mixture, blocks, capacity)
    local taken = math.min(blocks, S.blocksForLye(lye))
    if capacity then
        -- Each block puts in MIXTURE_PER_BLOCK and takes out its lye and that lye's water.
        local out = S.LYE_PER_BLOCK * (1 + (lye > EPSILON and water / lye or 0))
        local grows = S.MIXTURE_PER_BLOCK - out
        local room = capacity - lye - water - mixture
        if grows > EPSILON then taken = math.min(taken, math.max(room, 0) / grows) end
    end
    if taken <= EPSILON then return 0, lye, water, mixture end
    local lyeTaken = taken * S.LYE_PER_BLOCK
    local waterTaken = lye > EPSILON and water * lyeTaken / lye or 0
    lye, water = lye - lyeTaken, water - waterTaken
    if lye <= EPSILON then lye, water = 0, 0 end
    return taken, lye, water, mixture + taken * S.MIXTURE_PER_BLOCK
end

-- An hour of the cauldron at celsius counts this share of a steaming hour.
function S.boilSpeed(celsius)
    local low, high = S.BOIL_CURVE[1], S.BOIL_CURVE[2]
    if celsius <= low[1] then return 0 end
    if celsius >= high[1] then return 1 end
    return (celsius - low[1]) / (high[1] - low[1])
end

-- Bars of soap litres of mixture or soft soap make.
function S.barsFor(litres)
    return litres * S.BARS_PER_LITRE
end

-- Fat

-- A fat item's share of a block left (vanilla's Eat Half and Eat Quarter leave a part).
function S.fatShare(item)
    local base = item:getBaseHunger()
    if not base or base == 0 then return 1 end
    return math.max(math.min(item:getHungChange() / base, 1), 0)
end

-- Takes share of a block from a fat item: all of it goes, or what is left keeps its food by its share.
local function takeFat(item, share)
    local left = S.fatShare(item)
    if share >= left - EPSILON then
        local container = item:getContainer()
        if container then container:Remove(item) end
        return left
    end
    local keep = (left - share) / left
    item:setHungChange(item:getHungChange() * keep)
    item:setCalories(item:getCalories() * keep)
    item:setLipids(item:getLipids() * keep)
    item:setProteins(item:getProteins() * keep)
    item:setCarbohydrates(item:getCarbohydrates() * keep)
    return share
end

-- The carried fat, part-used first.
function S.carriedFat(character)
    local found = {}
    local items = character:getInventory():getAllEvalRecurse(function(item)
        return S.FATS[item:getFullType()] == true and not item:isRotten()
    end)
    for i = 0, items:size() - 1 do table.insert(found, items:get(i)) end
    table.sort(found, function(a, b) return S.fatShare(a) < S.fatShare(b) end)
    return found
end

-- Blocks of fat carried, shares counted.
function S.fatCarried(character)
    local blocks = 0
    for _, item in ipairs(S.carriedFat(character)) do blocks = blocks + S.fatShare(item) end
    return blocks
end

-- Takes blocks of fat from what the character carries, part-used first. Returns the blocks taken.
function S.takeFat(character, blocks)
    local taken = 0
    for _, item in ipairs(S.carriedFat(character)) do
        if blocks - taken <= EPSILON then break end
        taken = taken + takeFat(item, blocks - taken)
    end
    return taken
end

-- A pot

local function amount(container, name)
    local fluid = Fluid.Get(name)
    return fluid and container:getSpecificFluidAmount(fluid) or 0
end

-- A pot's Lye, water and Soap Mixture, when it holds them and nothing else (Lye or mixture among them); nil otherwise.
function S.potSoap(item)
    if not S.POTS[item:getFullType()] then return nil end
    local container = item:getFluidContainer()
    if not container or container:isEmpty() then return nil end
    local lye, water, mixture = amount(container, S.LYE), amount(container, S.WATER), amount(container, S.SOAP_MIXTURE)
    if container:getAmount() - lye - water - mixture > 0.001 or lye + mixture <= EPSILON then return nil end
    return lye, water, mixture
end

-- Why fat can't go into a pot now (a text key), or nil.
function S.potFatRefusal(item, character)
    local lye, water, mixture = S.potSoap(item)
    if not lye then return "IGUI_TraditionalPreservationSalt_SoapNoLye" end
    if lye <= EPSILON then return "IGUI_TraditionalPreservationSalt_SoapLyeTaken" end
    if character:getPerkLevel(Perks.Cooking) < S.SOAP_SKILL then return "IGUI_TraditionalPreservationSalt_SoapSkill" end
    if S.fatCarried(character) <= EPSILON then return "IGUI_TraditionalPreservationSalt_SoapNoFat" end
    local capacity = item:getFluidContainer():getCapacity()
    if S.addFatTo(lye, water, mixture, math.huge, capacity) <= EPSILON then return "IGUI_TraditionalPreservationSalt_SoapNoRoom" end
    return nil
end

-- Puts as much of the carried fat into a pot's lye as it takes and fits. Returns the blocks put in.
function S.fatIntoPot(item, character)
    if S.potFatRefusal(item, character) then return 0 end
    local container = item:getFluidContainer()
    local lye, water, mixture = S.potSoap(item)
    local blocks = S.addFatTo(lye, water, mixture, S.fatCarried(character), container:getCapacity())
    blocks = S.takeFat(character, blocks)
    local _, lyeLeft, waterLeft, mixtureNow = S.addFatTo(lye, water, mixture, blocks, container:getCapacity())
    container:Empty()
    if mixtureNow > EPSILON then container:addFluid(S.SOAP_MIXTURE, mixtureNow) end
    if lyeLeft > EPSILON then container:addFluid(S.LYE, lyeLeft) end
    if waterLeft > EPSILON then container:addFluid(S.WATER, waterLeft) end
    -- The boil starts over with fresh mixture in it.
    item:getModData()[ItemFluid.KEY] = nil
    Action.addXp(character, { "Cooking", S.FAT_XP * blocks })
    return blocks
end

-- The cauldron (TP Core's, its state in ml)

-- The cauldron's Lye, water and Soap Mixture in litres, when it holds them and nothing else; nil otherwise.
function S.cauldronSoap(cauldron)
    if (cauldron.ml or 0) <= 0 then return nil end
    local parts = CauldronFluid.partsOf(cauldron)
    local litres = {}
    for name, ml in pairs(parts) do
        if name ~= S.LYE and name ~= S.WATER and name ~= S.SOAP_MIXTURE then return nil end
        litres[name] = ml / CauldronFluid.ML_PER_L
    end
    local lye, mixture = litres[S.LYE] or 0, litres[S.SOAP_MIXTURE] or 0
    if lye + mixture <= EPSILON then return nil end
    return lye, litres[S.WATER] or 0, mixture
end

function S.cauldronFatRefusal(cauldron, character)
    local lye = S.cauldronSoap(cauldron)
    if not lye then return "IGUI_TraditionalPreservationSalt_SoapNoLye" end
    if lye <= EPSILON then return "IGUI_TraditionalPreservationSalt_SoapLyeTaken" end
    if character:getPerkLevel(Perks.Cooking) < S.SOAP_SKILL then return "IGUI_TraditionalPreservationSalt_SoapSkill" end
    if S.fatCarried(character) <= EPSILON then return "IGUI_TraditionalPreservationSalt_SoapNoFat" end
    return nil
end

-- Puts as much of the carried fat into the cauldron's lye as it takes (and fits: kettle, the cauldron's size). Returns
-- the blocks put in.
function S.fatIntoCauldron(cauldron, character, now, kettle)
    if S.cauldronFatRefusal(cauldron, character) then return 0 end
    local capacity = (kettle or CauldronFluid.CAULDRON).ml / CauldronFluid.ML_PER_L
    local lye, water, mixture = S.cauldronSoap(cauldron)
    local blocks = S.addFatTo(lye, water, mixture, S.fatCarried(character), capacity)
    blocks = S.takeFat(character, blocks)
    local _, lyeLeft, waterLeft, mixtureNow = S.addFatTo(lye, water, mixture, blocks, capacity)
    local _, _, tempC = CauldronFluid.take(cauldron)
    local parts, ml = {}, 0
    for name, litres in pairs({ [S.SOAP_MIXTURE] = mixtureNow, [S.LYE] = lyeLeft, [S.WATER] = waterLeft }) do
        if litres > EPSILON then
            parts[name] = litres * CauldronFluid.ML_PER_L
            ml = ml + parts[name]
        end
    end
    CauldronFluid.pourInto(cauldron, parts, ml, tempC or 20, now, kettle)
    cauldron[S.BOIL_KEY] = nil
    Action.addXp(character, { "Cooking", S.FAT_XP * blocks })
    return blocks
end

-- The cauldron's boil (a TP Core kettle watcher): Soap Mixture alone boils by its heat.
local function boiling(cauldron)
    return (cauldron.ml or 0) > 0 and cauldron.fluid == S.SOAP_MIXTURE and not cauldron.parts
end

function S.stepBoil(cauldron, hours, celsius)
    if not boiling(cauldron) then return end
    local done = (cauldron[S.BOIL_KEY] or 0) + hours * S.boilSpeed(celsius) / S.BOIL_HOURS
    if done < 1 - EPSILON then
        cauldron[S.BOIL_KEY] = done > 0 and done or nil
        return
    end
    cauldron.fluid, cauldron[S.BOIL_KEY] = S.SOFT_SOAP, nil
end

-- Hours until the cauldron's mixture is Soft Soap held at celsius (its own heat when nil); nil when it won't.
function S.boilHoursLeft(cauldron, celsius)
    if not boiling(cauldron) then return nil end
    local speed = S.boilSpeed(celsius or cauldron.tempC or 0)
    if speed <= 0 then return nil end
    return (1 - (cauldron[S.BOIL_KEY] or 0)) * S.BOIL_HOURS / speed
end

CauldronFluid.watch({
    reconcile = function(cauldron) if not boiling(cauldron) then cauldron[S.BOIL_KEY] = nil end end,
    working = boiling,
    step = S.stepBoil,
})

