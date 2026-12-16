-- Traditional Preservation (Salt): places each patch of deposit tiles once, the first time its ground is loaded, and
-- shows what each Leaching Vat is doing (its record, TraditionalPreservationSaltVat.lua).
-- Global ModData is the record of a deposit. The world object is only what the player sees,
-- so a lost object is put back on the same square and the site never moves or doubles up.
require "TraditionalPreservationSalt"
require "TraditionalPreservationSaltBrine"
require "TraditionalPreservationSaltVat"
local Station = require "TraditionalPreservationCore/Station"
local log = require "TraditionalPreservationCore/Log"
local Tiles = require "TraditionalPreservationSalt/Tiles"
local S = TraditionalPreservationSalt

TraditionalPreservationSaltWorld = TraditionalPreservationSaltWorld or {}
local World = TraditionalPreservationSaltWorld

local SEARCH_RADIUS = 12
local PATCH_REACH = 4  -- how far a patch can spread from its first tile
local PATCH_GROWTH_TRIES = 80
local MAX_ATTEMPTS = 8
local SEED_LIMIT = 2147483646

local NATURAL_SPRITE_PREFIXES = { "blends_", "e_newgrass", "d_", "vegetation_", "traditionalpreservationsalt_" }
local NEIGHBOURS = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }  -- sides only, so tiles always share a full edge

local function isNaturalSprite(name)
    if not name then return false end
    for _, prefix in ipairs(NATURAL_SPRITE_PREFIXES) do
        if string.sub(name, 1, #prefix) == prefix then return true end
    end
    return false
end

local function isSuitable(square)
    if square:getBuilding() or square:getRoom() or not square:isOutside() then return false end
    if square:getProperties():has(IsoFlagType.water) then return false end
    if square:HasTree() or square:getVehicleContainer() or not square:isFree(false) then return false end

    local floor = square:getFloor()
    if not floor or not floor:getSprite() then return false end
    if string.sub(floor:getSprite():getName() or "", 1, 7) ~= "blends_" then return false end

    local objects = square:getObjects()
    for i = 0, objects:size() - 1 do
        local sprite = objects:get(i):getSprite()
        if not sprite or not isNaturalSprite(sprite:getName()) then return false end
    end
    return true
end

-- Waits for the whole search area, so the result can't depend on the way the player arrived.
local function isAreaLoaded(cell, x, y)
    local r = SEARCH_RADIUS + PATCH_REACH
    return cell:getGridSquare(x - r, y - r, 0) and cell:getGridSquare(x + r, y - r, 0)
        and cell:getGridSquare(x - r, y + r, 0) and cell:getGridSquare(x + r, y + r, 0)
end

-- Walks outward in rings from the target and returns the nearest suitable square.
local function findSquare(cell, x, y)
    for r = 0, SEARCH_RADIUS do
        for dx = -r, r do
            for dy = -r, r do
                if math.max(math.abs(dx), math.abs(dy)) == r then
                    local square = cell:getGridSquare(x + dx, y + dy, 0)
                    if square and isSuitable(square) then return square end
                end
            end
        end
    end
    return nil
end

local function findMarker(square)
    local objects = square:getObjects()
    for i = 0, objects:size() - 1 do
        local lickTile = objects:get(i)
        if lickTile:getModData()[S.LICK_TILE_KEY] then return lickTile end
    end
    return nil
end

local function addMarker(square, site, tile)
    local lickTile = IsoObject.new(getCell(), square, getSprite(S.spriteFor(site, tile)))
    lickTile:getModData()[S.LICK_TILE_KEY] = site.region
    square:AddTileObject(lickTile)
end

-- Puts back a lost marker and keeps the look in step with the diggings left.
local function refreshMarker(square, site, tile)
    local marker = findMarker(square)
    if not marker then
        addMarker(square, site, tile)
        return
    end
    local name = S.spriteFor(site, tile)
    if marker:getSprite():getName() ~= name then
        marker:setSprite(getSprite(name))
    end
end

-- Spreads out from the first square one random neighbour at a time, for an uneven blob.
local function growPatch(cell, seed, site, first)
    local size = S.patchSize(seed, site.region)
    local nextRoll = S.nextRoll
    local roll = S.firstRoll(seed, site.region, site.attempt)
    local squares = { first }
    local taken = { [first:getX() .. "," .. first:getY()] = true }

    for _ = 1, PATCH_GROWTH_TRIES do
        if #squares >= size then break end
        roll = nextRoll(roll)
        local from = squares[roll % #squares + 1]
        roll = nextRoll(roll)
        local offset = NEIGHBOURS[roll % #NEIGHBOURS + 1]
        local x, y = from:getX() + offset[1], from:getY() + offset[2]
        local key = x .. "," .. y
        local inReach = math.max(math.abs(x - first:getX()), math.abs(y - first:getY())) <= PATCH_REACH
        local square = inReach and not taken[key] and cell:getGridSquare(x, y, 0)
        if square and isSuitable(square) then
            taken[key] = true
            table.insert(squares, square)
        end
    end
    return squares
end

local function placeSite(cell, saltModData, site)
    if not isAreaLoaded(cell, site.targetX, site.targetY) then return end

    local first = findSquare(cell, site.targetX, site.targetY)
    local squares = first and growPatch(cell, saltModData.seed, site, first)
    -- A cramped spot gets another try, but the last attempt takes whatever it finds.
    -- With nowhere usable at all it keeps moving, or the site would never be placed.
    if squares and (#squares >= S.MIN_PATCH_TILES or site.attempt >= MAX_ATTEMPTS) then
        local now = getGameTime():getWorldAgeHours()
        site.placed = true
        site.x = first:getX()
        site.y = first:getY()
        site.tiles = {}
        for _, square in ipairs(squares) do
            table.insert(site.tiles, S.newTile(square:getX(), square:getY(), now))
        end
        S.splitTiles(saltModData.seed, site, now)
        -- Every tile first, because a marker's sprite depends on its neighbours.
        for index, square in ipairs(squares) do
            refreshMarker(square, site, site.tiles[index])
        end
        log("TPS", "placed site %d at %d,%d with %d tiles", site.region, site.x, site.y, #squares)
        return
    end

    if site.attempt < MAX_ATTEMPTS or not first then
        site.attempt = site.attempt + 1
        site.targetX, site.targetY = S.pickTarget(saltModData.seed, site.region, site.attempt)
    end
end

local function checkSites()
    local saltModData = S.saltModData()
    if not saltModData.sites then return end

    local cell = getCell()
    local now = getGameTime():getWorldAgeHours()
    for _, site in ipairs(saltModData.sites) do
        if site.placed then
            for _, tile in ipairs(site.tiles) do
                local square = cell:getGridSquare(tile.x, tile.y, 0)
                if square then
                    S.catchUp(tile, now)
                    refreshMarker(square, site, tile)
                end
            end
        else
            placeSite(cell, saltModData, site)
        end
    end
end

local function initSites()
    S.applySandbox()
    local saltModData = S.saltModData()
    if not saltModData.seed then
        saltModData.seed = ZombRand(1, SEED_LIMIT)
    end
    if not saltModData.sites then
        saltModData.sites = {}
    end
    -- Adds any region not yet known, so new regions reach existing saves.
    for index = #saltModData.sites + 1, #S.REGIONS do
        saltModData.sites[index] = S.newSite(saltModData.seed, index)
    end
    for _, site in ipairs(saltModData.sites) do
        log("TPS", "site %d target %d,%d placed=%s", site.region, site.targetX, site.targetY, tostring(site.placed))
    end
end

Events.OnInitGlobalModData.Add(initSites)
Events.EveryOneMinute.Add(checkSites)

-- Brine waiting in a heat that has come on starts to boil (S.boilIn).
Station.onHeatNear(S.BOIL_HEAT, function(container) S.boilIn(container) end)

-- The vat's overlay by its look (S.vatLook: the bed's soil and the tub's level), a tile a facing from Tiles.VAT_LOOKS;
-- none for a bare vat with an empty tub.
local VAT_FACE = { [Tiles.PREFIX .. "0"] = 0, [Tiles.PREFIX .. "9"] = 1 }

function World.vatSprite(station, record)
    local soil, tub = S.vatLook(record)
    -- An ash bed shows the soil's look until its own tiles are drawn (art/vat_ash_mock.png, waiting for a go).
    local base = Tiles.VAT_LOOKS[soil .. ":" .. tub] or Tiles.VAT_LOOKS[soil:gsub("^ash", "") .. ":" .. tub]
    local face = VAT_FACE[station:getSprite():getName()]
    return base and face and Tiles.PREFIX .. (base + face) or nil
end

-- A vat built before 0.1.28 keeps the components it was saved with (ENGINE_NOTES, "A saved entity keeps the components
-- it was saved with"): its crafting window (UiConfig with the window on, CraftLogic, Resources), whose recipe is gone,
-- so vanilla's menu entry and left-click would error. Removed once (what the old slots held goes with them: no
-- migration, ROADMAP section 12); the save then keeps the vat without them. Its old overlay style is cleared.
local OLD_COMPONENTS = { "CraftLogic", "Resources" }

local function retireCraftLogic(station, sessionState)
    if sessionState.retired or not ComponentType then return end
    sessionState.retired = true
    local uiConfig = station:getComponent(ComponentType.UiConfig)
    if uiConfig and uiConfig:isUiEnabled() then GameEntityFactory.RemoveComponentType(station, ComponentType.UiConfig) end
    for _, name in ipairs(OLD_COMPONENTS) do
        if station:getComponent(ComponentType[name]) then
            GameEntityFactory.RemoveComponentType(station, ComponentType[name])
            log("TPS", "old vat at %d,%d,%d: %s removed", station:getX(), station:getY(), station:getZ(), name)
        end
    end
    local overlay = station:getComponent(ComponentType.SpriteOverlayConfig)
    if overlay then overlay:clearStyle() end
end

local function refreshVat(station, sessionState)
    retireCraftLogic(station, sessionState)
    local sprite = World.vatSprite(station, S.stationNow(station))
    Station.showSprites(station, sessionState, tostring(sprite), sprite and { sprite } or {})
end

local tracker = Station.tracker({ sprites = Tiles.STATIONS, refresh = refreshVat,
    newSessionState = function(isoObject) return S.isVat(isoObject) and {} or nil end })

World.track = tracker.track

-- Redraws a tracked vat now, without waiting for the next tick, e.g. after soil goes on or a pour.
function World.refresh(station)
    local sessionState = tracker.sessionStateOf(station)
    if sessionState then refreshVat(station, sessionState) end
end

tracker.start()
