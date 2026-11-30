# OctoThanks

Automatic friendly thanks for OctoWoW / Turtle-style Vanilla clients, by Sinestro. Version 1.7.1 brings the options and features up to Forever Thanks 0.1.0.23 while keeping the older client APIs.

## Features

- Private whispers by default. Optional Say, targeted Thank/random positive emotes, and custom text emotes remain automatic on this client.
- Only buffs lasting strictly longer than five minutes qualify. Self-buffs, NPC buffs, unknown durations, and short effects are ignored.
- 28 varied replies, one custom reply, or your own random whisper list with no consecutive repeats when more than one line is available.
- Shared or character-specific messages and lists. Use {name} for the caster and %s for the buff.
- Five-second default reply delay; per-caster cooldowns from 10 to 3600 seconds (default 60). Replies to different players are spaced three seconds apart.
- Group controls, exclusion of party/raid buff casters from every reply mode, and ignored buffs by name or spell ID.
- Login/zoning settling prevents restored buffs from generating thanks. Random animated emotes wait briefly for movement to stop when movement data is available.
- Saved settings, hideable/draggable heart minimap icon, square-map positioning, shared LibDBIcon icon-bag support when available, and click-to-toggle options.

## Party and raid filters

- **Allow thank-yous while grouped** unchecked: send no thank-yous while in a party or raid, including to outsiders.
- **Do not thank party/raid buff casters** checked: exclude members of your own party/raid in every reply mode. Leave **Allow thank-yous while grouped** checked to continue thanking outsiders.

The second checkbox now covers emotes as well as whispers (and Say on OctoWoW). Existing saved checkbox selections are preserved. `/ot groupthanks off` excludes group casters; `on` includes them. The older `groupwhisper` command remains a compatibility alias and now controls this same all-mode filter.

## Set up

Extract the OctoThanks folder into Interface/AddOns, restart the client, and enable the addon. Open /ot gui or click the heart icon. Click the icon again to close options. Use only one automatic buff-thanking addon at a time.

Select Whisper, Say, or Emote. Edit the custom-message box and click Save message. Empty Whisper text restores built-in replies; empty Emote text uses the built-in Thank/random emote. Custom emote text on this client is sent automatically, unlike the manual draft used on current Blizzard clients.

For your own whisper list, select Whisper and click Edit replies. Paste one reply per line, then Save. Up to 100 different replies, each up to 200 bytes before inserting names. Blank/duplicate lines are ignored; invalid lines are identified without replacing the saved list. Cancel or Escape discards unsaved edits. Restore defaults restores the built-in messages.

Check Use character-specific reply text to give an alt its own messages or list. Otherwise, text is shared. Other settings stay shared.

## Buff detection

Nampower 2.20 or newer provides caster-aware aura application events and reported durations. When unavailable, friendly spell-chat events are matched against the player buff tooltip and remaining time; a reply is sent only when the duration can be verified above five minutes. Unverifiable effects are skipped rather than guessed. No target is changed.

Random animations use GetUnitSpeed when provided, otherwise stationary samples from UnitPosition or GetPlayerMapPosition. If movement cannot be determined, random animation attempts expire; default Thank and chat replies do not need that check. Client limitations can still prevent delivery or animations.

## Commands

- /ot gui, /ot status, /ot preview, /ot debug
- /ot on or /ot off
- /ot mode whisper, /ot mode say, /ot mode emote
- /ot message Your text, /ot message random
- /ot messagescope global or /ot messagescope character
- /ot emotetext Your emote, /ot emotetext default
- /ot delay 5, /ot cooldown 60
- /ot group on|off (groups is also accepted)
- /ot groupthanks on|off
- /ot emotes thank|random
- /ot ignore add|remove|list|clear <buff name or ID>
- /ot minimap on|off

/octothanks is an alias for /ot. The whisper list editor applies only to whispers. Saving the single-message field deactivates the list without deleting it. Reset defaults clears reply text and the list only for the selected scope.

## Validation

Tests cover native and legacy callbacks, late SavedVariables restore, five-minute duration boundaries, group filters, caster cooldowns, queued replies, whisper lists, automatic Say/custom emotes, movement, tooltip duration fallback, minimap managers, and the options editor. Tests use Lua 5.1 with legacy runtime APIs modeled; live OctoWoW/Turtle confirmation is still required.
