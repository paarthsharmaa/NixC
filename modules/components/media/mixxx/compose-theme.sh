# Deere's stylesheet refers to icons relative to the stock skin directory.
# Mixxx resolves the system-skin prefix from either stock or user skins.
sed 's|url(skin:/\.\./Deere/|url(skins:Deere/|g' "$stockStyle" > "$out"
cat "$palette" >> "$out"
