# Changelog

All notable changes to QuestList are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0] - 2026-12-18

### Added
- **Show only tracked quests** option in the settings window. When on, the list shows only quests tracked on the objective tracker (Shift-click a quest to track or untrack it). Zones with no tracked quests are hidden. Off by default.

## [0.2.0] - 2026-12-16

### Added
- **Settings window.** Right-click the minimap button, or type `/ql settings` (`/ql config` and `/ql options` also work). It has toggles for:
  - the quest list
  - tracker replacement
  - the minimap button
  - objectives
  - quest levels
  - zone sorting
  - the window lock

  It also has a **Reset position and size** button.
- New options: **Show quest objectives**, **Show quest levels**, **Sort zones** (turn it off to keep the game's quest log order), and **Lock window position and size**.
- **Collapsible quests.** A **+/−** beside each quest with objectives collapses them into a `(done/total)` count.
- **Collapsible list.** Click the "Quests" heading or its **+/−** to collapse the whole list down to the heading.
- **Localization.** The addon's text is translated for Russian, German, French, Spanish (Spain and Mexico), Brazilian Portuguese, Italian, Korean, and Simplified and Traditional Chinese. The AddOns list description is translated too.
- `## Category: Quests` in the TOC, for clients that group addons by category.
- README.

### Changed
- Quests inside each zone are listed from highest level to lowest.
- Zone headings use **+/−** icons instead of `[+]`/`[-]` text, and the list is indented as a tree: zones, then quests, then objectives.
- A locked window stays fully transparent on hover: no background, close button or resize grip.
- New AddOns list description: "Replaces the quest tracker with a sorted, collapsible quest list."

## [0.1.0] - 2026-12-16

First version.

### Added
- Quest list window with each quest's objectives. Finished objectives and completed quests are shown in green.
- Quest titles colored by difficulty, like the default quest log.
- Collapsible zone headings with `(completed/total)` progress. Collapsed zones are remembered.
- Zones ordered by your location: current zone first, then other zones by distance, then events, professions and everything else.
- Quest item buttons with cooldowns and charges.
- Replaces the default on-screen quest tracker. Toggle with `/ql tracker`.
- Transparent, tracker-style window. Move it by dragging the heading, resize it from the corner, and it remembers its position and size.
- Click a quest to open it in the quest log. Shift-click to track it.
- Minimap button that shows or hides the window, and can be dragged around the minimap.
- Slash commands: `/ql`, `/ql reset`, `/ql tracker`, `/ql minimap`.
- Combat-safe behavior: anything the game doesn't allow during combat waits until combat ends.
- `tools/check.js`, a Lua 5.1 syntax and scope checker for development.
