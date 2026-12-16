-- Traditional Preservation (Salt & Lime): curing soap on the player's side (TraditionalPreservationSaltCuring; mock
-- art/soap_mock.png 6a). The soap's part of TP Core's Drying Frame menu and window (RackUI.kind: hang the carried Soap
-- (Curing), a row a bar with its share cured and the time left, the band, the place's damp); the bars off the frame
-- looked at every hour, carried and in the containers shown, curing at a third and turning to Soap where they lie; a
-- bar's tooltip line.
require "TraditionalPreservationSaltCuring"
local UI = require "TraditionalPreservationCore/UI"
local CoreRackUI = require "TraditionalPreservationCore/RackUI"
local Rack = require "TraditionalPreservationCore/Rack"
local InfoWindow = require "TraditionalPreservationCore/InfoWindow"
local Weather = require "TraditionalPreservationCore/Weather"
local Holds = require "TraditionalPreservationCore/Holds"
local ItemTooltip = require "TraditionalPreservationCore/ItemTooltip"

local S = TraditionalPreservationSalt
local KEY = "IGUI_TraditionalPreservationSalt_"
local DONE_COLOUR, GOOD_COLOUR, SLOW_COLOUR = { 0.35, 0.7, 0.35 }, { 0.35, 0.6, 0.3 }, { 0.75, 0.55, 0.2 }
local LOAD_COLOUR = { 0.59, 0.51, 0.39 }

local function now() return getGameTime():getWorldAgeHours() end

-- Hours until cured at its speed now; nil when nothing cures it.
local function hoursLeft(piece, ledger)
    local speed = S.pieceCureRate(piece, ledger)
    if speed <= 0 then return nil end
    return math.max(S.CURE_HOURS - piece.cured, 0) / speed
end

local function iconOfType(fullType)
    local script = getScriptManager():FindItem(fullType)
    return script and script:getNormalTexture()
end

-- One list row a bar: its share cured and the time left (days); paused or slowed with why.
local function soapRow(piece, ledger)
    local share = S.cureProgress(piece)
    local fullType = S.cureOutputType(piece)
    local row = { name = getItemNameFromFullType(fullType), tab = getText(KEY .. "SoapCureTab"), tabOrder = 70,
        share = share, colour = GOOD_COLOUR, icon = iconOfType(fullType) }
    local left = hoursLeft(piece, ledger)
    if piece.cured >= S.CURE_HOURS then
        row.text, row.colour = getText(KEY .. "SoapCureDone"), DONE_COLOUR
    elseif not left then
        row.text, row.colour, row.stopped = UI.say(KEY .. "SoapCurePaused", UI.percent(share)), SLOW_COLOUR, true
    else
        row.text = UI.say(KEY .. "SoapCureIn", UI.percent(share), UI.durationText(left))
        if S.pieceCureRate(piece, ledger) < 1 then row.colour = SLOW_COLOUR end
    end
    return row
end

local function band(rows)
    local count, done, stopped = #rows, 0, 0
    for _, row in ipairs(rows) do
        if row.colour == DONE_COLOUR then done = done + 1 end
        if row.stopped then stopped = stopped + 1 end
    end
    if count == 0 then return { KEY .. "SoapBandEmpty", getText(KEY .. "SoapBandEmptyText"), InfoWindow.BAND_IDLE } end
    if done == count then return { KEY .. "SoapBandDone", getText(KEY .. "SoapBandDoneText"), InfoWindow.BAND_WORKING } end
    if stopped > 0 then
        return { KEY .. "SoapBandPaused", UI.say(KEY .. "SoapBandPausedText", tostring(stopped), tostring(count)), InfoWindow.BAND_WAITING }
    end
    return { KEY .. "SoapBandCuring", UI.say(KEY .. "SoapBandCuringText", tostring(done), tostring(count)), InfoWindow.BAND_WORKING }
end

local function holding(rack, hanger)
    local limits = Rack.LIMITS[hanger.name]
    local count, weight = Rack.count(rack), Rack.weight(rack)
    return { kind = "cells", name = getText(KEY .. "SoapLoad"),
        amount = UI.say(KEY .. "SoapLoadWeight", string.format("%.1f", weight), tostring(limits.total)),
        state = UI.say(KEY .. "SoapLoadPieces", tostring(count), tostring(limits.pieces)),
        share = math.max(count / limits.pieces, weight / limits.total), colour = LOAD_COLOUR }
end

local function waitText(rack)
    if #(rack.pieces or {}) == 0 then return getText(KEY .. "SoapBandEmptyText") end
    local ledger, soonest = S.soapLedger(), nil
    for _, piece in ipairs(rack.pieces) do
        local left = hoursLeft(piece, ledger)
        if left and (not soonest or left < soonest) then soonest = left end
    end
    return soonest and UI.say(KEY .. "SoapNoneCured", UI.durationText(soonest)) or getText(KEY .. "SoapNoneCuring")
end

local function view(station, rack, place)
    local ledger = S.soapLedger()
    local hanger = Rack.hangerOf(station)
    local rows = {}
    for _, piece in ipairs(rack.pieces or {}) do
        if piece.kind == S.CURE_KIND then
            local row = soapRow(piece, ledger)
            row.pieceId = piece.id
            table.insert(rows, row)
        end
    end
    local ledgerPlace = S.cureLedgerPlace(place)
    -- Its rows and notes only where soap can lie (the Drying Frame): an empty rack shows every kind's.
    local stationRows, notes = {}, {}
    if hanger and hanger.name == "frame" then
        if S.CURE_OUTSIDE_AIR[ledgerPlace] then
            table.insert(stationRows, { KEY .. "SoapDamp", UI.percent(ledger.soapHumidity or 0) })
        elseif not Rack.firesideOf(station, now()) then
            table.insert(stationRows, { KEY .. "SoapAir", getText(KEY .. "SoapStillAir") })
        end
        notes = { getText(KEY .. "SoapNoteDrag"), getText(KEY .. "SoapNoteCure") }
    end
    return { band = band(rows), place = place, temperature = Weather.placeTemperature(ledger, ledgerPlace),
        stationRows = stationRows, holding = holding(rack, hanger), pieces = rows, notes = notes,
        doneIds = Rack.pieceIds(rack, true), allIds = Rack.pieceIds(rack), waitText = waitText(rack),
        doneIcon = CoreRackUI.firstDoneIcon(rack) }
end

local REFUSALS = { SoapFrameOnly = KEY .. "SoapFrameOnly" }

local function fitting(rack, hanger, items)
    local limits = Rack.LIMITS[hanger.name]
    local count, weight = Rack.count(rack), Rack.weight(rack)
    local take, takeWeight, refused = {}, weight, nil
    for _, item in ipairs(items) do
        local why = S.cureRefusal(item, hanger)
        if why then
            refused = refused or getText(REFUSALS[why])
        elseif count + #take >= limits.pieces or takeWeight + item:getActualWeight() > limits.total then
            refused = refused or getText(KEY .. "SoapRackFull")
        else
            table.insert(take, item)
            takeWeight = takeWeight + item:getActualWeight()
        end
    end
    return take, refused, count, weight, takeWeight, limits
end

local function hangGroups(rack, hanger, place, playerObj)
    local items = UI.findItems(playerObj, function(item) return item:getFullType() == S.SOAP_CURING end)
    if #items == 0 then return {} end
    local take, refused = fitting(rack, hanger, items)
    local row = { label = getItemNameFromFullType(S.SOAP_CURING), icon = items[1]:getTexture(),
        pieces = #take > 0 and take or items, room = #take, refusal = #take == 0 and refused or nil,
        noRoom = getText(KEY .. "SoapRackFull"), help = getText(KEY .. "SoapHangHelp") }
    return { { group = S.CURE_KIND, label = getText("ContextMenu_TraditionalPreservationSalt_RackHang_soap"), rows = { row },
        refusal = row.refusal } }
end

local function dropJudge(rack, hanger, place, items)
    local take, refused, count, weight, takeWeight, limits = fitting(rack, hanger, items)
    if #take == 0 then return { take = take, lines = { refused or getText(KEY .. "SoapRackFull") }, refused = refused, cells = 0 } end
    local function share(c, w) return math.max(c / limits.pieces, w / limits.total) end
    return { take = take, lines = { UI.say(KEY .. "SoapDropHang", tostring(#take), tostring(#items)) },
        refused = #take < #items and refused or nil,
        cells = Holds.filledCells({ share = share(count + #take, takeWeight) }) - Holds.filledCells({ share = share(count, weight) }) }
end

-- A Mold of Soap dragged onto a rack: cut it first.
local function refuseItem(item)
    if item:getFullType() == S.SOAP_MOULD then return getText(KEY .. "SoapCutFirst") end
    return nil
end

CoreRackUI.kind(S.CURE_KIND, { view = view, hangGroups = hangGroups, dropJudge = dropJudge, waitText = waitText,
    refuseItem = refuseItem })

-- Off the frame: every hour, the bars carried and in the containers the loot window shows.
local function lookIn(container)
    if not container then return end
    local bars = container:getAllTypeRecurse(S.SOAP_CURING)
    local seen = {}
    for i = 0, bars:size() - 1 do table.insert(seen, bars:get(i)) end
    local at = now()
    for _, bar in ipairs(seen) do S.cureLook(bar, at) end
end

Events.EveryHours.Add(function()
    for i = 0, getNumActivePlayers() - 1 do
        local player = getSpecificPlayer(i)
        if player then lookIn(player:getInventory()) end
    end
end)
Events.OnRefreshInventoryWindowContainers.Add(function(page, reason)
    if reason ~= "end" then return end
    for _, button in ipairs(page.backpacks or {}) do lookIn(button.inventory) end
end)

ItemTooltip.add(function(item)
    if item:getFullType() ~= S.SOAP_CURING then return nil end
    local cured = math.min((item:getModData()[S.CURED_KEY] or 0) / S.CURE_HOURS, 1)
    return UI.say(KEY .. "SoapCuringLine", UI.percent(cured), string.format("%.0f", S.cureHoursLeftOffFrame(item) / 24))
end)
