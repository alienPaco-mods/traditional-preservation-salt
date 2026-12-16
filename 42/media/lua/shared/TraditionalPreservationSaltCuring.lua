-- Traditional Preservation (Salt & Lime): curing soap, soap's last step (NewChains_Design section 4; mock
-- art/soap_mock.png 6, look A). Soap (Curing) bars dry and harden on TP Core's Drying Frame (Rack.kind "soap"), laid on
-- boards along its rails: CURE_HOURS at full speed (15 C or warmer), half from 5 to 10 C, nothing at 0 C or below
-- (CURE_CURVE, straight between); still air (a shut room, a basement) halves it, so does damp outside air over
-- CURE_DAMP; in the open nothing cures while it rains. By a fire (TP Core's Fireside) at the fire's heat, the fire
-- drawing the air, and dry. It never spoils. Off the frame (carried, in a crate) a bar cures at OFF_FRAME_SPEED by the
-- clock, wherever it is. Done, a bar is vanilla Soap (Base.Soap2), full, or a part bar's share of its uses.
-- The weather past a temperature (humidity, rain) is this mod's own reading (S.recordSoapWeather), on its own ledger.
TraditionalPreservationSalt = TraditionalPreservationSalt or {}
local S = TraditionalPreservationSalt
require "TraditionalPreservationSaltSoap"
local Weather = require "TraditionalPreservationCore/Weather"
local Fireside = require "TraditionalPreservationCore/Fireside"
local Rack = require "TraditionalPreservationCore/Rack"
local Action = require "TraditionalPreservationCore/Action"
local Tiles = require "TraditionalPreservationSalt/Tiles"

S.CURE_KIND = "soap"
S.CURE_HOURS = 28 * 24
S.CURE_CURVE = { { 0, 0 }, { 5, 0.5 }, { 10, 0.5 }, { 15, 1 } }
S.CURE_PLACE_SPEED = { Open = 1, Covered = 1, AiredRoom = 1, Sheltered = 0.5, Basement = 0.5 }
S.CURE_OUTSIDE_AIR = { Open = true, Covered = true, AiredRoom = true }
S.CURE_DAMP = 0.8
S.CURE_DAMP_SPEED = 0.5
S.OFF_FRAME_SPEED = 1 / 3
S.SOAP = "Base.Soap2"
S.SOAP_USES = 20
-- Its ledger and process, and the hours a bar has cured (on a Soap (Curing) off the frame, with the hour last seen):
-- save keys, never rename them.
S.CURE_PROCESS = "soapCure"
S.CURE_LEDGER_KEY = "TraditionalPreservationSaltSoap"
S.CURED_KEY = "tpsSoapCured"
S.CURED_AT_KEY = "tpsSoapCuredAt"

local NO_PROCESSES = {}

function S.newSoapLedger(now)
    return Weather.newLedger(now, NO_PROCESSES)
end

-- The ledger, its totals filled for every place.
function S.soapLedger()
    local ledger = Weather.getLedger(S.CURE_LEDGER_KEY, S.newSoapLedger)
    for _, place in ipairs(Weather.PLACES) do
        local key = S.CURE_PROCESS .. place
        ledger[key] = ledger[key] or 0
    end
    return ledger
end

-- The rate of curing at a place: a full-speed hour's share an hour.
function S.cureRate(celsius, place, humidity, raining)
    if place == "Open" and raining then return 0 end
    local rate = Weather.curve(S.CURE_CURVE, celsius) * (S.CURE_PLACE_SPEED[place] or 0.5)
    if S.CURE_OUTSIDE_AIR[place] and humidity and humidity > S.CURE_DAMP then rate = rate * S.CURE_DAMP_SPEED end
    return rate
end

-- By a fire: its heat, the air it draws (at least an aired room's) and dry.
function S.cureFireRate(celsius, placeWithoutFire)
    local speed = math.max(S.CURE_PLACE_SPEED[placeWithoutFire] or 0.5, S.CURE_PLACE_SPEED.AiredRoom)
    return Weather.curve(S.CURE_CURVE, celsius) * speed
end

-- One reading: the places' temperatures moved on, then each place's curing since the last at its rate now.
function S.recordSoapWeather(now, temperature, humidity, raining)
    local ledger = S.soapLedger()
    local hours = now - (ledger.lastHour or now)
    Weather.advance(ledger, now, temperature, NO_PROCESSES)
    ledger.soapHumidity = humidity
    for _, place in ipairs(Weather.PLACES) do
        local rate = S.cureRate(Weather.placeTemperature(ledger, place), place, humidity, raining)
        ledger[S.CURE_PROCESS .. place .. "Rate"] = rate
        if hours > 0 then ledger[S.CURE_PROCESS .. place] = ledger[S.CURE_PROCESS .. place] + rate * hours end
    end
end

-- Where a frame stands, as the ledger keeps it.
function S.cureLedgerPlace(place)
    for _, known in ipairs(Weather.PLACES) do
        if known == place then return place end
    end
    return "Sheltered"
end

-- A bar's share of a bar (a part bar's from the mold).
function S.barShare(item)
    return item:getModData()[S.SHARE_KEY] or 1
end

-- The finished soap a bar of share makes: vanilla Soap with that share of its uses.
function S.soapOf(share)
    local soap = instanceItem(S.SOAP)
    if share < 1 then soap:setCurrentUses(math.max(1, math.floor(S.SOAP_USES * share + 0.5))) end
    return soap
end

-- Off the frame: a bar cures at OFF_FRAME_SPEED by the clock from when it was last seen (or first seen now). Done, it
-- is swapped for vanilla Soap where it lies. Returns the item it is now.
function S.cureLook(item, now)
    if item:getFullType() ~= S.SOAP_CURING then return item end
    local modData = item:getModData()
    local seen = modData[S.CURED_AT_KEY] or now
    modData[S.CURED_KEY] = (modData[S.CURED_KEY] or 0) + math.max(now - seen, 0) * S.OFF_FRAME_SPEED
    modData[S.CURED_AT_KEY] = now
    if modData[S.CURED_KEY] < S.CURE_HOURS then return item end
    return Action.replaceItem(item, S.soapOf(S.barShare(item))) or item
end

-- Hours until a bar off the frame is cured.
function S.cureHoursLeftOffFrame(item)
    return math.max(S.CURE_HOURS - (item:getModData()[S.CURED_KEY] or 0), 0) / S.OFF_FRAME_SPEED
end

-- On the frame

-- Why a bar can't go on a hanger, or nil: the Drying Frame only.
function S.cureRefusal(item, hanger)
    if hanger and hanger.name ~= "frame" then return "SoapFrameOnly" end
    return nil
end

local function newPiece(item, place, now, ledger)
    ledger = ledger or S.soapLedger()
    local modData = item:getModData()
    -- Its time off the frame since it was last seen counts first.
    local cured = (modData[S.CURED_KEY] or 0) + math.max(now - (modData[S.CURED_AT_KEY] or now), 0) * S.OFF_FRAME_SPEED
    return { fullType = S.SOAP_CURING, weight = item:getActualWeight(), name = item:getDisplayName(),
        share = S.barShare(item), cured = cured, place = place, seen = now,
        marks = { [S.CURE_PROCESS] = Weather.mark({}, ledger, S.CURE_PROCESS) } }
end

-- A piece's curing rate now: by the fire noted at its last look while its fuel lasts, else its place's.
function S.pieceCureRate(piece, ledger, now)
    now = now or getGameTime():getWorldAgeHours()
    if piece.firePlace and (piece.fireUntil == nil or piece.fireUntil > now) then
        return S.cureFireRate(Fireside.fireC(piece.firePlace, ledger) or 0, piece.placeWithoutFire)
    end
    return ledger[S.CURE_PROCESS .. S.cureLedgerPlace(piece.place) .. "Rate"] or 0
end

-- Brings a piece up to now (Core's Rack.update): the curing at its place since its marks (by a fire, the fire's
-- heat while its fuel lasted). Returns whether it cured at all.
local function updatePiece(piece, place, now, _, ledger, fireside)
    ledger = ledger or S.soapLedger()
    place = S.cureLedgerPlace(place)
    piece.place = place
    local gain
    if piece.firePlace then
        gain = Fireside.catchUp(piece, piece.marks[S.CURE_PROCESS], ledger, S.CURE_PROCESS, piece.firePlace,
            function(celsius) return S.cureFireRate(celsius, piece.placeWithoutFire) end)
    else
        gain = Weather.catchUp(piece.marks[S.CURE_PROCESS], ledger, S.CURE_PROCESS, place)
    end
    piece.firePlace = fireside and fireside.place or nil
    piece.fireUntil = fireside and fireside.untilHour or nil
    piece.placeWithoutFire = fireside and place or nil
    piece.seen = now
    piece.cured = piece.cured + math.max(gain, 0)
    return gain > 0
end

local function finished(piece)
    return piece.cured >= S.CURE_HOURS
end

function S.cureProgress(piece)
    return math.min(piece.cured / S.CURE_HOURS, 1), false
end

-- What it comes off as: vanilla Soap once cured, else Soap (Curing) carrying its hours.
function S.cureOutput(piece, now)
    if finished(piece) then return S.soapOf(piece.share or 1) end
    local bar = instanceItem(S.SOAP_CURING)
    local modData = bar:getModData()
    modData[S.CURED_KEY] = piece.cured
    modData[S.CURED_AT_KEY] = now or getGameTime():getWorldAgeHours()
    if (piece.share or 1) < 1 then
        modData[S.SHARE_KEY] = piece.share
        bar:setActualWeight(S.CURD_WEIGHT * piece.share)
        bar:setCustomWeight(true)
    end
    return bar
end

function S.cureOutputType(piece)
    return finished(piece) and S.SOAP or S.SOAP_CURING
end

-- A spot's look: curing while any is not yet cured, else cured.
local function spotLook(pieces)
    for _, piece in ipairs(pieces) do
        if not finished(piece) then return 0 end
    end
    return 1
end

function S.cureSpotSprite(look, slot, faceIndex)
    return Tiles.PREFIX .. (Tiles.SOAP_SPOTS + (look * Tiles.FRAME_SPOTS + slot - 1) * Tiles.FACE_COUNT + faceIndex)
end

Rack.kind({
    id = S.CURE_KIND,
    owner = "Salt",
    takes = function(item) return item:getFullType() == S.SOAP_CURING end,
    refusal = S.cureRefusal,
    piece = newPiece,
    update = updatePiece,
    finished = finished,
    progress = S.cureProgress,
    output = S.cureOutput,
    outputType = S.cureOutputType,
    group = function() return 0 end,
    spot = spotLook,
    sprite = function(_, look, slot, faceIndex) return S.cureSpotSprite(look, slot, faceIndex) end,
})
