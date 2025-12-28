# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Z Lockscreen is a minimal KOReader plugin that displays custom content on e-reader sleep screens. It demonstrates how to create a custom screensaver by patching KOReader's screensaver system.

## Development

**No build process required** - Lua plugins run directly in KOReader.

### Deployment

Copy the entire `zlockscreen.koplugin` directory to the KOReader plugins folder:
- Kindle: `/mnt/us/koreader/plugins/`
- Kobo: `/mnt/onboard/.adds/koreader/plugins/`
- Android: `/sdcard/koreader/plugins/`

### Enabling the Plugin

After deployment, go to: Settings > Screen > Sleep screen > Wallpaper > Show zlockscreen on sleep screen

## Architecture

The plugin consists of the following files:
- `_meta.lua` - Plugin metadata (name, description) required by KOReader
- `main.lua` - Core plugin implementation and monkey patching logic
- `screen_top.lua` - Top half widget (quote display)
- `screen_bottom.lua` - Bottom half widget (greeting and date)
- `scripts/quotes.lua` - Quote data

### Core Mechanism: Monkey Patching

The plugin uses two patching strategies to extend KOReader without modifying its source:

1. **`patchDofile()`** - Intercepts `dofile()` to inject a custom menu option into the screensaver wallpaper submenu when KOReader loads the screensaver menu module

2. **`patchScreensaver()`** - Overrides `Screensaver.show()` to display a custom widget when `screensaver_type == "zlockscreen"`, handling device rotation and falling back to default behavior if widget creation fails

### Widget Display

The lockscreen is split into two halves:

- **Top half** (`screen_top.lua`) - Displays a random quote with author, centered vertically
- **Bottom half** (`screen_bottom.lua`) - Displays "Hello, Duong!" greeting and current date, centered vertically

`main.lua:createWidget()` composes these two halves using `ScreenTop:create()` and `ScreenBottom:create()`.

## KOReader Dependencies

All imports are from KOReader's standard library:
- `ui/widget/container/widgetcontainer` - Base plugin class
- `ui/widget/screensaverwidget` - Screensaver wrapper
- `ui/widget/container/centercontainer` - Centering layout container
- `ui/widget/verticalgroup` - Vertical stacking layout
- `ui/widget/textwidget` - Single-line text display
- `ui/widget/textboxwidget` - Multi-line wrapped text display
- `ui/widget/verticalspan` - Vertical spacing
- `ui/font` - Font management
- `ffi/blitbuffer` - Colors and drawing primitives
- `device` - Device APIs and rotation handling
- `G_reader_settings` - Persistent settings storage
