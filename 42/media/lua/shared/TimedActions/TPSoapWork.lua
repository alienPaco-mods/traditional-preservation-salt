-- Traditional Preservation (Salt & Lime): soap's hand jobs after the boil (TraditionalPreservationSaltSoap). "salt"
-- stirs the carried salt into Soft Soap, "curd" takes the risen curd into the carried empty Wooden Brick Molds, each in
-- a carried pot (target the pot) or the Stone Hearth's cauldron (target the fire); "cut" cuts a set Mold of Soap into
-- Soap (Curing) bars with a knife (target the mold).
require "TimedActions/ISBaseTimedAction"
require "TimedActions/TPAddFat"
require "TraditionalPreservationSaltSoap"

TPSoapWork = ISBaseTimedAction:derive("TPSoapWork")

local S = TraditionalPreservationSalt
local Fire = require "TraditionalPreservationCore/Fire"
local Cauldron = require "TraditionalPreservationCore/Cauldron"
local Action = require "TraditionalPreservationCore/Action"

local DURATION = { salt = 120, curd = 90, cut = 150 }

local function now() return getGameTime():getWorldAgeHours() end

function TPSoapWork:isValid()
    if self.mode == "cut" then
        return self.character:getInventory():containsRecursive(self.mould) and S.cutRefusal(self.mould, self.character, now()) == nil
    end
    local soft, curd
    if self.pot then
        if not self.character:getInventory():containsRecursive(self.pot) then return false end
        soft, _, curd = S.potSalting(self.pot)
    else
        if not self.fire:getSquare() then return false end
        local cauldron = TPAddFat.cauldronOf(self.fire)
        if not cauldron then return false end
        soft, _, curd = S.cauldronSalting(cauldron)
    end
    if self.mode == "salt" then return S.saltRefusal(soft, self.character) == nil end
    return S.takeCurdRefusal(curd, self.character) == nil
end

function TPSoapWork:waitToStart()
    if self.fire then self.character:faceThisObject(self.fire) end
    return self.character:shouldBeTurning()
end

function TPSoapWork:start()
    self:setActionAnim(self.mode == "cut" and CharacterActionAnims.Craft or "Loot")
end

function TPSoapWork:complete()
    if self.mode == "cut" then
        S.cutSoap(self.mould, self.character, now())
        return true
    end
    if self.pot then
        if self.mode == "salt" then S.saltPot(self.pot, self.character) else S.takeCurdFromPot(self.pot, self.character, now()) end
        return true
    end
    local state, kettle, attachment = Fire.kettleNow(self.fire)
    if not state or attachment.id ~= Cauldron.ID then return true end
    if self.mode == "salt" then
        S.saltCauldron(state, self.character, now(), kettle)
    else
        S.takeCurdFromCauldron(state, self.character, now(), kettle)
    end
    Fire.redraw(self.fire)
    return true
end

function TPSoapWork:perform()
    ISBaseTimedAction.perform(self)
end

function TPSoapWork:getDuration()
    return Action.duration(self.character, DURATION[self.mode])
end

-- mode "salt" or "curd" (target a carried pot, or a fire with the Cauldron fitted) or "cut" (target a Mold of Soap).
function TPSoapWork:new(character, mode, target)
    local o = ISBaseTimedAction.new(self, character)
    o.mode = mode
    if mode == "cut" then
        o.mould = target
    elseif instanceof(target, "IsoObject") then
        o.fire = target
    else
        o.pot = target
    end
    o.maxTime = o:getDuration()
    return o
end
