-- Traditional Preservation (Salt & Lime): boiling soap on the player's side (TraditionalPreservationSaltSoap; mock
-- art/soap_mock.png 5a-5b). Add Fat on a carried pot of Lye; on the Stone Hearth's cauldron, Add Fat in its menu and
-- as a button in Stone Hearth Info, the tank's words (how much more fat the lye takes, the bars to come) and notes
-- (TP Core's CauldronUI.addMenu, addRows, addTank, addNotes). TPAddFat does the work.
require "TimedActions/TPAddFat"
local UI = require "TraditionalPreservationCore/UI"
local CauldronUI = require "TraditionalPreservationCore/CauldronUI"

local S = TraditionalPreservationSalt
local KEY = "IGUI_TraditionalPreservationSalt_"
local FAT_ICON = "Item_Lard"
local say = UI.say

local function one(value) return string.format("%.1f", value) end

-- What Add Fat on a vessel holding lye, water and mixture (litres, capacity) would do: { title, tooltip, enabled }.
local function fatAction(playerObj, refusal, lye, water, mixture, capacity)
    local action = { title = getText("ContextMenu_TraditionalPreservationSalt_AddFat"), icon = FAT_ICON }
    if refusal then
        action.tooltip = say(refusal, tostring(S.SOAP_SKILL))
        return action
    end
    local blocks, lyeLeft, _, mixtureNow = S.addFatTo(lye, water, mixture, S.fatCarried(playerObj), capacity)
    action.enabled = true
    if lyeLeft > 0 then
        action.tooltip = say(KEY .. "SoapAddShort", one(blocks), one(lye), one(S.blocksForLye(lyeLeft)))
    else
        action.tooltip = say(KEY .. "SoapAddHelp", one(blocks), one(lye), one(mixtureNow), one(S.barsFor(mixtureNow)),
            tostring(S.BOIL_HOURS))
    end
    return action
end

local function addOption(menu, action, fn)
    local option = menu:addOption(action.title, nil, fn)
    option.iconTexture = getTexture(action.icon)
    if action.enabled then UI.tooltip(option, action.tooltip) else UI.disable(option, action.tooltip) end
end

-- A pot

Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context, items)
    local pot = UI.firstSelected(items, function(item)
        local lye = S.potSoap(item)
        return lye ~= nil and lye > 0
    end)
    if not pot then return end
    local playerObj = getSpecificPlayer(playerNum)
    local lye, water, mixture = S.potSoap(pot)
    local action = fatAction(playerObj, S.potFatRefusal(pot, playerObj), lye, water, mixture, pot:getFluidContainer():getCapacity())
    addOption(context, action, function()
        ISInventoryPaneContextMenu.transferIfNeeded(playerObj, pot)
        ISTimedActionQueue.add(TPAddFat:new(playerObj, "pot", pot))
    end)
end)

-- The cauldron

local function cauldronAction(playerObj, cauldron)
    local lye, water, mixture = S.cauldronSoap(cauldron)
    if not lye or lye <= 0 then return nil end
    return fatAction(playerObj, S.cauldronFatRefusal(cauldron, playerObj), lye, water, mixture, nil)
end

local function onCauldron(playerObj, fire)
    if not luautils.walkAdj(playerObj, fire:getSquare(), true) then return end
    ISTimedActionQueue.add(TPAddFat:new(playerObj, "cauldron", fire))
end

CauldronUI.addMenu(function(menu, playerObj, fire, cauldron)
    local action = cauldronAction(playerObj, cauldron)
    if action then addOption(menu, action, function() onCauldron(playerObj, fire) end) end
end)

CauldronUI.addRows(function(window, y, fireView)
    local cauldron, playerObj, fire = fireView.part, fireView.playerObj, fireView.fire
    local action = cauldron and cauldronAction(playerObj, cauldron)
    if not action then return y end
    return window:buttonRow(y, { { title = action.title, icon = action.icon, enabled = action.enabled, tooltip = action.tooltip,
        onClick = function() onCauldron(playerObj, fire) end } })
end)

CauldronUI.addTank(function(fireView, tank)
    local cauldron = fireView.part
    local lye, _, mixture = cauldron and S.cauldronSoap(cauldron)
    if lye and lye > 0 then
        tank.under = say(KEY .. "SoapTankMore", one(S.blocksForLye(lye)))
    elseif mixture and mixture > 0 then
        tank.under = say(KEY .. "SoapTankBars", one(S.barsFor(mixture)))
        local hours = S.boilHoursLeft(cauldron)
        if hours then
            tank.state = say(KEY .. "SoapBoiling", UI.shortDuration(hours))
        else
            tank.state = say(KEY .. "SoapTooCool", UI.degrees(S.BOIL_CURVE[1][1]))
        end
    elseif cauldron and cauldron.fluid == S.SOFT_SOAP and not cauldron.parts then
        tank.under = say(KEY .. "SoapTankBars", one(S.barsFor((cauldron.ml or 0) / 1000)))
    end
end)

CauldronUI.addNotes(function(fireView, notes)
    local cauldron = fireView.part
    local lye, _, mixture = cauldron and S.cauldronSoap(cauldron)
    if lye and lye > 0 then
        table.insert(notes, say(KEY .. "SoapNoteLye", one(S.LYE_PER_BLOCK)))
    elseif mixture and mixture > 0 then
        table.insert(notes, say(KEY .. "SoapNoteBoilCauldron", tostring(S.BOIL_HOURS), UI.degrees(S.BOIL_CURVE[1][1])))
    end
end)
