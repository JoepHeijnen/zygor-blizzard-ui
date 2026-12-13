# Zygor Blizzard UI

A small add-on for **WoW Forever** that gives Zygor Guides Viewer's windows a standard Blizzard look. It works together with Zygor's **"Quest Tracker (Blizzard)"** skin.

It is opt-in: with this add-on disabled, Zygor runs exactly as shipped. Zygor's own files are not changed.

## What it does

Each part can be switched on or off under **Esc > Options > AddOns > Zygor Blizzard UI** (or `/zbui`):

| Setting | Effect |
|---|---|
| Use the Quest Tracker (Blizzard) skin on every character | Zygor stores its skin per character; with this on, every character logs in with this skin |
| Open Zygor's options in Blizzard's Settings | Every Zygor options button opens Zygor's pages in Blizzard's Settings window |
| Blizzard-style controls on Zygor's option pages | Blizzard's checkboxes, sliders, headings and thin scrollbar |
| Guide menu in a Blizzard window | Blizzard window border, title bar, inset and search box around the guide menu |
| Blizzard font and scrollbars in Zygor's windows | Friz Quadrata with shadow, and Blizzard's thin scrollbars |
| Hide the Zygor logo and mascot | Logo and mascot placeholders hidden; guide images stay |
| Popups and small menus in Blizzard style | Popups look like Blizzard dialogs; small menus get the tooltip border |
| Notifications as a balloon next to the Social button | New notifications appear in Blizzard's help balloon next to the Social (O) button |
| Notification list as a Blizzard menu | The minimap icon opens the notification list as a Blizzard menu |

Everything is on by default. After changing a setting, reload the UI (the page shows a button for it).

## Requirements

- Zygor Guides Viewer (Forever): `ZygorGuidesViewerForever`
- Zygor's "Quest Tracker (Blizzard)" skin (style id `blizzard`), selected as the viewer skin. With any other skin this add-on changes nothing.

## Install

Copy the `ZygorBlizzardUI` folder into `World of Warcraft\_forever_\Interface\AddOns\`, then restart the game.

## How it works

- `Config.lua` puts SkinData flags and skin values on Zygor's `blizzard` style when the add-on loads, one group per enabled setting. The `blizzard-glass` variant inherits them.
- `BlizzardUI.lua` hooks Zygor (options, guide menu, popups, notifications). It only acts when the current skin carries the matching flag.
- `Settings.lua` holds the settings page, built from Blizzard's own templates.

Atlases are drawn at or below their native size, so everything scales with the UI scale without getting blurry.
