# QuestList

A quest tracker replacement for **WoW Forever**. It hides the default on-screen quest tracker and shows your quest log in a clean, transparent list: objectives, progress, quest items and all, ordered so the quests near you come first.

## Features

- **Quests with objectives.** Every quest in your log, with its objectives listed underneath. Finished objectives turn green. Click the **+/−** beside a quest to collapse its objectives into a `(done/total)` count.
- **Difficulty colors.** Quest titles are colored by difficulty, like the default quest log: red, orange, yellow, green, grey.
- **Smart ordering.** Zone groups are sorted in this order:
  1. The zone you're in, then other zones by distance
  2. Events (Seasonal and holiday quests)
  3. Professions
  4. Everything else (class quests and so on)

  Inside each zone, quests are listed from highest level to lowest.
- **Collapsible zones.** Click a zone heading to collapse or expand it. Each heading shows progress as `(completed/total)` and turns green when every quest in the zone is done. Collapsed zones are remembered.
- **Quest item buttons.** Quests with a usable item get a button beside them, with its cooldown and charges shown.
- **Tracker-style window.** Transparent, with no border. Click the "Quests" heading (or its **+/−**) to collapse the whole list down to the heading. Hover to see a faint background, the close button and the resize grip. Drag the heading to move it. Clicks on empty space go through to the game world.
- **Minimap button.** Click it to show or hide the list, right-click it for settings, and drag it around the minimap edge.
- **Settings window.** Turn features on and off without slash commands.

## Installation

1. Copy the `QuestList` folder into your WoW Forever AddOns folder. For example:
   `World of Warcraft/_classic_era_/Interface/AddOns/QuestList/`
   Check which folder your client actually uses.
2. Make sure the folder contains `QuestList.toc` and `QuestList.lua`.
3. Start the game (or type `/reload`) and enable **QuestList** in the AddOns list on the character screen.

If the addon shows as **out of date**, check your client's interface version with
`/dump select(4, GetBuildInfo())` and update the `## Interface:` line in `QuestList.toc` to match.

## Usage

| Action | What it does |
|---|---|
| Click a quest | Open it in the quest log |
| Shift-click a quest | Track or untrack it |
| Click the "Quests" heading or its **+/−** | Collapse or expand the whole list |
| Click a zone heading or its **+/−** | Collapse or expand the zone |
| Click **+/−** beside a quest | Collapse or expand its objectives |
| Click a quest item button | Use the item |
| Drag the heading | Move the window |
| Drag the bottom-right corner (on hover) | Resize the window |
| Click the minimap button | Show or hide the window |
| Right-click the minimap button | Open or close the settings window |
| Drag the minimap button | Move it around the minimap |

### Slash commands

| Command | What it does |
|---|---|
| `/ql` or `/questlist` | Show or hide the window |
| `/ql reset` | Move the window back below the minimap and restore its default size |
| `/ql tracker` | Bring back the default quest tracker, or hide it again |
| `/ql minimap` | Hide or show the minimap button |
| `/ql settings` | Open or close the settings window (`/ql config` and `/ql options` also work) |

### Settings

Right-click the minimap button, or type `/ql settings`.

| Option | Default | What it does |
|---|---|---|
| Show quest list | on | Show or hide the window (same as `/ql`) |
| Replace the default quest tracker | on | Hide the game's own tracker (same as `/ql tracker`) |
| Show minimap button | on | Same as `/ql minimap` |
| Show quest objectives | on | Objective lines under each quest |
| Show quest levels | on | The `[12]` before quest titles |
| Sort zones: location, events, professions | on | Turn off to keep the game's quest log order |
| Lock window position and size | off | Stops the window being dragged or resized. It also stays fully transparent on hover: no background, close button or resize grip |

The **Reset position and size** button does the same as `/ql reset`. Escape closes the settings window.

All settings are saved per account in `QuestListDB`.

## Notes and limitations

- **Combat.** Quest item buttons are secure buttons, so WoW won't let addons add, move or hide them during combat. While you're in combat:
  - the window can't be moved, resized, closed, or collapsed with its **+/−**
  - changes to the list (a new quest item, collapsing a zone) only reach the item buttons once combat ends
- **Hiding the default tracker** also hides its own item buttons. QuestList's buttons replace them. Shift-click tracking still works, but it changes the hidden default tracker.
- **Distances** are straight-line distances from you to each zone's center, not travel time. Inside instances your position isn't available, so other zones keep their quest log order.
- **Heading detection.**
  - Event headings are recognized from a list of English holiday names, plus any holiday the in-game calendar says is running today.
  - Profession headings are recognized in English and in your client's language.
  - A heading that doesn't match a known zone name is sorted under "everything else".
- **Escape** doesn't close the window, since it stands in for the tracker. Use the close button, `/ql` or the minimap button.

## Development

The addon has no libraries: one Lua file for the code and one for translations.

```
QuestList/
├── QuestList.toc      addon metadata (load order: Locales.lua, QuestList.lua)
├── Locales.lua        translated text
├── QuestList.lua      all addon code
└── tools/
    ├── check.js       Lua 5.1 syntax and scope checker
    └── package.json
```

### Localization

The addon's own text is translated for:
- English
- Russian
- German
- French
- Spanish (Spain and Mexico)
- Brazilian Portuguese
- Italian
- Korean
- Simplified Chinese
- Traditional Chinese

Quest, zone, objective and profession names come from the game, so they're always in your client's language.

To use translated text in the code:
1. Add the string to the `enUS` table in `Locales.lua`.
2. Use it in `QuestList.lua` as `L.YOUR_KEY`.
3. Add a translation to as many other language tables as you can. Missing translations fall back to English.

Keep `|cffffffff...|r` color codes and `%s` placeholders intact when translating. The AddOns list description is translated separately, with the `## Notes-xxXX:` lines in `QuestList.toc`.

The translations haven't been reviewed by native speakers yet. Corrections are welcome.

### Checking the code

`tools/check.js` parses every `.lua` file as Lua 5.1, the version WoW uses. It reports:
- syntax errors
- names used as globals that are also declared `local` elsewhere in the file. This is usually a function called before its `local` definition, which only fails at runtime in-game.
- every global the file reads and writes, so you can review them

It needs [Node.js](https://nodejs.org/). To install it once:

```bash
cd tools && npm install --no-bin-links
```

Then, from the addon folder:

```bash
node tools/check.js
```

It exits with code 1 if there are syntax errors or likely scope bugs.

`.git`, `tools/`, `README.md` and `.gitignore` live in the addon folder but are ignored by the game, which only loads the files listed in `QuestList.toc`. Leave them out when packaging the addon for release.
