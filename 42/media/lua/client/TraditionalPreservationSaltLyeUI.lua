-- Traditional Preservation (Salt & Lime): Stir In Slaked Lime on a carried container of Potash Liquor (lye, soap's
-- second step; TraditionalPreservationSaltLye), saying how many limes it takes for all the liquor and how much a short
-- dose limes, greyed with the reason when it can't be done. The action is TPLimeLiquor.
require "TimedActions/TPLimeLiquor"
local UI = require "TraditionalPreservationCore/UI"

local S = TraditionalPreservationSalt
local LIME_ICON = "media/textures/Item_SlakedLime.png"

local function onStir(playerObj, item)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, item)
    ISTimedActionQueue.add(TPLimeLiquor:new(playerObj, item))
end

local function holdsLiquor(item)
    local liquor = item.getFluidContainer and S.limeableLiquor(item:getFluidContainer())
    return liquor ~= nil and liquor > 0
end

local function one(value) return string.format("%.1f", value) end

local function fillLyeMenu(playerNum, context, items)
    local item = UI.firstSelected(items, holdsLiquor)
    if not item then return end
    local playerObj = getSpecificPlayer(playerNum)
    local liquor = S.limeableLiquor(item:getFluidContainer())
    local limes = S.limesCarriedForLye(playerObj)
    local subMenu = UI.itemSubMenu(context, item)
    local option = subMenu:addOption(getText("ContextMenu_TraditionalPreservationSalt_LimeLiquor"), playerObj, onStir, item)
    option.iconTexture = getTexture(LIME_ICON)
    local needed = S.limesForLiquor(liquor)
    local refusal = S.lyeRefusalFor(liquor, limes)
    if refusal then return UI.disable(option, UI.say(refusal, tostring(needed), one(liquor))) end
    local used, limed = S.liming(liquor, limes)
    if used < needed then
        return UI.tooltip(option, UI.say("IGUI_TraditionalPreservationSalt_LyeShort", tostring(used), one(limed), one(liquor), tostring(needed)))
    end
    UI.tooltip(option, UI.say("IGUI_TraditionalPreservationSalt_LyeHelp", tostring(needed), one(liquor)))
end

Events.OnFillInventoryObjectContextMenu.Add(fillLyeMenu)
