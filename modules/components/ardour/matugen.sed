/^<\?xml /d
s/theme-name="[^"]+"/theme-name="NixC Matugen"/
s/(name="theme:bg" value=")[^"]+/\1{{colors.surface.default.hex_stripped}}ff/
s/(name="theme:bg1" value=")[^"]+/\1{{colors.surface_container.default.hex_stripped}}ff/
