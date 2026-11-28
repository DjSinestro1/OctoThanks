-- Vanilla restores SavedVariables after addon Lua runs, before ADDON_LOADED.
local function eq(a, b) assert(a == b, tostring(a) .. " ~= " .. tostring(b)) end
local function load(saved, legacy, useVariablesLoaded)
    local env = setmetatable({SlashCmdList = {}}, {__index = _G})
    env._G = env
    local root
    env.GetTime = function() return 100 end
    env.DEFAULT_CHAT_FRAME = {AddMessage = function() end}
    env.CreateFrame = function()
        root = {scripts = {}, events = {}}
        function root:RegisterEvent(name) self.events[name] = true end
        function root:SetScript(name, fn) self.scripts[name] = fn end
        return root
    end
    local chunk = assert(loadfile("OctoThanks.lua"))
    setfenv(chunk, env); chunk()
    -- This assignment models the client's SavedVariables restore, NOT preloading.
    env.OctoThanksDB = saved
    local function event(name, arg)
        if legacy then
            env.event, env.arg1, env.this = name, arg, root
            root.scripts.OnEvent()
        else root.scripts.OnEvent(root, name, arg) end
    end
    event("ADDON_LOADED", "AnotherAddon")
    eq(env.OctoThanksDB, saved)
    event(useVariablesLoaded and "VARIABLES_LOADED" or "ADDON_LOADED", "OctoThanks")
    return env, event, root
end
for _, legacy in ipairs({false, true}) do
    for _, useVariablesLoaded in ipairs({false, true}) do
        local saved = {delay = 1, cooldown = 60, includeGroup = true}
        local env, event, root = load(saved, legacy, useVariablesLoaded)
        eq(env.OctoThanksDB, saved)
        local cmd = env.SlashCmdList.OCTOTHANKS
        cmd("mode emote"); cmd("delay 2"); cmd("cooldown 30")
        cmd("group off"); cmd("emotes random"); cmd("groupwhisper off")
        cmd("ignore add 21562"); cmd("message Cheers!")
        eq(saved.channel, "EMOTE"); eq(saved.delay, 2); eq(saved.cooldown, 30)
        assert(root.events.ADDON_LOADED and root.events.VARIABLES_LOADED)
        eq(saved.groups, false); eq(saved.emoteStyle, "RANDOM")
        eq(saved.skipGroupWhispers, true); eq(saved.ignoredBuffs["id:21562"], "21562")
        eq(saved.message, "Cheers!")
        event("VARIABLES_LOADED")
        event("ADDON_LOADED", "OctoThanks")
        local reloaded = load(saved, legacy, useVariablesLoaded)
        reloaded.SlashCmdList.OCTOTHANKS("delay 1")
        eq(saved.delay, 1); eq(saved.cooldown, 30); eq(saved.channel, "EMOTE")
        eq(saved.groups, false); eq(saved.emoteStyle, "RANDOM")
        local fresh = load(nil, legacy, useVariablesLoaded)
        eq(fresh.OctoThanksDB.channel, "WHISPER")
        eq(fresh.OctoThanksDB.delay, 5); eq(fresh.OctoThanksDB.cooldown, 60)
    end
end
print("PASS OctoThanks late SavedVariables load, live table identity, all saved options, reload, and fresh defaults")

