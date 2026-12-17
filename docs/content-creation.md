# Content creation on Yoga and Legion

The `content-creation` preset installs the native launchers. Select a wallpaper
in Quickshell to generate the app palettes. The same `theme-apply` command
restores the last wallpaper and mode at login. Each app can start with its
built-in appearance on a fresh profile.

Paths below use the default XDG locations. Matugen first renders the palettes
in `~/.cache/matugen`. The app-specific files installed by `theme-apply` are
limited to the named themes and skins.

| App | Setup and palette updates |
| --- | --- |
| OBS Studio | After applying a wallpaper, choose **Settings → Appearance → Theme → Yami**, then **Style → NixC Matugen**. For automatic reload, close OBS and set `AutoReload=true` in the existing `[Appearance]` section of `~/.config/obs-studio/user.ini`, then reopen it. OBS watches `themes/NixC-Matugen.ovt` in that config directory. It reloads the colors while open. It reads the theme's light/dark metadata at startup. |
| GPU Screen Recorder | Open **GPU Screen Recorder** from the launcher and press **Left Alt+Z** to show the stock overlay. Use its Record and Replay controls. Autostart is opt-in through the overlay. |
| Kdenlive | The shared Qt palette and Darkly apply on startup. After applying a wallpaper, select **Settings → Color Scheme → Matugen** to use `~/.local/share/color-schemes/Matugen.colors` explicitly. Reopen Kdenlive to pick up changes, or switch to another scheme and back to Matugen in the menu. Breeze is available in the same menu. |
| GIMP | In **Edit → Preferences → Interface → Theme**, select **System**. The palette comes from `~/.config/gtk-3.0/gtk.css`. Reopen GIMP after changing the wallpaper to refresh GTK's user stylesheet. **Reload Current Theme** refreshes GIMP's selected theme. |
| Ardour | Choose **Edit → Preferences → Appearance → Colors → Color Theme → NixC Matugen**. Ardour reads `~/.config/ardour9/themes/nixc_matugen-ardour.colors` the next time it opens. The theme uses the stock Dark or Captain Light palette as its base. |
| Mixxx | Choose **Preferences → Interface → Skin → NixC Matugen**. The Deere-based variant uses `~/.mixxx/skins/NixC Matugen/skin.xml` and `style.qss`. It refreshes on launch. For an in-session refresh, start with `mixxx --developer` and choose **Developer → Reload Skin** between sets. |
| Audacity | Choose the built-in theme and accent under **Preferences → Appearance**. Audacity 4.0 uses its bundled palettes and has no supported custom palette import. |
| Blender | Choose **Edit → Preferences → Themes → Presets → NixC Matugen**. The preset already appears in the menu through `~/.config/blender/5.2/scripts/presets/interface_theme/NixC_Matugen.xml`. Select the preset again after a wallpaper change. |
