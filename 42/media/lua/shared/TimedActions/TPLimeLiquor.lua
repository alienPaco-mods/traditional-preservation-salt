-- Traditional Preservation (Salt & Lime): stirring Slaked Lime into a carried container's Potash Liquor (S.limeLiquor),
-- the soap chain's lye.
require "TimedActions/ISBaseTimedAction"
require "TraditionalPreservationSaltLye"

TPLimeLiquor = ISBaseTimedAction:derive("TPLimeLiquor")

local S = TraditionalPreservationSalt
local Action = require "TraditionalPreservationCore/Action"

TPLimeLiquor.TICKS_PER_LITRE = 30
TPLimeLiquor.MOST_TICKS = 300

function TPLimeLiquor:isValid()
    return self.character:getInventory():containsRecursive(self.item) and S.lyeRefusal(self.item, self.character) == nil
end

function TPLimeLiquor:start()
    self:setActionAnim(CharacterActionAnims.Craft)
end

function TPLimeLiquor:complete()
    return S.limeLiquor(self.item, self.character) > 0
end

function TPLimeLiquor:perform()
    ISBaseTimedAction.perform(self)
end

function TPLimeLiquor:getDuration()
    local liquor = S.limeableLiquor(self.item:getFluidContainer()) or 0
    return Action.duration(self.character, math.min(TPLimeLiquor.TICKS_PER_LITRE * math.max(1, math.floor(liquor)), TPLimeLiquor.MOST_TICKS))
end

function TPLimeLiquor:new(character, item)
    local o = ISBaseTimedAction.new(self, character)
    o.item = item
    o.maxTime = o:getDuration()
    return o
end
