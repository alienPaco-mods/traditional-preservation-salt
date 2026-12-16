-- Checks boiling soap (soap's third step): fat into Lye, 2.5 L of Lye a block counted as Lye in any water, 3 L of Soap
-- Mixture a block (3 bars), part blocks by their share, the pot's 1.5 L, the cauldron's, and the mixture turning to
-- Soft Soap kept steaming 6 h. Run from the mod folder: luajit tests/test_soap.lua
local H = dofile((os.getenv("TPCORE") or "../TraditionalPreservationCore") .. "/tests/harness.lua")
local check, near = H.check, H.near
H.useModPaths()
H.installClock(100)
H.installModData()
H.installEvents()
H.installGetText()
Fluid = { Get = function(name) return name end }
Perks = { Cooking = "Cooking" }
function getScriptManager() return { FindItem = function() return nil end } end

require "TraditionalPreservationSaltSoap"
local CauldronFluid = require "TraditionalPreservationCore/CauldronFluid"
local S = TraditionalPreservationSalt

-- The rules
local blocks, lye, water, mixture = S.addFatTo(12, 8, 0, 10, nil)
check("12 L of Lye in 20 L takes 4.8 blocks: 14.4 L of mixture, 14.4 bars, the water gone with the lye",
    near(blocks, 4.8) and lye == 0 and water == 0 and near(mixture, 14.4) and near(S.barsFor(mixture), 14.4))
blocks, lye, water, mixture = S.addFatTo(12, 8, 0, 2, nil)
check("2 blocks into it: 5 L of Lye taken with its water, 7 L of Lye left", near(blocks, 2) and near(lye, 7)
    and near(water, 8 * 7 / 12) and near(mixture, 6))
blocks, lye, water, mixture = S.addFatTo(1.25, 0, 0, 3, 1.5)
check("a pot of 1.25 L strong Lye takes half a block: 1.5 L, 1.5 bars", near(blocks, 0.5) and lye == 0 and near(mixture, 1.5))
blocks = S.addFatTo(1.5, 0, 0, 3, 1.5)
check("a pot filled to the brim with Lye has no room: the mixture is more than the lye it takes", blocks == 0)
blocks, lye, water, mixture = S.addFatTo(0.6, 0.9, 0, 3, 1.5)
check("weak lye in a pot: its 0.6 L of Lye takes 0.24 blocks, the water steams off with it", near(blocks, 0.24) and lye == 0
    and water == 0 and near(mixture, 0.72))

-- Fat items: a share by hunger
local function fat(share, fullType)
    local item = { hunger = -24 * share, kcal = 4095 * share, fullType = fullType or "Base.Lard" }
    function item:getBaseHunger() return -24 end
    function item:getHungChange() return self.hunger end
    function item:setHungChange(v) self.hunger = v end
    function item:getCalories() return self.kcal end
    function item:setCalories(v) self.kcal = v end
    for _, field in ipairs({ "Lipids", "Proteins", "Carbohydrates" }) do
        item["get" .. field] = function() return 0 end
        item["set" .. field] = function() end
    end
    function item:getFullType() return self.fullType end
    function item:isRotten() return false end
    function item:getContainer() return item.bag end
    return item
end
local carried = {}
local bag = { Remove = function(_, item) for i, it in ipairs(carried) do if it == item then table.remove(carried, i) end end end }
local xp = 0
local character = {
    getInventory = function() return { getAllEvalRecurse = function(_, test)
        local found = {}
        for _, it in ipairs(carried) do if test(it) then table.insert(found, it) end end
        return H.list(found)
    end } end,
    getPerkLevel = function() return 3 end,
    getXp = function() return { AddXP = function(_, _, n) xp = xp + n end } end,
}
local function carry(...)
    carried = {}
    for _, share in ipairs({ ... }) do
        local item = fat(share)
        item.bag = bag
        table.insert(carried, item)
    end
end
carry(1, 0.5)
check("a block and a half carried, the part one first", near(S.fatCarried(character), 1.5) and near(S.carriedFat(character)[1]:getHungChange(), -12))
check("taking 0.7: the half goes, 0.2 of the whole one, which keeps its food by its share",
    near(S.takeFat(character, 0.7), 0.7) and #carried == 1 and near(carried[1]:getHungChange(), -24 * 0.8)
    and near(carried[1].kcal, 4095 * 0.8))

-- A pot
local function pot(parts, fullType)
    local c = { fluids = parts, capacity = 1.5 }
    function c:isEmpty() return self:getAmount() <= 0 end
    function c:getAmount() local t = 0; for _, v in pairs(self.fluids) do t = t + v end; return t end
    function c:getSpecificFluidAmount(name) return self.fluids[name] or 0 end
    function c:getCapacity() return self.capacity end
    function c:Empty() self.fluids = {} end
    function c:addFluid(name, amount) self.fluids[name] = (self.fluids[name] or 0) + amount end
    local item = { fc = c, modData = {}, fullType = fullType or "Base.Pot" }
    function item:getFluidContainer() return self.fc end
    function item:getModData() return self.modData end
    function item:getFullType() return self.fullType end
    return item
end
carry(1)
local p = pot({ Lye = 1.25 })
check("a saucepan isn't a soap pot; a pot of Lye with fat carried can take it", S.potSoap(pot({ Lye = 0.5 }, "Base.Saucepan")) == nil
    and S.potFatRefusal(p, character) == nil)
check("Add Fat in the pot: half a block in, 1.5 L of Soap Mixture alone, half a block left",
    near(S.fatIntoPot(p, character), 0.5) and near(p.fc.fluids.SoapMixture, 1.5) and p.fc.fluids.Lye == nil
    and near(S.fatCarried(character), 0.5))
check("the lye taken up, Add Fat is refused", S.potFatRefusal(p, character) == "IGUI_TraditionalPreservationSalt_SoapLyeTaken")
check("brine in the pot: not soap", S.potSoap(pot({ Lye = 1, Brine = 0.2 })) == nil)

-- The cauldron (its state in ml)
carry(1, 1, 1, 1, 1)
local cauldron = {}
CauldronFluid.pourInto(cauldron, { Lye = 12000, Water = 8000 }, 20000, 90, 100)
check("Lye in its water goes into the cauldron as a blend", near(S.cauldronSoap(cauldron), 12))
check("Add Fat: 4.8 blocks, 14.4 L of Soap Mixture alone", near(S.fatIntoCauldron(cauldron, character, 100), 4.8)
    and cauldron.fluid == S.SOAP_MIXTURE and cauldron.parts == nil and near(cauldron.ml, 14400) and near(S.fatCarried(character), 0.2))
check("the cauldron's boil goes by its heat: none under 60 C, half at 72.5, full steaming",
    S.boilSpeed(55) == 0 and near(S.boilSpeed(72.5), 0.5) and S.boilSpeed(90) == 1 and near(S.boilHoursLeft(cauldron, 90), 6)
    and near(S.boilHoursLeft(cauldron, 72.5), 12) and S.boilHoursLeft(cauldron, 50) == nil)
S.stepBoil(cauldron, 4, 72.5)
check("4 h at 72.5 C count 2 steaming hours", near(cauldron[S.BOIL_KEY], 2 / 6))
S.stepBoil(cauldron, 4, 90)
check("4 more steaming: Soft Soap, the same 14.4 L", cauldron.fluid == S.SOFT_SOAP and cauldron[S.BOIL_KEY] == nil
    and near(cauldron.ml, 14400))
local watched = {}
CauldronFluid.pourInto(watched, S.SOAP_MIXTURE, 3000, 20, 100)
watched.lastHour = 100
CauldronFluid.advanceWatched(watched, 106, 20, nil, nil)
check("a cold cauldron of mixture left 6 h: nothing boils", watched.fluid == S.SOAP_MIXTURE and (watched[S.BOIL_KEY] or 0) == 0)

-- Salting out (step D): the rules
local salted, uses = S.salting(14.4, 100)
check("14.4 L of Soft Soap takes 44 salt (3 a litre), all salted", near(salted, 14.4) and uses == 44)
salted, uses = S.salting(14.4, 9)
check("9 salt salts 3 L of it", near(salted, 3) and uses == 9)
local filled, left, spent = S.curdInto(14.4, 2)
check("14.4 bars of curd and 2 molds: 6 and 6, 2.4 left, 6 L of Spent Lye", #filled == 2 and filled[1] == 6
    and near(left, 2.4) and near(spent, 6))
filled, left = S.curdInto(14.4, 3)
check("3 molds take it all: 6, 6, 2.4", #filled == 3 and near(filled[3], 2.4) and left == 0)
local whole, part = S.cutBars(2.4)
check("a mold of 2.4 bars cuts 2 bars and a part bar of 0.4", whole == 2 and near(part, 0.4))
check("6 bars cut even", select(2, S.cutBars(6)) == 0 and S.cutBars(6) == 6)

-- Salting out in the cauldron
local Uses = require "TraditionalPreservationCore/Uses"
ItemTag = ItemTag or {}
ItemTag.SALT = "base:salt"
local salt = 50
Uses.count = function() return salt end
Uses.take = function(_, _, owed) salt = salt - owed end
local soap = {}
CauldronFluid.pourInto(soap, S.SOFT_SOAP, 14400, 90, 200)
check("Soft Soap in the cauldron reads for salting", near(S.cauldronSalting(soap), 14.4))
salt = 9
check("9 salt: 3 L salted, a mix that doesn't separate", near(S.saltCauldron(soap, character, 200), 3) and soap.parts ~= nil
    and salt == 0 and near(CauldronFluid.hoursToTurn(soap) or -1, -1))
salt = 50
check("the rest salted with 35 more: Soft Soap (Salted) alone, 1 h steaming to the curd",
    near(S.saltCauldron(soap, character, 200), 11.4) and soap.fluid == S.SALTED_SOAP and soap.parts == nil
    and salt == 15 and near(CauldronFluid.hoursToTurn(soap), 1))
soap.fluid = S.SOAP_CURD
local moulds = {}
local inventoryMoulds = {}
character.getInventory = function() return {
    getAllEvalRecurse = function() return H.list({}) end,
    getAllTypeRecurse = function(_, fullType) return H.list(fullType == S.MOULD and inventoryMoulds or {}) end,
} end
local function mould()
    local m = { modData = {} }
    function m:getModData() return self.modData end
    function m:getContainer() return { Remove = function(_, it)
        for i, x in ipairs(inventoryMoulds) do if x == it then table.remove(inventoryMoulds, i) end end
    end, AddItem = function(_, it) table.insert(moulds, it) end } end
    function m:getWorldItem() return nil end
    return m
end
function instanceItem(fullType)
    local it = mould()
    it.fullType = fullType
    function it:setActualWeight(w) self.weight = w end
    function it:setCustomWeight() end
    return it
end
check("no empty mold carried: Take the Curd is refused", S.takeCurdRefusal(14.4, character) == "IGUI_TraditionalPreservationSalt_SoapNoMould")
inventoryMoulds = { mould(), mould() }
check("2 molds: 12 bars taken, 2.4 left as curd over 6 L of Spent Lye", near(S.takeCurdFromCauldron(soap, character, 300), 12)
    and #moulds == 2 and moulds[1].modData[S.BARS_KEY] == 6 and near(moulds[1].weight, 0.3 + 6 * 0.3)
    and near(CauldronFluid.partsOf(soap)[S.SOAP_CURD], 2400) and near(CauldronFluid.partsOf(soap)[S.SPENT_LYE], 6000))

-- Cutting
local filledMould = moulds[1]
character.getInventory = function() return { containsTagRecurse = function() return true end,
    AddItem = function(_, fullType) local b = instanceItem(fullType); table.insert(moulds, b); return b end } end
check("a day to set: cut refused at 10 h, allowed at 24", S.cutRefusal(filledMould, character, 310) == "IGUI_TraditionalPreservationSalt_SoapSetting"
    and S.cutRefusal(filledMould, character, 324) == nil)
local before = #moulds
check("Cut Soap: 6 Soap (Curing) and the mold back", near(S.cutSoap(filledMould, character, 324), 6) and #moulds == before + 7
    and moulds[#moulds].fullType == S.MOULD)

H.done()
