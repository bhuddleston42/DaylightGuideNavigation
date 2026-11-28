local _, ns = ...
local OWNER = "Daylight Guide Search"

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function number(value)
    return readable(value) and type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function coordinates(position)
    if readable(position) and position then
        local x, y = position:GetXY()
        if number(x) and number(y) then return x, y end
    end
end

local function worldPosition(map, x, y)
    if not C_Map.GetWorldPosFromMapPos or not CreateVector2D then return end
    local instance, position = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(x, y))
    local worldX, worldY = coordinates(position)
    if number(instance) and worldX then return worldX, worldY, instance end
end

local function playerPosition()
    local here = {}
    local map = C_Map.GetBestMapForUnit("player")
    if number(map) then
        here.map = map
        here.x, here.y = coordinates(C_Map.GetPlayerMapPosition(map, "player"))
        if here.x and C_Map.GetMapWorldSize then
            local w, h = C_Map.GetMapWorldSize(map)
            if number(w) and number(h) and w > 0 and h > 0 then here.width, here.height = w, h end
        end
    end
    local x, y, _, instance = UnitPosition("player")
    if number(x) and number(y) and number(instance) then
        here.worldX, here.worldY, here.instance = x, y, instance
    elseif here.x then
        here.worldX, here.worldY, here.instance = worldPosition(map, here.x, here.y)
    end
    return here
end

-- World-map axes and UnitPosition have the same order. Zone-map fractions can
-- only be compared on their own map; use its width and height to recover yards.
local function distanceSquared(here, location)
    local x, y, instance = worldPosition(location.map, location.x, location.y)
    if instance and here.instance then
        if instance ~= here.instance then return nil, false, true end
        return (x - here.worldX)^2 + (y - here.worldY)^2, true
    end
    if location.map == here.map and here.x then
        local dx, dy = location.x - here.x, location.y - here.y
        if here.width then return (dx * here.width)^2 + (dy * here.height)^2, true end
        return dx^2 + dy^2, false
    end
end

local function valid(location)
    return type(location) == "table" and type(location.name) == "string" and location.name ~= ""
        and number(location.map) and location.map > 0 and location.map % 1 == 0
        and number(location.x) and location.x >= 0 and location.x <= 1
        and number(location.y) and location.y >= 0 and location.y <= 1
end

local function continent(map)
    local types = Enum and Enum.UIMapType
    if not types then return end
    for _ = 1, 12 do
        local info = map and C_Map.GetMapInfo(map)
        if not info or info.mapType == types.Dungeon then return end
        if info.mapType == types.Continent then return map, info.name end
        if not info.parentMapID or info.parentMapID == 0 or info.parentMapID == map then return end
        map = info.parentMapID
    end
end

-- World coordinates from different continents have no shared distance scale.
-- Break ties consistently without running SPF's travel planner for every seller.
local function precedes(a, b)
    if a.name ~= b.name then return a.name < b.name end
    if a.map ~= b.map then return a.map < b.map end
    if a.x ~= b.x then return a.x < b.x end
    return a.y < b.y
end

local function nearest(locations, here)
    local best, bestDistance, bestInYards
    local overseas
    for _, location in ipairs(locations) do
        if valid(location) then
            local distance, inYards, otherWorld = distanceSquared(here, location)
            if distance then
                local prefer = not best or (inYards and not bestInYards)
                if best and inYards == bestInYards then
                    prefer = distance < bestDistance or (distance == bestDistance and location.name < best.name)
                end
                if prefer then best, bestDistance, bestInYards = location, distance, inYards end
            elseif otherWorld and type(location.item) == "string" then
                overseas = overseas or {}
                overseas[#overseas + 1] = location
            end
        end
    end
    if best or not overseas then return best end
    local home = continent(here.map)
    if not home then return end
    local regions, chosenRegion = {}, nil
    for _, location in ipairs(overseas) do
        if regions[location.map] == nil then
            local id, name = continent(location.map)
            regions[location.map] = id and id ~= home and name or false
        end
        local region = regions[location.map]
        if region and (not best or precedes(location, best)) then
            best, chosenRegion = location, region
        end
    end
    return best, chosenRegion
end

function ns.RouteToNearest(locations, query)
    query = query or "this search"
    local api = ShortestPathForever and ShortestPathForever.API
    if not api or type(api.Navigate) ~= "function" then return nil, "Shortest Path Forever is unavailable." end
    if not locations or #locations == 0 then return nil, "No known locations for " .. query .. "." end
    local here = playerPosition()
    if not here.instance and not here.x then return nil, "Your current location is unavailable." end
    local best, overseas = nearest(locations, here)
    if not best then return nil, "No known location for " .. query .. " on your current map or continent." end
    local title = best.name
    local kind
    if type(best.item) == "string" and best.item ~= "" then
        title, kind = best.item .. " - " .. best.name, "vendor"
    end
    if overseas then title = title .. " (" .. overseas .. ")" end
    if api.Navigate(OWNER, best.map, best.x, best.y, title, kind) then
        -- SPF can transfer a stop at identical coordinates without replacing its old label.
        if api.RenameStop then api.RenameStop(OWNER, 1, title) end
        return best
    end
    return nil, "Shortest Path Forever could not start a journey to " .. title .. "."
end

function ns.CancelSearchRoute()
    local api = ShortestPathForever and ShortestPathForever.API
    return api and type(api.Cancel) == "function" and api.Cancel(OWNER) == true or false
end

-- Read the owner's result rather than guessing arrival from distance or a
-- different guide's arrow. Older SPF releases can omit this optional feedback.
function ns.SearchRouteStatus()
    local api = ShortestPathForever and ShortestPathForever.API
    if not api or type(api.CurrentStop) ~= "function" or type(api.Ended) ~= "function" then return end
    if api.CurrentStop(OWNER) then return true end
    return false, api.Ended(OWNER)
end
