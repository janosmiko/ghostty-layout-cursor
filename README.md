# ghostty-layout-cursor

Draws a flag on the Ghostty cursor to show the active macOS keyboard layout.

## Install

1. Add these lines to `~/.config/ghostty/config`:

   ```
   config-file = ?layout-cursor
   app-notifications = no-config-reload
   ```

2. Run `make install`.

## Configure

Edit the `settings` map in `main.swift`, then run `make install`. Each entry holds the Ghostty config lines for one layout, for example a flag shader from `flags/` or a `cursor-color`. A layout that is not in the map keeps the theme cursor.

To find a layout ID, run `defaults read com.apple.HIToolbox AppleSelectedInputSources`.

## Uninstall

Run `make uninstall`.
