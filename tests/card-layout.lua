local root=assert(arg[1],"pass addon source folder")
local timers,frames={},{}
local Frame={};Frame.__index=Frame
local function make(parent,top)
    local f=setmetatable({parent=parent,top=top,shown=true,scripts={},children={},width=242,height=123},Frame)
    frames[#frames+1]=f
    if parent then parent.children[#parent.children+1]=f end
    return f
end
function Frame:SetScript(k,fn)self.scripts[k]=fn end
function Frame:GetScript(k)return self.scripts[k] end
function Frame:HookScript(k,fn)
    local old=self.scripts[k]
    self.scripts[k]=function(...)if old then old(...)end;fn(...)end
end
function Frame:RegisterEvent()end
function Frame:GetParent()return self.parent end
function Frame:GetChildren()return unpack(self.children)end
function Frame:GetTop()return self.top end
function Frame:GetWidth()return self.width end
function Frame:GetHeight()return self.height end
function Frame:IsShown()return self.shown end
function Frame:IsVisible()return self.shown and (not self.parent or self.parent:IsVisible())end
function CreateFrame()return make()end
function hooksecurefunc(owner,key,fn)
    local old=owner[key]
    owner[key]=function(...)local result=old(...);fn(...);return result end
end
C_Timer={After=function(_,fn)timers[#timers+1]=fn end}
local function nextFrame()
    local pending=timers;timers={}
    for _,fn in ipairs(pending)do fn()end
end
local function settle()nextFrame();nextFrame()end
local now,combat=1,false
function GetTime()return now end
function InCombatLockdown()return combat end
BaruisaSPFArrivalDB={nativeGuideMigration={}}
local clip=make(nil,856.66)
local frame=make(clip,858.66);frame.height=305
local content=make(frame,850.66)
local wheel=make(clip,856.66)
local wheelCalls=0
wheel:SetScript("OnMouseWheel",function(_,delta)wheelCalls=wheelCalls+delta end)
local items={}
for i=1,3 do
    local card=make(content,nil);card.height=({38,163,87})[i]
    local row=make(card);local hover=make(row);local button=make(row);button.rxpHoverFrame=make(button)
    row.hoverFrame=hover;row.button=button
    items[i]={frame=card,elementRows={row}}
end
local layouts=0
local failLayout=false
local container={frame=frame,content=content,scrollOffset=61}
function container:DoLayout()
    layouts=layouts+1
    if failLayout then error("synthetic layout failure")end
    local y=content.top-3
    for _,item in ipairs(items)do item.frame.top=y;y=y-item.frame.height-3 end
    RXP.v2:UpdateActiveStepsFrame() -- native callbacks must not recursively repair
end
local player={activeStepFrame=container,activeStepItems=items}
RXP={player={name="Fixture"},v2={state={player={Fixture=player}},
    BuildGuideStepsSnapshot=function()return {rows={}}end,UpdateGuideWindow=function()end,UpdateActiveStepsFrame=function()end}}
local ns={}
assert(loadfile(root.."/GuideView.lua"))("BaruisaSPFArrival",ns)
local checks=0
local function check(ok,message)assert(ok,message);checks=checks+1 end
local function breakCards()for _,item in ipairs(items)do item.frame.top=nil end end
local function event(script,...)
    assert(script,"expected hooked native input handler")
    script(nil,...)
end
nextFrame();check(layouts==0,"first-frame transient layout is left alone")
nextFrame();check(layouts==1 and items[1].frame.top~=nil,"shown cards without rects get a native layout recovery")
check(container.scrollOffset==61 and frame.parent==clip and frame.height==305,"recovery preserves viewport, offset and root geometry")
RXP.v2:UpdateGuideWindow();settle();check(layouts==1,"healthy refresh does not relayout")
breakCards();items[2].frame.top=700
event(wheel.scripts.OnMouseWheel,-1);settle()
check(layouts==1 and wheelCalls==-1,"partial clipping preserves native scrolling without a repair")
breakCards();now=3
event(wheel.scripts.OnMouseWheel,1)
event(frame.scripts.OnEnter);event(frame.scripts.OnLeave)
check(#timers==1,"wheel and hover coalesce into one settled check")
nextFrame();check(layouts==1,"input waits for native layout to settle")
nextFrame();check(layouts==2 and wheelCalls==0,"wheel-driven missing positions recover and original wheel handler still runs")
breakCards();now=5;event(items[3].elementRows[1].hoverFrame.scripts.OnEnter);settle()
check(layouts==3,"hover on a later step's text is observed even when earlier steps were healthy")
breakCards();now=7;frame.shown=false;RXP.v2:UpdateGuideWindow();settle()
check(layouts==3,"hidden or intentionally folded card container stays hidden")
frame.shown=true;clip.shown=false;RXP.v2:UpdateGuideWindow();settle()
check(layouts==3,"folded parent viewport is not reopened")
clip.shown=true;combat=true;RXP.v2:UpdateGuideWindow();settle()
check(layouts==3,"layout changes defer in combat")
combat=false
local events=frames[#frames]
events.scripts.OnEvent(nil,"PLAYER_REGEN_ENABLED");settle()
check(layouts==4,"leaving combat retries the observed invalid layout")
breakCards();now=9;content.top=nil;RXP.v2:UpdateGuideWindow();settle()
check(layouts==4,"unresolved parent geometry is not mistaken for broken card layout")
content.top=850.66;BaruisaSPFArrivalDB.nativeGuideMigration.undone=true
RXP.v2:UpdateGuideWindow();settle();check(layouts==4,"unmanaged renderer is not changed")
BaruisaSPFArrivalDB.nativeGuideMigration.undone=nil;player.activeStepItems={}
RXP.v2:UpdateGuideWindow();settle();check(layouts==4,"no active cards do not create placeholder content")
player.activeStepItems=items;now=11;failLayout=true
RXP.v2:UpdateGuideWindow();settle();check(layouts==5,"native layout failure stays bounded")
RXP.v2:UpdateGuideWindow();settle();check(layouts==5 and #timers==0,"failed recovery cannot create a self-sustaining timer loop")
now=13;failLayout=false;event(wheel.scripts.OnMouseWheel,1);settle()
check(layouts==6 and items[1].frame.top~=nil,"later input can retry after a failed native layout")
breakCards();now=15
RXP.v2:UpdateGuideWindow();nextFrame()
for _,item in ipairs(items)do item.frame.top=700 end
nextFrame();check(layouts==6,"ordinary delayed rendering resolves before intervention")
breakCards();items[1].frame.shown=false;items[2].frame.shown=false;items[3].frame.shown=false
RXP.v2:UpdateGuideWindow();settle();check(layouts==6,"explicitly hidden cards are not made visible")
check(container.scrollOffset==61 and RXP.player.name=="Fixture","guide identity and user's scroll offset are never changed")
print("Passed "..checks.." native active-card recovery checks.")
