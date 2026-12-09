-- Final transition update. Keep the last working version available when the
-- replacement is missing, disabled, outdated or missing its dependencies.
local addon, G = ...
local function replacementReady()
    local api, id = C_AddOns, "ForeverGuide"
    if not api or not api.GetAddOnMetadata or not api.IsAddOnLoadable then return false end
    local who = UnitGUID("player")
    return api.GetAddOnMetadata(id, "X-Guide-Steward-Import") == "1"
        and api.GetAddOnEnableState(id, who) == 2 and api.IsAddOnLoadable(id, who)
end
local ok, ready = pcall(replacementReady)
G.skip = _G.GuideStewardOwner ~= nil or (ok and ready)
if G.skip then
    _G.GuideStewardHandoff = true
    return
end
_G.GuideStewardOwner = addon
G.daylight, G.standalone, G.host, G.version = true, false, "Daylight", "1.10.3"
local notice = CreateFrame("Frame")
notice:RegisterEvent("PLAYER_LOGIN")
notice:SetScript("OnEvent", function()
    if ForeverGuideCharDB and ForeverGuideCharDB.importedDaylight then return end
    print("|cff74dfffDaylight Guide Navigation|r has moved to Guide Steward. Install Guide Steward 0.5.0 or later with RestedXP and Shortest Path Forever. Keep both enabled on each Daylight character for one login and logout to transfer settings.")
end)
