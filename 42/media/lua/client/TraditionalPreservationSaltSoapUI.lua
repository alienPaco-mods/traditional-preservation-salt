-- Traditional Preservation (Salt & Lime): boiling soap on the player's side (TraditionalPreservationSaltSoap; mock
-- art/soap_mock.png 5a-5b). Add Fat on a carried pot of Lye; on the Stone Hearth's cauldron, Add Fat in its menu and
-- as a button in Stone Hearth Info, the tank's words (how much more fat the lye takes, the bars to come) and notes
-- (TP Core's CauldronUI.addMenu, addRows, addTank, addNotes). TPAddFat does the work. Then salting out (5c-5d): Stir
-- In Salt and Take the Curd on a pot and on the cauldron (menu and Info buttons), the tank's words; Cut Soap on a Mold
-- of Soap, and its tooltip line (TP Core's ItemTooltip). TPSoapWork does those.
require "TimedActions/TPAddFat"
require "TimedActions/TPSoapWork"
local UI = require "TraditionalPreservationCore/UI"
local CauldronUI = require "TraditionalPreservationCore/CauldronUI"
local ItemTooltip = require "TraditionalPreservationCore/ItemTooltip"
local Uses = require "TraditionalPreservationCore/Uses"

local S = TraditionalPreservationSalt
local KEY = "IGUI_TraditionalPreservationSalt_"
local FAT_ICON = "Item_Lard"
local SALT_ICON = "media/textures/Item_BagOfSalt.png"
local MOULD_ICON = "media/textures/Item_SoapMould.png"
local CUT_ICON = "media/textures/Item_SoapCuring.png"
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

-- Salting out and the curd: { title, icon, tooltip, enabled } for a vessel's Soft Soap and curd (litres), nil when it
-- has none of them.
local function saltAction(playerObj, soft, salted)
    if not soft or soft <= 0 then return nil end
    local action = { title = getText("ContextMenu_TraditionalPreservationSalt_StirInSalt"), icon = SALT_ICON }
    local refusal = S.saltRefusal(soft, playerObj)
    if refusal then
        action.tooltip = getText(refusal)
        return action
    end
    local uses = Uses.count(playerObj, ItemTag.SALT)
    local litres, taken = S.salting(soft, uses)
    action.enabled = true
    if litres < soft - 0.001 then
        action.tooltip = say(KEY .. "SoapSaltShort", tostring(taken), one(litres), one(soft), tostring(math.ceil(soft * S.SALT_PER_LITRE - 0.001)))
    else
        action.tooltip = say(KEY .. "SoapSaltHelp", tostring(taken), one(soft), tostring(S.SALT_HOURS))
    end
    return action
end

local function curdAction(playerObj, curd)
    if not curd or curd <= 0 then return nil end
    local action = { title = getText("ContextMenu_TraditionalPreservationSalt_TakeCurd"), icon = MOULD_ICON }
    local refusal = S.takeCurdRefusal(curd, playerObj)
    if refusal then
        action.tooltip = say(refusal, tostring(S.MOULD_BARS))
        return action
    end
    local filled, left = S.curdInto(curd, #S.emptyMoulds(playerObj))
    action.enabled = true
    action.tooltip = say(KEY .. "SoapCurdHelp", tostring(#filled), one(curd - left), one(left))
    return action
end

-- A pot

Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context, items)
    local pot = UI.firstSelected(items, function(item) return S.potSalting(item) ~= nil end)
    if not pot then return end
    local playerObj = getSpecificPlayer(playerNum)
    local soft, salted, curd = S.potSalting(pot)
    local function queue(mode)
        return function()
            ISInventoryPaneContextMenu.transferIfNeeded(playerObj, pot)
            ISTimedActionQueue.add(TPSoapWork:new(playerObj, mode, pot))
        end
    end
    local salt = saltAction(playerObj, soft, salted)
    if salt then addOption(context, salt, queue("salt")) end
    local take = curdAction(playerObj, curd)
    if take then addOption(context, take, queue("curd")) end
end)

-- The cauldron

local function onCauldronWork(playerObj, fire, mode)
    if not luautils.walkAdj(playerObj, fire:getSquare(), true) then return end
    ISTimedActionQueue.add(TPSoapWork:new(playerObj, mode, fire))
end

local function cauldronWork(playerObj, cauldron)
    local soft, salted, curd = S.cauldronSalting(cauldron)
    if not soft then return {} end
    local actions = {}
    local salt = saltAction(playerObj, soft, salted)
    if salt then table.insert(actions, { action = salt, mode = "salt" }) end
    local take = curdAction(playerObj, curd)
    if take then table.insert(actions, { action = take, mode = "curd" }) end
    return actions
end

CauldronUI.addMenu(function(menu, playerObj, fire, cauldron)
    for _, work in ipairs(cauldronWork(playerObj, cauldron)) do
        addOption(menu, work.action, function() onCauldronWork(playerObj, fire, work.mode) end)
    end
end)

CauldronUI.addRows(function(window, y, fireView)
    local cauldron, playerObj, fire = fireView.part, fireView.playerObj, fireView.fire
    if not cauldron then return y end
    local buttons = {}
    for _, work in ipairs(cauldronWork(playerObj, cauldron)) do
        local action = work.action
        table.insert(buttons, { title = action.title, icon = action.icon, enabled = action.enabled, tooltip = action.tooltip,
            onClick = function() onCauldronWork(playerObj, fire, work.mode) end })
    end
    if #buttons == 0 then return y end
    return window:buttonRow(y, buttons)
end)

CauldronUI.addTank(function(fireView, tank)
    local cauldron = fireView.part
    local soft, salted, curd, spent = cauldron and S.cauldronSalting(cauldron)
    if not soft then return end
    if soft > 0 and salted > 0 then
        tank.under = say(KEY .. "SoapTankSalt", tostring(math.ceil(soft * S.SALT_PER_LITRE - 0.001)))
    elseif salted > 0 then
        tank.under = say(KEY .. "SoapTankSalted", one(S.barsFor(salted)))
    elseif curd > 0 then
        tank.under = say(KEY .. "SoapTankCurd", one(curd))
        tank.settled = { share = math.min(spent / ((cauldron.ml or 1) / 1000), 1), colour = { 0.43, 0.31, 0.17 } }
    end
end)

CauldronUI.addNotes(function(fireView, notes)
    local cauldron = fireView.part
    local soft, salted, curd, spent = cauldron and S.cauldronSalting(cauldron)
    if not soft then return end
    if soft > 0 then
        table.insert(notes, say(KEY .. "SoapNoteSalt", tostring(S.SALT_PER_LITRE), tostring(S.SALT_HOURS)))
    elseif curd > 0 then
        table.insert(notes, say(KEY .. "SoapNoteCurd", tostring(S.MOULD_BARS), tostring(S.SET_HOURS)))
    elseif spent > 0 and salted <= 0 then
        table.insert(notes, getText(KEY .. "SoapNoteSpent"))
    end
end)

-- A Mold of Soap

local function now() return getGameTime():getWorldAgeHours() end

Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context, items)
    local mould = UI.firstSelected(items, function(item) return item:getFullType() == S.SOAP_MOULD end)
    if not mould then return end
    local playerObj = getSpecificPlayer(playerNum)
    local option = context:addOption(getText("ContextMenu_TraditionalPreservationSalt_CutSoap"), nil, function()
        ISInventoryPaneContextMenu.transferIfNeeded(playerObj, mould)
        ISTimedActionQueue.add(TPSoapWork:new(playerObj, "cut", mould))
    end)
    option.iconTexture = getTexture(CUT_ICON)
    local refusal = S.cutRefusal(mould, playerObj, now())
    if refusal then return UI.disable(option, say(refusal, UI.shortDuration(S.setHoursLeft(mould, now())))) end
    local whole, part = S.cutBars(S.mouldBars(mould))
    UI.tooltip(option, say(KEY .. "SoapCutHelp", tostring(whole), part > 0 and say(KEY .. "SoapCutPart", one(part)) or ""))
end)

ItemTooltip.add(function(item)
    if item:getFullType() ~= S.SOAP_MOULD then return nil end
    local left = S.setHoursLeft(item, now())
    if left > 0 then return say(KEY .. "SoapMouldSetting", one(S.mouldBars(item)), UI.shortDuration(left)) end
    return say(KEY .. "SoapMouldSet", one(S.mouldBars(item)))
end)

