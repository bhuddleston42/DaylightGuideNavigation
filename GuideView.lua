-- RXP owns the cards and their content. Keep the optional list's focus and
-- recover a settled active-card layout whose children have lost their rects.
local _, ns = ...
local hooked, guide, progress, pending, queued

local function managed()
    local migration = BaruisaSPFArrivalDB and BaruisaSPFArrivalDB.nativeGuideMigration
    return migration and not migration.undone
end

local cardQueued, cardLayingOut
local cardWatched = setmetatable({}, {__mode="k"})
local cardLastAttempt = setmetatable({}, {__mode="k"})
local queueCards

local function plainNumber(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return type(value)=="number" and value==value and value or nil
end

local function watchCardInput(frame)
    if not frame or cardWatched[frame] or not frame.HookScript then return end
    cardWatched[frame]=true
    frame:HookScript("OnEnter",queueCards)
    frame:HookScript("OnLeave",queueCards)
    if frame.GetScript and type(frame:GetScript("OnMouseWheel"))=="function" then
        frame:HookScript("OnMouseWheel",queueCards)
    end
end

local function checkCards()
    cardQueued=nil
    if cardLayingOut or not managed() or (InCombatLockdown and InCombatLockdown()) then return end
    local rxp=RXP
    local state=rxp and rxp.v2 and rxp.v2.state
    local player=state and state.player and rxp.player and state.player[rxp.player.name]
    local container=player and player.activeStepFrame
    local frame,content=container and container.frame,container and container.content
    if not (frame and content and frame:IsVisible() and type(container.DoLayout)=="function") then return end
    local clip=frame:GetParent()
    watchCardInput(frame)
    -- Daylight's wheel-only overlay is a sibling of RXP's active-card frame.
    -- Hook its existing handler; leave the native scrolling implementation intact.
    if clip and clip.GetChildren then
        for _,child in ipairs({clip:GetChildren()}) do
            if child~=frame and child.GetScript and type(child:GetScript("OnMouseWheel"))=="function" then
                watchCardInput(child)
            end
        end
    end
    if not (plainNumber(frame:GetTop()) and plainNumber(content:GetTop()) and
        (plainNumber(content:GetWidth()) or 0)>1) then return end
    local count,resolved=0,false
    for _,item in ipairs(player.activeStepItems or {}) do
        local child=item.frame
        if child and child:IsShown() and child:GetParent()==content then
            watchCardInput(child)
            for _,row in ipairs(item.elementRows or {}) do
                watchCardInput(row)
                watchCardInput(row.hoverFrame)
                watchCardInput(row.button)
                watchCardInput(row.button and row.button.rxpHoverFrame)
            end
            count=count+1
            -- Partially clipped/scrolled cards are not a reason to reset layout.
            if plainNumber(child:GetTop()) then resolved=true end
        end
    end
    if resolved then cardLastAttempt[container]=nil;return end
    if count==0 then return end
    local now=GetTime()
    local last=cardLastAttempt[container]
    if last and now-last<1 then return end
    cardLastAttempt[container]=now
    cardLayingOut=true
    -- Use RXP's own layout. Do not replace content, move the viewport, change
    -- the guide step, clear an intentional fold, or reset a scrolling offset.
    pcall(container.DoLayout,container)
    cardLayingOut=nil
end

queueCards=function()
    if cardQueued or cardLayingOut or not managed() then return end
    cardQueued=true
    -- Let normal RXP/skin/scroll layouts and the renderer settle first. A
    -- temporary invalid rect during ClearAllPoints must not trigger a repair.
    C_Timer.After(0,function() C_Timer.After(0,checkCards) end)
end

local function selectRow(rows, steps, index)
    local current, otherActive, upcoming, last
    for _, row in ipairs(rows) do
        if not row.hidden then
            last = row
            if row.index == index then current = row end
            if not upcoming and row.index >= index then upcoming = row end
            if steps[row.index] and steps[row.index].active then
                if not otherActive or math.abs(index - row.index) < math.abs(index - otherActive.index) then
                    otherActive = row
                end
            end
        end
    end
    -- Only a real progress/active row gets the badge. A nearby row can be a
    -- scroll destination when RXP hides every active step from its full list.
    local marked = current or otherActive
    for _, row in ipairs(rows) do row.current = row == marked end
    return marked or upcoming or last
end

local function cancel()
    pending = nil
end

local function focus()
    queued = nil
    if not (pending and managed()) then return end
    local state = hooked and hooked.state
    local w = state and state.guideWindow
    local list = w and w.guideSteps
    local sc = list and list.scroll
    local sf = sc and sc.scrollframe
    if not (sf and list.frame:IsVisible() and sf:GetHeight() > 1 and list.items and list.rows) then return end
    -- RXP measures the marked row. If it hides all active rows, use the
    -- rendered positions of the next visible row after Daylight's rewrap.
    for i, row in ipairs(list.rows) do
        local item = list.items[i]
        if not row.hidden and item then
            if row.index == pending then
                local offset = row.current and list.activeOffset
                if not offset and list.content and item.frame then
                    local top, rowTop = list.content:GetTop(), item.frame:GetTop()
                    if top and rowTop then offset = top - rowTop end
                end
                if offset and not sc.noScrollbar then
                    sc:ScrollToOffset(offset)
                    pending = nil
                elseif list.rowsHeight and list.rowsHeight <= sf:GetHeight() then
                    pending = nil -- the whole list already fits
                end
                return
            end
        end
    end
end

local function schedule()
    if not (pending and not queued) then return end
    queued = true
    -- Daylight rewraps rows one frame after RXP creates or resizes the list.
    C_Timer.After(0, function() C_Timer.After(0, focus) end)
end

local function attach()
    local rxp = RXP
    local v2 = rxp and rxp.v2
    if not (v2 and v2.BuildGuideStepsSnapshot and v2.UpdateGuideWindow and v2 ~= hooked) then return end
    hooked = v2
    local build = v2.BuildGuideStepsSnapshot
    function v2:BuildGuideStepsSnapshot(includeRows, ...)
        local snapshot = build(self, includeRows, ...)
        local currentGuide = rxp.currentGuide
        if not (managed() and includeRows ~= false and snapshot and snapshot.rows and currentGuide and currentGuide.steps) then
            guide, progress, pending = nil, nil, nil
            return snapshot
        end
        local index = rxp.GetGuideProgress()
        if not index then return snapshot end
        local row = selectRow(snapshot.rows, currentGuide.steps, index)
        if row and (pending or guide ~= currentGuide or progress ~= index) then
            guide, progress, pending = currentGuide, index, row.index
        end
        return snapshot
    end
    local watched
    hooksecurefunc(v2, "UpdateGuideWindow", function()
        local w = v2.state and v2.state.guideWindow
        if ns and ns.SyncGuideControls then ns.SyncGuideControls(w) end
        local sc = w and w.guideSteps and w.guideSteps.scroll
        local sf = sc and sc.scrollframe
        if sf and sf ~= watched then
            watched = sf
            sf:HookScript("OnShow", schedule)
            sf:HookScript("OnSizeChanged", schedule)
            sf:HookScript("OnMouseWheel", cancel)
        end
        schedule()
        queueCards()
    end)
    if type(v2.UpdateActiveStepsFrame)=="function" then hooksecurefunc(v2,"UpdateActiveStepsFrame",queueCards) end
    queueCards()
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("GLOBAL_MOUSE_DOWN")
events:SetScript("OnEvent", function(_, event, name)
    if event == "GLOBAL_MOUSE_DOWN" then
        -- A scrollbar drag is a deliberate scroll, even during the first layout.
        local w = pending and hooked and hooked.state and hooked.state.guideWindow
        if w and w.frame and w.frame:IsMouseOver() then cancel() end
    elseif event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_ENABLED" then queueCards()
    elseif event == "PLAYER_LOGIN" or name == "RXPGuides" then attach() end
end)
attach()
