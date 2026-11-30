# 1.7.1

- Fixes the party/raid caster exclusion applying only to whispers. It now blocks every thank-you mode for your group members, including built-in emotes and custom-emote prompts; OctoWoW also excludes group casters from Say and automatic custom emotes.
- Renames the checkbox to Do not thank party/raid buff casters so its effect is clear.
- Preserves existing saved checkbox selections and continues allowing replies to outsiders when Allow thank-yous while grouped is enabled.
- Adds `/ot groupthanks on|off`; keeps `groupwhisper` as an alias for the same setting.

# 1.7.0

- Brings the UI and options up to Forever Thanks 0.1.0.23, using native Vanilla callbacks and timers.
- Adds shared/character-specific custom text, caster and buff placeholders, and editable random whisper lists.
- Keeps Whisper as the default and preserves automatic Say, built-in emotes, and custom text emotes on this client.
- Requires buffs longer than five minutes, with verified duration in the chat fallback.
- Adds movement-aware random animations, spaced replies to different casters, and cooldowns from 10 to 3600 seconds.
- Adds the saved minimap hide/show option, square-map positioning, optional shared icon-bag registration, and click-to-toggle options.
- Preserves the earlier fixes for settings reverting after logout, old group preferences, and legacy callback handling.

# 1.6.3

- Fixes all settings reverting after reload or logout on Vanilla clients by initializing only after SavedVariables are loaded.
- Keeps GUI controls, slash commands, and minimap position bound to the actual saved settings table.
- Fixes checkbox callbacks on clients that supply the legacy global `this` instead of a button argument.
- Adds regression coverage for late SavedVariables loading and persistence of mode, delay, cooldown, group settings, emote style, custom messages, and ignored buffs.

# 1.6.2

- Fixes reply delay and per-caster cooldown reverting after editing the options window without pressing Enter.
- Saves valid numbers as they are typed, including when another control is clicked or the window is closed.
- Invalid entries restore the last valid value without clearing the other field.
- Preserves an explicitly saved one-second reply delay on login instead of resetting it to five seconds.
- Adds options-window regression tests, including Vanilla callbacks and reloading saved settings.

# 1.6.1

- Fixes the missing minimap icon using a 128x128 TGA texture of the blue Thank You artwork with the golden heart.
- Places the button on the minimap's outer edge and above map artwork.
- Adds dragging around the minimap, with the position saved between sessions.
- Fixes the minimap tooltip callback for Vanilla clients.

# 1.6.0

- Adds an in-game options window opened with `/ot gui` or the minimap button.
- Adds saved controls for enable/disable, whisper/say/emote mode, five-second reply delay, cooldown, group handling, and custom messages.
- Adds optional suppression of whispers to party/raid buff casters.
- Adds random positive emotes: Salute, Bow, Wave, Cheer, and Applaud.
- Adds an ignored-buff list that accepts spell names or spell IDs.
- Migrates the old implicit one-second delay to the new five-second default.
- Keeps slash commands available as a troubleshooting and accessibility fallback.

# 1.5.0

- Changes the default mode from SAY to WHISPER.
- Preserves an explicitly selected SAY, WHISPER, or EMOTE mode across reloads and logouts.
- Repairs installations whose saved mode was missing: they now initialize to WHISPER instead of SAY.
- Adds relog/default-mode regression coverage.

# 1.4.0

- Adds optional targeted THANK emotes via /ot mode emote (channel is an alias).
- Preserves automatic SAY as the default and existing saved SAY/WHISPER choices.
- Emote mode persists across reloads and uses the existing filters, delay, and cooldown.
- Changing mode cancels pending replies. Failed emotes do not trigger chat fallback or retries.
- Targeted emote delivery still needs in-game testing on OctoWoW/Turtle.

# 1.3.0

- Added /ot channel say|whisper; say is now the default for settings without a channel.
- Added 20 slang-inspired replies, for 28 total, with no consecutive random repeat.
- Preserved existing custom messages, buff detection, delay, and per-player cooldown.
- Added automated channel, filter, cooldown, saved-setting, and message-rotation tests.
- New say behavior still needs an in-game check on the legacy client.
