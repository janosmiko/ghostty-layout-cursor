# ghostty-layout-cursor

Changes the Ghostty cursor color to show the active macOS keyboard layout.

## Install

1. Add these lines to `~/.config/ghostty/config`:

   ```
   config-file = ?layout-cursor
   app-notifications = no-config-reload
   ```

2. Run `make install`.

## Configure

Edit the `colors` map in `main.swift`, then run `make install`. A layout that is not in the map keeps the theme cursor color.

To find a layout ID, run `defaults read com.apple.HIToolbox AppleSelectedInputSources`.

## Uninstall

Run `make uninstall`.
