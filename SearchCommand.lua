local _, ns = ...
local serial = 0
local shortCommand = "/duifind"

local function report(message)
    print("|cff74dfffDaylight Guide|r  " .. message)
end

local function watchArrival(token, label)
    if serial ~= token or not ns.SearchRouteStatus then return end
    local active, ended = ns.SearchRouteStatus()
    if active then
        C_Timer.After(0.5, function() watchArrival(token, label) end)
    elseif ended == "arrived" then
        report(label .. ": destination reached. Search detour complete; normal navigation resumed.")
    end
end

local function search(query, token, deadline)
    if serial ~= token then return end
    local locations, problem, pending
    if query:lower() == "mailbox" or query:lower() == "mailboxes" then
        locations, problem = ns.FindMailboxes()
    else
        locations, problem, pending = ns.FindVendorLocations(query)
    end
    if pending then
        if GetTime() < deadline then
            C_Timer.After(0.3, function() search(query, token, deadline) end)
        else
            report("The vendor catalogue is still loading. Try your search again in a moment.")
        end
        return
    end
    if problem then report(problem); return end
    local destination, reason = ns.RouteToNearest(locations, query)
    if not destination then report(reason); return end
    local info = C_Map.GetMapInfo(destination.map)
    local label = destination.item and (destination.item .. " at " .. destination.name) or destination.name
    report(("%s — %s (%.1f, %.1f)"):format(label, info and info.name or tostring(destination.map),
        destination.x * 100, destination.y * 100))
    C_Timer.After(0.5, function() watchArrival(token, label) end)
end

local function handle(input)
    local query = (input or ""):match("^%s*(.-)%s*$")
    if query == "" or query:lower() == "help" then
        report(("%s mailbox  ·  %s <vendor item>  ·  %s cancel"):format(shortCommand, shortCommand, shortCommand))
        return
    end
    serial = serial + 1
    if query:lower() == "cancel" then
        report(ns.CancelSearchRoute() and "Search detour cleared." or "No active search detour.")
        return
    end
    search(query, serial, GetTime() + 30)
end

local function slashInUse(command)
    if hash_SlashCmdList and hash_SlashCmdList[command:upper()] then return true end
    for key in pairs(SlashCmdList) do
        local prefix = "SLASH_" .. key
        local i = 1
        while _G[prefix .. i] do
            if _G[prefix .. i]:lower() == command then return true end
            i = i + 1
        end
    end
    return false
end

-- Allow the client and other startup addons to register their commands first.
C_Timer.After(0, function()
    SLASH_DAYLIGHTGUIDEFIND1 = "/duifind"
    local index = 2
    for _, alias in ipairs({ "/df", "/fd" }) do
        if not slashInUse(alias) then
            _G["SLASH_DAYLIGHTGUIDEFIND" .. index] = alias
            if index == 2 then shortCommand = alias end
            index = index + 1
        end
    end
    SlashCmdList.DAYLIGHTGUIDEFIND = handle
end)
