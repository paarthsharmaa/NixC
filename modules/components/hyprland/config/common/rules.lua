hl.window_rule({
    name =
        "suppress-maximize-events",

    match = {
        class = ".*",
    },

    suppress_event =
        "maximize",
})

hl.window_rule({
    name =
        "fix-xwayland-drag-focus",

    match = {
        class = "^$",
        title = "^$",

        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },

    no_focus = true,
})

-- Notification center drops down from the top edge.
hl.layer_rule({
    name =
        "notification-center-slide",

    match = {
        namespace = "^swaync-control-center$",
    },

    animation = "slide top",
})

-- Quickshell clipboard sheet rises from the bottom edge.
hl.layer_rule({
    name =
        "clipboard-slide",

    match = {
        namespace = "^quickshell:clipboard$",
    },

    animation = "slide bottom",
})

hl.layer_rule({
    name =
        "emoji-slide",

    match = {
        namespace = "^quickshell:emoji$",
    },

    animation = "slide bottom",
})

-- Quickshell slides the visible bar inside its full-height layer surface.
hl.layer_rule({
    name = "quickshell-pill",
    match = { namespace = "^quickshell:pill$" },
    no_anim = true,
})

-- Keep the black screen masks flush with the panel during session changes.
hl.layer_rule({
    name =
        "screen-corners",

    match = {
        namespace = "^nixc-screen-corner$",
    },

    no_anim = true,
    blur = false,
})
