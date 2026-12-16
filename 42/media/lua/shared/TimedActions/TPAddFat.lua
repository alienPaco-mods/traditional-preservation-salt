-- Traditional Preservation (Salt & Lime): fat into lye, soap's third step (TraditionalPreservationSaltSoap). "pot" puts
-- the carried fat into a carried pot's Lye, "cauldron" into the Stone Hearth's cauldron, as much as the lye takes and
-- the vessel holds; the lot is Soap Mixture once no Lye is left.
require "TimedActions/ISBaseTimedAction"
require "TraditionalPreservationSaltSoap"

TPAddFat = ISBaseTimedAction:derive("TPAddFat")

local S = TraditionalPreservationSalt
local Fire = require "TraditionalPreservationCore/Fire"
local Cauldron = require "TraditionalPreservationCore/Cauldron"
local Action = require "TraditionalPreservationCore/Action"

local TICKS_A_BLOCK = 60

-- The fire's cauldron state, as saved (isValid runs often), or nil when the Cauldron isn't fitted.
function TPAddFat.cauldronOf(fire)
    local state, _, attachment = Fire.kettleOf(fire)
    if not attachment or attachment.id ~= Cauldron.ID then return nil end
    return state
end

function TPAddFat:isValid()
    if self.mode == "pot" then
        return self.character:getInventory():containsRecursive(self.pot) and S.potFatRefusal(self.pot, self.character) == nil
    end
    if not self.fire:getSquare() then return false end
    local cauldron = TPAddFat.cauldronOf(self.fire)
    return cauldron ~= nil and S.cauldronFatRefusal(cauldron, self.character) == nil
end

function TPAddFat:waitToStart()
    if self.fire then self.character:faceThisObject(self.fire) end
    return self.character:shouldBeTurning()
end

function TPAddFat:start()
    self:setActionAnim("Loot")
end

function TPAddFat:complete()
    if self.mode == "pot" then
        S.fatIntoPot(self.pot, self.character)
        return true
    end
    local state, kettle, attachment = Fire.kettleNow(self.fire)
    if not state or attachment.id ~= Cauldron.ID then return true end
    S.fatIntoCauldron(state, self.character, getGameTime():getWorldAgeHours(), kettle)
    Fire.redraw(self.fire)
    return true
end

function TPAddFat:perform()
    ISBaseTimedAction.perform(self)
end

function TPAddFat:getDuration()
    return Action.duration(self.character, TICKS_A_BLOCK * math.max(1, math.ceil(S.fatCarried(self.character))))
end

-- mode "pot" (target the carried pot) or "cauldron" (target the fire).
function TPAddFat:new(character, mode, target)
    local o = ISBaseTimedAction.new(self, character)
    o.mode = mode
    if mode == "pot" then o.pot = target else o.fire = target end
    o.maxTime = o:getDuration()
    return o
end
