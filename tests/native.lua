local tests, passed = {}, 0
local function test(name, fn) tests[#tests+1] = {name, fn} end
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function make(saved, character, legacy, chatOnly, late)
    local h={now=100,sent={},emotes={},output={},names={},speed=0}
    local e=setmetatable({SlashCmdList={},OctoThanksCharDB=character or {}},{__index=_G})
    e._G=e
    if legacy then
        e.string={}; for k,v in pairs(string) do e.string[k]=v end
        e.string.match=nil; e.string.gmatch=nil
        e.math={}; for k,v in pairs(math) do e.math[k]=v end
        e.math.huge=nil
    end
    e.GetTime=function() return h.now end
    e.DEFAULT_CHAT_FRAME={AddMessage=function(_,text) h.output[#h.output+1]=text end}
    e.CreateFrame=function(kind,name)
        local f={scripts={},events={}}
        function f:RegisterEvent(event) self.events[event]=true end
        function f:SetScript(event,callback) self.scripts[event]=callback; if kind=="Frame" then h[event]=callback end end
        if kind=="GameTooltip" then
            function f:SetOwner() end
            function f:ClearLines() end
            function f:SetPlayerBuff() e.OctoThanksAuraTooltipTextLeft1={GetText=function() return "Fortitude" end} end
            function f:Hide() end
        end
        return f
    end
    e.GetNumPartyMembers=function() return h.party and 1 or 0 end
    e.GetNumRaidMembers=function() return h.raid and 1 or 0 end
    e.UnitName=function(unit)
        if unit=="player" then return "Self" end
        if unit=="party1" then return h.party end
        if unit=="raid1" then return h.raid end
        if h.noName then return nil end
        return h.names[unit] or "Friend"
    end
    e.UnitIsPlayer=function(unit) return unit~="NPC" end
    e.GetSpellRecField=function() return "Fortitude" end
    e.GetUnitSpeed=function() return h.speed end
    e.IsFalling=function() return h.falling or false end
    e.SendChatMessage=function(text,channel,language,target)
        if h.sendError then error("blocked") end
        h.sent[#h.sent+1]={text=text,channel=channel,target=target}
    end
    e.DoEmote=function(token,target)
        h.emotes[#h.emotes+1]={token=token,target=target}
        if h.emoteError then error("blocked") end
    end
    if not chatOnly then
        e.Nampower={HasMinimumVersion=function() return true end,RegisterEvent=function(_,event,callback)
            eq(event,"AURA_CAST_ON_SELF"); h.aura=callback
        end}
    else
        e.GetPlayerBuff=function(i) return i==0 and 0 or -1 end
        e.GetPlayerBuffTimeLeft=function() return h.duration or 3600 end
    end
    local chunk=assert(loadfile("OctoThanks.lua")); setfenv(chunk,e); chunk()
    function h:event(event,arg)
        if legacy then e.event,e.arg1,e.this=event,arg,nil; self.OnEvent()
        else self.OnEvent(nil,event,arg) end
    end
    function h:advance(seconds)
        local target=self.now+seconds
        while self.now<target do self.now=math.min(target,self.now+0.05); self.OnUpdate() end
    end
    function h:cmd(text) e.SlashCmdList.OCTOTHANKS(text) end
    function h:buff(name,duration,id)
        self.names[name or "FriendGuid"]=name or "Friend"
        self.aura(id or 1,name or "FriendGuid","self",nil,nil,nil,nil,duration or 3600000)
    end
    h.env=e
    if late then return h end
    e.OctoThanksDB=saved
    h:event("ADDON_LOADED","OctoThanks"); h:event("PLAYER_ENTERING_WORLD"); h:advance(6)
    return h
end
for _,legacy in ipairs({false,true}) do
    test("native callbacks and five-second delay "..tostring(legacy),function()
        local h=make(nil,nil,legacy); eq(h.env.OctoThanksDB.delay,5)
        h:buff(); h:advance(4.9); eq(#h.sent,0); h:advance(0.2)
        eq(#h.sent,1); eq(h.sent[1].channel,"WHISPER"); eq(h.sent[1].target,"Friend")
    end)
end
test("late SavedVariables restore, settings identity, and character text",function()
    local h=make(nil,nil,true,false,true); h:event("ADDON_LOADED","AnotherAddon"); eq(h.env.OctoThanksDB,nil)
    local saved={channel="SAY",delay=2,cooldown=10,includeGroup=false}
    h.env.OctoThanksDB=saved; h:event("VARIABLES_LOADED"); eq(h.env.OctoThanksDB,saved); eq(saved.groups,false)
    h:cmd("mode whisper"); h:cmd("groups on"); h:cmd("messagescope character"); h:cmd("message Hi {name}!")
    h=make(saved,h.env.OctoThanksCharDB,true); h:buff(); h:advance(2.1); eq(h.sent[1].text,"Hi Friend!")
end)
test("five-minute boundary and self/NPC/login filters",function()
    for _,duration in ipairs({0,15000,120001,180000,300000,300001}) do
        local h=make({delay=0}); h:buff("Friend",duration); h:advance(0.1); eq(#h.sent,duration>300000 and 1 or 0)
    end
    for _,caster in ipairs({"player","NPC"}) do local h=make({delay=0}); h:buff(caster); h:advance(1); eq(#h.sent,0) end
    local h=make(); h:event("PLAYER_ENTERING_WORLD"); h:buff(); h:advance(7); eq(#h.sent,0)
end)
test("different casters queue with spacing and same-caster coalescing",function()
    local h=make({delay=1}); h:buff("Priest"); h:buff("Priest"); h:buff("Paladin")
    h:advance(1.1); eq(#h.sent,1); h:advance(3); eq(#h.sent,2); assert(h.sent[1].target~=h.sent[2].target)
end)
test("disable, mode changes, zoning, ignored buffs, and groups",function()
    for _,cancel in ipairs({"off","mode emote","zone","ignore add Fortitude"}) do
        local h=make({delay=1}); h:buff()
        if cancel=="zone" then h:event("PLAYER_LEAVING_WORLD") else h:cmd(cancel) end
        h:advance(4); eq(#h.sent,0); eq(#h.emotes,0)
    end
    local h=make({skipGroupWhispers=true,delay=0}); h.party="Friend"; h:buff(); h:advance(1); eq(#h.sent,0)
    h:cmd("mode emote"); h:buff(); h:advance(1); eq(#h.emotes,0)
    h:buff("Outsider"); h:advance(0.1); eq(#h.emotes,1)
    h=make({groups=false,delay=0}); h.party="Friend"; h:buff(); h:advance(1); eq(#h.sent,0)
end)
test("random whisper lists, placeholders, no-repeat, and character isolation",function()
    local saved={delay=0,useWhisperList=true,whisperReplies={"Cheers {name} for %s!","Thanks {name}!"}}
    local h=make(saved)
    for i=1,10 do
        h:buff(); h:advance(0.1); eq(#h.sent,i)
        if i>1 then assert(h.sent[i].text~=h.sent[i-1].text) end
        assert(not h.sent[i].text:find("{name}",1,true)); h:advance(61)
    end
    h=make(saved,{useCharacterMessage=true,message="My own thanks, {name}!"}); h:buff(); h:advance(0.1)
    eq(h.sent[1].text,"My own thanks, Friend!"); eq(#saved.whisperReplies,2)
end)
test("Say and custom text emotes stay automatic",function()
    for _,mode in ipairs({"SAY","EMOTE"}) do
        local h=make({channel=mode,delay=0,message="Hi {name}!",emoteText="thanks {name} for %s!"})
        h:buff(); h:advance(0.1); eq(#h.sent,1); eq(h.sent[1].channel,mode); eq(h.sent[1].target,nil)
        if mode=="EMOTE" then eq(h.sent[1].text,"thanks Friend for Fortitude!") end
    end
end)
test("random animations wait for movement; whispers and default Thank do not",function()
    local h=make({channel="EMOTE",delay=0,emoteStyle="RANDOM"}); h.speed=7; h:buff(); h:advance(1); eq(#h.emotes,0)
    h.speed=0; h:advance(0.6); eq(#h.emotes,1)
    h=make({channel="EMOTE",delay=0}); h.speed=7; h:buff(); h:advance(0.1); eq(#h.emotes,1)
    h=make({delay=0}); h.speed=7; h:buff(); h:advance(0.1); eq(#h.sent,1)
end)
test("legacy position sampling works without the modern movement API",function()
    local h=make({channel="EMOTE",delay=0,emoteStyle="RANDOM"}); h.env.GetUnitSpeed=nil
    h.env.GetPlayerMapPosition=function() return h.x or 0.4,0.6 end
    h:advance(1); h:buff(); h:advance(0.1); eq(#h.emotes,1)
end)
test("chat fallback verifies duration before thanking",function()
    local h=make({delay=1},nil,true,true); h.env.SPELLLOGOTHERSELF="%s casts %s on you."
    h:event("CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF","Priest casts Fortitude on you.")
    h:advance(1.3); eq(#h.sent,1); eq(h.sent[1].target,"Priest")
    h=make({delay=0},nil,true,true); h.duration=180
    h:event("CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF","Priest casts Fortitude on you."); h:advance(1); eq(#h.sent,0)
    h.env.GetPlayerBuffTimeLeft=nil
    h:event("CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF","Priest casts Fortitude on you."); h:advance(1); eq(#h.sent,0)
end)
test("ten-second cooldown and failed sends are safe",function()
    local h=make({cooldown=10,delay=0}); h:buff(); h:advance(0.1); h:buff(); h:advance(1); eq(#h.sent,1)
    h:advance(10); h:buff(); h:advance(0.1); eq(#h.sent,2)
    h=make({delay=0}); h.sendError=true; h:buff(); h:advance(1); eq(#h.sent,0)
    h=make({channel="EMOTE",delay=0}); h.emoteError=true; h:buff(); h:advance(1); eq(#h.emotes,1)
end)

test("party and raid filters cover every mode and both checkbox combinations",function()
    for _, reply in ipairs({"WHISPER","EMOTE","CUSTOM","SAY"}) do
        for _, roster in ipairs({"party","raid"}) do
            for _, allow in ipairs({false,true}) do
                for _, exclude in ipairs({false,true}) do
                    for _, member in ipairs({false,true}) do
                        local h=make({delay=0,channel=reply=="CUSTOM" and "EMOTE" or reply,
                            emoteText=reply=="CUSTOM" and "thanks {name}!" or nil,
                            groups=allow,skipGroupWhispers=exclude})
                        h[roster]="Member";h:buff(member and "Member" or "Outsider");h:advance(0.1)
                        eq(#h.sent+#h.emotes,allow and (not exclude or not member) and 1 or 0)
                    end
                end
            end
        end
    end
end)
test("joining the group during the emote delay suppresses the reply",function()
    local h=make({delay=1,channel="EMOTE",skipGroupWhispers=true})
    h:buff("Member");h.party="Member";h:advance(1.1);eq(#h.emotes,0)
end)
test("groupthanks and groupwhisper commands control the same all-mode setting",function()
    for _, command in ipairs({"groupthanks","groupwhisper"}) do
        local h=make({delay=0,channel="EMOTE"});h.party="Member"
        h:cmd(command.." off");h:buff("Member");h:advance(0.1);eq(#h.emotes,0)
        h:cmd(command.." on");h:buff("Member");h:advance(0.1);eq(#h.emotes,1)
    end
end)

for _,item in ipairs(tests) do item[2](); passed=passed+1; print("PASS "..item[1]) end
print(passed.." OctoThanks native tests passed")
