return {
    terminal =
        "uwsm app -t service -- kitty",

    browser =
        "uwsm app -t service -- librewolf",

    files =
        "uwsm app -t service -- dolphin",

    launcher =
        "qs ipc call island launcher "
        .. ">/dev/null 2>&1 "
        .. "|| uwsm app -t service -- fuzzel",

    controlCenter =
        "qs ipc call island controlcenter",

    wallpaper =
        "qs ipc call island wallpaper",

    media =
        "qs ipc call island media",

    notifications =
        "swaync-client -t -sw",

    powerMenu =
        "uwsm app -t service -- wlogout",

    lock =
        "hyprlock",

    logout =
        "uwsm stop",

    screenshot =
        "screenshot-region",

    colorPicker =
        "uwsm app -t service -- hyprpicker -a -f hex",

    emoji =
        "qs ipc call island emoji",

    -- Quickshell's clipboard sheet; fuzzel picker if quickshell is down.
    clipboard =
        "qs ipc call island clipboard "
        .. ">/dev/null 2>&1 "
        .. "|| clipboard-picker",
}
