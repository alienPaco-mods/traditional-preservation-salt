-- Checks curing soap (soap's last step): the curve (0 C nothing, 5-10 C half, 15 C full, straight between), still air
-- and damp halving it, rain in the open stopping it, a bar on TP Core's Drying Frame curing on this mod's ledger to
-- vanilla Soap (a part bar to its share of the uses), and a bar off the frame curing a third as fast by the clock. Run
-- from the mod folder: luajit tests/test_curing.lua
local H = dofile((os.getenv("TPCORE") or "../TraditionalPreservationCore") .. "/tests/harness.lua")
local check, near = H.check, H.near
H.useModPaths()
H.installClock(100)
H.installModData()
H.installEvents()
H.installGetText()
Fluid = { Get = function(name) return name end }
function getScriptManager() return { FindItem = function() return nil end } end

require "TraditionalPreservationSaltCuring"
local Rack = require "TraditionalPreservationCore/Rack"
local S = TraditionalPreservationSalt

-- The rules
check("the table: 0 C none, 2.5 C a quarter, 5-10 C half, 12.5 C three quarters, 15 C full",
    S.cureRate(0, "Open") == 0 and near(S.cureRate(2.5, "Open"), 0.25) and near(S.cureRate(5, "Open"), 0.5)
    and near(S.cureRate(10, "Open"), 0.5) and near(S.cureRate(12.5, "Open"), 0.75) and S.cureRate(20, "Open") == 1)
check("still air halves it; an aired room is full", near(S.cureRate(20, "Sheltered"), 0.5) and near(S.cureRate(20, "Basement"), 0.5)
    and S.cureRate(20, "AiredRoom") == 1)
check("damp outside air over 80 percent halves it; rain in the open stops it, not under a roof",
    near(S.cureRate(20, "Covered", 0.85), 0.5) and S.cureRate(20, "Covered", 0.7) == 1 and S.cureRate(20, "Open", 0.5, true) == 0
    and S.cureRate(20, "Covered", 0.5, true) == 1)
check("by a fire: its heat and the air it draws", S.cureFireRate(28, "Sheltered") == 1)
check("28 days at full speed", S.CURE_HOURS == 672)

-- Items
local function bar(share)
    local item = { modData = {}, fullType = S.SOAP_CURING, weight = 0.3 * (share or 1) }
    if share then item.modData[S.SHARE_KEY] = share end
    function item:getModData() return self.modData end
    function item:getFullType() return self.fullType end
    function item:getActualWeight() return self.weight end
    function item:getDisplayName() return "Soap (Curing)" end
    function item:setActualWeight(w) self.weight = w end
    function item:setCustomWeight() end
    function item:setCurrentUses(n) self.uses = n end
    function item:getContainer() return self.bag end
    function item:getWorldItem() return nil end
    return item
end
function instanceItem(fullType) local it = bar(); it.fullType = fullType; return it end
local replaced = {}
local bag = { Remove = function() end, AddItem = function(_, it) table.insert(replaced, it) end }

-- Off the frame
local loose = bar()
loose.bag = bag
S.cureLook(loose, 100)
S.cureLook(loose, 100 + 24 * 30)
check("off the frame 30 days: 10 days' curing (a third)", near(loose.modData[S.CURED_KEY], 240)
    and near(S.cureHoursLeftOffFrame(loose), (672 - 240) * 3))
local part = bar(0.4)
part.bag = bag
part.modData[S.CURED_KEY], part.modData[S.CURED_AT_KEY] = 660, 100
local became = S.cureLook(part, 100 + 36)
check("a part bar cured off the frame: vanilla Soap with 8 of its 20 uses", became.fullType == S.SOAP and became.uses == 8)

-- On the frame, on the ledger
local rack, hanger = {}, { name = "frame" }
local item = bar()
item.modData[S.CURED_KEY], item.modData[S.CURED_AT_KEY] = 30, 100
check("the frame takes it; a Hanging Beam doesn't", Rack.refusal(rack, hanger, "AiredRoom", item) == nil
    and Rack.refusal(rack, { name = "medium" }, "AiredRoom", item) == "SoapFrameOnly")
local ledger = S.soapLedger()
ledger.lastHour = 100
S.recordSoapWeather(100, 20, 0.5, false)
S.recordSoapWeather(112, 20, 0.5, false)
local piece = Rack.hang(rack, item, "AiredRoom", 112)
check("hung 12 h after its last look off the frame: 30 + 4 h cured", near(piece.cured, 34))
S.recordSoapWeather(112 + 24 * 10, 20, 0.5, false)
Rack.update(rack, "AiredRoom", 112 + 24 * 10, nil)
check("10 days in an aired room at 20 C: 240 h more", near(piece.cured, 274, 0.5) and not Rack.done(piece))
S.recordSoapWeather(112 + 24 * 30, 20, 0.5, false)
Rack.update(rack, "AiredRoom", 112 + 24 * 30, nil)
local soap = Rack.output(piece, 112 + 24 * 30)
check("cured: done, and it comes off as vanilla Soap, full", Rack.done(piece) and soap.fullType == S.SOAP and soap.uses == nil)
local early = Rack.hang(rack, bar(0.4), "AiredRoom", 112 + 24 * 30)
local off = Rack.output(early, 112 + 24 * 30)
check("taken off early: a Soap (Curing) carrying its hours and its share", off.fullType == S.SOAP_CURING
    and off.modData[S.SHARE_KEY] == 0.4 and off.modData[S.CURED_KEY] ~= nil)

H.done()
