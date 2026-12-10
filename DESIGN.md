---
version: alpha
name: "put.io on Roku"
description: "Design contract for the put.io Roku channel: put.io tokens on custom SceneGraph components."
mode: "dark only"
---

# put.io on Roku

Shared colours, type families and icons come from
[`@putdotio/design`](https://github.com/putdotio/putio-design/tree/main/dist).
Its [DESIGN.md](https://github.com/putdotio/putio-design/blob/main/DESIGN.md)
sets the rules for every platform. This file sets how Roku applies them.

## Layout

- Author at 1920x1080 FHD. Never author at 1280x720.
- Take screen, grid, margin, row and border values from [UiMetrics.brs](components/shared/UiMetrics/UiMetrics.brs).
- Snap computed positions with `uiSnap()` to the 3px grid.
- The page margin is a constant. Do not read `tv.overscan.*`.
- Borders are 3px. A 1px border disappears after the device scales the frame.
- Import `DialogStyle.brs` after `UiMetrics.brs`.

## Typography

- [Typography.brs](components/shared/Typography/Typography.brs) owns the type roles and sizes.
- Each role names the Roku built-in font that stands in when the brand faces are absent.
- A size change reflows every label and row. Treat it as a layout change.
- Set no mono font in the channel.
- Roku has no tabular figures. Leave room for numbers to reflow.

## Colors

- [generate-roku-design.ts](scripts/generate-roku-design.ts) maps token keys to Roku names and writes [DesignTokens.brs](source/DesignTokens.brs).
- Read colours with `designTokenColor(name)` or `setDialogNodeColor(node, name)`.
- Write no hex literal in a `.brs` or `.xml` file.
- To add a colour, add a row to the generator map. A missing key fails the build.
- Names can mislead: `primaryPressed` is the same yellow as `primary`, and `transparent` is the list-item background. Read the map.

## Shapes

- SceneGraph has no corner radius.
- Rounded focus comes from the nine-patch [list-item-focus.9.png](images/list-item-focus.9.png).
- Do not read `--radius-tv`.

## Components

- Use stock nodes for the overhang, keyboard, lists, video, audio and images: `Overhang`, `MiniKeyboard`, `MarkupList`, `Video`, `Audio`, `Poster`.
- Build the rest from tokens in [components/shared](components/shared).
- Extend `AppDialog` and `DialogStyle.brs` for every modal. Build no one-off modal.
- Use `MiniKeyboard` for text entry. Do not restyle it or blend its focus.
- `ScreenHeader` keeps the stock `Overhang` for logo and options, with no clock. It draws the title and divider itself.
- Only Files shows the overhang options affordance.
- `ListItem`, `FileListItem` and `HistoryListItem` share one 120px row.
- A value-bearing `ListItem` caps its title before the value slot. Settings values cycle on OK.

### Focus

- Lists focus with the nine-patch, blended to `focus`, drawn under the row.
- Focus has no scale, elevation or border.
- Dialog buttons are full-width bars set by `applyDialogButtonState`. They skip `tv.focus.control.*`.
- Player controls focus on a grey disc. The focused progress bar thickens.

## Icons

- Icons are Phosphor glyphs, rendered to white PNG templates and tinted at runtime with `blendColor`.
- [phosphor-icons.json](config/phosphor-icons.json) maps each asset name to a Phosphor name and weight. Use the asset name.
- Change icons in the manifest, then run `pnpm roku icons`. Never edit `images/icons/*.png` by hand.
- File, navigation and settings glyphs are `primary`. History errors are `danger`.
- Player controls stay white over video.
- Active and transport glyphs use the fill weight. Others use regular.
- Brand art, posters, splash, loaders and focus art stay outside the icon set.

## Content

- Show raw filenames verbatim.
- Browse is a list. Do not use `PosterGrid` or `RowList`.
- Show no on-screen remote hints.
- A destructive dialog names the file in its body. Cancel takes focus first.
- History shows only `transfer_completed` and `file_shared` events.
- Sign-in shows a device code that the user redeems at `put.io/link` on another device.
