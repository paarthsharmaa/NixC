-- Yoga 6 13ALC6 internal panel.
--
-- Start at integer scale 1 for predictable application
-- rendering. Move to 1.25 only if the interface feels too small.

local internalOutput = "eDP-1"

hl.monitor({
    output = internalOutput,
    mode = "1920x1080@60",
    position = "0x0",
    scale = 1,
})

-- Fallback for USB-C displays and unexpected connector names.

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

return { primaryOutput = internalOutput }
